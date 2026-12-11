# Tiered verification (see AGENTS.md). Gate A and ROM-dependent goldens
# need the local ROM file; z2-nes/z2-core golden tests skip gracefully
# without it unless Z2_REQUIRE_ROM=1 is set (the verify targets set it,
# so a missing ROM fails loudly instead of passing vacuously).

.PHONY: setup baseline verify-fast verify-full verify-release clean-local

# One-time per clone: pre-commit hook + exact missing-asset report (ROADMAP Phase 0).
setup:
	git config core.hooksPath .githooks
	@echo "setup: hooksPath=$$(git config --get core.hooksPath)"
	@ls ./*.nes >/dev/null 2>&1 && echo "setup: ROM present at repo root" || echo "setup: ROM MISSING — copy 'Zelda II - The Adventure of Link (USA).nes' to the repo root (see docs/SETUP.md §2)"
	@command -v ca65 >/dev/null 2>&1 && echo "setup: ca65 on PATH ($$(command -v ca65))" || { [ -x tools/cc65/usr/bin/ca65 ] && echo "setup: ca65 via tools/cc65/usr/bin fallback (not on PATH)" || echo "setup: ca65 MISSING — sudo apt install cc65 or restore tools/cc65/"; }
	@[ -x tools/fceux/usr/games/fceux ] && echo "setup: FCEUX oracle present (tools/fceux/)" || echo "setup: FCEUX oracle absent (optional; milestone cross-checks only)"

# Session-start baseline (AGENTS.md loop step 1): state + all gates, fail-fast.
baseline:
	@git log --oneline -5; git status --short
	python3 tools/check_docs.py
	python3 tools/check_asm_slice.py
	$(MAKE) -C asm check
	cargo test --workspace
	Z2_REQUIRE_ROM=1 cargo test -p z2-core --test golden_boot
	Z2_REQUIRE_ROM=1 cargo test -p z2-nes --test golden_boot

# Asm-only / docs-only changes: mechanical checker + Gate A + tests + next_screen.
verify-fast:
	python3 tools/check_docs.py
	python3 tools/check_asm_slice.py
	$(MAKE) -C asm check
	cargo test --workspace
	Z2_REQUIRE_ROM=1 cargo test -p z2-core --test golden_boot next_screen

# Rust/system changes and per-bank milestones: everything, incl. FCEUX if present.
# The cross-check failure is NOT masked: a red oracle means stop and look.
verify-full:
	cargo fmt --all --check
	cargo clippy --workspace --all-targets -- -D warnings
	python3 tools/check_docs.py
	python3 tools/check_asm_slice.py
	$(MAKE) -C asm check
	cargo test --workspace
	Z2_REQUIRE_ROM=1 cargo test -p z2-core --test golden_boot
	Z2_REQUIRE_ROM=1 cargo test -p z2-nes --test golden_boot
	@if [ -x tools/oracle/run_cross_check.sh ]; then tools/oracle/run_cross_check.sh 180 0; else echo "verify-full: FCEUX oracle absent, skipping cross-check"; fi

# Release-mode determinism evidence (debug/release digests must match goldens).
verify-release:
	Z2_REQUIRE_ROM=1 cargo test --release -p z2-core --test golden_boot
	Z2_REQUIRE_ROM=1 cargo test --release -p z2-nes --test golden_boot

# Remove gitignored local bulk (explicit invocation only). tools/mesen/ is
# left in place: deleting the abandoned oracle extraction is a user call.
clean-local:
	@du -sh build/oracle tools/mesen 2>/dev/null || true
	rm -rf build/oracle
	@echo "clean-local: build/oracle removed; tools/mesen/ (80M, abandoned oracle) left for manual removal"
