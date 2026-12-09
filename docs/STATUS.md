# STATUS — work ledger

Last updated: Phase 0 (infrastructure). ROM: `Zelda II - The Adventure of Link (USA).nes`,
SHA256 `ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c`.

## Gates

- **Gate A (asm):** `make -C asm check` — ca65 rebuild SHA256 == original. **PASSING**
  (skeleton: untouched regions `.incbin` the local ROM; 0 routines decompiled yet).
- **Gate B (port):** per-frame state/framebuffer digests vs reference traces
  (docs/GOLDEN.md). Harness + synthetic goldens passing; no game scenario golden yet.
  **Oracle:** cross-checked vs FCEUX 2.6.5 (`tools/oracle/run_cross_check.sh`, 120 frames,
  zero input): SRAM + logical nametables + palette **MATCH** from frame 10; RAM matches
  except stack page (FCEUX 0xFF power-on pattern vs ours 0x00) and sprite-0-dependent
  counters (see Limitations). Mesen 2.1.1 `--testRunner` proved unreliable on this
  machine (crashes/hangs) — FCEUX is the oracle; OAM has no FCEUX Lua readback (skipped).

## Coverage

| Metric | Value | Evidence |
|---|---|---|
| ROM bytes round-tripping through asm rebuild | 262160 / 262160 (100%) | Gate A PASS |
| PRG decompiled to hand-written asm | 0 / 131072 bytes (0%) | `asm/zelda2.s` skeleton only |
| Reference-emulator boot (zero input) | reaches steady loop by ~frame 9, PC `$A73D/$A740`, 300 frames w/o illegal opcode | `cargo run -p z2-nes --example trace_boot` (PROVISIONAL: stub PPU timing) |
| Independent cross-check (FCEUX, 120f zero input) | SRAM/NT/PAL exact frames≥10; RAM diff = stack power-on pattern + sprite0-stall counters | `tools/oracle/run_cross_check.sh` |
| Automated tests | 36 passing (z2-core 10, z2-nes 26 incl. synthetic + real-ROM smoke) | `cargo test --workspace` |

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

## Limitations / unverified (do not build claims on these)

- **PPU rendering: none.** No pixels, no sprite evaluation, no sprite-0 hit timing.
  Consequence (verified): the bank0 main loop waits `BIT $2002/BVC` on sprite-0 hit
  (`$A7B1`), then increments `$12` and advances scroll/sprite-shadow state — ours stalls
  there (NMIs stop, `$12` frozen at 5) while FCEUX iterates. This is the first acceptance
  criterion for the rendering unit. Stack-page RAM also differs by power-on pattern only.
- Frame timing is a stub: 29781 cycles/frame, vblank in tail from cycle 27394, NMI latched on entry.
- `$2007` reads return immediately; hardware buffers VRAM reads (except palette). Unmodelled.
- APU: register writes logged + digested, but no synthesis/frame-counter state.
- MMC1 SRAM-enable bit semantics unverified — bus currently always allows SRAM access.
- Joypad 2 always reports no buttons. Open-bus behaviour unmodelled.
- `$2007` read path clones CHR per access (correct, slow) — optimise when rendering lands.

## Next units (in order; "continue" = first unfinished)

1. ~~**Independent-oracle cross-check**~~ — done (see Gates). Re-run after each emulation
   change: `tools/oracle/run_cross_check.sh [frames] [start_frame]`.
2. **PPU rendering + sprite-0 hit** (tiles/attributes/palette/scroll, sprite evaluation),
   framebuffer digests added to traces. Acceptance: cross-check RAM matches at steady
   state (main loop iterates, `$12` advances), framebuffer digests stable vs FCEUX
   screenshot/pixel dump if added.
3. **Input trace goldens** — zero-input boot (provisional → golden after 1+2), then Start-press
   to file-select, recorded under `crates/z2-nes/tests/` goldens.
4. **Vertical slice in z2-core** — boot → title → file select → new game → overworld movement,
   proven screen-by-screen against goldens.
5. **Asm replacement begins** — fixed bank (bank 7, `$C000-$FFFF`): reset `$FF70`, NMI `$C07B`
   (verified vector bytes, see MAP.md), one routine at a time under Gate A.
6. **APU state model**, then per-system decomp (main loop, overworld, combat, towns/dungeons,
   items/spells, bosses, endings) guided by this ledger.

## Blockers

None.
