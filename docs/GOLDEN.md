# Golden trace format (v2)

Deterministic comparison of simulation state per frame under a fixed
joypad-per-frame input script. Zero tolerance: first differing frame is the bug report.

## Digests

FNV-1a 64-bit (offset basis `0xcbf29ce484222325`, prime `0x100000001b3`), implemented
identically in `z2-core::digest` and `z2-nes::trace` (known-vector tests pin both).

Reference-emulator `state_digest` mixes tagged regions into one running hash:
`1`=RAM, `2`=SRAM, `3`=CIRAM, `4`=palette RAM, `5`=OAM, `6`=MMC1 regs,
`7`=CPU regs (a,x,y,sp,pc,status), `8`=APU write log so far, `9`=framebuffer
(palette indices, 256×240). `FrameRecord` also carries `framebuffer_digest` (tag 9 alone).
Tag mixing: `hash ^= tag * 0x9e3779b97f4a7c15`, then per byte `hash ^= b; hash *= prime`,
region ends with `hash ^= len * prime`. Port-framebuffer goldens (when they exist)
digest the 256×240 palette-index framebuffer the same plain way (`Framebuffer::digest`).

## Records

Compare `input` byte and `state_digest` per frame, in order, fixed length.
A record also carries `pc` and total cycles for diagnostics (not compared in v1
except through the CPU-regs tag). Report format:

`first diff at frame <n> (input 0xNN): expected <digest>, actual <digest>`

## Files (v2)

Goldens live in `crates/z2-nes/tests/goldens/*.txt`: `#` comment header
(script definition), then one line per frame —
`frame input_hex state_digest_hex framebuffer_digest_hex observable_digest_hex`.
`state_digest` is the emulator-internal digest (z2-nes self-check);
`framebuffer_digest` is plain FNV-1a (= `z2_core::Framebuffer::digest`);
`observable_digest` is the port-comparable digest (SRAM, logical NT, palette,
OAM, framebuffer — tags 2/11/4/5/9, `z2_core::digest::observable_digest`).
v2 change note: fb column switched tagged→plain and observable column added
for port comparison; `state_digest` values unchanged (simulation identical).
Recorded scenarios: `boot_zero.txt` (180f, no input), `start_file_select.txt`
(360f, Start pulse frames 150–152 → file-select), `name_registration.txt`
(600f, Start@180 → REGISTER YOUR NAME, Right held 300–419),
`gameplay_entry.txt` (950f, letters + Select×3 + Start exits name→SELECT
created slot, Start loads file → gameplay spawn + Right walk 700–850;
superseded in z2-core by overworld_walk which shares its prefix),
`overworld_walk.txt` (1600f, extends with jump@800, attack@900,
pause@1000/unpause@1100, walk-to-edge@1250; port replay superseded by
next_screen), `next_screen.txt` (2400f, minimal walk: chained screen
transitions with Right held from f700). Tests:
`z2-nes/tests/golden_boot.rs` (all columns) and `z2-core/tests/golden_boot.rs`
(fb + observable — the port Gate B check; requires local ROM for both).
Recorded with `cargo run -p z2-nes --example record_golden -- <out> <frames> <pulse_at|-1> [pulse_len]`.

## Rules

- Goldens stored in-tree must never contain ROM bytes — digests + input scripts only.
- Regenerating a golden requires a root-cause note in `docs/STATUS.md` (what changed
  in hardware/model understanding), never a silent re-bless.
- Recorded goldens are regression pins for our own emulator (content cross-checked
  vs FCEUX, including the Start-press transition: NT/PAL converge, SRAM differs only
  in transient press frames). Gate B evidence for the Rust *port*:
  `z2-core/tests/golden_boot.rs` reproduces the fb + observable columns for
  `boot_zero` / `start_file_select` / `name_registration` / `next_screen`
  (traced scenarios only — see STATUS Gates/Limitations for coverage bounds);
  `gameplay_entry` and `overworld_walk` remain z2-nes regression pins,
  superseded in the port by `next_screen`.
  Cross-check vs FCEUX (`tools/oracle/run_cross_check.sh`) validates SRAM/nametable/
  palette exactly and framebuffers to 99.7% (split line only); boot phase differs
  by 2 frames between emulators (comparator auto-aligns lag −4..+4), RAM stack page
  differs by power-on pattern, and sampler phase affects the `$FF` shadow byte.
