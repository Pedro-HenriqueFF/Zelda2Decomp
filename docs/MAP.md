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
| Name registration (REGISTER YOUR NAME) | Entered via Start on SELECT default cursor. Letter grid page0 rows18-25 (displayed continuous, pattern switch $2000=0xB0 at line 22). Cursor vars $23 (x pix, wraps 128->48), $25 (y pix 144/160/176/192 by row); $22 repeat counter while held. A inputs letter (NT change per tap, max 8 observed). Start/directions alone do not exit (probed) — exit condition TBD by disassembly. Decorative sprites 1/17 animate (series assets). |
| File-select screen | Palette 32B @ bank5 `$BBF8`. No sprite-0 split; pattern switch $2000 0x30→0xB0 at line 32. Rendering off press+2..+9, on at +10. Cursor = sprite0 tile 104↔106 toggled every 4 frames from press+12. Transition phases (SRAM/NT/OAM) documented in z2-core `assets.rs` provenance. |

## Game RAM map / routine map

Not started. Add entries only with bank+address+evidence per AGENTS.md.
