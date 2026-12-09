# Golden trace format (v1)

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

## Files

Goldens live in `crates/z2-nes/tests/goldens/*.txt`: `#` comment header
(script definition), then one line per frame —
`frame input_hex state_digest_hex framebuffer_digest_hex`.
Recorded scenarios: `boot_zero.txt` (180f, no input), `start_file_select.txt`
(360f, Start pulse frames 150–152 → file-select). Tests: `tests/golden_boot.rs`
(`cargo test -p z2-nes --test golden_boot`, requires local ROM).
Recorded with `cargo run -p z2-nes --example record_golden -- <out> <frames> <pulse_at|-1> [pulse_len]`.

## Rules

- Goldens stored in-tree must never contain ROM bytes — digests + input scripts only.
- Regenerating a golden requires a root-cause note in `docs/STATUS.md` (what changed
  in hardware/model understanding), never a silent re-bless.
- Recorded goldens are regression pins for our own emulator (content cross-checked
  vs FCEUX, including the Start-press transition: NT/PAL converge, SRAM differs only
  in transient press frames), not yet Gate B evidence for the Rust *port* — that
  begins when `z2-core` reproduces these digests (vertical-slice unit).
  Cross-check vs FCEUX (`tools/oracle/run_cross_check.sh`) validates SRAM/nametable/
  palette exactly and framebuffers to 99.7% (split line only); boot phase differs
  by 2 frames between emulators (comparator auto-aligns lag −4..+4), RAM stack page
  differs by power-on pattern, and sampler phase affects the `$FF` shadow byte.
