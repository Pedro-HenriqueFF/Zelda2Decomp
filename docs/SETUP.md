# SETUP — running this repo on another machine

The repo is self-contained except for three gitignored local assets:
the **ROM**, the **cc65 toolchain extraction**, and optionally
**FCEUX**. Everything else (asm sources, Rust crates, Python tools,
golden hashes) is committed.

## 1. Prerequisites

| Thing | Needed for | Linux / WSL2 | Pure Windows |
|---|---|---|---|
| Git | clone/push | `sudo apt install git` | Git for Windows (also provides Git Bash + GNU coreutils) |
| Rust stable (+ rustfmt, clippy) | all builds/tests | rustup | rustup (MSVC toolchain recommended for `z2-app`/wgpu) |
| Python 3 | `tools/*.py` | `sudo apt install python3` | python.org installer, add to PATH |
| cc65 (`ca65`/`ld65`) | Gate A + checker + sync | `sudo apt install cc65` **or** copy `tools/cc65/` extraction | Official cc65 Windows binaries (`ca65.exe`/`ld65.exe`) on PATH |
| GNU make + coreutils | `make -C asm check`, root `Makefile` | preinstalled | Git Bash provides both; PowerShell/cmd do not |
| FCEUX (optional) | `tools/oracle/run_cross_check.sh` only | copy `tools/fceux/` extraction, or adapt script to system `fceux` | Not wired up (script targets the Linux binary) — skip or adapt later |

Notes:

- Toolchain lookup differs per tool: `asm/Makefile` prefers `ca65` on
  PATH, else `tools/cc65/usr/bin/ca65`; `tools/check_asm_slice.py` and
  `tools/sync_status.py` prefer the local extraction, else PATH. Either
  source works — Gate A's SHA256 match is the proof. (`ca65` does not
  need to be on PATH when the local extraction is present.)
- `z2-core`/`z2-nes` have minimal dependencies; the full workspace
  build fetches `wgpu` etc. for `z2-app` from crates.io on first build.

## 2. The ROM (never committed)

Copy `Zelda II - The Adventure of Link (USA).nes` into the repo root
(same filename; `asm/Makefile` defaults to it). `*.nes` is gitignored
by design — do not force-add it.

Verify integrity:

```bash
sha256sum "Zelda II - The Adventure of Link (USA).nes"
# ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c
```

Without the ROM: Gate A and the asm checker cannot run and all
ROM-backed tests (z2-nes goldens, z2-core port goldens) **skip
silently** — they pass vacuously. Set `Z2_REQUIRE_ROM=1` (the Make
verify targets do) to turn a missing ROM into a loud failure.

## 3. Clone and verify

```bash
git clone <your-remote-url> Zelda2Decomp
cd Zelda2Decomp
# copy the ROM + (optionally) tools/cc65 and tools/fceux extractions here

make setup                 # hooksPath + exact ROM/ca65/FCEUX presence report
make baseline              # full session-start baseline (fails loudly without ROM)
make -C asm check          # GATE A PASS (byte-identical rebuild)
cargo test --workspace     # 99 passing
make verify-fast           # checker + Gate A + tests + next_screen golden
python3 tools/check_docs.py            # STATUS-number drift checker
python3 -m unittest discover -s tools -p 'test_*.py'   # tooling negative tests
```

`asm/build/rom.nes` is auto-copied from the root ROM by the Makefile;
`target/` rebuilds from scratch on first `cargo` run.

## 4. Windows specifics

**Pure Windows works for the core loop** (Rust + Python + ca65.exe),
with these adaptations:

- **Shell:** use **Git Bash** for `make` targets (needs GNU `make`,
  `cp`, `sha256sum`, `cut` — all in Git Bash, none in PowerShell/cmd).
  Alternatively run the three Gate A steps manually:
  `python tools/check_asm_slice.py`, then `ca65`/`ld65` per
  `asm/Makefile`, then compare hashes (`Get-FileHash`).
- **cc65:** use the official Windows binaries and put them on PATH;
  byte output is platform-identical (proven by Gate A's SHA256).
- **FCEUX oracle:** `run_cross_check.sh` targets the Linux binary +
  `LD_LIBRARY_PATH`; on Windows either skip milestone cross-checks or
  adapt the script to a Windows FCEUX build later. Nothing else
  depends on it.
- **Line endings:** `.gitattributes` in this repo forces LF for all
  text files, so Windows checkouts won't CRLF-corrupt asm/Rust/Python
  sources. Keep it.
- **OpenCode app** runs fine natively; point its shell at Git Bash if
  you want `make` targets to work from the agent. Cargo target-dir
  builds can be slow under AV scanning — excluding the repo from
  real-time scanning helps.
- Long paths: if a build ever fails on path length, enable long-path
  support in Windows settings.

**WSL2 (Ubuntu) is the zero-friction option:** everything above works
exactly as documented for Linux, including the FCEUX oracle. Pure
Windows trades the oracle script for native tooling.

## 5. Installing OpenCode

OpenCode is the agent harness this project is developed with. Install
it **in the same environment where you run the toolchain** (WSL distro
or native Windows) — not both.

### Recommended: WSL2 (Windows)

```powershell
# PowerShell (admin), once:
wsl --install        # reboot, then create your Linux user in Ubuntu
```

```bash
# Inside Ubuntu (WSL terminal):
curl -fsSL https://opencode.ai/install | bash
opencode --version   # verify
```

Then clone **inside the WSL filesystem** (faster builds, working file
watching; avoid `/mnt/c/...`):

```bash
cd ~
git clone <your-remote-url> Zelda2Decomp
cd Zelda2Decomp
opencode             # first run: /connect to add your provider
```

### Native Windows / macOS / Linux alternatives

- Windows: `choco install opencode`, `scoop install opencode`, or
  `npm install -g opencode-ai` (needs Node 18+); also distributed as a
  desktop app and standalone binaries on GitHub Releases.
- macOS/Linux: the same curl script above, or
  `brew install anomalyco/tap/opencode`.

The repo root `AGENTS.md` is the agent's standing instruction set —
no `/init` needed; a fresh session reads it automatically. This
project's workflow then works identically on Linux, WSL2, and
(adaptations per section 4) native Windows.

## 6. Starting a new session (starter prompt)

Paste this as the first message in a fresh OpenCode session in the
repo root:

```text
You are continuing the Zelda II decomp → native Rust port in this repo.
First read AGENTS.md and docs/STATUS.md (queue + limitations), check
`git log --oneline -5` and `git status`, then run the baseline:
`python3 tools/check_asm_slice.py`, `make -C asm check`,
`cargo test --workspace`, `cargo test -p z2-core --test golden_boot`.
All must pass — the ROM sits at the repo root (SHA256 ad8c0fbc…680c).
ca65 resolves via PATH *or* the tools/cc65/ fallback (asm/Makefile);
Gate A passing is the proof, PATH is not required. `make baseline`
runs exactly this and fails loudly (Z2_REQUIRE_ROM=1) if the ROM is
missing. If baseline fails on a missing ROM or toolchain, stop and
report exactly what is missing.

State source of truth: STATUS "Next units" **NEXT:** pointer +
docs/ROADMAP.md phase table (do not rely on dated handoff prose).
Gate A is DONE (all 8 banks hand-written, incbin 0). Local main may
be ahead of origin/main, pushed manually by the user: NEVER
force-push; if an SSH push is blocked (passphrase agent), report
back and stop. PORT cadence: alternate Q7 burn-down units with
Q6/Q3 trace attempts and fidelity residuals; Q3/Q6 remain blocked
on the screen39 bird encounter (see STATUS Limitations).

Workflow (orchestrator model, retained): you are the sole writer /
integrator. Scout subagents are read-only research / trace-search
roles registered in docs/SCOUTS.md (session IDs + liveness — verify
a scout resumes before relying on it; handoffs are file-based so a
dead scout is simply replaced). Scouts write draft blocks to
/tmp/opencode/<area>/blockNNN.<ext> and return the path; you read
the file (never paste from rendered message text).

Execute exactly one smallest verified unit, prove it per AGENTS.md
tiered verification (Gate A for asm touches, goldens for port work;
zero tolerance for diffs), update docs/STATUS.md + docs/MAP.md in the
same commit (run tools/sync_status.py first), commit per verified
unit, and end with: unit done, evidence (addrs/trace ids), coverage
change, next unit. Never commit *.nes or ROM-derived dumps; never
regenerate a golden without a STATUS root-cause note.

Environment: WSL2 Ubuntu 22.04, repo in /home (native ext4).
FCEUX oracle is SOURCE-BUILT in gitignored tools/fceux/ (the distro
apt fceux 2.6.5 crashes at startup here — do not use /usr/games/fceux);
tools/oracle/run_cross_check.sh works (SRAM/NT/PAL match; known
residuals in STATUS). .gitattributes forces LF; edit files inside
WSL, not from Windows apps over the \\wsl$ path.
```

### Current handoff — next-session prompt (2026-12-11)

```text
Continue the Zelda II decomp → native Rust port autonomously
(read AGENTS.md + docs/STATUS.md first; HEAD bba1cfb, tree clean,
make baseline PASS, all 4 port goldens PASS — re-verify with
make baseline + git status).

Next unit: fit the NMI-tail $12 singles model (walk2 frozen
rel891/899/906, double rel890/897/903), then fuller DMA +
second-walk extension. Do NOT re-derive these established facts:

- Handler inc offset from vblank ≈2379cy sits ~at the 2380cy
  record wrap (89342 dots/frame ÷ 3). Normal walk2 frames land
  the inc at dot ~0-60 of the NEXT record; frozen = pre-inc work
  pushes it past the wrap, double = previous handler's inc lands
  this record + own inc lands same record.
- Measured (z2-nes, inc dot − entry dot): normal ≈2379cy,
  rel890 double pair = 3708cy (delayed prev) + 2201cy (own),
  rel891 frozen = 2542cy, load-stage9 frames ≈3708cy.
- Entry delay is prompt (≤33cy, $C07B first fetch) — SEI/entry
  theories dead. Gate bytes $074C/$0524 are 0 throughout walk2
  (write-watch rel888-919: NO writes) — gate-exit theories dead.
- $9000 bank6 sound tick = 602cy constant when it runs (every
  walk2 handler via $C1C1; $C1C1 entry skips the $07AB inc, so
  $07AB stays $68 all walk2 — $07AB-carry-sequence theories dead).
  Remaining variance (±~340cy) is $C1CD/$9000 duration vs APU
  state + main-loop carry at vblank.
- A landing-queue model (offset = 1779 + 600·sound + 20·upload
  writes, threshold 2380) reproduces rel890 double + rel891
  frozen exactly, but breaks load-phase attribution (stage9
  handler uploads would defer incs hardware lands same-record,
  shifting $12 by −2 through walk1). Frozen frames correlate
  with end-state $501==0 (891/899/906) but not exactly.
- Port state: inert cycle-credit skeleton in core.rs
  (tail_credit/walk_cost_prev, cap 1 tail/frame — cannot express
  doubles). Queue experiment reverted; HEAD stays green.
  $0727/$0729 parity exact (rel166-988, verified).

Plan: (1) in z2-nes, decompose per-handler inc offset by PC
range (head/upload/$C1C1 joypad/$C1CD/$9000/dec loop) across
rel888-920 and correlate the $9000/carry term with APU state +
main-loop terminal instruction before vblank; (2) port the
dominant duration term into an offset function; (3) replace the
credit skeleton with landing-queue attribution (handler k lands
frame k iff offset_k < 2380cy; cap 2 tails/frame once a slip is
owed), re-fit BASE so load attribution stays exact; (4) verify
$12 exact rel166-988, next_screen golden, shadow_probe walk2
enemy entries; (5) then selective→full $4014 DMA in walk
windows, deleting walk2 enemy diffs (306) window-by-window.
One verified unit per commit with STATUS/MAP updates (run
tools/sync_status.py first); never regenerate goldens without a
STATUS root-cause note; temp z2-nes diagnostic examples must be
deleted before commit/push.
```

## 7. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `ca65 failed` / `Cannot open include file 'build/rom.nes'` | ROM missing from repo root, or cc65 not on PATH (or stale `asm/build/`) — fix both, retry |
| Gate A FAIL with huge diff | Wrong ROM file (check SHA256 above) or wrong cc65 version output |
| z2-nes tests skip | ROM absent — expected; drop the ROM in repo root to enable them |
| `make` not found (Windows) | Use Git Bash, or run the commands manually (section 4) |
| First `cargo test` hangs on network | crates.io fetch for `z2-app` deps; requires internet once |
