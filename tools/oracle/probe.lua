local f = io.open("/tmp/opencode/fceux-probe.log", "w")
for i = 1, 5 do
  emu.frameadvance()
  local ram = memory.readbyterange(0x0000, 0x10)
  local ok, pc = pcall(function() return debug.getregister("pc") end)
  f:write(string.format("frame %d ram10=%02x pcpcall=%s\n", i, ram:byte(0x11) or 0, tostring(ok and pc)))
  f:flush()
end
f:close()
os.exit(0)
