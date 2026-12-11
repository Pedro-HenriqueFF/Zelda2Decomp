# Zelda II decomp → native Rust port

Goal: staged, proven equivalence to the ROM below — not "looks/plays the same".
A: matching 6502 disassembly reassembling byte-identical. B: Rust core producing
identical per-frame state (RAM/SRAM, VRAM/OAM/palette, PPU regs/scroll, APU regs,
framebuffer) for identical inputs. Never claim B beyond traced scenarios in STATUS.

## Source of truth
- ROM SHA256 `ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c`
  (MD5 `764d36fa8a2450834da5e8194281035a`). iNES MMC1, 128K PRG + 128K CHR.
- Never commit `*.nes`, savestates, or ROM-derived dumps (.gitignore covers them).
  Commit hashes/addresses/labels only. Never edit the ROM binary.
- Public disasm/labels are LEADS only. A claim is trusted only with: ROM byte at
  bank+address, OR a trace frame, OR byte-identical rebuild. If sources conflict, ROM wins.

## Layout (Phase 0 created these paths; if a path/command is missing, create it in the current unit)
- `asm/`          ca65 matching disassembly; builds a ROM, SHA256 must equal the original.
                  `zelda2.s` is the main file (HDR + segment/include skeleton + CHR);
                  per-bank bodies live in `asm/bank0.s` … `asm/bank7.s`.
- `crates/z2-core` pure deterministic simulation. NO wgpu/winit/IO/GPU. Input → state+framebuffer.
- `crates/z2-nes`  headless reference (6502/MMC1/PPU-state) generating/verifying traces from the ROM.
- `crates/z2-app`  wgpu+winit window. Presentation only; must not influence simulation.
- `docs/STATUS.md` work ledger (unit, bank/addr, state, evidence, next; `**NEXT:**` pointer = immediate unit). `docs/MAP.md` labels/RAM map. `docs/ROADMAP.md` phased plan to full equivalence + playable app (audit traceability).
- `docs/SETUP.md` machine setup (ROM placement, toolchains, Windows/WSL notes).
- `tools/`         extraction/trace scripts. Golden tests store hashes, not ROM bytes.

## Commands
- `cargo fmt --all --check && cargo clippy --workspace --all-targets -- -D warnings`
- `cargo test --workspace`
- `cargo test -p z2-core --test golden_boot <name>`  # single port-golden test (boot_zero / start_file_select)
- `make -C asm check`                            # rebuild + SHA256 compare (no diff tolerated)
- `make setup`                                   # once per clone: hooksPath + exact ROM/ca65/FCEUX presence report
- `make baseline`                                # session-start baseline (state + checker/docs/Gate A/workspace/goldens, fails loudly without ROM)
- `tools/check_asm_slice.py [--segment PRG0]`     # incbin arithmetic + listing-vs-ROM diff + segment totals + jmp-label scan (run before Gate A on asm slices)
- `python3 tools/check_docs.py`                  # STATUS-number drift + stale-phrase regression (in pre-commit hook + CI)
- `python3 -m unittest discover -s tools -p 'test_*.py'`  # tooling negative tests (checker/ff_chunk regression net)
- `git config core.hooksPath .githooks`           # once per clone: checker+Gate A pre-commit hook (.githooks/pre-commit)
- `tools/ff_chunk.py <start_hex> <len_hex> <old_incbin_line> [base_hex]`  # $FF run slice (.res) with asserted arithmetic
- `tools/splice_records.py <start_hex> <end_hex> <old_incbin_line> [tag] [bank]`  # .byte-row record slices from ROM
- `tools/transplant_block.py <header_substr> <old_incbin_line> <resume_hex> <label_prefix> [OLD>NEW ...]`  # mirror-bank block transplant (bounded extraction)
- `tools/mirror_diff.py [bankN]`                  # identical-range map vs reference bank (Phase 1)
- Tiered verification: asm-only commits need Gate A + checker (pre-commit hook enforces; workspace/golden runs are milestone cadence, not per-slice, since z2-core does not consume asm); Rust commits need fmt+clippy (when Rust changes) + workspace tests + affected goldens; full golden set + FCEUX cross-check per system milestone.
- `tools/oracle/run_cross_check.sh [frames] [start_frame]`  # z2-nes vs FCEUX oracle (local `tools/fceux/`; see STATUS)
- `cargo run -p z2-nes --example record_golden -- <out.txt> <frames> <pulse_at|-1> [len]`  # re-record goldens (needs STATUS root-cause note)
- `cargo run -p z2-nes --example search_inputs -- <frames> [seed|""] [out]`  # reactive input search (env knobs in its docstring)
- Update this file in the same commit when commands/layout change.

## Autonomous loop ("continue" = next unit in STATUS.md; don't ask per routine)
1. Read this file + STATUS + git log/status; run baseline checks above.
2. Pick the first unfinished queue item in STATUS.md Next units (one
   routine/table/screen/mechanic, one session). Cadence (PORT phase, asm done):
   alternate Q7 burn-down units with TRACE attempts (Q6/Q3) and fidelity
   residuals. Orchestrator model (retained): persistent scout sessions are
   read-only research / trace-search roles; the orchestrator is sole writer.
   Scout handoffs are file-based: subagents write draft blocks to
   `/tmp/opencode/<area>/blockNNN.<ext>` and return the path; the integrator
   reads the file (never pastes from rendered message text).
3. Hypothesize from leads → verify vs ROM bytes/bank mapping → implement smallest increment.
4. Prove gate A (asm) and/or B (traces) for that unit; zero tolerance for diffs.
5. Update STATUS.md + MAP.md in the SAME commit as the code (run
   `tools/sync_status.py` for numbers; hand-edit prose rows). If the unit
   closes a Next/Limitations item, delete that phrase in the same commit.
   Commit per verified unit.
6. If blocked after 2 evidence-based hypotheses, log blocker+evidence in STATUS, move on.
   Ask the user only if the oracle is ambiguous, sources conflict irreconcilably, or scope must change.
7. End with: unit done, evidence (addrs/trace ids), coverage change, next unit.

Done = code + passing gate + ledger updated + committed. No manual playtest is a gate.

## Decomp / hardware rules
- MMC1: 16K PRG switchable `$8000-$BFFF`, last bank fixed `$C000-$FFFF`; CHR 4K/8K banking;
  mirroring/PRG mode from the MMC1 control register, NOT the iNES header. SRAM `$6000-$7FFF`.
  Address ≠ file offset without bank translation — always record bank+CPU addr.
- Keep original addresses/banks in labels (e.g. `Bank3_B800_Name`) until a name is verified.
- Byte-identical skeleton first: untouched banks assembled via `.incbin` of the local ROM
  (gitignored) so gate A never drifts as routines are replaced with real asm.
- `$FF` padding runs: one `.res` for the whole run in a single slice (no 512B chunking);
  always compute end addresses in-script with asserts (off+len == segment end), never
  by hand hex arithmetic. Per-bank label prefixes for new slices: PRG2 `g`, PRG3 `h`,
  PRG4 `i`, PRG5 `j`, PRG6 `k` (banks 0/1/7 keep existing labels); `jmp`/`jsr` operands
  are always literals, labels only for relative branches.

## Rust safety & determinism
- `#![forbid(unsafe_code)]` in our crates. No unwrap/expect/panic on ROM/game data — return errors.
- 6502 semantics explicit: `wrapping_*` arithmetic (debug/release must never differ).
- No wall-clock, HashMap iteration order, or GPU state may affect simulation. Fixed timestep,
  joypad sampled once per frame as the original does. Original RNG algorithm, never invent one.
- Core runs fully headless. Tests never go through a wgpu window/screenshot.

## Testing rules
- Golden traces: fixed joypad-per-frame input scripts; compare per frame — first diff
  (frame, input, expected vs actual digest) is the bug report. Zero tolerance. See docs/GOLDEN.md.
- Never "fix" a failing golden by regenerating it without a root-cause note in STATUS.
- Track coverage in STATUS. Untested = unverified; claims must name their trace/asm evidence.

## Mods (later, after vanilla equivalence)
- Vanilla is default; golden tests always run with mods disabled. Mod hooks live outside
  the proven-equal path and must not break gates A/B.
