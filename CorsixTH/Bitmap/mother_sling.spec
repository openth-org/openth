-- The baby a mother takes home in a sling (Lua/maternity_sling.lua), all in one bitmap.
local SPEC = {
  bitmap = "mother_sling.bmp",
  sprites = { -- x, y, width and height in the bitmap
    {0,0,13,15}, {13,0,15,23}, {28,0,16,23}, {44,0,17,23}, {61,0,17,22}, {78,0,16,23},
    {94,0,17,23}, {111,0,9,22}, {0,23,16,14}, {16,23,8,8}, {24,23,6,5}, {30,23,7,10},
    {37,23,11,13}, {48,23,15,23}, {63,23,14,22}, {77,23,17,23}, {94,23,11,18}, {105,23,17,21},
    {0,46,16,23}, {16,46,16,23}, {32,46,13,15}, {45,46,15,23}, {60,46,16,23}, {76,46,17,23},
    {93,46,17,22}, {110,46,16,23}, {0,69,17,23}, {17,69,9,22}, {26,69,16,14}, {42,69,8,8},
    {50,69,6,5}, {56,69,7,10}, {63,69,11,13}, {74,69,15,23}, {89,69,14,22}, {103,69,17,23},
    {0,92,11,18}, {11,92,17,21}, {28,92,16,23}, {44,92,16,23},
  },

  -- Palette options
  palette = "from bitmap",

  -- Compression options
  complex = true,
  rnc = false,

  -- Output filenames
  output_tab = "mother_sling.tab",
  output_dat = "mother_sling.dat",
}

return SPEC
