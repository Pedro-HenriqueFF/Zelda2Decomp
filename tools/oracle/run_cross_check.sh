#!/usr/bin/env bash
# Independent-oracle cross-check: z2-nes vs FCEUX (--loadlua).
# Usage: tools/oracle/run_cross_check.sh [frames] [start_frame]
# FCEUX binary/libs: tools/fceux/ local extraction (gitignored), see STATUS.
set -u
cd "$(dirname "$0")/../.."
FRAMES="${1:-120}"
START_FRAME="${2:-999999}"
SCRIPT="${3:-}"
# Fresh HOME per run: a stale FCEUX battery save would change initial SRAM.
rm -rf build/oracle/home
mkdir -p build/oracle/home

if [ -n "$SCRIPT" ]; then
  cargo run -q -p z2-nes --example probe_inputs -- "$FRAMES" "$PWD/build/oracle/ours.bin" "$SCRIPT" || exit 1
else
  cargo run -q -p z2-nes --example dump_frames -- "$FRAMES" "$PWD/build/oracle/ours.bin" "$START_FRAME" || exit 1
fi
export ORACLE_SCRIPT="$SCRIPT"

rm -f build/oracle/fceux.done build/oracle/fceux.bin build/oracle/fceux.bin.fb
export HOME="$PWD/build/oracle/home"
export LD_LIBRARY_PATH="$PWD/tools/fceux/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
# Source-built FCEUX in tools/fceux needs its Qt plugins (offscreen) reachable:
if [ -d "$PWD/tools/fceux/usr/lib/x86_64-linux-gnu/qt6/plugins" ]; then
  export QT_PLUGIN_PATH="$PWD/tools/fceux/usr/lib/x86_64-linux-gnu/qt6/plugins${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
fi
FCEUX_BIN="${FCEUX_BIN:-$PWD/tools/fceux/usr/games/fceux}"
export ORACLE_FRAMES="$FRAMES" ORACLE_START_FRAME="$START_FRAME"
export ORACLE_OUT="$PWD/build/oracle/fceux.bin" ORACLE_DONE="$PWD/build/oracle/fceux.done"
export ORACLE_FB_OUT="$PWD/build/oracle/fceux.bin.fb"
[ -z "${DISPLAY:-}" ] && export QT_QPA_PLATFORM=offscreen

timeout 900 "$FCEUX_BIN" --sound 0 \
  --loadlua "$PWD/tools/oracle/dump_frames.lua" \
  "$PWD/Zelda II - The Adventure of Link (USA).nes" \
  > build/oracle/fceux.log 2>&1 &
FPID=$!
for _ in $(seq 1 3600); do
  [ -f build/oracle/fceux.done ] && break
  kill -0 "$FPID" 2>/dev/null || break
  sleep 0.1
done
kill "$FPID" 2>/dev/null; wait "$FPID" 2>/dev/null
if [ ! -f build/oracle/fceux.done ]; then
  echo "FCEUX dump did not complete; log:"; tail -20 build/oracle/fceux.log; exit 1
fi
python3 tools/oracle/compare.py build/oracle/ours.bin build/oracle/fceux.bin "${ORACLE_SKIP:-10}"
