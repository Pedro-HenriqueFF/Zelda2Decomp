# STATUS — work ledger

Last updated: Phase 0 (infrastructure). ROM: `Zelda II - The Adventure of Link (USA).nes`,
SHA256 `ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c`.

## Gates

- **Gate A (asm):** `make -C asm check` — ca65 rebuild SHA256 == original. **PASSING**
  (skeleton: untouched regions `.incbin` the local ROM; 0 routines decompiled yet).
- **Gate B (port):** per-frame observable/framebuffer digests vs reference traces
  (docs/GOLDEN.md v2). `z2-core` vertical slice (boot → title → file select)
  reproduces both recorded goldens (`boot_zero` 180f, `start_file_select` 360f)
  frame-exactly. Work-RAM/CPU internals are not yet compared (per-system units).
  **Oracle:** cross-checked vs FCEUX 2.6.5 (`tools/oracle/run_cross_check.sh`, 180 frames,
  zero input, best lag −2 frames for boot phase): SRAM + logical nametables + palette
  **MATCH**; framebuffer **99.7% pixels match** (only the sprite-0 split line 143 differs,
  190px/frame — fetch-level timing residual, see Limitations); RAM matches except stack
  page (power-on pattern), `$FF` shadow sampled at a different intra-frame phase, and
  periodic 10-frame transients at the split. Mesen 2.1.1 `--testRunner` proved unreliable
  on this machine (crashes/hangs) — FCEUX is the oracle; OAM has no FCEUX Lua readback (skipped).

## Coverage

| Metric | Value | Evidence |
|---|---|---|
| ROM bytes round-tripping through asm rebuild | 262160 / 262160 (100%) | Gate A PASS |
| PRG decompiled to hand-written asm | 0 / 131072 bytes (0%) | `asm/zelda2.s` skeleton only |
| Reference-emulator boot (zero input) | reaches steady loop by ~frame 9, PC `$A73D/$A740`, 300 frames w/o illegal opcode | `cargo run -p z2-nes --example trace_boot` (PROVISIONAL: stub PPU timing) |
| Independent cross-check (FCEUX, 180f zero input) | SRAM/NT/PAL exact; FB 99.7% (split line 143 only); RAM = stack pattern + `$FF` phase + transients | `tools/oracle/run_cross_check.sh` |
| Automated tests | 48 passing (z2-core 14 incl. 2 port goldens, z2-nes 34) | `cargo test --workspace` |

## Completed units

| Unit | State | Evidence |
|---|---|---|
| Repo/gitignore/AGENTS/workspace skeleton | done | commits on `main`; ROM ignored |
| ca65 toolchain (2.19, Ubuntu cc65 pkg extracted to gitignored `tools/cc65/`; `sudo apt install cc65` also works, Makefile prefers PATH) | done | Gate A PASS |
| FCEUX 2.6.5 oracle (apt debs extracted to gitignored `tools/fceux/` + libs; `sudo apt install fceux` also works) | done | `tools/oracle/run_cross_check.sh` |
| Gate A skeleton (header + 8 PRG banks + CHR via `.incbin`) | done | `make -C asm check` PASS |
| ROM loader (strict iNES, Mapper 1, SHA256 assert) + MMC1 serial/banking/mirroring | done | unit tests in `rom.rs`/`mmc1.rs` |
| 6502 CPU (official opcodes, interrupts, cycle counts) | done* | unit tests; *cycle counts not yet validated vs hardware traces |
| Bus: RAM mirrors, SRAM, joypad strobe/shift, PPU regs/VRAM state, APU write log | done* | unit tests; *see Limitations |
| Trace runner + golden compare (first-diff) + synthetic-ROM determinism | done | `synthetic_trace.rs`, `golden.rs` tests |
| wgpu app shell (clear-colour window; no simulation wired yet) | done | builds; launches to event loop (manual smoke only, not a gate) |
| Independent-oracle cross-check harness (FCEUX Lua dump + compare) | done | NT/PAL/SRAM match; see Gates |
| CPU bugfix: stores no longer bus-read their operand (phantom $2007/$4016 side effects) | done | regression test `stores_do_not_read_operand_address`; found by cross-check |
| PPU scanline renderer (BG tiles/attributes, sprites, sprite-0 hit, dot-256 Y-inc/X-copy, $2007-during-rendering Y quirk) + OAM DMA ($4014, 513-cycle stall) | done* | unit tests + FCEUX FB cross-check; *split-line fetch timing residual (see Limitations) |
| Renderer bugfix: attribute byte index is coarseX>>2 | done | regression test `attribute_byte_index_uses_coarse_x_div_4`; found by FB cross-check |
| Input-trace goldens: `boot_zero` (180f) + `start_file_select` (360f, Start pulse @150) | done | `tests/goldens/*.txt` + `golden_boot.rs`; Start transition cross-checked vs FCEUX (NT/PAL converge, SRAM transient-only diff) |
| Shared renderer moved to z2-core (z2-nes delegates); Mirroring/digest unified | done | single renderer implementation; z2-nes tests unchanged |
| Vertical slice in z2-core: boot phases → title loop (split, attr animation) → file-select transition + cursor, golden-exact | done* | `core.rs`/`machine.rs`/`assets.rs` + port golden tests; *boot/transition are trace-timed phase tables (see Limitations) |
| Name-registration screen (formerly mislabelled new-game/overworld) | done* | golden + port state renamed `NameEntry`; *exit-to-gameplay condition not yet found (see Limitations) |

## Limitations / unverified (do not build claims on these)

- **Split-line fetch timing:** rendering is scanline-snapshot based. On the sprite-0
  split line (title: line 143, `$2006` writes at dots 275/287) hardware fetches straddle
  the scroll change; ours differs on that one line (190px/frame vs FCEUX). All other
  lines pixel-match. Fix needs tile-fetch-level simulation (queued follow-up).
- Frame timing: dot-based (341/line, 262 lines) but odd-frame dot skip ignored and
  DMA stall fixed at 513 cycles (514 odd-cycle variant unmodelled).
- `$2007` reads return immediately; hardware buffers VRAM reads (except palette). Unmodelled.
- **Name-entry exit unknown:** the REGISTER YOUR NAME routine's confirm/exit
  condition was not found by input probing (A inputs letters, 8 max observed;
  Start/D-pad alone do not exit). Disassembly located the routine (bank5
  `$B677+`, letter table `$BD75`, cursor `$1F/$20`, name pos `$1E`, mode
  `$073E` stage machine via `$B433`/`$B3F0`); ruled out by probing: A on
  END-candidate cells (3,10)=`$F4` and (2,5)=`$CF`, Start after full name,
  B after wrap, END-at-wrap, Select-cycle+Start (exits back to SELECT).
  Sequencer map: `$B433` stages `$073E` 0→1 (`$0725`=6) →2 (`$0725`=7,
  `$19`=0); stage2 Start+`$19`==3 → `$0736`=1 (name screen). Gameplay entry
  likely via `$0736`=8/`$14` dispatcher (`$C4CB`) trigger not yet located.
  Trace evidence: `$C4CB` is the screen-setup dispatcher (tables `$C4BD`/
  `$C4C3/$C4C7` → bank5 routine/data ptrs by `$0725`, indexed by `$0561`);
  gameplay init at `$C443` sets `$0736`=7. Name→gameplay trigger is in the
  `$073B` stage completion path (`$B3F0` dispatch-by-`$073B` routines) —
  finish reading `$C4CB` pointer tables next.
  Gameplay (overworld) has NOT been reached or golden-recorded yet.
- **Slice scaffolding:** boot/transition in `z2-core` are trace-timed phase tables
  (`assets.rs` provenance noted) reproducing write timing frame-exactly, not yet
  ports of the original routines. Replace per-routine as asm/per-system units land;
  work-RAM is not part of the port observable digest until then.
- APU: register writes logged + digested, but no synthesis/frame-counter state.
- MMC1 SRAM-enable bit semantics unverified — bus currently always allows SRAM access.
- Joypad 2 always reports no buttons. Open-bus behaviour unmodelled.
- `$2007` read path clones CHR per access (correct, slow) — optimise when rendering lands.

## Next units (in order; "continue" = first unfinished)

1. ~~**Independent-oracle cross-check**~~ — done (see Gates). Re-run after each emulation
   change: `tools/oracle/run_cross_check.sh [frames] [start_frame]`.
2. ~~**PPU rendering + sprite-0 hit**~~ — done (see Gates). Follow-up when a screen
   needs it: fetch-level split timing for the one-line residual.
3. ~~**Input trace goldens**~~ — done (see Gates). Extend the same way per screen
   (new file + scenario assertions in `golden_boot.rs` + FCEUX cross-check).
4. ~~**Vertical slice in z2-core (boot/title/file-select/name)**~~ — done (see Gates).
   Next: disassemble name-entry exit → record gameplay-entry + overworld
   movement goldens → port. Do not assume the name screen is gameplay.
5. **Asm replacement begins** — fixed bank (bank 7, `$C000-$FFFF`): reset `$FF70`, NMI `$C07B`
   (verified vector bytes, see MAP.md), one routine at a time under Gate A.
6. **APU state model**, then per-system decomp (main loop, overworld, combat, towns/dungeons,
   items/spells, bosses, endings) guided by this ledger.

## Blockers

None.
