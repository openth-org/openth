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

-- A masked text box (the multiplayer room's password, 4 December 2026: a
-- streamer's screen gave it away) shows a star for each byte of its text, so
-- the cursor, which counts bytes, stays in its place.
describe("Textbox masked", function()
  setup(function()
    require("corsixth")
    require("class_test_base")
    require("window")
  end)

  local function box(text)
    local labels = {}
    local panel = {setLabel = function(_, label) labels[#labels + 1] = label end}
    return setmetatable({panel = panel, text = text}, {__index = _G["Textbox"]}), labels
  end

  it("shows its text until it is masked, then a star a byte", function()
    local b, labels = box("abc")
    assert.are.equal("abc", b:shownText())
    b:setMasked(true)
    assert.are.equal("***", labels[#labels])
    -- (A two-byte letter: two stars, as many as the cursor counts.)
    b:setText("aé")
    assert.are.equal("***", labels[#labels])
    b:setMasked(false)
    assert.are.equal("aé", labels[#labels])
  end)
end)
