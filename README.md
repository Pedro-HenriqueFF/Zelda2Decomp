# Zelda II decomp → native Rust port

A staged, proven-equivalence decompilation of *Zelda II: The Adventure of Link* (USA)
into safe, deterministic Rust.

- **Gate A:** a matching 6502 disassembly (`asm/`, ca65) that reassembles to a
  byte-identical ROM (SHA256 must match the original).
- **Gate B:** a pure-Rust simulation core (`crates/z2-core`) proven frame-identical
  to the original (RAM/SRAM, VRAM, PPU/APU state, framebuffer) under fixed inputs,
  using a headless reference emulator (`crates/z2-nes`) over the original ROM.
- `crates/z2-app` is a wgpu presentation shell only; simulation never depends on it.

Read `AGENTS.md` first, then `docs/STATUS.md` for the current unit and coverage.
The original ROM is required locally for gates/traces and is **never committed**
(`*.nes` is gitignored); see the SHA256 in `AGENTS.md`.

## Quick start

```sh
cargo test --workspace        # headless unit/synthetic tests (no ROM needed)
make -C asm check             # requires local ROM + ca65 (see asm/Makefile)
cargo run -p z2-app           # window smoke test; needs a display/GPU, not a gate
```

Status: Phase 0 infrastructure (see `docs/STATUS.md`). PPU rendering, the title-screen
vertical slice, and audio are upcoming units in the ledger — not yet implemented.
