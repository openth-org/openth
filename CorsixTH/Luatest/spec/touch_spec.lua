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

-- touch.lua: a finger's mouse events become taps, long presses and map drags.
describe("Touch", function()
  local Touch, now, calls, app, saved_app, saved_sdl

  local function ui(windows)
    return {
      windows = windows or {},
      onMouseDown = function(_, code, x, y) calls[#calls + 1] = ("down %d %d,%d"):format(code, x, y) end,
      onMouseUp = function(_, code, x, y) calls[#calls + 1] = ("up %d %d,%d"):format(code, x, y) end,
      onMouseMove = function() calls[#calls + 1] = "move" end,
      ScreenToWorld = function(_, x, y) return x / 10, y / 10 end,
    }
  end

  before_each(function()
    saved_app, saved_sdl = _G.TheApp, package.loaded.sdl
    now = 1000
    package.loaded.sdl = {getTicks = function() return now end}
    _G.TheApp = {
      video = {getRenderSize = function() return 800, 600 end},
      gfx = {getUIScale = function() return 1 end},
    }
    package.loaded.touch = nil
    Touch = require("touch")
    calls = {}
    app = {ui = ui(), moviePlayer = {playing = false}, touch = false}
  end)

  after_each(function()
    _G.TheApp, package.loaded.sdl = saved_app, saved_sdl
  end)

  local function clicks()
    local out = {}
    for _, c in ipairs(calls) do
      if c ~= "move" then out[#out + 1] = c end
    end
    return out
  end

  it("makes a tap a left click where the finger was", function()
    Touch.down(app, 1, 100, 100)
    assert.same({}, clicks()) -- nothing until the finger lifts
    Touch.move(app, 103, 102, 3, 2) -- a little wander is still a tap
    Touch.up(app, 1, 103, 102)
    assert.same({"down 1 100,100", "up 1 100,100"}, clicks())
    assert.is_nil(app.touch)
  end)

  it("makes a long press a right click", function()
    Touch.down(app, 1, 50, 60)
    now = now + 300
    assert.is_false(Touch.tick(app))
    now = now + 250
    assert.is_true(Touch.tick(app))
    Touch.up(app, 1, 50, 60)
    assert.same({"down 3 50,60", "up 3 50,60"}, clicks())
  end)

  it("scrolls the map with the middle button when the finger drags", function()
    Touch.down(app, 1, 100, 100)
    Touch.move(app, 160, 100, 60, 0)
    Touch.move(app, 200, 120, 40, 20)
    Touch.up(app, 1, 200, 120)
    assert.same({"down 2 100,100", "up 2 200,120"}, clicks())
    -- No long press after a drag.
    now = now + 2000
    assert.is_false(Touch.tick(app))
  end)

  it("is the mouse over a window", function()
    app.ui = ui({{x = 0, y = 0, visible = true, hitTest = function(_, x, y) return x < 50 and y < 50 end}})
    Touch.down(app, 1, 10, 10)
    Touch.move(app, 40, 40, 30, 30)
    Touch.up(app, 1, 40, 40)
    assert.same({"down 1 10,10", "up 1 40,40"}, clicks())
  end)

  it("is the mouse inside a room outline being drawn", function()
    app.ui = ui({{x = 0, y = 0, visible = true, phase = "walls",
      blueprint_rect = {x = 10, y = 10, w = 4, h = 4},
      hitTest = function() return false end}})
    Touch.down(app, 1, 115, 115) -- world tile 11,11
    Touch.move(app, 160, 160, 45, 45)
    Touch.up(app, 1, 160, 160)
    assert.same({"down 1 115,115", "up 1 160,160"}, clicks())
  end)
end)
