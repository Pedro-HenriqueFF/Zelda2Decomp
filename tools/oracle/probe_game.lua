local script = {}
for part in string.gmatch(os.getenv("ORACLE_SCRIPT") or "", "[^,]+") do
  local f, b = part:match("(%d+):(%x+)")
  if f then script[tonumber(f)] = tonumber(b, 16) end
end
local function set_buttons(byte)
  local function bit(i) return math.floor(byte / (2 ^ i)) % 2 ~= 0 end
  joypad.set(1, {
    A = bit(0), B = bit(1), select = bit(2), start = bit(3),
    up = bit(4), down = bit(5), left = bit(6), right = bit(7),
  })
end
local f = io.open("/tmp/opencode/probe_game.log", "w")
local frames = tonumber(os.getenv("ORACLE_FRAMES") or "700")
local cur = 0
for frame = 0, frames - 1 do
  if script[frame] ~= nil then cur = script[frame] end
  set_buttons(cur)
  emu.frameadvance()
  if frame % 50 == 0 or (frame >= 295 and frame <= 330) then
    local sum, nz = 0, 0
    for y = 0, 239 do for x = 0, 255 do local _, _, _, pal = emu.getscreenpixel(x, y, true); sum = sum + pal; if pal ~= 15 then nz = nz + 1 end end end
    f:write(string.format("  FB f%d sum=%d nz=%d\n", frame, sum, nz))
    local oam0 = {}
    for i = 0, 3 do oam0[#oam0+1] = tostring(ppu.readbyte(0xFE00 + i) or -1) end
    f:write(string.format("f%d in=%02x $22=%d $1d=%d oam0raw=%s\n", frame, cur,
      memory.readbyte(0x22), memory.readbyte(0x1D), table.concat(oam0, ",")))
    f:flush()
  end
end
f:close()
emu.exit()
