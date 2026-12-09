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
| $D2EC upload engine (bank7) | Stream blocks [hi,lo,ctrl,data...]: ctrl bit7=inc32, bit6=RLE repeat-single-byte (disasm $D2EC: asl/pha/asl chain), bits5-0=count (0=256); $FF=end, $4C=new ptr (lo,hi). Per block: $2002 read (toggle reset), $2006 pair, $2000 bit2 from ctrl bit7. Ported in z2-core Machine::upload_stream (+unit tests). Screen streams staged via $C4CB setups into RAM buffers ($00 ptr from $C03D table by $0725 in NMI handler, called per frame from $C0D9; ptr resets to buffer start each call — setups rewrite buffer contents per stage). |
| Screen staging ($C4CB + interpreters) | $C4CB dispatcher: $D4/$D6 ptrs from tables $C4C3/$C4C7 (selected by $C4BD[$0707-or-4]) indexed by $0561*$2. For spawn ($0561=0,$0707=0): $D4=$8CB5 (**bank1**, traced live at $C755 entry — earlier bank5 $861F reading was the wrong bank), $D6=$7000. $C4CB fills 4 SRAM buffers $6000/$60D0/$61A0/$6270 (each $D0) with $40 (rec[2]&$70!=0) else $42, calls $C755 then $C89D, then tail (reads rec[1]&$1C → $C4AF/$C4A7 overlay loop; no-op for spawn as $C4AF[0]=0), then sets load params from $697B/$6982 by $075C. $D2EC uploads staged RAM stream ($0302, built from buffers by later loader stages) per-NMI from $C0D9. Fixed stream $C449 at $0725=12 = palette upload. $BA40 is the *save-file* copier, not screen staging. Interpreters PORTED in z2-core `staging.rs` (spawn-validated, see next row); buffer→stream step not yet ported. |
| $C755/$C89D interpreters (bank7) | $D385 dispatcher: ASL index, pop JSR return addr into $0C/$0D, read word at ret+1+2*idx into $0E/$0F, JMP ($0E). $C819 ($0707=0) → bank1 $81A3: $0C=$8100+mem[$819B+$010C], $010D=mem[$0C+8] (attr). $C755 loop: $0730=rec[Y] via $C95C (=$C988 E0-reset $010A=(cmd&3)<<4,Y+=2 + $C95F accumulator $010A+=cmd&$F, cmd=(cmd&$F0)|($010A&$F), $0717=$010A>>4); $C947 selects buffer $6000+($0717&3)*$D0 into $0E (lo table $C93C, hi $C940); compare $010A/$010B (signed BPL): equal→$D0-cmd ($0731/$0486 from next byte) or skip data byte ($0F escape), less→skip to next cmd; $C82B placement: pattern $C735[$0731*2..] bit-windows (mask $E0 cnt5..0, or $38 cnt3..0 when $0486, then second byte) → look table ($0C), 12 tiles down the column + attr $010D at row12; $40=skip, $42=write-only-onto-$40. $C89D pairs (cmd,param): $D0=same-position continue; param&$F0→$C912→$80EE table $8107 idx=(param>>4)-1 (+15 if cmd&$F0==$F0) → bank1 $81F3 (2×$DEE7 runs, $DF4C between) / $8201 ($DEE7 run) / $821D (1 $DF56 tile, $0730=A=y+$10, then $DF56 run of $00-value) / $8217 ($DF56 run); param==$0F→$C9A5 object spawn; else $C927→$812F table $8133[param] → $8340 (writes $4E,$4F). Setup $8247 (bank1): X=dispatch idx, tables $81B7 (rec[1] carry0)/$81D5 (carry1) → $0112/$00. Spawn record bank1 $8CB5 len $36: $C755 fills 64 cols, $C89D 24 pairs; sim+Rust port reproduce dump buffers 832/832 bytes. |
| Load stream builders ($D082/$96A8/$9AEA+$FED0) | Three $0300-page sub-buffers $0302/$0363/$03A4 selected by $0725 (words $C03D[0..2]; NMI $C0D9 decrements $0725, writes $0301+x=0/$0302+x=$FF with x=$C05D[y]=0/$61/$A2). $D082 (bank7) palette: SRAM $7919+$79A9 16+16B → $3F00 block at $0302; $FF in 2nd half replaced by palette[0] (A=$0305 on FF path) + $0751:=palette[0]. Bank0 $96A8 (called from bank7 $D0FC stage code after fixed ROM stream $D0D1+$4C→$0302) builds initial $0302 stream (tables $962E/$9641, state $074F/$0750/$0770-$0783): PORTED in staging.rs (`build_initial_stream`, probe-exact 42/42 bytes + $02F8 tail; $A5A4 divider ported as `divide_a5a4`). Bank0 $9AEA+$FED0 strip builder (per frame, $0736=9): two ctrl-$9A inc32 blocks of 26 tiles at $03A4/$03C1, header [hi=$071D, lo=entry A, $9A]; $FED0 switches bank to $0769 ($FFC9)/$FFC5 restores bank0, per column desc $0464[x] (&$C0 twiddled asl/rol/rol/asl → $8500 ptr table in $0769 bank; ($0E)+((desc&$3F)<<2)+((($0740&1)^1)<<1) → 2 stream bytes; $0471[$04]|=twiddled $03 variant by $05/$01 bit0). Callers advance lo +1, $0740 -1 per block. $D082+$9AEA/$FED0+$96A8 PORTED in staging.rs (probe-validated f592-f595). Stage-9 driver $9A04 (bank0, called from $D120 loop): dec $0740 (reset $08 + zero $0471[1..7] on underflow), $D385 dispatch table $9A1E by $0740 → $9B13/$99BC/$99C4/$9B77; desc copy at $9A89: $0464[x] = buffer[$0732&3 or $0733&3 via $9AA0 table][$0734 or $0735 + x*$10] for x<13 (buffer ptrs $6000/$60D0/$61A0/$6270); scroll col counters $9A38/$9A5A by $0720 bit0. $0770-$0785 state written f461 by bank5 $B2B6/$B916 (load-file path). Driver PORTED in staging.rs (`stage9_frame`, probe-exact f594/f595 + countdown advance; enemy loop $D625/$9B13-OAM body skipped as non-NT). WIRED in core.rs gameplay_load_builders (rel124-165): buffers progressive (placements 10+1p/32+1p/55+1p by frame, $C89D pairs 21+3), palette rel132, initial rel133 (ROM $D0D1 + $96A8 streams, mid-block split at $206E byte 11 — golden snapshot catches upload mid-block), stage9 rel134-165 + attr upload $FD82 (NMI $C0C7 when $07AE set at $0740==0). 3889 load diffs removed; next_screen golden + FCEUX steady-frame NT/SRAM/PAL exact. |
| Joypad layout (`$D372` reader) | `$F7` current: bit0 Right,1 Left,2 Down,3 Up,4 Start,5 Select,6 B,7 A. `$F5` newly-pressed edge mask, same layout. |
| File-select screen | Palette 32B @ bank5 `$BBF8`. No sprite-0 split; pattern switch $2000 0x30→0xB0 at line 32. Rendering off press+2..+9, on at +10. Cursor = sprite0 tile 104↔106 toggled every 4 frames from press+12. Transition phases (SRAM/NT/OAM) documented in z2-core `assets.rs` provenance. |

## Game RAM map / routine map

Not started. Add entries only with bank+address+evidence per AGENTS.md.
