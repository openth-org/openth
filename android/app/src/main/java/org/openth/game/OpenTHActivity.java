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
