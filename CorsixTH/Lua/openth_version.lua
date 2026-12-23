--[[ Copyright (c) 2026 OpenTH contributors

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
SOFTWARE. --]]

--! OpenTH's own version number, the one players see: the main menu's
--! version line, OpenTH.exe's file properties on Windows (CMake reads the
--! line below into openth_version.h for CorsixTH.rc) and the macOS app's
--! Get Info. CorsixTH's own release string (App:getReleaseString) stays as
--! it is underneath: multiplayer build matching and CorsixTH's update check
--! use that one.
--!
--! Numbering (https://openth.org/updates): every stable update is the next
--! minor number (1.6.0, 1.7.0); a stable that only fixes the latest update
--! adds to the last digit (1.6.1). A test build carries the number it will
--! have if it becomes the stable one, so set it before building the test
--! build that should become the next stable. Keep the line below exactly in
--! this form: CMake looks for return "<major>.<minor>.<patch>".

return "1.10.0"
