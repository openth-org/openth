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

require("corsixth")
require("class_test_base")
require("window")

-- minimap.lua: where the mini-map stands, what of the map it shows, and the
-- view following a click and a drag on it.
describe("Minimap", function()
  local Minimap = require("minimap")
  local N = 128

  local function overlaps(r, x, y, w, h)
    return r.x < x + w and x < r.x + r.w and r.y < y + h and y < r.y + r.h
  end

  it("stands beside the bottom bar on a wide screen", function()
    local r = Minimap.place(2560, 1440, 1, {x = 960, y = 1392, zoom = 1}, 0.17)
    assert.equal(330, r.w)
    assert.equal(165, r.h)
    assert.is_true(r.x + r.w < 960)
    assert.is_true(r.y + r.h > 1392) -- (down in the corner)
    assert.is_true(r.y + r.h <= 1440)
  end)

  it("stands above the bottom bar where there is no room beside it", function()
    for _, screen in ipairs({{640, 480, 1}, {1024, 768, 1}, {1920, 1080, 2}}) do
      local w, h, s = screen[1], screen[2], screen[3]
      local bar_y = h - 48 * s
      local r = Minimap.place(w, h, s, {x = (w - 640 * s) / 2, y = bar_y, zoom = 1}, 0.17)
      assert.equal(180 * s, r.w)
      assert.is_true(r.x > 0 and r.y > 0)
      assert.is_true(r.y + r.h <= bar_y - 30 * s) -- (the message icons)
    end
  end)

  it("goes beside the finger buttons at the left edge", function()
    local bar = {x = 40, y = 612, zoom = 1.1}
    local free = Minimap.place(1600, 720, 2, bar, 0.21)
    local r = Minimap.place(1600, 720, 2, bar, 0.21, {{4, free.y - 50, 60, 100}})
    assert.is_false(overlaps(r, 4, free.y - 50, 60, 100))
    assert.equal(free.w, r.w)
    -- (One out of its way changes nothing.)
    assert.same(free, Minimap.place(1600, 720, 2, bar, 0.21, {{4, 20, 60, 60}}))
  end)

  it("leaves the watch a place that is not on it", function()
    for _, c in ipairs({{2560, 1440, 1, 960, 1392}, {1024, 768, 1, 192, 720}, {1600, 720, 2, 40, 612}}) do
      local h, s = c[2], c[3]
      local r = Minimap.place(c[1], h, s, {x = c[4], y = c[5], zoom = 1}, 0.2)
      local x, y = Minimap.besideIt(r, h, s, c[5])
      assert.is_true(y <= -100)
      assert.is_false(overlaps(r, x * s, h + (y - 79) * s, 39 * s, 79 * s))
    end
  end)

  describe("put elsewhere", function()
    local grip = Minimap.grip()
    local screens = {{2560, 1440, 1, {x = 960, y = 1392, w = 640, zoom = 1}},
        {1024, 768, 1, {x = 192, y = 720, w = 640, zoom = 1}}, {640, 480, 1, {x = 0, y = 432, w = 640, zoom = 1}},
        {1600, 720, 2, {x = 40, y = 612, w = 1408, zoom = 1.1}}}

    it("is in the corner asked for, on the screen, off the bar and the menu", function()
      for _, c in ipairs(screens) do
        local w, h, s, bar = c[1], c[2], c[3], c[4]
        assert.same(Minimap.place(w, h, s, bar, 0.17), (Minimap.placeAt("bottom_left", w, h, s, bar, 0.17, nil, grip)))
        assert.same(Minimap.place(w, h, s, bar, 0.17), (Minimap.placeAt("nonsense", w, h, s, bar, 0.17, nil, grip)))
        for _, corner in ipairs({"top_left", "top_right", "bottom_right"}) do
          local r = Minimap.placeAt(corner, w, h, s, bar, 0.17, nil, grip)
          assert.is_true(r.x >= 0 and r.x + r.w <= w and r.y - grip * s >= 18 * s and r.y + r.h <= h)
          assert.is_false(overlaps(r, bar.x, bar.y, bar.w, h - bar.y))
          if corner == "top_left" then assert.is_true(r.x < w / 2 and r.y < h / 2) end
          if corner == "top_right" then assert.is_true(r.x + r.w > w / 2 and r.y < h / 2) end
          if corner == "bottom_right" then assert.is_true(r.x + r.w > w / 2 and r.y + r.h > h / 2) end
        end
      end
    end)

    it("stays on the screen and off the bar and the boards wherever it is dragged", function()
      for _, c in ipairs(screens) do
        local w, h, s, bar = c[1], c[2], c[3], c[4]
        for _, at in ipairs({{-500, -500}, {w + 500, h + 500}, {w / 2, h}, {w / 3, h / 3}}) do
          local r = Minimap.placeAt(at, w, h, s, bar, 0.17, nil, grip)
          assert.is_true(r.x >= 0 and r.x + r.w <= w and r.y >= 0 and r.y + r.h <= h)
          assert.is_false(overlaps(r, bar.x, bar.y, bar.w, h - bar.y))
        end
      end
      local board = {2200, 1100, 340, 300}
      local r = Minimap.placeAt("bottom_right", 2560, 1440, 1, screens[1][4], 0.17, {board}, grip)
      assert.is_false(overlaps(r, board[1], board[2], board[3], board[4]))
    end)

    it("keeps a place as a share of the screen", function()
      local w, h, s, bar = 2560, 1440, 1, screens[1][4]
      local r, area = Minimap.placeAt("0.500 0.250", w, h, s, bar, 0.17, nil, grip)
      assert.near((area[1] + area[3]) / 2, r.x, 1)
      assert.near(area[2] + (area[4] - area[2]) / 4, r.y, 1)
    end)
  end)

  local function plots(x0, y0, x1, y1)
    local list = {}
    for i = 1, N * N do list[i] = 0 end
    for y = y0, y1 do
      for x = x0, x1 do list[(y - 1) * N + x] = 1 end
    end
    return list
  end

  it("shows the plots and the land around them, twice as wide as high", function()
    local part = Minimap.shownPart(N, plots(50, 50, 80, 70))
    assert.equal(part.w, 2 * part.h)
    assert.is_true(part.w < 64 * N)
    for _, tile in ipairs({{49, 49}, {79, 49}, {49, 69}, {79, 69}}) do
      local x, y = 32 * (tile[1] - tile[2]), 16 * (tile[1] + tile[2])
      assert.is_true(x > part.x and x < part.x + part.w)
      assert.is_true(y > part.y and y < part.y + part.h)
    end
  end)

  it("shows the whole map without plots or with plots all over it", function()
    local whole = {x = -32 * N, y = 0, w = 64 * N, h = 32 * N}
    assert.same(whole, Minimap.shownPart(N, plots(1, 1, 0, 0)))
    assert.same(whole, Minimap.shownPart(N, plots(1, 1, N, N)))
  end)

  it("paints rooms lighter than corridors, and land nobody has without a colour", function()
    local function light(colour)
      return math.floor(colour / 0x10000) + math.floor(colour / 0x100) % 0x100 + colour % 0x100
    end
    local red = {236, 130, 118}
    local corridor, room = Minimap.tileColour(17, false, red), Minimap.tileColour(17, true, red)
    assert.is_true(light(room) > light(corridor))
    assert.are_not.equal(corridor, Minimap.tileColour(17, false, {70, 120, 235}))
    assert.are_not.equal(corridor, Minimap.tileColour(17, false))
    -- (A block nobody knows is grass.)
    assert.equal(Minimap.tileColour(1, false), Minimap.tileColour(150, false))
  end)

  it("lets the chat's lines begin beside the finger's buttons", function()
    local saved = Minimap.fingerButtons
    local rects = {{8, 120, 124, 220}}
    Minimap.fingerButtons = function() return rects end
    local ui = {app = {gfx = {getUIScale = function() return 2 end},
        video = {getRenderSize = function() return 1600, 720 end}}}
    assert.equal(140, Minimap.chatLeft(ui, 24, 56, 400))
    assert.equal(24, Minimap.chatLeft(ui, 24, 400, 200)) -- (lines below the buttons)
    rects = {{700, 120, 124, 220}} -- (dragged to the middle)
    assert.equal(24, Minimap.chatLeft(ui, 24, 56, 400))
    rects = {}
    assert.equal(24, Minimap.chatLeft(ui, 24, 56, 400))
    Minimap.fingerButtons = saved
  end)

  it("gives the chat the bigger room above or below it", function()
    local saved_shown, saved_rect = Minimap.isShown, Minimap.rect
    local r = {x = 24, w = 504, h = 252}
    Minimap.isShown = function() return true end
    Minimap.rect = function() return r end
    local ui = {app = {gfx = {getUIScale = function() return 2 end}},
        bottom_panel = {getRealXY = function() return 200, 938 end}}
    -- (A full HD phone: a few pixels too little above it, still not below,
    -- where the lines covered the bottom bar.)
    r.y = 570
    local y, room = Minimap.chatTop(ui, 112, 1200, 432)
    assert.equal(112, y)
    assert.is_true(room > 400 and 112 + room <= 570 - 8)
    -- In the top left corner: below it, down to the bar.
    r.y = 70
    y, room = Minimap.chatTop(ui, 112, 1200, 432)
    assert.is_true(y >= 70 + 252 + 8)
    assert.equal(938, y + room)
    -- At the right: not in the way.
    r.x = 1800
    assert.equal(112, (Minimap.chatTop(ui, 112, 1200, 432)))
    Minimap.isShown, Minimap.rect = saved_shown, saved_rect
  end)

  describe("under the mouse", function()
    local ui, saved_hit, saved_rect, saved_part

    before_each(function()
      saved_hit, saved_rect, saved_part = Minimap.isShown, Minimap.rect, Minimap.part
      Minimap.isShown = function() return true end
      Minimap.rect = function() return {x = 20, y = 400, w = 320, h = 160} end
      Minimap.part = function() return {x = -1600, y = 400, w = 3200, h = 1600} end
      ui = {
        windows = {},
        current_momentum = {x = 3, y = 4, z = 0},
        screen_offset_x = -400, screen_offset_y = 900,
        app = {config = {}, gfx = {getUIScale = function() return 1 end},
          video = {getRenderSize = function() return 800, 600 end}},
        getEffectiveZoom = function() return 1 end,
        scrollMapTo = function(self, x, y)
          self.screen_offset_x, self.screen_offset_y = x - 400, y - 300
        end,
      }
    end)

    after_each(function()
      Minimap.letGo()
      Minimap.isShown, Minimap.rect, Minimap.part = saved_hit, saved_rect, saved_part
    end)

    local function middle()
      local x, y, w, h = Minimap.viewRect(ui, Minimap.rect(ui))
      return x + w / 2, y + h / 2
    end

    it("a click beside the rectangle brings the view there", function()
      assert.is_true(Minimap.down(ui, 1, 260, 450))
      local x, y = middle()
      assert.near(260, x, 0.01)
      assert.near(450, y, 0.01)
      assert.equal(0, ui.current_momentum.x)
      assert.is_true(Minimap.up(1))
      assert.is_false(Minimap.move(ui, 100, 500))
    end)

    it("the rectangle is dragged from where it is taken", function()
      local x0, y0 = middle()
      assert.is_true(Minimap.down(ui, 1, x0 + 20, y0 - 10))
      local x, y = middle()
      assert.near(x0, x, 0.01)
      assert.near(y0, y, 0.01)
      assert.is_true(Minimap.move(ui, x0 + 50, y0 - 5))
      x, y = middle()
      assert.near(x0 + 30, x, 0.01)
      assert.near(y0 + 5, y, 0.01)
    end)

    it("the rectangle is bigger when zoomed out", function()
      local _, _, w, h = Minimap.viewRect(ui, Minimap.rect(ui))
      ui.getEffectiveZoom = function() return 0.5 end
      local _, _, w_out, h_out = Minimap.viewRect(ui, Minimap.rect(ui))
      assert.near(2 * w, w_out, 0.01)
      assert.near(2 * h, h_out, 0.01)
    end)

    it("is dragged by its handle, and the place is kept", function()
      local saved = 0
      ui.app.saveConfig = function() saved = saved + 1 end
      Minimap.rect = function(_, want)
        local corners = {bottom_left = {20, 400}, top_left = {20, 30}, top_right = {460, 30}, bottom_right = {460, 400}}
        local at = corners[want] or Minimap.dragged and {Minimap.dragged[1], Minimap.dragged[2]} or corners.bottom_left
        return {x = at[1], y = at[2], w = 320, h = 160}, {20, 30, 460, 400}
      end
      local x0, y0 = middle()
      assert.is_true(Minimap.down(ui, 1, 180, 394)) -- (on the handle, above the picture)
      assert.is_true(Minimap.move(ui, 280, 300))
      local x, y = middle()
      assert.near(x0, x, 0.01) -- (the view stays)
      assert.near(y0, y, 0.01)
      Minimap.dragged = {240, 215}
      assert.is_true(Minimap.up(1))
      assert.equal("0.500 0.500", ui.app.config.minimap_place)
      assert.equal(1, saved)
      -- Let go near a corner: that corner.
      assert.is_true(Minimap.down(ui, 1, 400, 208))
      Minimap.move(ui, 600, 40)
      Minimap.dragged = {450, 45}
      Minimap.up(1)
      assert.equal("top_right", ui.app.config.minimap_place)
      Minimap.dragged = nil
    end)

    it("leaves clicks beside it and on a window over it alone", function()
      assert.is_false(Minimap.down(ui, 1, 500, 100))
      assert.is_false(Minimap.up(1))
      local window = {x = 0, y = 0, hitTest = function() return true end, getRealXY = function() return 0, 0 end}
      ui.windows = {window}
      assert.is_false(Minimap.hit(ui, 100, 450))
      window.visible = false
      assert.is_true(Minimap.hit(ui, 100, 450))
    end)
  end)
end)
