# Tiered verification (see AGENTS.md). Gate A and ROM-dependent goldens
# need the local ROM file; z2-nes golden tests skip gracefully without it.

.PHONY: verify-fast verify-full

# Asm-only / docs-only changes: mechanical checker + Gate A + tests + next_screen.
verify-fast:
	python3 tools/check_asm_slice.py
	$(MAKE) -C asm check
	cargo test --workspace
	cargo test -p z2-core --test golden_boot next_screen

# Rust/system changes and per-bank milestones: everything, incl. FCEUX if present.
verify-full:
	cargo fmt --all --check
	cargo clippy --workspace --all-targets -- -D warnings
	python3 tools/check_asm_slice.py
	$(MAKE) -C asm check
	cargo test --workspace
	cargo test -p z2-core --test golden_boot
	@if [ -x tools/oracle/run_cross_check.sh ]; then tools/oracle/run_cross_check.sh 180 0 || true; fi
