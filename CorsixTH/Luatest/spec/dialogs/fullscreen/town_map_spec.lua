--[[ Copyright (c) 2026 Jan Bakalar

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

-- The number, owner, area and price of a plot at the bottom of the town map.
describe("Town map plot details:", function()
  local UITownMap

  setup(function()
    require("corsixth")
    require("class_test_base")
    require("utility")
    require("window")
    require("dialogs/fullscreen")
    require("dialogs/fullscreen/town_map")
    UITownMap = _G["UITownMap"]
  end)

  local old_app
  before_each(function() old_app = rawget(_G, "TheApp") end)
  after_each(function() rawset(_G, "TheApp", old_app) end)

  -- Draw two rows with the given labels, in a font with letters of 10 pixels
  -- (at UI scale 1). Returns the x position of each text drawn.
  local function draw(scale, first_label, second_label)
    rawset(_G, "TheApp", {gfx = {getUIScale = function() return scale end}})
    local drawn = {}
    local town_map = setmetatable({city_font = {
      sizeOf = function(_, text) return #text * 10 * scale, 12 * scale end,
      draw = function(_, _, text, x, y) drawn[#drawn + 1] = {text, x, y} end,
    }}, {__index = UITownMap})
    town_map:drawPlotDetails(nil, 200 * scale, 270 * scale, 290 * scale, {
      {first_label, 4, 435 * scale},
      {second_label, "Anna", 450 * scale},
    })
    return drawn
  end

  it("stay where they are when the labels fit", function()
    assert.same({
      {"Plot", 200, 435}, {":", 270, 435}, {4, 290, 435},
      {"Owner", 200, 450}, {":", 270, 450}, {"Anna", 290, 450},
    }, draw(1, "Plot", "Owner"))
  end)

  it("move the whole column right for a label that is too long", function()
    -- 10 letters: 100 pixels and a gap of 3, in a space of 70.
    assert.same({
      {"Plot", 200, 435}, {":", 303, 435}, {4, 323, 435},
      {"Plot owner", 200, 450}, {":", 303, 450}, {"Anna", 323, 450},
    }, draw(1, "Plot", "Plot owner"))
  end)

  it("move in step with the UI scale", function()
    assert.same({
      {"Plot", 400, 870}, {":", 606, 870}, {4, 646, 870},
      {"Plot owner", 400, 900}, {":", 606, 900}, {"Anna", 646, 900},
    }, draw(2, "Plot", "Plot owner"))
  end)
end)
