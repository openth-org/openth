--[[ Copyright (c) 2009 Peter "Corsix" Cawley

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

local TH = require("TH")

local pathsep = package.config:sub(1, 1)

--- Layer for loading (and subsequently caching) graphical resources.
--- The Graphics class handles loading and caching of graphics resources.
--- It can adapt as the API to C changes, and hide these changes from most of
--- the other Lua code.
class "Graphics"

---@class Graphics
---@operator call: Graphics
local Graphics = _G["Graphics"] ---@type Graphics

local cursor_data = {
  default = { id = 1, x = 0, y = 0 }, -- 18x20
  clicked = { id = 2, x = 0, y = 0 }, -- 16x18
  resize_room = { id = 3, x = 0, y = 0 }, -- 16x16
  edit_room = { id = 4, x = 8, y = 9 }, -- 16x18
  ns_arrow = { id = 5, x = 16, y = 7 }, -- 32x15
  we_arrow = { id = 6, x = 16, y = 7 }, -- 32x15
  nswe_arrow = { id = 7, x = 16, y = 7 }, -- 32x15
  move_room = { id = 8, x = 5, y = 3 }, -- 10x12
  sleep = { id = 9 , x = 0, y = 0 }, -- 17x11
  kill_rat = { id = 10, x = 8, y = 8 }, -- 17x17
  kill_rat_hover = { id = 11, x = 8, y = 8 }, -- 17x17
  epidemic_hover = { id = 12, x = 0, y = 0 }, -- 21x21
  epidemic = { id = 13, x = 0, y = 0 }, -- 21x21*
  grab = { id = 14, x = 8, y = 14 }, -- 16x15
  quit = { id = 15, x = 0, y = 0 }, -- 14x16
  staff = { id = 16, x = 0, y = 0 }, -- 20x20
  repair = { id = 17, x = 0, y = 0 }, -- 20x19
  patient = { id = 18, x = 0, y = 0 }, -- 20x23
  queue = { id = 19, x = 0, y = 0 }, -- 19x26
  queue_drag = { id = 20, x = 0, y = 0 }, -- 14x16
  bank = { id = 36, x = 5, y = 8 }, -- 10x16
  banksummary = { id = 44, x = 8, y = 7 }, -- 15x14
}
local cursors_palette = {
  [36] = "Bank01V.pal",
  [44] = "Stat01V.pal",
}

---@enum THFontCharset
local charsets = {
  ["cp437"] = 1,
  ["mik"] = 2
}

---@enum BitmapType
local BitmapType = {
  th_pal = 0,
  png = 1
}

function Graphics:Graphics(app, gfx_set, charset)
  self.app = app
  self.target = self.app.video
  self.actual_ui_scale = nil
  self.display_scale = self:_adjustWindowDisplayScale(self.target:getWindowDisplayScale())

  -- The cache is used to avoid reloading an object if it is already loaded
  self.cache = {
    raw = {},
    tabled = {},
    palette = {},
    palette_greyscale_ghost = {},
    money_insurance_palette = nil,
    panel_green_palette = nil,
    menu_fonts = {},
    ghosts = {},
    anims = {},
    language_fonts = {},
    cursors = setmetatable({}, {__mode = "k"}),
  }
  self.th_charset = charset and charsets[charset] or charsets["cp437"]

  self.custom_graphics = {}
  -- The load info table records how objects were loaded, and is used to
  -- persist objects as instructions on how to load them.
  self.load_info = setmetatable({}, {__mode = "k"})
  -- If the video target changes then resources will need to be reloaded
  -- (at least with some rendering engines). Note that reloading is different
  -- to loading (as in load_info), as reloading is done while the application
  -- is running, upon objects which are already loaded, whereas loading might
  -- be done with a different graphics engine, or might only need to grab an
  -- object from the cache.
  self.reload_functions = setmetatable({}, {__mode = "k"})
  -- Cursors and fonts need to be reloaded after sprite sheets, as they are
  -- created from sprite sheets.
  self.reload_functions_last = setmetatable({}, {__mode = "k"})

  self:loadFontFile()
  self:_loadPalettes(gfx_set)

  local graphics_folder = nil
  if self.app.config.use_new_graphics then
    -- Check if the config specifies a place to look for graphics in.
    -- Otherwise check in the default "Graphics" folder.
    graphics_folder = self.app.config.new_graphics_folder or self.app:getFullPath("Graphics", true)
    if graphics_folder:sub(-1) ~= pathsep then
      graphics_folder = graphics_folder .. pathsep
    end

    local graphics_config_file = graphics_folder .. "file_mapping.txt"
    local result, err = loadfile_envcall(graphics_config_file)

    if not result then
      print("Warning: Failed to read custom graphics configuration:\n" .. err)
    else
      result(self.custom_graphics)
      if not self.custom_graphics.file_mapping then
        print("Error: An invalid custom graphics mapping file was found")
      end
    end
  end
  self.custom_graphics_folder = graphics_folder
end

function Graphics:_loadPalettes(gfx_set)
  -- Load base palettes
  self:_loadPalette("Bitmap", "bootstrap_font.pal", true, false)
  self:_loadPalette("Bitmap", "lose.pl8", true, true)
  self:_loadPalette("Bitmap", "mainmenu1080.pal", false, false)
  self:_loadPalette("Bitmap", "mainmenu480.pal", false, false)
  self:_loadPalette("Bitmap", "mainmenu720.pal", false, false)
  self:_loadPalette("Bitmap", "mainmenu1440.pal", false, false)
  self:_loadPalette("Bitmap", "mainmenu2160.pal", false, false)
  self:_loadPalette("Bitmap", "winlevel.pl8", true, true)
  self:_loadPalette("Bitmap", "tree_ctrl.pal", false, false)

  if gfx_set == "base" then
    return
  end

  -- Load demo palettes
  self:_loadPalette("Data", "MPalette.dat", true, false)
  self:_loadPalette("QData", "Area01V.pal", true, false)
  self:_loadPalette("QData", "Award01V.pal", true, false)
  self:_loadPalette("QData", "Award02V.pal", true, false)
  self:_loadPalette("QData", "Bid01V.pal", true, false)
  self:_loadPalette("QData", "Brief01V.pal", true, false)
  self:_loadPalette("QData", "Cred01V.pal", true, false)
  self:_loadPalette("QData", "Fame01V.pal", true, false)
  self:_loadPalette("QData", "Fax01V.pal", true, false)
  self:_loadPalette("QData", "Load01V.pal", true, false)
  self:_loadPalette("QData", "Main01M.pal", true, false)
  self:_loadPalette("QData", "Pref01V.pal", true, false)
  self:_loadPalette("QData", "Score01V.pal", true, false)

  if gfx_set == "demo" then
    return
  end

  -- Load full palettes
  self:_loadPalette("QData", "Bank01V.pal", true, false)
  self:_loadPalette("QData", "DrugN01V.pal", true, false)
  self:_loadPalette("QData", "Graph01V.pal", true, false)
  self:_loadPalette("QData", "Pol01V.pal", true, false)
  self:_loadPalette("QData", "Rep01V.pal", true, false)
  self:_loadPalette("QData", "Res01V.pal", true, false)
  self:_loadPalette("QData", "Staff01V.pal", true, false)
  self:_loadPalette("QData", "Stat01V.pal", true, false)
  self:_loadPalette("QData", "Title01V.pal", true, false)
  self:_loadPalette("QData", "Town01V.pal", true, false)
end

--- The pixel font the builds ship (Fusion Pixel, SIL Open Font License; its
--- licences are in Fonts/). Not used by default any more: drawn at its own
--- 12 px it is bigger than the bitmap fonts of many windows (the policy
--- sliders, the casebook), so text ran out of its boxes (Jan, Czech,
--- 2026-11-19). The smooth default is sized to each window's font.
Graphics.PIXEL_FONT = "Fonts/fusion-pixel-12px-proportional-zh_hans.ttf"

--- The smooth fonts the builds ship (CorsixTHUnicode.ttf is Go Noto).
local DEFAULT_FONTS = { "CorsixTHUnicode.ttf", "GoNotoKurrent-Regular.ttf" }

--- Whether a configured font is one the builds ship rather than the player's
--- own choice. The config file remembers the font the game chose after the
--- first start: the smooth default, or (builds of 2026-11-18) the pixel font.
--- @param path string
--- @return boolean
local function isShippedFont(path)
  local name = path:match("([^/\\]+)$") or path
  for _, default in ipairs(DEFAULT_FONTS) do
    if name == default then return true end
  end
  return name == Graphics.PIXEL_FONT:match("([^/]+)$")
end

--- Which Unicode font file to load.
--- The order: the font given in the config file as unicode_font (unless it is
--- one the builds ship), the font of the compile setting WITH_FONT, the smooth
--- default font in the CorsixTH folder, a shipped font the config names
--- elsewhere, then the pixel font.
--- @param config_path string|nil unicode_font from the config file.
--- @param compile_path string|nil The compile setting WITH_FONT.
--- @param dir string The CorsixTH folder, ending in a path separator.
--- @param exists function path -> true if that file exists.
--- @return string|nil font_file The font file, or nil.
--- @return string? error Why none was found.
function Graphics.chooseFontFile(config_path, compile_path, dir, exists)
  local config_err, compile_err = "", ""
  local config_is_shipped = config_path and isShippedFont(config_path)
  if config_path and not config_is_shipped then
    if exists(config_path) then return config_path end
    config_err = "Configured font set but not found. Check path " .. config_path
  end
  if compile_path then
    if exists(compile_path) then return compile_path end
    compile_err = " Compiled font path set but not found. Check path " .. compile_path
  end
  for _, name in ipairs(DEFAULT_FONTS) do
    if exists(dir .. name) then return dir .. name end
  end
  if config_is_shipped and exists(config_path) and not Graphics.pixelFontSize(config_path) then
    return config_path
  end
  if exists(dir .. Graphics.PIXEL_FONT) then return dir .. Graphics.PIXEL_FONT end
  if config_is_shipped and exists(config_path) then return config_path end
  return nil, config_err .. compile_err
end

--- The design size of a pixel font file, or nil for an ordinary font.
--- Fusion Pixel's files name it: fusion-pixel-12px-....ttf.
--- @param path string
--- @return number|nil
function Graphics.pixelFontSize(path)
  local name = (path:match("([^/\\]+)$") or path):lower()
  local size = name:match("^fusion%-pixel%-(%d+)px")
  return size and tonumber(size) or nil
end

--- Tries to load the font file given in the config file as unicode_font.
--- If it is not found it tries to use the font file from the compile setting WITH_FONT,
--- or look for one in the CorsixTH folder, the grandparent of this file.
function Graphics:loadFontFile()
  local lfs = require("lfs")
  local function check(path) return lfs.attributes(path, "mode") == "file" end
  local config_path, compile_path = self.app.config.unicode_font, TH.GetCompileOptions().font

  local font_file, err = Graphics.chooseFontFile(config_path, compile_path,
      self.app:getInstalledPath(), check)

  if not font_file then
    print("Unicode font not found, no fallback available.", err)
    return
  end

  local font = io.open(font_file, "rb")
  if font then
    self.ttf_font_data = font:read("*a")
    self.ttf_pixel_size = Graphics.pixelFontSize(font_file)
    font:close()
    if self.ttf_font_data and config_path ~= font_file then
      self.app.config.unicode_font = font_file
      self.app:saveConfig()
      if config_path and Graphics.pixelFontSize(config_path) and not Graphics.pixelFontSize(font_file) then
        print("Using the smooth font " .. font_file .. " instead of the pixel font.")
      else
        print("Configured unicode font not found, using " .. font_file .. " instead.")
      end
      print("This will be written to the config file.")
    end
  end
end

function Graphics:loadMainCursor(name)
  local cursor = cursor_data[name]
  local id = cursor.id
  if id > 20 then -- SPointer cursors
    local cursor_palette = self:getPalette(cursors_palette[id])
    return self:loadCursor(
        self:loadSpriteTable("QData", "SPointer", false, cursor_palette),
        id - 20,
        cursor.x,
        cursor.y)
  else
    return self:loadCursor(
        self:loadSpriteTable("Data", "MPointer"),
        id,
        cursor.x,
        cursor.y)
  end
end

function Graphics:loadCursor(sheet, index, hot_x, hot_y)
  local sheet_cache = self.cache.cursors[sheet]
  if not sheet_cache then
    sheet_cache = {}
    self.cache.cursors[sheet] = sheet_cache
  end
  local cursor = sheet_cache[index]
  if not cursor then
    hot_x = hot_x or 0
    hot_y = hot_y or 0
    cursor = TH.cursor()
    if not cursor:load(sheet, index, hot_x, hot_y) then
      cursor = {
        draw = function(canvas, x, y)
          local cs = TheApp.config.cursor_scale * self.display_scale
          if cs == 0 then
            cs = self:getUIScale()
          end
          sheet:draw(canvas, index, x - hot_x * cs, y - hot_y * cs, { scaleFactor = cs })
        end,
      }
    else
      local function cursor_reloader(res)
        assert(res:load(sheet, index, hot_x, hot_y))
      end
      self.reload_functions_last[cursor] = cursor_reloader
    end
    sheet_cache[index] = cursor
    self.load_info[cursor] = {self.loadCursor, self, sheet, index, hot_x, hot_y}
  end
  return cursor
end

local function makeGreyscaleGhost(pal)
  local remap = {}
  local stride = #pal / 256
  assert(stride == 3 or stride == 4, "Palette length is not valid")
  -- Convert pal from a string to an array of palette entries
  local entries = {}
  for i = 1, #pal, stride do
    local entry = {pal:byte(i, i + 2)} -- R, G, B at [1], [2], [3]
    entries[(i - 1) / stride] = entry
  end
  -- For each palette entry, convert it to grey and then find the nearest
  -- entry in the palette to that grey.
  for i = 0, #entries do
    local entry = entries[i]
    local grey = entry[1] * 0.299 + entry[2] * 0.587 + entry[3] * 0.114
    local grey_index = 0
    local grey_diff = 100000 -- greater than 3*63^2 (TH uses 6 bit colour channels)
    for j = 0, #entries do
      local replace_entry = entries[j]
      local diff_r = replace_entry[1] - grey
      local diff_g = replace_entry[2] - grey
      local diff_b = replace_entry[3] - grey
      local diff = diff_r * diff_r + diff_g * diff_g + diff_b * diff_b
      if diff < grey_diff then
        grey_diff = diff
        grey_index = j
      end
    end
    remap[i] = string.char(grey_index)
  end
  -- Convert remap from an array to a string
  return table.concat(remap, "", 0, 255)
end

--- Load a palette file
--- @param dir (string) The directory of the palette relative to the HOSPITAL directory
--- @param name (string) The name of the palette file
--- @param transparent_255 (boolean) Whether the 255th entry in the palette should be transparent
--- @return string, string # The palette and a string representing the palette converted to greyscale
function Graphics:_loadPalette(dir, name, transparent_255, pal8bit)
  name = name or "MPalette.dat"

  if self.cache.palette[name] then
    local li = self.load_info[self.cache.palette[name]]
    if li and li[5] ~= transparent_255 then
      print("Warning: palette " .. name .. " requested with different flags than stored")
    end

    return self.cache.palette[name],
      self.cache.palette_greyscale_ghost[name]
  end

  local data = self.app:readDataFile(dir or "Data", name)
  local palette = TH.palette(data, pal8bit)
  if transparent_255 then
    palette:setEntry(255, 0xFF, 0x00, 0xFF)
  end
  local ghost_palette = makeGreyscaleGhost(data)
  self.cache.palette[name] = palette
  self.cache.palette_greyscale_ghost[name] = ghost_palette

  permanent("palette_" .. name, palette)
  permanent("ghost_palette_" .. name, ghost_palette)

  return palette, self.cache.palette_greyscale_ghost[name]
end

function Graphics:getPalette(name)
  name = name or "MPalette.dat"
  if not self.cache.palette[name] then
    error("Palette " .. name .. " not found")
  end
  return self.cache.palette[name], self.cache.palette_greyscale_ghost[name]
end

function Graphics:allPalettes()
  return self.cache.palette
end

function Graphics:loadGhost(dir, name, index)
  local cached = self.cache.ghosts[name]
  if not cached then
    local data = self.app:readDataFile(dir, name)
    cached = data
    self.cache.ghosts[name] = cached
  end
  return cached:sub(index * 256 + 1, index * 256 + 256)
end

--- Load a bitmap from a png file
--- @param name (string) The file name of the png without the .png extension
--- @param width? (integer) The width of the bitmap. Defaults to 640
--- @param height? (integer) The height of the bitmap. Defaults to 480
--- @param dir? (string) The directory of the bitmap. Defaults to Bitmap
--- @param flags? (table) Additional flags for loading the bitmap
function Graphics:loadPNG(name, width, height, dir, flags)
  if self.cache.raw[name] then
    return self.cache.raw[name]
  end
  dir = dir or "Bitmap"
  width = width or 640
  height = height or 480

  flags = flags or {}
  flags.type = BitmapType.png

  local data = self.app:readDataFile(dir, name .. ".png")
  local bitmap = TH.bitmap()
  assert(bitmap:load(data, width, self.target, flags))

  local function bitmap_reloader(bm)
    local bitmap_data = self.app:readDataFile(dir, name .. ".png")
    assert(bm:load(bitmap_data, width, self.target, flags))
  end
  self.reload_functions[bitmap] = bitmap_reloader

  self.cache.raw[name] = bitmap
  self.load_info[bitmap] = {self.loadPNG, self, name, width, height, dir, flags}
  return bitmap
end

--- Load a bitmap from a dat file and palette
--- @param name (string) The file name of the bitmap without the .dat extension
--- @param width? (integer) The width of the bitmap. Defaults to 640
--- @param height? (integer) The height of the bitmap. Defaults to 480
--- @param dir? (string) The directory of the bitmap. Defaults to QData
--- @param _paldir? (string) ignored
--- @param pal? (string) The name of the palette
--- @param _transparent_255? (boolean) ignored
--- @param flags? (table) Additional flags for loading the bitmap
function Graphics:loadRaw(name, width, height, dir, _paldir, pal, _transparent_255, flags)
  if self.cache.raw[name] then
    return self.cache.raw[name]
  end

  width = width or 640
  height = height or 480
  dir = dir or "QData"
  pal = pal or (name .. ".pal")
  local data = self.app:readDataFile(dir, name .. ".dat")
  data = data:sub(1, width * height)

  local bitmap = TH.bitmap()
  local palette = self:getPalette(pal)
  bitmap:setPalette(palette)
  assert(bitmap:load(data, width, self.target, flags))

  local function bitmap_reloader(bm)
    bm:setPalette(palette)
    local bitmap_data = self.app:readDataFile(dir, name .. ".dat")
    bitmap_data = bitmap_data:sub(1, width * height)
    assert(bm:load(bitmap_data, width, self.target))
  end
  self.reload_functions[bitmap] = bitmap_reloader

  self.cache.raw[name] = bitmap
  -- 0 in place of nil so that unpack doesn't break
  self.load_info[bitmap] = {self.loadRaw, self, name, width, height, dir, 0, pal, 0, flags}
  return bitmap
end

function Graphics:loadBuiltinFont()
  local font = self.builtin_font
  if not font then
    local dat, tab, pal = TH.GetBuiltinFont()
    local function dernc(x)
      if x:sub(1, 3) == "RNC" then
        return rnc.decompress(x)
      else
        return x
      end
    end
    local palette = TH.palette(dernc(pal))
    local sheet = TH.sheet()
    sheet:setPalette(palette)
    sheet:load(dernc(tab), dernc(dat), true, self.target)
    font = TH.bitmap_font()
    font:setSheet(sheet, charsets["cp437"]) -- CorsixTH only ships with a cp437 font
    font:setSeparation(1, 0)
    font:setScaleFactor(self:getUIScale())
    self.load_info[font] = {self.loadBuiltinFont, self}
    self.builtin_font = font
  end
  return font
end

function Graphics:hasLanguageFont(font)
  if font == nil then
    -- Original game fonts are always present.
    return true
  elseif charsets[font] == self.th_charset then
    return true
  else
    -- TODO: Handle more than one font
    return not not self.ttf_font_data
  end
end

-- Which texts the original bitmap fonts cannot show, by text (reset when
-- it grows large: chat lines and names come and go).
local beyond_cache, beyond_cache_size = {}, 0

--- Whether `text` has letters the original bitmap font (Theme Hospital's
--- own) cannot show: another script's, e.g. a Russian player's name for a
--- player of the English game, or Chinese in the multiplayer chat. Code
--- page 437 shows the Latin-1 letters, the Russian game's MIK the Russian
--- ones (and Ё, drawn as Е). Punctuation and symbols (U+2000 to U+2E7F)
--- stay with the bitmap font, as before.
--- @param text (string) UTF-8 text
--- @param mik (boolean) the Russian game's font, else code page 437
--- @return boolean
local function beyond_bitmap_font(text, mik)
  if not text:find("[\195-\244]") then return false end
  local key = mik and "m" .. text or text
  local known = beyond_cache[key]
  if known ~= nil then return known end
  local beyond = false
  for c in text:gmatch("[\195-\244][\128-\191]*") do
    local b1, b2, b3 = c:byte(1, 3)
    b2, b3 = (b2 or 0x80) - 0x80, (b3 or 0x80) - 0x80
    local cp
    if b1 < 0xE0 then
      cp = (b1 - 0xC0) * 64 + b2
    elseif b1 < 0xF0 then
      cp = (b1 - 0xE0) * 4096 + b2 * 64 + b3
    else
      cp = 0x10000
    end
    if cp >= 0x2E80 or (cp < 0x2000 and cp >= (mik and 0xC0 or 0x100) and
        not (mik and (cp == 0x401 or cp == 0x451 or (cp >= 0x410 and cp <= 0x44F)))) then
      beyond = true
      break
    end
  end
  if beyond_cache_size >= 2000 then beyond_cache, beyond_cache_size = {}, 0 end
  beyond_cache[key] = beyond
  beyond_cache_size = beyond_cache_size + 1
  return beyond
end

--- The font that draws `text`: a bitmap font's Unicode stand-in (the
--- same size and colour) when the bitmap font cannot show it.
--- @param self The font proxy.
--- @param text The text, a string or a game string.
local function font_for(self, text)
  local unicode = self._unicode
  if not unicode then return self._proxy end
  if type(text) == "userdata" then text = TH.stringProxy._unwrap(text) end
  if type(text) ~= "string" or not beyond_bitmap_font(text, unicode.mik) then return self._proxy end
  if not unicode.font then
    unicode.font = unicode.gfx:_loadTrueTypeFont("unicode", unicode.sprite_table, unicode.font_options)
  end
  return unicode.font
end

--- Font proxy meta table wrapping the C++ class.
local font_proxy_mt = {
  __index = {
    sizeOf = function(self, text, ...)
      return font_for(self, text):sizeOf(text, ...)
    end,
    draw = function(self, canvas, text, ...)
      return font_for(self, text):draw(canvas, text, ...)
    end,
    drawWrapped = function(self, canvas, text, ...)
      return font_for(self, text):drawWrapped(canvas, text, ...)
    end,
    drawTooltip = function(self, canvas, text, ...)
      return font_for(self, text):drawTooltip(canvas, text, ...)
    end,
    isBitmap = function(self)
      return self._proxy:isBitmap()
    end
  }
}

function Graphics:onChangeLanguage()
  pause_gc_and_use_weak_keys(function(g)
    -- Some fonts might need changing between bitmap and freetype
    local load_info = g.load_info
    g.load_info = {} -- Any newly made objects are temporary, and shouldn't
    -- remember reload information (also avoids insertions
    -- into a table being iterated over).
    for object, info in pairs(load_info) do
      if object._proxy then
        local fn = info[1]
        local new_object = fn(unpack(info, 2))
        object._proxy = new_object._proxy
        object._unicode = new_object._unicode
      end
    end
    g.load_info = load_info
  end, self)
end

function Graphics:onChangeWindowDisplayScale(scale)
  scale = self:_adjustWindowDisplayScale(scale)
  if scale == self.display_scale then return end
  self.display_scale = scale

  self:onChangeUIScale()
end

function Graphics:_adjustWindowDisplayScale(scale)
  local config = self.app.config
  if not config.apply_window_display_scale then
    return 1
  end
  if not self.app.config.debug_fractional_scaling then
    return math.max(math.floor(scale), 1)
  end
  return scale
end

-- Call when the configured ui_scale is changed
function Graphics:onChangeUIScale()
  self:onChangeResolution()
end

-- Call when the render size changes
function Graphics:onChangeResolution()
  local old_ui_scale = self.actual_ui_scale
  self.actual_ui_scale = nil
  local new_ui_scale = self:getUIScale()
  if new_ui_scale ~= old_ui_scale then
    self:_onChangeUIScale()
  end
end

-- Reload any assets that depend on the actual ui scale
function Graphics:_onChangeUIScale()
  if self.builtin_font then
    self.builtin_font:setScaleFactor(self:getUIScale())
  end
  -- Update / replace fonts
  self:onChangeLanguage()
end

--- Font reload function.
--- @param font # The font to (force) reloading.
local function font_reloader(font)
  font:clearCache()
end

function Graphics:_isLanguageSupportedByTHAssets()
  return self.language_font == nil or charsets[self.language_font] == self.th_charset
end

--- Utility function to return preferred font for main menu ui
function Graphics:loadMenuFont()
  -- Use the defined unicode font if set
  local font
  local font_supported = self:hasLanguageFont("unicode")
  if font_supported then
    font = self:loadLanguageFont(font_supported, self:loadSpriteTable("QData", "Font01V"), { apply_ui_scale = true })
  -- Otherwise, fall back to the built in font
  else
    font = self:loadBuiltinFont()
  end
  return font
end

local ttf_col_to_cache_key = function(ttf_color)
  if type(ttf_color) == "number" then
    return string.format("argb:%d", ttf_color)
  elseif type(ttf_color) == "table" then
    return string.format("a%d,r%d,g%d,b%d",
      ttf_color.alpha or 255,
      ttf_color.red or 0,
      ttf_color.green or 0,
      ttf_color.blue or 0)
  else
    return "nil"
  end
end

local shadow_to_cache_key = function(ttf_shadow)
  if type(ttf_shadow) == "table" then
    return string.format("sx%d,sy%d,s%s",
      ttf_shadow.offset_x or 1,
      ttf_shadow.offset_y or 1,
      ttf_col_to_cache_key(ttf_shadow.color))
  elseif ttf_shadow == true then
    return "sx1,sy1,sa255,r0,g0,b0"
  end
  return "nil"
end

local language_font_cache_key = function(name, font_options)
  return string.format("%s,%d,%d,%s,%s,%s,%s,%s",
    name or "nil",
    font_options.x_sep or 0,
    font_options.y_sep or 0,
    ttf_col_to_cache_key(font_options.ttf_color),
    font_options.force_bitmap and "T" or "F",
    shadow_to_cache_key(font_options.ttf_shadow),
    font_options.apply_ui_scale and "s" or "f",
    tostring(font_options.scale_mul or 1))
end

local sprite_table_cache_key = function(name, palette)
  if palette then
    return string.format("%s,%s", name, tostring(palette))
  end
  return name
end

--- Load a true type font
---
--- The `font_options` are:
--- * `x_sep` (integer) The horizontal separation of the font. Defaults to 0.
--- * `y_sep` (integer) The vertical separation of the font. Defaults to 0.
--- * `ttf_color` (table) The colour of the font in form .red, .green and .blue. If
---   nil, the colour will be detected from the sprite table.
--- * `force_bitmap` (boolean) Whether to force the font to be a bitmap font. If
---   nil, this will be set to true for Font05V if the language uses Arabic
---   numerals.
--- * `ttf_width` (integer) The nominal width of the font, in pixels. If nil, the
---   width will be detected from the sprite table.
--- * `ttf_height` (integer) The nominal height of the font, in pixels. If nil, the
---   height will be detected from the sprite table.
--- * `ttf_shadow` (table|boolean) table with fields offset_x, offset_y and color.
---   The color field has the same format as ttf_color. If this field is
---   present, the font will be drawn with a shadow of the specified colour and
---   offset. color is optional and defaults to opaque black. offset_x and
---   offset_y are optional and default to 1. If the field is omitted entirely,
---   no shadow is drawn. Alternately ttf_shadow can be set to true to draw a
---   shadow with default parameters, or false to disable any shadow.
--- * `apply_ui_scale` (boolean) Whether to apply the UI scale factor to the font
---   size.
--- @param name (string) The name of the font from the language file. Always `unicode`.
--- @param sprite_table (userdata) The sprite table of the font this font is replacing. Used for default colour and metrics.
--- @param font_options (table) A table with font options.
--- @param y_sep (integer) **Deprecated**: use `font_options.y_sep` instead.
--- @param ttf_color (table) **Deprecated**: use `font_options.ttf_color` instead.
--- @param force_bitmap (boolean) **Deprecated**: use `font_options.force_bitmap` instead.
function Graphics:loadLanguageFont(name, sprite_table, font_options, y_sep, ttf_color, force_bitmap)
  -- Afterload fix for saves before 232
  if font_options == nil or type(font_options) == "number" then
    local fo = {
      x_sep = font_options,
      y_sep = y_sep,
      ttf_color = ttf_color,
      force_bitmap = force_bitmap
    }
    font_options = fo
  end

  if name == nil or charsets[name] == self.th_charset then
    return self:loadFont(sprite_table, font_options)
  end

  local font = self:_loadTrueTypeFont("unicode", sprite_table, font_options)

  -- A change of language or scale might cause the font to change,
  -- so wrap it in a proxy object which allows the actual object to
  -- be changed easily.
  font = setmetatable({ _proxy = font }, font_proxy_mt)
  self.load_info[font] = {self.loadLanguageFont, self, name, sprite_table, font_options}
  return font
end

--- Load a true type font
---
--- The `font_options` are:
--- * `x_sep` (integer) The horizontal separation of the font. Defaults to 0.
--- * `y_sep` (integer) The vertical separation of the font. Defaults to 0.
--- * `ttf_color` (table) The colour of the font in form .red, .green and .blue. If
---   nil, the colour will be detected from the sprite table.
--- * `force_bitmap` (boolean) Whether to force the font to be a bitmap font. If
---   nil, this will be set to true for Font05V if the language uses Arabic
---   numerals.
--- * `ttf_width` (integer) The nominal width of the font, in pixels. If nil, the
---   width will be detected from the sprite table.
--- * `ttf_height` (integer) The nominal height of the font, in pixels. If nil, the
---   height will be detected from the sprite table.
--- * `ttf_shadow` (table|boolean) table with fields offset_x, offset_y and color.
---   The color field has the same format as ttf_color. If this field is
---   present, the font will be drawn with a shadow of the specified colour and
---   offset. color is optional and defaults to opaque black. offset_x and
---   offset_y are optional and default to 1. If the field is omitted entirely,
---   no shadow is drawn. Alternately ttf_shadow can be set to true to draw a
---   shadow with default parameters, or false to disable any shadow.
--- * `apply_ui_scale` (boolean) Whether to apply the UI scale factor to the font
---   size.
--- @param name (string) The name of the font from the language file. Always 'unicode'.
--- @param sprite_table (userdata) The sprite table of the font this font is replacing. Used for default colour and metrics.
--- @param font_options (table) A table with font options.
function Graphics:_loadTrueTypeFont(name, sprite_table, font_options)
  local cache_key = language_font_cache_key(name, font_options)
  local cache = self.cache.language_fonts[cache_key]
  local font = cache and cache[sprite_table]
  -- (scale_mul: that many times the UI scale, the finger menu's big text,
  -- dialogs/touch_menu.lua.)
  local s = self:getUIScale() * (font_options.scale_mul or 1)
  font_options.ttf_pixel_size = self.ttf_pixel_size

  if font and font_options.apply_ui_scale and font_options.scale_factor ~= s then
    font_options.scale_factor = s
    font:setFontOptions(sprite_table, font_options)
    font:clearCache()
  elseif not font then
    if font_options.apply_ui_scale then
      font_options.scale_factor = s
    end

    font = TH.freetype_font()
    -- TODO: Choose face based on "name" rather than always using same face.
    font:setFace(self.ttf_font_data)
    font:setFontOptions(sprite_table, font_options)
    self.reload_functions_last[font] = font_reloader

    if not cache then
      cache = {}
      self.cache.language_fonts[cache_key] = cache
    end
    cache[sprite_table] = font
  end
  return font
end

--- Load a font and the corresponding sprite sheet in one operation.
---
--- This is the same as calling loadFont(Graphics:loadSpriteTable(dir, name, complex, palette), font_options)
--- except that force_bitmap is set to true automatically for some sprite tables.
---
--- The `font_options` are:
--- * `x_sep` (integer) The horizontal separation of the font. Defaults to 0.
--- * `y_sep` (integer) The vertical separation of the font. Defaults to 0.
--- * `ttf_color` (table) The colour of the font in form .red, .green and .blue. If
---   nil, the colour will be detected from the sprite table.
--- * `force_bitmap` (boolean) Whether to force the font to be a bitmap font. If
---   nil, this will be set to true for Font05V if the language uses Arabic
---   numerals.
--- * `ttf_width` (integer) The nominal width of the font, in pixels. If nil, the
---   width will be detected from the sprite table.
--- * `ttf_height` (integer) The nominal height of the font, in pixels. If nil, the
---   height will be detected from the sprite table.
--- * `ttf_shadow` (table|boolean) table with fields offset_x, offset_y and color.
---   The color field has the same format as ttf_color. If this field is
---   present, the font will be drawn with a shadow of the specified colour and
---   offset. color is optional and defaults to opaque black. offset_x and
---   offset_y are optional and default to 1. If the field is omitted entirely,
---   no shadow is drawn. Alternately ttf_shadow can be set to true to draw a
---   shadow with default parameters, or false to disable any shadow.
--- * `apply_ui_scale` (boolean) Whether to apply the UI scale factor to the font
---   size.
--- @param dir (string) The directory of the sprite table relative to the HOSPITAL directory.
--- @param name (string) The name of the sprite table file without the .dat extension.
--- @param complex (boolean) Whether the sprite table is complex or not.
--- @param palette (string) The name of the palette file. If nil, the default palette will be used.
--- @param font_options (table) A table with font options:
function Graphics:loadFontAndSpriteTable(dir, name, complex, palette, font_options, menu_text)
  local sprite_table = self:loadSpriteTable(dir, name, complex, palette)

  font_options = font_options or {}
  if font_options.force_bitmap == nil then
    font_options.force_bitmap = (name == "Font05V" and self:arabicNumerals())
  end
  -- The menus' white and blue text in the menu font (Graphics.MENU_FONTS).
  -- Whether it is the menus' text (no level loaded: the main menu, the
  -- lobby) is decided when the font is first made; made again (a language
  -- or UI scale change, a saved game loaded, a multiplayer repair) it stays
  -- what it was, so a game's text never becomes the menu font.
  local menu = dir == "QData" and Graphics.MENU_FONT_SHEETS[name]
  if menu and menu_text == nil then menu_text = self.app.map == nil and self.app.world == nil end
  local font
  if menu and menu_text and not font_options.force_bitmap then
    local face, def = self:_menuFontFace()
    if face then font = self:_loadMenuFont(def, face, sprite_table, font_options) end
  end
  font = font or self:loadFont(sprite_table, font_options)
  if menu then
    -- (How it is made again: the menu font, or the game's own or Unicode
    -- font for another language. One table: an argument list with nils in
    -- it, as complex and palette often are, loses what follows them.)
    self.load_info[font] = {self._remakeFont, self, {dir = dir, name = name, complex = complex,
        palette = palette, font_options = font_options, menu_text = menu_text}}
  end
  return font
end

--! A font of Graphics:loadFontAndSpriteTable made again (its load_info).
function Graphics:_remakeFont(how)
  return self:loadFontAndSpriteTable(how.dir, how.name, how.complex, how.palette, how.font_options,
      how.menu_text)
end

--! OpenTH's menu fonts (Customise > Menu Font, config menu_font): the text of
--! the menus, the lobby and the other windows open while no game runs, in a
--! language the game's own fonts can write, in one of these TrueType fonts
--! (Bitmap/fonts, each with its licence, the SIL Open Font License). `scale`:
--! its letters that much of the game font's (Press Start 2P is wide), `width`:
--! that much narrower again, `thin_shadow`: the shadow one pixel away at any
--! UI scale (Graphics:_loadMenuFont). (The engine draws a TrueType font at least 14
--! pixels high and 9 wide, freetype_font::set_ideal_character_size: at UI
--! scale 1 a smaller size grows, at 2 it does not.)
--! "original": the game's own pixel font. Arcade by default (Jan, 2026-11-27:
--! Press Start 2P, "less bold" so that it fits): OpenTH Arcade, Press Start
--! 2P with thinner upright strokes, narrow letters as narrow as they are and
--! the space half as wide, drawn at 85% (scripts/thin_font.py; its licence
--! keeps the name Press Start 2P for the font as made). At UI scale 2 it is
--! as high as the 2P and 0.89 as wide; at 1 (both grow to 14 pixels high
--! there) 85% as high.
--! Bungee: a thinner copy (Bungee OpenTH Thin); the font as made is Bungee
--! Bold. (The thin Bungee was "bungee" while it was the default, 2026-11-26:
--! a setting saved then gets the new default.)
Graphics.MENU_FONTS = {
  {id = "arcade", name = "Arcade", file = "OpenTHArcade-Regular.ttf", scale = 1, width = 0.89, thin_shadow = true},
  {id = "press_start", name = "Press Start 2P", file = "PressStart2P-Regular.ttf", scale = 0.8},
  {id = "bungee_thin", name = "Bungee", file = "BungeeOpenTHThin-Regular.ttf"},
  {id = "bungee_bold", name = "Bungee Bold", file = "Bungee-Regular.ttf"},
  {id = "silkscreen", name = "Silkscreen", file = "Silkscreen-Regular.ttf"},
  {id = "original", name = "Theme Hospital"},
}
Graphics.DEFAULT_MENU_FONT = "arcade"
--! The game fonts the menu font stands in for: the white and the blue one.
Graphics.MENU_FONT_SHEETS = {Font01V = true, Font02V = true}

--! The menu font chosen (an entry of Graphics.MENU_FONTS).
function Graphics.menuFontDef(id)
  for _, def in ipairs(Graphics.MENU_FONTS) do
    if def.id == id then return def end
  end
  return Graphics.menuFontDef(Graphics.DEFAULT_MENU_FONT)
end

--! The face (the font file's contents) of the menu font to use now, and its
--! entry; nil: the game's own fonts (the language needs the Unicode font,
--! "original" chosen, or the file is missing).
function Graphics:_menuFontFace()
  if not self:_isLanguageSupportedByTHAssets() then return nil end
  local def = Graphics.menuFontDef(self.app.config.menu_font)
  if not def.file then return nil end
  self.menu_font_data = self.menu_font_data or {}
  local data = self.menu_font_data[def.id]
  if data == nil then
    local ok, contents = pcall(self.app.readDataFile, self.app, "Bitmap",
        "fonts" .. package.config:sub(1, 1) .. def.file)
    data = ok and contents or false
    if not ok then print("Menu font " .. def.file .. " not found: the game's own font") end
    self.menu_font_data[def.id] = data
  end
  return data or nil, def
end

--! A TrueType font in the menu font `def` (face `face`) standing in for the
--! bitmap font `sprite_table` (cached as Graphics:_loadTrueTypeFont does).
function Graphics:_loadMenuFont(def, face, sprite_table, font_options)
  local options = {}
  for k, v in pairs(font_options) do options[k] = v end
  if def.scale then
    -- (The game's text is as large as its font's M: TH_freetype_font.)
    local w, h = sprite_table:size(string.byte("M") - 31)
    if not (w and w > 1) then w, h = sprite_table:size(string.byte("0") - 31) end
    if w and w > 1 then
      options.ttf_width = math.max(4, math.floor(w * def.scale * (def.width or 1) + 0.5))
      options.ttf_height = math.max(4, math.floor(h * def.scale + 0.5))
    end
  end
  local s = self:getUIScale()
  -- (`thin_shadow`: the size times the UI scale made here, not by the
  -- engine, which would put the shadow as many pixels away: at 2, two pixels
  -- from strokes hardly wider showed the window between letter and shadow;
  -- one pixel at any scale. Argus, 2026-11-27.)
  local own_scale = def.thin_shadow and options.apply_ui_scale and options.ttf_width
  if own_scale then
    options.ttf_width = math.max(4, math.floor(options.ttf_width * s + 0.5))
    options.ttf_height = math.max(4, math.floor(options.ttf_height * s + 0.5))
    options.apply_ui_scale = nil
  end
  local key = def.id .. "," .. (own_scale and (s .. ",") or "") .. language_font_cache_key("menu", options)
  local cache = self.cache.menu_fonts[key]
  local entry = cache and cache[sprite_table]
  if entry and options.apply_ui_scale and entry.options.scale_factor ~= s then
    entry.options.scale_factor = s
    entry.font:setFontOptions(sprite_table, entry.options)
    entry.font:clearCache()
  elseif not entry then
    if options.apply_ui_scale then options.scale_factor = s end
    local font = TH.freetype_font()
    font:setFace(face)
    font:setFontOptions(sprite_table, options)
    self.reload_functions_last[font] = font_reloader
    entry = {font = font, options = options}
    if not cache then
      cache = {}
      self.cache.menu_fonts[key] = cache
    end
    cache[sprite_table] = entry
  end
  return setmetatable({ _proxy = entry.font }, font_proxy_mt)
end

--- Load a font for the given sprite table.
---
--- The `font_options` are:
--- * `x_sep` (integer) The horizontal separation of the font. Defaults to 0.
--- * `y_sep` (integer) The vertical separation of the font. Defaults to 0.
--- * `ttf_color` (table) The colour of the font in form .red, .green and .blue. If
---   nil, the colour will be detected from the sprite table.
--- * `force_bitmap` (boolean) Whether to force the font to be a bitmap font. If
---   nil, this will be set to true for Font05V if the language uses Arabic
---   numerals.
--- * `ttf_width` (integer) The nominal width of the font, in pixels. If nil, the
---   width will be detected from the sprite table.
--- * `ttf_height` (integer) The nominal height of the font, in pixels. If nil, the
---   height will be detected from the sprite table.
--- * `ttf_shadow` (table|boolean) table with fields offset_x, offset_y and color.
---   The color field has the same format as ttf_color. If this field is
---   present, the font will be drawn with a shadow of the specified colour and
---   offset. color is optional and defaults to opaque black. offset_x and
---   offset_y are optional and default to 1. If the field is omitted entirely,
---   no shadow is drawn. Alternately ttf_shadow can be set to true to draw a
---   shadow with default parameters, or false to disable any shadow.
--- * `apply_ui_scale` (boolean) Whether to apply the UI scale factor to the font
---   size.
--- @param sprite_table (userdata) The sprite table of the font this font is replacing. Used for default colour and metrics.
--- @param font_options (table) A table with font options.
function Graphics:loadFont(sprite_table, font_options, y_sep, ttf_color, force_bitmap)

  -- afterLoad fix. Saves before 215 would double the y_sep argument, but did not have ttf_col
  if type(ttf_color) == "number" then
    ttf_color = nil
  end

  -- Afterload fix for saves before 232
  if font_options == nil or type(font_options) == "number" then
    local fo = {
      x_sep = font_options,
      y_sep = y_sep,
      ttf_color = ttf_color,
      force_bitmap = force_bitmap
    }
    font_options = fo
  end

  -- Use a bitmap font if forced, or the language uses bitmap, or the
  -- sprite_table has no M in it, indicating it's probably a symbol file.
  local use_bitmap_font = font_options.force_bitmap or
      self:_isLanguageSupportedByTHAssets() or not sprite_table:isVisible(46)
  local font
  local unicode -- the Unicode font for text the bitmap font cannot show
  if use_bitmap_font then
    font = TH.bitmap_font()
    font:setSeparation(font_options.x_sep or 0, font_options.y_sep or 0)
    font:setSheet(sprite_table, self.th_charset)
    if font_options.apply_ui_scale then
      font:setScaleFactor(self:getUIScale() * (font_options.scale_mul or 1))
    end
    if self.ttf_font_data and not font_options.force_bitmap and sprite_table:isVisible(46) then
      -- (Made when first needed: font_for.)
      unicode = {gfx = self, sprite_table = sprite_table, font_options = font_options,
          mik = self.th_charset == charsets["mik"]}
    end
  else
    font = self:_loadTrueTypeFont("unicode", sprite_table, font_options)
  end
  -- A change of language or scale might cause the font to change,
  -- so wrap it in a proxy object which allows the actual object to
  -- be changed easily.
  font = setmetatable({ _proxy = font, _unicode = unicode }, font_proxy_mt)
  self.load_info[font] = { self.loadFont, self, sprite_table, font_options }
  return font
end

function Graphics:arabicNumerals()
  local strings = self.app.strings
  local language = self.app.config.language
  local arabic_numerals = strings:isArabicNumerals(language)
  return arabic_numerals
end

function Graphics:drawNumbersFromUnicode()
  return self.language_font and not self:arabicNumerals()
end

function Graphics:loadAnimations(dir, prefix)
  if self.cache.anims[prefix] then
    return self.cache.anims[prefix]
  end

  --- Load a custom animation file (if it can be found)
  --- @param path (string) Path to the file.
  local function loadCustomAnims(path)
    local file, err = io.open(path, "rb")
    if not file then
      return nil, err
    end
    local data = file:read("*a")
    file:close()
    return data
  end

  local sheet = self:loadSpriteTable(dir, prefix .. "Spr-0")
  local anims = TH.anims()
  anims:setSheet(sheet)
  if not anims:load(
  self.app:readDataFile(dir, prefix .. "Start-1.ani"),
  self.app:readDataFile(dir, prefix .. "Fra-1.ani"),
  self.app:readDataFile(dir, prefix .. "List-1.ani"),
  self.app:readDataFile(dir, prefix .. "Ele-1.ani"))
  then
    error("Cannot load original animations " .. prefix)
  end

  if self.custom_graphics_folder and self.custom_graphics.file_mapping then
    for _, fname in pairs(self.custom_graphics.file_mapping) do
      anims:setCanvas(self.target)
      local data, err = loadCustomAnims(self.custom_graphics_folder .. fname)
      if not data then
        print("Error when loading custom animations:\n" .. err)
      elseif not anims:loadCustom(data) then
        print("Warning: custom animations loading failed")
      end
    end
  end

  self.cache.anims[prefix] = anims
  self.load_info[anims] = {self.loadAnimations, self, dir, prefix}
  return anims
end

--- Build a copy of the main palette with green hues rotated to blue.
--- @return (string) # The shifted palette
function Graphics:_makeBluePaletteForFloatingBanknote()
  -- Only entries where green clearly leads the other channels are touched, so
  -- anything else - greys and the black background of the art in particular -
  -- is left exactly as it was. A plain "green is not less than red and blue"
  -- test would sweep up every neutral grey in the palette as well.
  --
  -- How far green has to lead the other channels, in six-bit units, before an
  -- entry counts as green rather than as a neutral.
  local green_lead = 4
  local data = self.app:readDataFile("Data", "MPalette.dat")
  if #data ~= 256 * 3 then
    error("Unexpected MPalette.dat length: " .. #data)
  end
  local shifted = {}
  for i = 0, 255 do
    local o = i * 3 + 1
    local r, g, b = data:byte(o, o + 2)
    if g >= r + green_lead and g >= b + green_lead then
      -- Carries the green channel's brightness onto blue, with enough red and
      -- green to keep the hue reading as blue rather than pure primary.
      shifted[#shifted + 1] = string.char(
        math.min(63, math.floor(g * 0.35)),
        math.min(63, math.floor(g * 0.55)),
        g)
    else
      shifted[#shifted + 1] = string.char(r, g, b)
    end
  end
  local palette = TH.palette(table.concat(shifted), false)
  -- MPalette.dat is loaded with a transparent 255th entry, so match that.
  palette:setEntry(255, 0xFF, 0x00, 0xFF)
  self.load_info[palette] = {self._makeBluePaletteForFloatingBanknote, self}
  return palette
end

--- The sprite sheet for floating banknote above a patient.
---
--- Payments made through an insurance company are drawn in blue so that
--- a player can tell at a glance that the money will not be directly
--- credited to the balance. Original banknote art; only its palette differs.
--- @param insurance (boolean) Whether the payment went through insurance
--- @return (string) # The sprite sheet to draw the amount with
function Graphics:getFloatingBanknoteSpriteTable(insurance)
  if not insurance or not self.app.config.enable_insurance_blue_banknote then
    return self:loadSpriteTable("Data", "Money01V")
  end
  local palette = self.cache.money_insurance_palette
  if not palette then
    palette = self:_makeBluePaletteForFloatingBanknote()
    self.cache.money_insurance_palette = palette
  end
  return self:loadSpriteTable("Data", "Money01V", nil, palette)
end

--- A copy of the main palette whose greens are OpenTH's panel green
--- (Colours.PanelDefault, after Argus's main menu, 2026-11-26), for the
--- original game's green boxes (the confirm box): its face (6-bit green 46,
--- 61, 186, 69 on screen) becomes the panel colour, the lighter and darker
--- greens round it keep their shading.
--- @return (palette) # The palette
function Graphics:_makePanelGreenPalette()
  local green_lead = 4 -- (as for the banknote: greens only, not the greys)
  local data = self.app:readDataFile("Data", "MPalette.dat")
  if #data ~= 256 * 3 then
    error("Unexpected MPalette.dat length: " .. #data)
  end
  local panel = Colours.PanelDefault
  local face_green = 46 -- (the box's face in the main palette, 6-bit)
  local scale = panel.green * 63 / 255 / face_green
  local entries = {}
  for i = 0, 255 do
    local o = i * 3 + 1
    local r, g, b = data:byte(o, o + 2)
    if g >= r + green_lead and g >= b + green_lead then
      local ng = math.min(63, math.floor(g * scale + 0.5))
      entries[#entries + 1] = string.char(math.floor(ng * panel.red / panel.green + 0.5), ng,
          math.floor(ng * panel.blue / panel.green + 0.5))
    else
      entries[#entries + 1] = string.char(r, g, b)
    end
  end
  local palette = TH.palette(table.concat(entries), false)
  palette:setEntry(255, 0xFF, 0x00, 0xFF)
  self.load_info[palette] = {self._makePanelGreenPalette, self}
  return palette
end

--- An original sprite sheet drawn in OpenTH's panel green
--- (Graphics:_makePanelGreenPalette) instead of the game's own green.
--- @param dir (string) The directory of the sheet
--- @param name (string) The name of the sheet file
--- @param complex (boolean) Whether the sheet needs the complex loading path
--- @return (string) # The loaded sprite sheet
function Graphics:loadPanelGreenSpriteTable(dir, name, complex)
  local palette = self.cache.panel_green_palette
  if not palette then
    palette = self:_makePanelGreenPalette()
    self.cache.panel_green_palette = palette
  end
  return self:loadSpriteTable(dir, name, complex, palette)
end

--- Hue (0 to 360), saturation and value (0 to 1) of a colour of 0 to 1 each.
local function rgb_to_hsv(r, g, b)
  local high, low = math.max(r, g, b), math.min(r, g, b)
  if high == 0 or high == low then return 0, 0, high end
  local h
  if high == r then h = 60 * (((g - b) / (high - low)) % 6)
  elseif high == g then h = 60 * ((b - r) / (high - low) + 2)
  else h = 60 * ((r - g) / (high - low) + 4) end
  return h, (high - low) / high, high
end

-- (Hue in degrees, saturation and value 0 to 1: red, green, blue 0 to 1.)
local function hsv_to_rgb(h, s, v)
  local c = v * s
  local x = c * (1 - math.abs((h / 60) % 2 - 1))
  local m = v - c
  local r, g, b
  if h < 60 then r, g, b = c, x, 0
  elseif h < 120 then r, g, b = x, c, 0
  elseif h < 180 then r, g, b = 0, c, x
  elseif h < 240 then r, g, b = 0, x, c
  elseif h < 300 then r, g, b = x, 0, c
  else r, g, b = c, 0, x end
  return r + m, g + m, b + m
end

--- The colours of the multiplayer screen of a team mate's staff
--- (UIMultiplayerTeamStaff): that player's colour (Jan, 2026-12-12: "it
--- would then be easier to remember who is whom"; Argus: another colour
--- than the staff list's own). Keyed "colour1" to "colour8", the lobby's
--- colours (MultiplayerSession.colourRGB); made when first asked for.
--- Each is the hue the staff list's blues turn to, and the factors for their
--- saturation and brightness.
Graphics.TEAM_STAFF_SHADES = {}

--- The staff list's own background blue (palette entry 119): its
--- saturation and brightness.
local STAFF_BLUE_S, STAFF_BLUE_V = 0.70, 0.78

--- The shade for player colour `rgb` ({r, g, b}, 0 to 255): the list's
--- background comes out about that colour, no brighter than the list's own
--- (white text stays readable on it); white and black as light and dark
--- grey; teal darker, not to be taken for the player's own list.
--- @param rgb (table) the colour
--- @return (table) # {hue, saturation, value}
function Graphics.shadeOfColour(rgb)
  local h, s, v = rgb_to_hsv(rgb[1] / 255, rgb[2] / 255, rgb[3] / 255)
  if s < 0.15 then
    return {hue = 0, saturation = 0.03, value = (v > 0.5 and 0.68 or 0.32) / STAFF_BLUE_V}
  end
  local value = math.min(v, 0.80)
  if math.abs(h - 192) < 20 then value = 0.58 end
  return {hue = h, saturation = s / STAFF_BLUE_S, value = value / STAFF_BLUE_V}
end

--- The shade of a key of Graphics.TEAM_STAFF_SHADES ("colour1" to
--- "colour8"), or nil.
--- @param key (string) the shade's key
--- @return (table) # {hue, saturation, value}, or nil
function Graphics.teamStaffShade(key)
  local shade = Graphics.TEAM_STAFF_SHADES[key]
  if shade then return shade end
  local colour = tonumber(tostring(key):match("^colour(%d+)$"))
  local session = rawget(_G, "MultiplayerSession")
  if not (colour and session and session.colourRGB) then return nil end
  shade = Graphics.shadeOfColour(session.colourRGB(colour))
  Graphics.TEAM_STAFF_SHADES[key] = shade
  return shade
end

--- One colour of the staff list's palette in a shade (Graphics.teamStaffShade):
--- its blues (hue 175 to 215 degrees, not greyish) moved, the rest (the
--- faces, the green, red and yellow bars, the greys) as they are.
--- @param r (integer) red, 0 to 63 (a 6-bit palette entry)
--- @param g (integer) green, 0 to 63
--- @param b (integer) blue, 0 to 63
--- @param shade (string) a key of Graphics.TEAM_STAFF_SHADES
--- @return integer, integer, integer # the colour, 0 to 63 each
function Graphics.shadeBlue(r, g, b, shade)
  local to = Graphics.teamStaffShade(shade)
  if not to then return r, g, b end
  local h, s, v = rgb_to_hsv(r / 63, g / 63, b / 63)
  if h < 175 or h > 215 or s < 0.3 then return r, g, b end
  local r1, g1, b1 = hsv_to_rgb(to.hue, math.min(1, s * to.saturation), math.min(1, v * to.value))
  local function six(value) return math.floor(value * 63 + 0.5) end
  return six(r1), six(g1), six(b1)
end

--- One of the windows' panel colours ({red, green, blue}, 0 to 255) in a
--- shade (Graphics.teamStaffShade): the windows that deal with one other
--- player (trade, research, money, dirty tricks) in that player's colour, as
--- the team mates' staff screen (Jan, 2026-12-13). Its hue the shade's, its
--- saturation and brightness moved as the staff list's blues are.
--- @param colour (table) {red, green, blue}
--- @param shade (string) a key of Graphics.TEAM_STAFF_SHADES
--- @return (table) # {red, green, blue}: `colour` itself without the shade
function Graphics.shadePanel(colour, shade)
  local to = Graphics.teamStaffShade(shade)
  if not to then return colour end
  local _, s, v = rgb_to_hsv(colour.red / 255, colour.green / 255, colour.blue / 255)
  local r, g, b = hsv_to_rgb(to.hue, math.min(1, s * to.saturation), math.min(1, v * to.value))
  local function byte(value) return math.floor(value * 255 + 0.5) end
  return {red = byte(r), green = byte(g), blue = byte(b)}
end

--- The staff list's palette (Staff01V.pal) with its blues in `shade`.
--- @param shade (string) a key of Graphics.TEAM_STAFF_SHADES
--- @return (palette) # The palette
function Graphics:_makeTeamStaffPalette(shade)
  local data = self.app:readDataFile("QData", "Staff01V.pal")
  if #data ~= 256 * 3 then
    error("Unexpected Staff01V.pal length: " .. #data)
  end
  local entries = {}
  for i = 0, 255 do
    local o = i * 3 + 1
    entries[#entries + 1] = string.char(Graphics.shadeBlue(data:byte(o), data:byte(o + 1), data:byte(o + 2), shade))
  end
  local palette = TH.palette(table.concat(entries), false)
  -- (Staff01V.pal is loaded with a transparent 255th entry: so is this.)
  palette:setEntry(255, 0xFF, 0x00, 0xFF)
  self.load_info[palette] = {self._makeTeamStaffPalette, self, shade}
  return palette
end

--- The staff list's palette in `shade` (made once).
--- @param shade (string) a key of Graphics.TEAM_STAFF_SHADES
--- @return (palette) # The palette
function Graphics:getTeamStaffPalette(shade)
  self.cache.team_staff_palette = self.cache.team_staff_palette or {}
  local palette = self.cache.team_staff_palette[shade]
  if not palette then
    palette = self:_makeTeamStaffPalette(shade)
    self.cache.team_staff_palette[shade] = palette
  end
  return palette
end

--- The staff list's picture (Staff01V) in `shade`.
--- @param shade (string) a key of Graphics.TEAM_STAFF_SHADES
--- @return (bitmap) # The picture
function Graphics:loadTeamStaffRaw(shade)
  local key = "Staff01V:" .. shade
  if self.cache.raw[key] then return self.cache.raw[key] end
  local palette = self:getTeamStaffPalette(shade)
  local bitmap = TH.bitmap()
  local function bitmap_reloader(bm)
    bm:setPalette(palette)
    local data = self.app:readDataFile("QData", "Staff01V.dat"):sub(1, 640 * 480)
    assert(bm:load(data, 640, self.target))
  end
  bitmap_reloader(bitmap)
  self.reload_functions[bitmap] = bitmap_reloader
  self.cache.raw[key] = bitmap
  self.load_info[bitmap] = {self.loadTeamStaffRaw, self, shade}
  return bitmap
end

--- The staff list's buttons and bars (Staff02V) in `shade`.
--- @param shade (string) a key of Graphics.TEAM_STAFF_SHADES
--- @return (sheet) # The sprite sheet
function Graphics:loadTeamStaffSprites(shade)
  return self:loadSpriteTable("QData", "Staff02V", true, self:getTeamStaffPalette(shade))
end

--- The pictures of an expectant mother's bump (maternity_bump.lua), in the
--- colour of her clothes.
--- @param clothes (integer) what she wears (layer 1: 0, 2, 4 or 6)
--- @param colour (integer) the colour 5 to 8 her hospital has it redrawn in
--- (MultiplayerSession.shirtMaps), or nil
--- @return (sheet) # The sprite sheet
function Graphics:loadBump(clothes, colour)
  return self:loadSpriteTable("Bitmap", "mother_bump", true, self:getBumpPalette(clothes, colour))
end

--- The palette of Graphics:loadBump (made once for each colour).
--- @return (palette) # The palette
function Graphics:getBumpPalette(clothes, colour)
  self.cache.bump_palette = self.cache.bump_palette or {}
  local key = clothes .. ":" .. (colour or 0)
  local palette = self.cache.bump_palette[key]
  if not palette then
    local data = self.app:readDataFile("Data", "MPalette.dat")
    palette = TH.palette(corsixth.require("maternity").bumpPalette(data, clothes, colour), false)
    palette:setEntry(255, 0xFF, 0x00, 0xFF)
    self.cache.bump_palette[key] = palette
    self.load_info[palette] = {self.getBumpPalette, self, clothes, colour}
  end
  return palette
end

--- Load a sprite table, optionally with a palette of its own.
--- @param dir (string) The directory of the sheet relative to the HOSPITAL directory
--- @param name (string) The name of the sheet file
--- @param complex (boolean) Whether the sheet needs the complex loading path
--- @param palette (palette) Palette to draw the sheet with, or nil for the default
--- @return (string) # The loaded sprite sheet
function Graphics:loadSpriteTable(dir, name, complex, palette)
  -- A sheet with a custom palette is a distinct sheet from the same-named sheet
  -- drawn with the default one, so the cache is keyed by palette as well as by
  -- name. Without that, asking for the same art in two colours would hand back
  -- whichever was loaded first and silently ignore the second palette.
  local cache_key = sprite_table_cache_key(name, palette)
  local cached = self.cache.tabled[cache_key]
  if cached then
    return cached
  end

  local function sheet_reloader(sheet)
    sheet:setPalette(palette or self.cache.palette["MPalette.dat"])
    local data_tab, data_dat
    data_tab = self.app:readDataFile(dir, name .. ".tab")
    data_dat = self.app:readDataFile(dir, name .. ".dat")
    if not sheet:load(data_tab, data_dat, complex, self.target) then
      error("Cannot load sprite sheet " .. dir .. ":" .. name)
    end
  end
  local sheet = TH.sheet()
  self.reload_functions[sheet] = sheet_reloader
  sheet_reloader(sheet)

  if name ~= "SPointer" then
    self.cache.tabled[cache_key] = sheet
  end
  self.load_info[sheet] = {self.loadSpriteTable, self, dir, name, complex, palette}
  return sheet
end

function Graphics:updateTarget(target)
  self.target = target
  pause_gc_and_use_weak_keys(function(g)
    for _, res_set in ipairs({"reload_functions", "reload_functions_last"}) do
      for resource, reloader in pairs(g[res_set]) do
        reloader(resource)
      end
    end
  end, self)
end

--- Utility class for setting animation markers and querying animation length.
class "AnimationManager"

---@class AnimationManager
---@operator call: AnimationManager
local AnimationManager = _G["AnimationManager"] ---@type AnimationManager

function AnimationManager:AnimationManager(anims)
  self.anim_length_cache = {}
  self.anims = anims
end

--- For overriding animations which have builtin repeats or excess frames
function AnimationManager:setAnimLength(anim, length)
  self.anim_length_cache[anim] = length
end

function AnimationManager:getAnimLength(anim)
  if not self.anim_length_cache[anim] then
    local length = 0
    local seen = {}
    local frame = self.anims:getFirstFrame(anim)
    while not seen[frame] do
      seen[frame] = true
      length = length + 1
      frame = self.anims:getNextFrame(frame)
    end
    self.anim_length_cache[anim] = length
  end
  return self.anim_length_cache[anim]
end

--[[ A marker position can be used to indicate the position of en entity in the
  frame of an animation relative to the position of drawing the animation.

  The marker position is used to display a humanoid in the circular area of its
  window. It is also used to position mood icons or smoke of a machine above
  the entity.

  There are two marker positions associated with each frame of an animation.
  The primary marker is reserved for patients and machines. The secondary
  marker is used for staff and other officials such as VIPs and inspectors.

  Markers are set as part of the animation definitions of entities with code like

  -- Sets the primary markers of all frames of an animation:
  local anim_mgr = TheApp.animation_manager
  anim_mgr:setPatientMarker(...)

  -- Sets the secondary markers of all frames of an animation:
  local anim_mgr = TheApp.animation_manager
  anim_mgr:setStaffMarker(...)

  Markers can be set using a variety of different arguments:
  * set{Patient/Staff}Marker(anim_number, position)
  * set{Patient/Staff}Marker(anim_number, {position1, position2, ..., positionN})
  * set{Patient/Staff}Marker(anim_number, start_position, end_position)
  * set{Patient/Staff}Marker(anim_number, keyframe_1, keyframe_1_position, keyframe_2, ...)

  The 'position' should be a table; An {x, y} pair for a tile position or
  {x, y, "px"} for a pixel position. In both cases the position should be the
  humanoid centre at floor level, with the centre of the (0, 0) tile being the
  origin in both cases.

  The first variant of set{Patient,Staff}Marker sets the same marker for each frame.
  The second variant of has a unique position for each frame. 'nil' can be used to
  repeat the previous position.
  The third variant does linear interpolation of the two positions between the first
  frame and the last frame.
  The fourth variant does linear interpolation between keyframes, and then the final
  position for frames after the last keyframe. The keyframe arguments should be
  0-based integers, as in the animation viewer.

  To set the markers for multiple animations at once, the anim_number argument
  can be a table, in which case the marker is set for all values in the table.
  Alternatively, the values function (defined in utility.lua) can be used in
  conjection with a for loop to set markers for multiple things.

  The AnimView program can be used to easily obtain position information in frames.
--]]

--- Define the centre of a patient at floor level in an animation.
function AnimationManager:setPatientMarker(anim, ...)
  self:_unfoldAnims(anim, "setFramePrimaryMarker", ...)
end

--- Define the centre of a staff member at floor level in an animation.
function AnimationManager:setStaffMarker(anim, ...)
  self:_unfoldAnims(anim, "setFrameSecondaryMarker", ...)
end

--- Convert a humanoid position to a pixel offset.
---
--- The position is either a tile position of the form `{x, y}` with floating
--- point numbers, or a pixel position of the form `{x, y, "px"}` with integer
--- numbers. In both cases, the origin is at the center of tile `(0, 0)`, at floor level.
--- @param pos ({x: number, y: number} | {x: integer, y: integer, px: integer}) Humanoid center position to convert.
--- @return integer # The computed `x` offset wrt to the origin in pixels.
--- @return integer # The computed `y` offset wrt to the origin in pixels.
local function positionToXy(pos)
  if pos[3] == "px" then
    return pos[1], pos[2]
  else
    local x, y = Map:WorldToScreen(pos[1] + 1, pos[2] + 1)
    return math.floor(x), math.floor(y)
  end
end

--- Unfold tables containing animation numbers.
function AnimationManager:_unfoldAnims(anim, fn, ...)
  if not anim then return end

  if type(anim) == "table" then
    for _, val in pairs(anim) do
      self:_unfoldAnims(val, fn, ...)
    end
  else
    self:setMarkerRaw(anim, fn, ...)
  end
end

function AnimationManager:setMarkerRaw(anim, fn, arg1, arg2, ...)
  local anim_length = self:getAnimLength(anim)
  local frame = self.anims:getFirstFrame(anim)

  --- Set marker position for frame
  --- param x1y1 (boolean) Use values given by `x1` and `y1` only if true, otherwise use linear interpolation between `x1/y1` and `x2/y2`.
  --- @param x1 (integer) Tile or pixel position.
  --- @param y1 (integer) Tile of pixels position.
  --- @param x2 (integer?) Optional pixel postion.
  --- @param y2 (integer?) Optional pixel postion.
  --- @param n (number) Fraction between start and end frame of linear interpolation
  local function setMarkerFramePosition(x1y1, x1, y1, x2, y2, n)
    assert(type(x1) == "number" and type(y1) == "number",
        "Anim " .. anim .. ", frame " .. frame .. " has missing marker position")
    local pos_x = x1y1 and x1 or math.floor((x2 - x1) * n + x1)
    local pos_y = x1y1 and y1 or math.floor((y2 - y1) * n + y1)
    self.anims[fn](self.anims, frame, pos_x, pos_y)
  end

  local tp_arg1 = type(arg1)
  if tp_arg1 == "table" then
    if arg2 then
      -- Linear-interpolation positions
      local x1, y1 = positionToXy(arg1)
      local x2, y2 = positionToXy(arg2)
      for i = 0, anim_length - 1 do
        local n = i / (anim_length - 1)
        setMarkerFramePosition(false, x1, y1, x2, y2, n)
        frame = self.anims:getNextFrame(frame)
      end
    elseif type(arg1[1]) == "table" then
      -- A position for each frame.
      local x, y
      for rel_frame = 1, anim_length do
        if arg1[rel_frame] then
          x, y = positionToXy(arg1[rel_frame])
        end
        setMarkerFramePosition(true, x, y)
        frame = self.anims:getNextFrame(frame)
      end
    else
      -- Static position
      local x, y = positionToXy(arg1)
      for _ = 1, anim_length do
        setMarkerFramePosition(true, x, y)
        frame = self.anims:getNextFrame(frame)
      end
    end
  elseif tp_arg1 == "number" then
    -- Keyframe positions, using liner-interpolation
    local f1, x1, y1 = 0, 0, 0
    local args
    if arg1 == 0 then
      x1, y1 = positionToXy(arg2)
      args = {...}
    else
      args = {arg1, arg2, ...}
    end
    local f2, x2, y2
    local args_i = 1
    for f = 0, anim_length - 1 do
      if f2 and f == f2 then
        f1, x1, y1 = f2, x2, y2
        f2, x2, y2 = nil, nil, nil
      end
      if not f2 then
        f2 = args[args_i]
        if f2 then
          x2, y2 = positionToXy(args[args_i + 1])
          args_i = args_i + 2
        end
      end
      if f2 then
        local n = (f - f1) / (f2 - f1)
        setMarkerFramePosition(false, x1, y1, x2, y2, n)
      else
        setMarkerFramePosition(true, x1, y1)
      end
      frame = self.anims:getNextFrame(frame)
    end
  else
    error("Invalid arguments to setMarker", 2)
  end
end

--- Kept for load compatibility
function Graphics:loadPalette(_, name)
  -- Was named PREF01V.PAL in ui.lua until version 240
  if name == "PREF01V.PAL" then
    name = "Pref01V.pal"
  end
  return self:getPalette(name)
end

function Graphics:getUIScale()
  if self.actual_ui_scale ~= nil then
    return self.actual_ui_scale
  end
  local scr_w, scr_h = self.target:getRenderSize()
  local max_scale = math.floor(math.min(scr_w / App.MIN_WINDOW_WIDTH, scr_h / App.MIN_WINDOW_HEIGHT));
  local cs = TheApp.config.ui_scale * self.display_scale
  if cs == 0 or cs > max_scale then
    self.actual_ui_scale = max_scale
  else
    self.actual_ui_scale = cs
  end
  return self.actual_ui_scale
end

function Graphics:getWindowDisplayScale()
  return self.display_scale
end

return Graphics
