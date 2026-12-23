--[[ Usage: corsix-th --interpreter=scripts/multiplayer/minimap_cost.lua --config-file=...
(CORSIXTH_SOURCE: the checkout; MP_SAVE: a saved game, else level 1)

What the mini-map costs: the CPU time and the wall time of a frame with it on
and off, in turns. Prints "MINIMAP COST ...". ]]

local args = {...}
local source_dir = assert(os.getenv("CORSIXTH_SOURCE"), "Missing CORSIXTH_SOURCE")
assert(loadfile(source_dir .. "/CorsixTH/CorsixTH.lua"))((table.unpack or unpack)(args))
local sdl = require("sdl")
if os.getenv("MP_SAVE") then LoadGameFile(os.getenv("MP_SAVE")) else TheApp:loadLevel(1, "full") end
TheApp.ui:setZoom(1, false)
local cpu, wall = {on = 0, off = 0}, {on = 0, off = 0}
local FRAMES = 60
for _ = 1, 8 do
  for _, side in ipairs({"on", "off"}) do
    TheApp.config.minimap = side == "on"
    TheApp:drawFrame()
    local c, w = os.clock(), sdl.getTicks()
    for _ = 1, FRAMES do TheApp:drawFrame() end
    cpu[side] = cpu[side] + os.clock() - c
    wall[side] = wall[side] + sdl.getTicks() - w
  end
end
local n = 8 * FRAMES
print(("MINIMAP COST per frame: CPU %.2f ms with it, %.2f without; time %.2f and %.2f ms"):format(
    cpu.on * 1000 / n, cpu.off * 1000 / n, wall.on / n, wall.off / n))
os.exit(0)
