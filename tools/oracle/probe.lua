local f = io.open("/tmp/opencode/fceux-pixels.log", "w")
for i = 1, 20 do emu.frameadvance() end
for _, mode in ipairs({true, false}) do
  f:write("mode=" .. tostring(mode) .. "\n")
  for y = 0, 239, 40 do
    local row = {}
    for x = 0, 255 do
      local r,g,b,p = emu.getscreenpixel(x, y, mode)
      row[#row+1] = tostring(p)
    end
    f:write("y=" .. y .. " " .. table.concat(row, ",") .. "\n")
  end
end
f:close()
emu.exit()
