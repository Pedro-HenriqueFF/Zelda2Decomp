# ROADMAP — remaining work to full proven equivalence + playable port

Written 2026-12-11 from a full repo audit. Phases are ordered by dependency,
not strictly sequential: the PORT cadence (alternate Q7 burn-down units with
TRACE attempts and fidelity residuals, one verified unit per commit per
AGENTS.md) applies inside every phase. A phase is done only when its exit
gate passes; claims never run ahead of trace/asm evidence (AGENTS.md).

Principles carried through all phases:

- Zero tolerance: Gate A byte-identical, Gate B frame-exact vs goldens.
- Goldens pin *our* z2-nes reference; where z2-nes diverges from FCEUX the
  port inherits it — so reference-fidelity fixes (Phase 2) precede claims
  that depend on them (Phases 4–5), and golden regeneration always needs a
  STATUS root-cause note.
- Push at session end when the SSH agent is unlocked (never force-push);
  unpushed commits are a single-copy risk.

## Phase 0 — workflow hardening (implemented 2026-12-11)

Audit items: false-green ROM tests, masked oracle, CI gaps, stale docs,
hand-drifted numbers, missing baseline/setup commands, scout registry.

| Unit | Status |
|---|---|
| `Z2_REQUIRE_ROM=1` guard in ROM-backed tests (z2-core `golden_boot`, z2-nes `golden_boot` + `real_rom`); Make verify targets set it | done |
| `make baseline` (log/status + checker + Gate A + workspace + goldens, fail-fast with exact missing-asset message), `make setup` (hooksPath + ROM/ca65/FCEUX presence report), `make verify-release`, `make clean-local` (lists gitignored bulk, deletes only on explicit invocation) | done |
| `verify-full` FCEUX cross-check no longer masked (`\|\| true` removed) | done |
| CI: Python tool tests (`tools/test_tools.py`) + `tools/check_docs.py` steps | done |
| `tools/check_docs.py`: assets total + GAMEPLAY line refs + test-count in STATUS vs live counts; stale-phrase regression list for README/SETUP/GOLDEN; wired into pre-commit hook + CI | done |
| Stale-doc fixes: README status paragraph, SETUP starter prompt (ca65 fallback truth, no dated state, NEXT-pointer rule, scout-registry pointer), SETUP cc65 precedence, GOLDEN.md stale phrase + examples index table | done |
| `docs/SCOUTS.md` registry (roles, session IDs, liveness unverified, file-based handoffs) | done |
| STATUS: `NEXT:` pointer line; stale Limitations fragments pruned (`$C690`/`$D625` already ported) | done |
| `LICENSE-MIT` + `LICENSE-APACHE` matching Cargo.toml SPDX | done |

Exit gate: `make baseline` PASS; `python3 tools/check_docs.py` PASS;
`python3 -m unittest discover -s tools` PASS; workspace + goldens PASS.

## Phase 1 — ledger hygiene (next)

Audit items: STATUS bloat (~200 historical Gate-A rows), MAP/STATUS
duplicated evidence prose, remaining stale phrases inside long bullets.

- Archive completed Gate-A asm rows to `docs/STATUS-ARCHIVE.md` (Gate A +
  checker guard the code regardless; STATUS keeps Gates/Coverage/port rows).
- Sweep Limitations for phrases superseded by later completed rows
  (same treatment as Phase 0's `$C690`/`$D625` prune).
- MAP.md = labels/addresses only; STATUS.md = evidence/state. Cross-ref,
  don't restate.

Exit gate: STATUS < ~350 lines; `check_docs.py` extended with a
superseded-phrase list for the pruned bullets; no evidence lost (archive
keeps every row verbatim).

## Phase 2 — reference fidelity (z2-nes vs hardware/FCEUX)

Audit items: split-line fetch, post-unpause, f1447 lag, `$2007` buffering,
frame/DMA timing variants, CPU cycles, MMC1 SRAM-enable, joypad-2/open bus,
remaining `$9678` head semantics, `$2007` CHR-clone performance.

One unit each, FCEUX cross-check (`tools/oracle/run_cross_check.sh`) as the
oracle plus a golden root-cause note before any re-record:

1. Post-unpause rendering: investigate `$2005` handling in the exit wipe
   (FB diff ~30k px at steady frames; NT exact today).
2. f1447 transition phase lag root-cause (FCEUX one frame ahead from f1447;
   stage sequences identical, transient NT/SRAM diffs on wipe frames).
3. Split-line tile-fetch timing (sprite-0 line 143, 190px/frame residual).
4. `$2007` read buffering (port z2-nes read path; may affect later areas).
5. Odd-frame dot skip + 514-cycle DMA variant.
6. CPU validation: nestest-style test ROM (local gitignored ROM pattern like
   the main ROM) for opcode/cycle counts; MMC1 SRAM-enable bit trace;
   joypad-2 readback; open-bus behaviour.
7. bank0 `$9678-$968C` head decode (bytes proven; semantics only — entries
   `$968D`/`$96A8` already ported around it).
8. Performance: stop cloning CHR per `$2007` read in z2-nes; document
   replay timings (2400f `next_screen` golden) in STATUS coverage.

Exit gate: cross-check residuals reduced to documented zero (or each
remaining residual individually dispositioned in Limitations); CPU test-ROM
log clean.

## Phase 3 — Q7 assets burn-down, remaining statics

Audit item: 24 statics / ~62.9K lines remain after TITLE/OAM (2026-12-11).

Order (each = one routine-port unit, goldens must stay green):

1. FS group: NT subgroup DONE 2026-12-11 (`FS_NT_PAGE0/PAGE2` were dead
   statics; `FS_NT_6/8/9` replaced by `$D2BE` fill + patched bank5 `$BC19`
   stream); OAM subgroup DONE 2026-12-11 (`$D250` hide + `$B384` builders
   replace `FS_OAM_STAGE1/FINAL`); FS_CREATED NT/OAM/rel12 DONE 2026-12-11
   (fill + patched `$BC19` stream + `$B529` blocks); FS_CREATED SRAM
   markers DONE 2026-12-11 (`$BA18` commit rel2-4 + `$BA40` refresh
   rel7-9, scout block001). FS group complete: 0 statics remain.
2. NAME group DONE 2026-12-11 (all 8 statics: `$B24E` recopy + `$D2BE`
   fill, `$BCBF` split stream, `$B678` interactive OAM build, `$BD75`
   letter store + `$B529` at `$20CD`; SPR series were dead statics;
   scout block002).
3. SRAM boot/transition DONE 2026-12-11 (`$B960` boot init phased
   f1/f2, `$BA40` refresh rel2-5 phased, `$B24E` copy rel6, patches rel7;
   scout block003 — `$CD40` ruled out for boot).
4. GAMEPLAY windows expansion (58,214L/2): extend computed windows beyond
   rel166-507/890-988 (scroll, diffs) screen by screen as traces land
   (depends on Phase 4 traces for new screens).

Exit gate: assets.rs scaffolding → 0 statics for the covered screens;
`tools/sync_status.py` generated line trends to zero group by group.

## Phase 4 — Gate B expansion (new traces)

Audit items: third screen/town blocked, `$C4CB` tail constants, death,
palette mode≥3, `$B6>=2`, live enemy walk updates.

1. Screen39 bird encounter, remaining hypotheses: stage-9/10 window
   (entry positioning/speed) inputs, pre-encounter state variants — via
   `search_inputs` knobs. Success = first third-screen trace.
2. Town-entry golden (Q6) once a passing encounter exists.
3. `$C4CB` generalization: `$C5F9` tail constants computed from a
   third-screen trace (`$071B/$0720/$0732-$0735` via `$C690` x-index),
   replacing traced values in `core.rs`.
4. Verification traces for synthetic-only ports: palette mode≥3 (needs a
   mode≥3 scenario), `$B6>=2` states (needs combat in a script),
   live type-13/33/34 walk updates (currently unit-test ceiling only).
5. Death/game-over flow golden (Link death currently only observed
   incidentally in search runs).
6. Per-screen goldens added the same way (record → port replay → FCEUX
   cross-check) for every new screen reached.

Exit gate: port goldens cover spawn → screen39 → third screen → town;
no `$C4CB` traced constants remain for covered screens.

## Phase 5 — game systems beyond the overworld slice

Audit item: Gate B backlog (STATUS Next item 7).

- Dungeons, bosses, endings: routine ports per system (interior staging
  variants `$0707≠0`, dungeon object sets) with a golden per system.
- APU: state model first (frame counter, length/envelope/linear-counter
  state digested), synthesis last; until then APU stays write-log-only and
  must not be claimed beyond the log.
- Enemies/types not yet dispatched live (`$6D8D` types beyond 0/13/33/34),
  `$EEB2/$EC02/$CF30` tails.

Exit gate: each system has a named golden or stays explicitly unverified
in Limitations.

## Phase 6 — playable app (`z2-app`)

Audit item: app was a Phase-0 clear-colour shell. Steps 1-3 wired
2026-12-11 (manual smoke still pending — no display in the dev env;
compile/clippy/headless error-path verified only).

1. Load ROM (path arg/env, SHA256 assert via z2-nes `Rom`), construct
   `z2_core::Core`, fixed-timestep step loop (no wall-clock in sim).
   — done (one `step_frame` per redraw).
2. Keyboard → joypad byte (once-per-frame sampling as the original).
   — done (arrows/WASD, X=A, Z=B, Enter=Start, Shift=Select, Esc quit).
3. Blit `Framebuffer` 1:1 (wgpu texture upload); sprite/BG rendering is
   already in `z2-core` (`render.rs`), presentation only here.
   — done (RGBA texture upload, NES palette table, fullscreen triangle).
4. Optional later: audio sink fed from the Phase-5 APU model, pause/
   reset UI. Never a gate; headless goldens remain the proof.

Exit gate: manual smoke (window shows title, Start reaches file-select);
`cargo test --workspace` unaffected (app stays 0-test by design).

## Phase 7 — polish & performance

Audit items: release determinism evidence, local bulk, dead oracle.

- `make verify-release` in CI (ROM-less CI still skips ROM goldens — the
  guard from Phase 0 keeps that honest; release run is a local milestone).
- Replay-timing budget for the 2400f golden in release; optimize hot
  paths only against that budget (see Phase 2 item 8).
- `make clean-local` run once: remove `build/oracle/` dumps (3.5G) and
  decide on `tools/mesen/` (80M, oracle abandoned per STATUS) — both
  gitignored local assets, deletion is a user-side call.
- `[profile.release]` tuning only if the budget demands it.

Exit gate: release goldens PASS locally; documented frame-time headroom
for 60fps app play.

## Audit traceability

| Audit point | Phase |
|---|---|
| App not wired (§A1) | 6 |
| Gate B ends at screen39 (§A2) | 4, then 5 |
| 56K-line GAMEPLAY assets + 24 statics (§A3) | 3 |
| `$C4CB` traced tail constants (§A4) | 4.3 |
| Fidelity residuals + APU log-only (§A5) | 2, 5 |
| Synthetic-only verifications (§A6) | 4.4 |
| `$9678` head DEBT (§A7) | 2.7 |
| CPU unvalidated (§A8) | 2.6 |
| README/SETUP/GOLDEN stale (§B1–B3, B6) | 0 |
| STATUS self-contradictions (§B4) | 0 (prune) + 1 (sweep) |
| Hand-numbered drift (§B5) | 0 (`check_docs.py`) |
| No LICENSE file (§B7) | 0 |
| Local bulk: build/oracle, mesen (§B8) | 7 (+ target in 0) |
| False-green ROM tests (§C-P0.1) | 0 |
| Masked FCEUX in verify-full (§C-P0.2) | 0 |
| CI missing Python tests (§C-P0.3) | 0 |
| No baseline/setup commands (§C-P1.4) | 0 |
| Starter/scout rot (§C-P1.5) | 0 |
| Queue ambiguity / NEXT pointer (§C-P1.6) | 0 |
| Docs-number checker (§C-P1.7) | 0 |
| STATUS archive/dedup (§C-P2.8) | 1 |
| Examples index (§C-P2.9) | 0 |
| Release determinism (§C-P2.10) | 0 target + 7 CI/budget |
| Push-lag single-copy risk (§C-P2.11) | principles (above) |
