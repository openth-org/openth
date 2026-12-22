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
import android.os.Build;
import android.os.Bundle;
import android.system.Os;
import android.util.Log;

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
