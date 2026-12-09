# MAP — labels and addresses

Only verified facts belong here (ROM byte, trace, or byte-identical rebuild).
Public-disassembly names stay in code comments as `BankN_$AAAA_Name` until verified.

## Interrupt vectors (verified: bytes at fixed bank 7, PRG file offset $1C000+$3FFA)

| Vector | CPU addr | Target | Evidence |
|---|---|---|---|
| NMI | `$FFFA` | `$C07B` | ROM bytes at bank 7 offset $3FFA |
| RESET | `$FFFC` | `$FF70` | ROM bytes at bank 7 offset $3FFC |
| IRQ/BRK | `$FFFE` | `$FFF0` | ROM bytes at bank 7 offset $3FFE |

## CPU memory map (hardware, mapper 1)

| Range | Content |
|---|---|
| `$0000-$1FFF` | 2K work RAM, mirrored |
| `$2000-$3FFF` | PPU registers, mirrored every 8 |
| `$4000-$4017` | APU + joypad 1 (`$4016`) / joypad 2 (`$4017` read) |
| `$6000-$7FFF` | SRAM (battery) |
| `$8000-$BFFF` | switchable 16K PRG bank (MMC1 PRG bank reg) |
| `$C000-$FFFF` | fixed last PRG bank (bank 7) in PRG mode 3 |

## Runtime observations (provisional — stub PPU timing, see STATUS)

- Zero-input boot reaches a steady two-state loop at PC `$A73D/$A740` by ~frame 9.
  Which screen this is (presumably title idle) is **not yet verified** — do not label it yet.

## Code facts (byte-verified disassembly via da65; interpretation from asm listing)

| Address (bank) | Fact |
|---|---|
| bank7 `$C07B` | NMI handler entry (vector). Body updates PPU ctrl/mask from `$FF`, sprite DMA via `$4014`, scroll from `$FC/$FD`, sets `$FF` bit7 at end (`$C1A8` area) as NMI-occurred flag. |
| bank7 `$C182` | `INC $12` — gated frame-counter increment in NMI handler (path via `$074C`/`$0524` checks at `$C14E-$C169`). |
| bank0 `$A7B1` | Main-loop sprite-0 wait: `BIT $2002 / BVC` (V = sprite-0-hit flag), then scroll writes and `INC $12` at `$A7CD`, every-8th-frame sprite-shadow update. Explains stall without PPU rendering (see STATUS). |
| `$FF` (zp) | PPU control shadow + NMI flag (bit7 handshake between NMI handler and main loop). |
| `$12` (zp) | Per-frame counter incremented in both NMI (gated) and main-loop paths above. |
| bank5 `$A73D` | Sprite-0 wait variant in bank5 main loop: `BIT $2002 / BVC $A73D`, delay loops, then `$2000`/`$2006` split writes. |
| OAM sprite 0 (title) | Shadow `$0200`: y=127, tile=240, attr=1, x=248 (verified via DMA'd OAM dump). Hit at scanline 128; split `$2006` writes land line 143 dots 275/287 ($2006=$2A00, $2000=$32→$B2 pattern-table switch) — from bus write log with dot timestamps. |
| Title data tables (bank5) | Palette 32B @ `$AF40`; OAM shadow 256B @ `$A7C1` (DMA source). Title sprite attr animation: entries 53-63 every 8 frames, 26-52 every 16 (attr low-2 bits +1). |
| Name registration (REGISTER YOUR NAME) | Entered via Start on SELECT default cursor ($19=3 REGISTER, $073E=2 select → $073E=1 name). Routine bank5 `$B677+`: cursor grid col `$1F` (0-10), row `$20` (0-3), name pos `$1E` (0-7 wraps), repeat `$22`, held `$21`; letter table bank5 `$BD75` (44 entries: A-Z, symbols, `$F4` at (3,10)); A (`$F5&$80`) stores letter to SRAM name buffer (ptr table `$B23C`, slot `$19`); cursor sprite = OAM 17 (`$23/$25` pix coords), name-pos indicator = OAM 1. Ruled out by probing: A on (3,10)/(2,5), Start after full name, B after wrap. Exit condition in `$073E` stage machine (`$B433`, `$B3F0`) — TBD. Decorative sprites 1/17 animate (series assets). Select (`$F5&$20`) cycles `$19` in name mode; Start+`$19`=3 exits name→SELECT (probed). |
| Pause (gameplay Start) | Status screen: single-segment scroll (t=0x081E at entry, ctrl 0x32→0xB2 at line32, mask 0x18, CHR bank16). Unpause Start → 50-frame wipe back; rendering stays pause-style while scroll static (z2-nes) — FCEUX resumes segmented sooner (divergence documented in STATUS). Jump: vy=-4px/f, gravity tick every 4th frame, ground y=176, overshoot landing; sprite Y offset -4 while rising with tile72. |
| Spawn right-edge transition | Completes with minimal Right-hold script (no jump/attack/pause): loader stages `$0736` 5→11→2→5→9→11, `$0561`=39 (next screen), chained transitions every ~300f walking (backdrop windows in z2-core render_gameplay). Earlier deadlock (`$0736`=5, checkerboard NT) was Link death from attack-walking into the bird enemy (~f900, `$70` magic→0) — game-over state in both emulators, not a loader bug. |
| Gameplay entry flow | Name exit: letters entered, Select-cycle `$19`→3, Start → SELECT with slot created (NT variant, fairy slot0 y=64). Start on created slot0 → load stages (`$0736` 17→20→9→10→11, NT uploads, CHR bank 2, mirroring→vertical during load). Gameplay render: status segment lines0-31 (scroll 0, ctrl 0x30), main from line32 (series scroll/ctrl48), NMI bit at line143. Link camera-fixed x=120 while walking right at spawn (tree collision in both emulators). |
| Screen sequencer (`$B433`, bank5) | `$073E` stages: 0→`$0725`=6 (select setup), 1→`$0725`=7 (name setup, `$19`=0), 2=interactive select (Start+`$19`=3 → `$0736`=1 name; Start+file → load-file path `$B462`). Dispatcher `$C4CB` (bank7) runs screen setups when `$0736`=8/`$14`: tables `$C4BD` (index by `$0725` via `$0707/$0706`) → routine ptrs `$C4C3/$C4C7` + data ptrs indexed by `$0561`, loaded to `$D4/$D6`. Gameplay init `$C443` sets `$0736`=7. `$073B` stage dispatch at `$B3F0` (via `$D385` jump table): stages call `$BA18`/`$BA40` copy loops, `$0736`=0 routine, `$0726` inc routine. Name→gameplay trigger not yet located (likely `$073B` stage completion). |
| $D2EC upload engine (bank7) | Stream blocks [hi,lo,ctrl,data...]: ctrl bit7=inc32, bits5-0=count (0=256); $FF=end, $4C=new ptr (lo,hi). Per block: $2002 read (toggle reset), $2006 pair, $2000 bit2 from ctrl bit7. Ported in z2-core Machine::upload_stream (+unit tests). Screen streams staged via $C4CB setups into RAM buffers ($00 ptr from $C03D table by $0725 in NMI handler, called per frame from $C0D9; ptr resets to buffer start each call — setups rewrite buffer contents per stage). |
| Screen staging ($C4CB + $C755) | $C4CB dispatcher: $D4/$D6 pointers from tables $C4C3/$C4C7 (by $0725 via $C4BD) indexed by $0561 — $D4 = bank5 setup routine ptr (table $8523: spawn=$861F), $D6 = RAM state buffer ($85A1: $7001...). $C755 setup interpreter reads ($D4) record bytes (len $072E, $-commands) building RAM buffers ($0300 stream buffer for $D2EC, $0600/$0700 pages); $D2EC uploads buffers to VRAM per-NMI from $C0D9 (ptr reload from $C03D by $0725). Fixed stream $C449 at $0725=12 = palette upload. $BA40 is the *save-file* copier (SRAM slots $6002/$6034/$6066 ↔ working $7402 area, tables $BAC5/$BAD1/$BAD7 by $0772, $5A magic byte) — not screen staging. |
| $C755 interpreter (bank7 $C755+) | Entry: $010C=(byte&$70)>>4, $072F=4, JSR $C819 (dispatch by $0707 via $D385 table at $C81F; spawn $0707=0 → bank5 $81A3 tile-writer helpers $DEE7/$DF56 loop). Main loop: $0730=($D4),Y parsed by $C95C → $010B; $C947: $010A+=($010B>>4), $0730 low nibble := $010A&$F, $0717=$010A>>4 (scroll accumulator); $C82B per-tile placement: $C735 table by $0731 tile type masked by $010E (from $0486), 6 sub-iterations, writes ($0E) tilemap buffer, attribute $010D every 2 tiles. $D0-command (in $C7C6/$C988): $0731=next&$F, $0486=next&$80. $E0-command ($C988): $010A=($0730&3)<<4, skip next byte. Second variant $C89D: byte pairs ($0730 cmd, $0731 param): $D0=head, $0731&$F0→$C912 dispatch by $0707, $0731==$0F→$C9A5, else $C927. Spawn record @bank5 $861F: len $46=70 bytes, packed tile/run data. |
| Joypad layout (`$D372` reader) | `$F7` current: bit0 Right,1 Left,2 Down,3 Up,4 Start,5 Select,6 B,7 A. `$F5` newly-pressed edge mask, same layout. |
| File-select screen | Palette 32B @ bank5 `$BBF8`. No sprite-0 split; pattern switch $2000 0x30→0xB0 at line 32. Rendering off press+2..+9, on at +10. Cursor = sprite0 tile 104↔106 toggled every 4 frames from press+12. Transition phases (SRAM/NT/OAM) documented in z2-core `assets.rs` provenance. |

## Game RAM map / routine map

Not started. Add entries only with bank+address+evidence per AGENTS.md.
