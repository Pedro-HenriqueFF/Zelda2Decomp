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

- Build tools look for `tools/cc65/usr/bin/ca65` first, else `ca65`
  on PATH (`asm/Makefile`, `tools/check_asm_slice.py`,
  `tools/sync_status.py`). A system install is enough; the local
  extraction (Ubuntu cc65 2.19) is just the proven copy.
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

Without the ROM: Gate A and the asm checker cannot run and z2-nes
ROM-backed tests skip gracefully; z2-core port goldens (committed
trace hashes) still pass.

## 3. Clone and verify

```bash
git clone <your-remote-url> Zelda2Decomp
cd Zelda2Decomp
# copy the ROM + (optionally) tools/cc65 and tools/fceux extractions here

make -C asm check          # GATE A PASS (byte-identical rebuild)
cargo test --workspace     # 98 passing
make verify-fast           # checker + Gate A + tests + next_screen golden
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

## 5. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `ca65 failed` / `Cannot open include file 'build/rom.nes'` | ROM missing from repo root, or cc65 not on PATH (or stale `asm/build/`) — fix both, retry |
| Gate A FAIL with huge diff | Wrong ROM file (check SHA256 above) or wrong cc65 version output |
| z2-nes tests skip | ROM absent — expected; drop the ROM in repo root to enable them |
| `make` not found (Windows) | Use Git Bash, or run the commands manually (section 4) |
| First `cargo test` hangs on network | crates.io fetch for `z2-app` deps; requires internet once |
