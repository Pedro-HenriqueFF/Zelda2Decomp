# STATUS — work ledger

Last updated: Phase 0 (infrastructure). ROM: `Zelda II - The Adventure of Link (USA).nes`,
SHA256 `ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c`.

## Gates

- **Gate A (asm):** `make -C asm check` — ca65 rebuild SHA256 == original. **PASSING**
  (skeleton: untouched regions `.incbin` the local ROM; 0 routines decompiled yet).
- **Gate B (port):** per-frame state/framebuffer digests vs reference traces
  (docs/GOLDEN.md). Harness + synthetic goldens passing; no game scenario golden yet.
  **Oracle caveat:** traces currently come from `z2-nes` itself — cross-validating
  against an independent emulator is a queued unit before framebuffer goldens count as B.

## Coverage

| Metric | Value | Evidence |
|---|---|---|
| ROM bytes round-tripping through asm rebuild | 262160 / 262160 (100%) | Gate A PASS |
| PRG decompiled to hand-written asm | 0 / 131072 bytes (0%) | `asm/zelda2.s` skeleton only |
| Reference-emulator boot (zero input) | reaches steady loop by ~frame 9, PC `$A73D/$A740`, 300 frames w/o illegal opcode | `cargo run -p z2-nes --example trace_boot` (PROVISIONAL: stub PPU timing) |
| Automated tests | 35 passing (z2-core 10, z2-nes 25 incl. synthetic + real-ROM smoke) | `cargo test --workspace` |

## Completed units

| Unit | State | Evidence |
|---|---|---|
| Repo/gitignore/AGENTS/workspace skeleton | done | commits on `main`; ROM ignored |
| ca65 toolchain (2.19, Ubuntu cc65 pkg extracted to gitignored `tools/cc65/`; `sudo apt install cc65` also works, Makefile prefers PATH) | done | Gate A PASS |
| Gate A skeleton (header + 8 PRG banks + CHR via `.incbin`) | done | `make -C asm check` PASS |
| ROM loader (strict iNES, Mapper 1, SHA256 assert) + MMC1 serial/banking/mirroring | done | unit tests in `rom.rs`/`mmc1.rs` |
| 6502 CPU (official opcodes, interrupts, cycle counts) | done* | unit tests; *cycle counts not yet validated vs hardware traces |
| Bus: RAM mirrors, SRAM, joypad strobe/shift, PPU regs/VRAM state, APU write log | done* | unit tests; *see Limitations |
| Trace runner + golden compare (first-diff) + synthetic-ROM determinism | done | `synthetic_trace.rs`, `golden.rs` tests |
| wgpu app shell (clear-colour window; no simulation wired yet) | done | builds; launches to event loop (manual smoke only, not a gate) |

## Limitations / unverified (do not build claims on these)

- **PPU rendering: none.** No pixels, no sprite evaluation, no sprite-0 hit timing.
- Frame timing is a stub: 29781 cycles/frame, vblank in tail from cycle 27394, NMI latched on entry.
- `$2007` reads return immediately; hardware buffers VRAM reads (except palette). Unmodelled.
- APU: register writes logged + digested, but no synthesis/frame-counter state.
- MMC1 SRAM-enable bit semantics unverified — bus currently always allows SRAM access.
- Joypad 2 always reports no buttons. Open-bus behaviour unmodelled.
- `$2007` read path clones CHR per access (correct, slow) — optimise when rendering lands.

## Next units (in order; "continue" = first unfinished)

1. **Independent-oracle cross-check** — run boot + a fixed input script on an external
   emulator; compare RAM/VRAM/MAPPER/PPU-reg state to `z2-nes` traces. Resolves oracle trust.
2. **PPU background rendering** (tiles/attributes/palette/scroll from one frame's registers),
   framebuffer digests added to traces; cross-checked per unit 1.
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
