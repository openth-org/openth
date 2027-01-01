local SPEC = {
  sprites = { -- one bmp per line, the numbers used in Lua/objects/nursery_bed.lua
    "nursery_cot_empty.bmp",
    "nursery_cot_baby.bmp",
    "nursery_curtain_1.bmp",
    "nursery_curtain_2.bmp",
    "nursery_curtain_3.bmp",
    "nursery_star.bmp",
    "nursery_puff.bmp",
    "nursery_heart.bmp",
    "nursery_alarm.bmp",
    "nursery_midwife.bmp", -- (Maternity.drawMidwife)
    "nursery_midwife_card.bmp",
    "nursery_curtain_pull_1.bmp", -- (pulled round the bed, or folded back)
    "nursery_curtain_pull_2.bmp",
    "nursery_curtain_pull_3.bmp",
    "nursery_curtain_pull_4.bmp",
    "nursery_curtain_pull_5.bmp",
    "nursery_curtain_pull_6.bmp",
    "nursery_curtain_pull_7.bmp",
    "nursery_curtain_pull_8.bmp",
    "nursery_curtain_pull_9.bmp",
    "nursery_curtain_pull_10.bmp",
    "nursery_curtain_pull_11.bmp",
    "nursery_cot_baby_dark.bmp",
  },

  -- Palette options
  palette = "from bitmap",

  -- Compression options
  complex = true,
  rnc = false,

  -- Output filenames
  output_tab = "nursery.tab",
  output_dat = "nursery.dat",
}

return SPEC
