-- Independent-oracle frame dump for FCEUX (tools/oracle/run_cross_check.sh).
-- Record layout per frame must match crates/z2-nes/examples/dump_frames.rs:
-- RAM 2048 | SRAM 8192 | logical nametables $2000-$2FFF 4096 | palette 32 | OAM 256.
-- Env: ORACLE_FRAMES, ORACLE_OUT, ORACLE_DONE, ORACLE_START_FRAME (hold Start from here).

local frames = tonumber(os.getenv("ORACLE_FRAMES") or "120")
local out_path = os.getenv("ORACLE_OUT") or "build/oracle/fceux.bin"
local done_path = os.getenv("ORACLE_DONE") or "build/oracle/fceux.done"
local start_frame = tonumber(os.getenv("ORACLE_START_FRAME") or "999999")
-- Generic script: ORACLE_SCRIPT="150:08,153:00,..." (byte held until next entry)
local script = {}
for part in string.gmatch(os.getenv("ORACLE_SCRIPT") or "", "[^,]+") do
  local f, b = part:match("(%d+):(%x+)")
  if f then script[tonumber(f)] = tonumber(b, 16) end
end
local function bit(byte, i) return math.floor(byte / (2 ^ i)) % 2 ~= 0 end

local function pad(s, n)
  if s == nil then return string.rep("\0", n) end
  if #s < n then s = s .. string.rep("\0", n - #s) end
  return s:sub(1, n)
end

local function readrange(fn, addr, n, fallback)
  local ok, s = pcall(fn, addr, n)
  if not ok then return pad(fallback, n) end
  return pad(s, n)
end

local f = io.open(out_path, "wb")
if not f then error("cannot open output: " .. out_path) end
local fb_path = os.getenv("ORACLE_FB_OUT") or "build/oracle/fceux.bin.fb"
local fb = io.open(fb_path, "wb")
if not fb then error("cannot open fb output: " .. fb_path) end

local cur_byte = 0
for frame = 1, frames do
  local f0 = frame - 1
  if script[f0] ~= nil then cur_byte = script[f0] end
  local input = { up = bit(cur_byte, 4), down = bit(cur_byte, 5), left = bit(cur_byte, 6), right = bit(cur_byte, 7),
                  A = bit(cur_byte, 0), B = bit(cur_byte, 1), select = bit(cur_byte, 2), start = bit(cur_byte, 3) }
  if next(script) == nil and frame > start_frame then input.start = true end
  joypad.set(1, input)
  emu.frameadvance()
  f:write(pad(memory.readbyterange(0x0000, 0x800), 0x800))
  f:write(readrange(memory.readbyterange, 0x6000, 0x2000, nil))
  f:write(readrange(ppu.readbyterange, 0x2000, 0x1000, nil))
  f:write(readrange(ppu.readbyterange, 0x3F00, 0x20, nil))
  -- FCEUX Lua has no OAM readback (ppu.readbyterange wraps into palette);
  -- write zeros and let compare.py skip this region.
  f:write(string.rep("\0", 0x100))
  f:flush()
  -- Framebuffer as palette indices (emu.getscreenpixel 4th return).
  local row = {}
  for y = 0, 239 do
    for x = 0, 255 do
      local _, _, _, pal = emu.getscreenpixel(x, y, true)
      row[#row + 1] = string.char(pal or 0)
    end
  end
  fb:write(table.concat(row))
  fb:flush()
end
f:close()
fb:close()

local d = io.open(done_path, "w")
if d then d:write("done\n") d:close() end
emu.exit()
