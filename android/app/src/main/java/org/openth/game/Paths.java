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

import android.content.Context;

import java.io.File;

/** Where the Android build keeps its files. */
final class Paths {
    private Paths() {}

    /** The game's own Lua scripts, graphics and fonts (unpacked from game.zip). */
    static File gameDir(Context c) {
        return new File(c.getFilesDir(), "game");
    }

    /** XDG_CONFIG_HOME: config.txt, saves and the rest live in its CorsixTH folder. */
    static File configHome(Context c) {
        return new File(c.getFilesDir(), "config");
    }

    static File configFile(Context c) {
        return new File(new File(configHome(c), "CorsixTH"), "config.txt");
    }

    /** The player's copy of the original game's files. */
    static File themeHospitalDir(Context c) {
        File base = c.getExternalFilesDir(null);
        if (base == null) base = c.getFilesDir();
        return new File(base, "ThemeHospital");
    }
}
