/*
Copyright (c) 2026 Jan Bakalar

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
of the Software, and to permit persons to whom the Software is furnished to do
so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/

package org.openth.game;

import android.Manifest;
import android.content.pm.PackageManager;
import android.graphics.Insets;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.system.Os;
import android.util.Log;
import android.view.Window;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;

import org.libsdl.app.SDLActivity;

import java.io.File;

/**
 * The game itself: SDL's activity running the native library "main" (the
 * OpenTH engine). LauncherActivity has already unpacked the game's own files
 * into files/game and the player's Theme Hospital files into the app's
 * external files folder, and written config.txt.
 */
public class OpenTHActivity extends SDLActivity {
    private static final String TAG = "OpenTH";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        // The game finds its settings folder from XDG_CONFIG_HOME
        // (config_finder.lua) and the player's name from USER.
        try {
            Os.setenv("XDG_CONFIG_HOME", Paths.configHome(this).getAbsolutePath(), true);
            Os.setenv("HOME", getFilesDir().getAbsolutePath(), true);
        } catch (Exception e) {
            Log.e(TAG, "setenv failed", e);
        }
        super.onCreate(savedInstanceState);
        if (Build.VERSION.SDK_INT >= 30 && mLayout != null) {
            mLayout.setOnApplyWindowInsetsListener((view, insets) -> {
                checkBars(insets);
                return view.onApplyWindowInsets(insets);
            });
            hideBars();
        }
    }

    // The system bars (status bar, navigation bar). The game has the whole
    // screen. SDL asks for that at the start, and hides bars that come back
    // only in some cases: on a phone the status bar stayed, and the bottom of
    // the picture, with the buttons there, was cut off (Jan, 2026-12-23, moto
    // g32; what brought the bar back there is not known). So: the window never
    // makes room for the bars by itself, bars that show are hidden again, and
    // if they stay all the same, the game gets the space beside them. (Android
    // 11 and later; before that, SDL's own way.)

    /** Time before bars that show are hidden (again), in ms. */
    private static final int HIDE_BARS_AFTER = 500;
    /** Tries to hide them before the game makes room for them. */
    private static final int HIDE_BARS_TRIES = 3;
    private final Handler barsHandler = new Handler(Looper.getMainLooper());
    private int barsTries = 0;

    private final Runnable hideBarsAgain = () -> {
        if (isFinishing() || isDestroyed() || !hasWindowFocus() || mLayout == null) {
            return;
        }
        barsTries++;
        hideBars();
        WindowInsets insets = mLayout.getRootWindowInsets();
        if (insets != null) {
            checkBars(insets);
        }
    };

    private void hideBars() {
        if (Build.VERSION.SDK_INT < 30) {
            return;
        }
        Window window = getWindow();
        WindowManager.LayoutParams attrs = window.getAttributes();
        if (attrs.layoutInDisplayCutoutMode
                != WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS) {
            attrs.layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_ALWAYS;
            window.setAttributes(attrs);
        }
        window.setDecorFitsSystemWindows(false);
        WindowInsetsController bars = window.getDecorView().getWindowInsetsController();
        if (bars != null) {
            bars.setSystemBarsBehavior(
                    WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            bars.hide(WindowInsets.Type.systemBars());
        }
    }

    /** Do bars show, though they should not? (A swipe's passing bars are not
     * told to the app, so they do not count.) */
    private void checkBars(WindowInsets insets) {
        if (Build.VERSION.SDK_INT < 30 || mLayout == null) {
            return;
        }
        if (insets.isVisible(WindowInsets.Type.ime())) {
            // (The keyboard may bring the navigation bar: not ours to hide.)
            barsHandler.removeCallbacks(hideBarsAgain);
            return;
        }
        boolean shown = insets.isVisible(WindowInsets.Type.statusBars())
                || insets.isVisible(WindowInsets.Type.navigationBars());
        if (!shown) {
            barsHandler.removeCallbacks(hideBarsAgain);
            barsTries = 0;
            mLayout.setPadding(0, 0, 0, 0);
            return;
        }
        if (barsTries >= HIDE_BARS_TRIES) {
            // They stay: the game beside them (the surface gets the new size,
            // and the game with it). Another try when the app gets the focus.
            Insets space = insets.getInsets(WindowInsets.Type.systemBars());
            mLayout.setPadding(space.left, space.top, space.right, space.bottom);
        } else if (hasWindowFocus()) {
            barsHandler.removeCallbacks(hideBarsAgain);
            barsHandler.postDelayed(hideBarsAgain, HIDE_BARS_AFTER);
        }
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus && Build.VERSION.SDK_INT >= 30 && mLayout != null) {
            // Back from another app, a question of Android's or the shade.
            barsTries = 0;
            hideBars();
            WindowInsets insets = mLayout.getRootWindowInsets();
            if (insets != null) {
                checkBars(insets);
            }
        }
    }

    /**
     * The game has ended (its Exit): the app goes away as a whole, gone from
     * the recent apps too, and its process ends (Jan, 2026-12-21: "when I
     * click on the exit button, the game doesn't actually close, I only get
     * back to the OS"). SDL finishes the activity when its main returns; the
     * engine cannot start again in the same process anyway.
     */
    @Override
    public void finish() {
        if (mSDLMainFinished) {
            finishAndRemoveTask();
        } else {
            super.finish();
        }
    }

    /** sdl.androidMessage: the game's messages to the Java side. */
    private static final int MESSAGE_KEEP_RUNNING = 0x8001;

    @Override
    protected boolean onUnhandledMessage(int command, Object param) {
        if (command == MESSAGE_KEEP_RUNNING) {
            // (A multiplayer room or game: kept running behind other apps,
            // GameService; its notification may first need the player's yes.)
            boolean on = (param instanceof Integer) && ((Integer) param) != 0;
            if (on && Build.VERSION.SDK_INT >= 33
                    && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                        != PackageManager.PERMISSION_GRANTED) {
                requestPermissions(new String[] { Manifest.permission.POST_NOTIFICATIONS }, 1);
            }
            GameService.set(this, on);
            return true;
        }
        return super.onUnhandledMessage(command, param);
    }

    @Override
    protected void onDestroy() {
        barsHandler.removeCallbacks(hideBarsAgain);
        GameService.set(this, false);
        super.onDestroy();
        if (mSDLMainFinished) {
            Log.v(TAG, "the game ended: the process ends too");
            System.exit(0);
        }
    }

    @Override
    protected String[] getLibraries() {
        // SDL3 and every other library are linked into libmain.so.
        return new String[] { "main" };
    }

    @Override
    protected String[] getArguments() {
        File lua = new File(Paths.gameDir(this), "CorsixTH.lua");
        return new String[] { "--interpreter=" + lua.getAbsolutePath() };
    }
}
