# STATUS — work ledger

Last updated: hand asm bank0 $8000-$BFFB; bank1 $8000-$BFFF; bank7 $C07B-$FFDF (auto-synced by `tools/sync_status.py`). ROM: `Zelda II - The Adventure of Link (USA).nes`,
SHA256 `ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c`.

## Gates

- **Gate A (asm):** `make -C asm check` — ca65 rebuild SHA256 == original. **PASSING**
  (hand ranges: bank0 $8000-$BFFB; bank1 $8000-$BFFF; bank7 $C07B-$FFDF; untouched regions `.incbin` the local ROM). Companion mechanical checker:
  `tools/check_asm_slice.py` (incbin arithmetic + listing-vs-ROM byte diff) —
  run it before Gate A on every asm slice.
- **Gate B (port):** per-frame observable/framebuffer digests vs reference traces
  (docs/GOLDEN.md v2). `z2-core` reproduces the recorded goldens frame-exactly:
  `boot_zero` (180f), `start_file_select` (360f), `name_registration`, and
  `next_screen` (2400f: spawn load + screen-39 transition + chained walk).
  Work-RAM/CPU internals are compared only where wired (see unit rows).
  **Oracle:** cross-checked vs FCEUX 2.6.5 (`tools/oracle/run_cross_check.sh`):
  steady frames in covered windows are SRAM/NT/PAL-exact; known residuals are
  the sprite-0 split line 143 (190px/frame), post-unpause rendering, and the
  f1447 transition phase lag (see Limitations). Mesen 2.1.1 `--testRunner`
  proved unreliable on this machine (crashes/hangs) — FCEUX is the oracle;
  OAM has no FCEUX Lua readback (skipped).

## Coverage

| Metric | Value | Evidence |
|---|---|---|
| ROM bytes round-tripping through asm rebuild | 262160 / 262160 (100%) | Gate A PASS |
| PRG decompiled to hand-written asm | 48995 / 131072 bytes (37.38%) | bank0 $8000-$BFFB; bank1 $8000-$BFFF; bank7 $C07B-$FFDF in `asm/zelda2.s`; Gate A PASS. Split (listing/source-classified): hand-decoded code ~23436B, tables/pattern data ~12724B, `$FF` padding ~12835B — padding/data inflate the headline %; track code separately |
| Reference-emulator boot (zero input) | reaches steady loop by ~frame 9, PC `$A73D/$A740`, 300 frames w/o illegal opcode | `cargo run -p z2-nes --example trace_boot` (PROVISIONAL: stub PPU timing) |
| Independent cross-check (FCEUX, 180f zero input) | SRAM/NT/PAL exact; FB 99.7% (split line 143 only); RAM = stack pattern + `$FF` phase + transients | `tools/oracle/run_cross_check.sh` |
| Automated tests | 98 passing (z2-core 60: 55 unit + 1 golden + 4 port goldens (`boot_zero`/`start_file_select`/`name_registration`/`next_screen`); z2-nes 38: 30 unit + 6 golden_boot + real_rom + synthetic_trace; z2-app 0) | `cargo test --workspace` |

<!-- BEGIN GENERATED COVERAGE (tools/sync_status.py) -->
| Bank | Code | Data | Padding | Incbin | State |
|---|---|---|---|---|---|
| PRG0 | 8789 | 1839 | 5756 | 0 | complete |
| PRG1 | 2830 | 7111 | 6441 | 0 | complete |
| PRG2 | 0 | 0 | 0 | 16384 | — |
| PRG3 | 0 | 0 | 0 | 16384 | — |
| PRG4 | 0 | 0 | 0 | 16384 | — |
| PRG5 | 0 | 0 | 0 | 16384 | — |
| PRG6 | 0 | 0 | 0 | 16384 | — |
| PRG7 | 11817 | 3774 | 638 | 155 | $C07B-$FFDF |
Overlap-debt regions marked `; DEBT:` in asm: 4
assets.rs scaffolding: 63175 lines, 28 statics (GAMEPLAY 58214L/2, SRAM 1621L/3, FS 1555L/11, NAME 1475L/8, TITLE 278L/3, OAM 20L/1)
<!-- END GENERATED COVERAGE -->


## Completed units

| Unit | State | Evidence |
|---|---|---|
| Repo/gitignore/AGENTS/workspace skeleton | done | commits on `main`; ROM ignored |
| ca65 toolchain (2.19, Ubuntu cc65 pkg extracted to gitignored `tools/cc65/`; `sudo apt install cc65` also works, Makefile prefers PATH) | done | Gate A PASS |
| FCEUX 2.6.5 oracle (apt debs extracted to gitignored `tools/fceux/` + libs; `sudo apt install fceux` also works) | done | `tools/oracle/run_cross_check.sh` |
| Gate A skeleton (header + 8 PRG banks + CHR via `.incbin`) | done | `make -C asm check` PASS |
| Asm: bank7 $FF70 reset block ($FF70-$FFDF) | done | Hand ca65 asm in asm/zelda2.s (reset wait loop + MMC1 serial helpers $FF9D/$FFB1/$FFC5/$FFC9/$FFCC); rebuilt ROM byte-identical (SHA256 == original); 112 PRG bytes replaced. Absolute jsr/jmp operands are literals (file-offset segments in cfg); labels only for relative branches. Next: NMI $C07B |
| Asm: bank7 $C07B NMI handler ($C07B-$C1B5) | done | Hand ca65 asm: php/bit $0100 re-entry guard (outward branches byte-encoded to $C060/$C077 tails), PPU ctrl/mask update, $4014 DMA, $FD82 attr upload, stream dispatch via $C03D[$0725] -> $D2EC, scroll latch, $0725 dec + $0301/$0302 stream reset, $C1C1/$D346/$C1CD calls, $074C-gated counters, RTI. 315 more PRG bytes; Gate A PASS. Absolute /bin/bash012 inc encoded (EE 12 00). Next: $C1B6 helper + $C1CD walk check, $C245, $D2EC engine |
| Asm: bank7 $C1B6-$DCC1 sequential units | done | Hand ca65 asm per-unit under Gate A (see git log 86aca19..938a55f): $C1B6/$C1CD, $C245/$C258, $C2CA/$C2E6/$C31E/$C34F/$C38D stubs, $C3B5, $C449 streams, $C4CB dispatcher, $C62F/$C722, $C755 interpreter, $C819/$C82B, $C89D pairs, $C941 cluster, $C9A5 spawn, $CA1B/$CA85, $CB32, $CC0F/$CCAF, $CD40/$CE77 boot copy, $CF21/$CFFC, $D0B8/$D120, $D19B integrators, $D2EC engine, $D346 joypad, $D382 dispatchers, $D39A/$D477 clusters, $D58F frame loop, $D625 spawn check, $D6DB type-13, $D78B type-15/16, $D91E type-0, $DA54 tails, $DC45 tables+$DC91 facing (contiguous $C07B-$DCC1) |
| Asm: bank7 $DDC0 tables + $DE20/$DE3D/$DE6C cluster ($DDC0-$DEBD) | done | Hand ca65 asm (254 bytes): $DDC0/$DDDC tables + $FF padding, $DDEC $0414-indexed $0756/$0755 add chain, $DE20 spawn-child transform, $DE3D release check ($EA32/$F27D/$1A gate), $DE6C clamp checks -> $DD3D. Gate A PASS |
| Asm: bank7 $DEBE wrappers + $DF01 unpack ($DEBE-$DF5D) | done | Hand ca65 asm (160 bytes): $DEBE/$DEC8/$DECE integrator wrappers, $DED4 slot+7 dual-integrate, $DEE7 stream-copy tail, $DF01 coordinate unpack ($75/$76 -> $0A/$77/$79/$7A/$7D/$7E), $DF3F divide-by-15, $DF4A/$DF56 store tails. Gate A PASS |
| Asm: bank7 $DF5E tables + $DF79 search + dispatch stubs ($DF5E-$E02C) | done | Hand ca65 asm (207 bytes): $DF5E/$DF62/$DF66 tables, $DF79 ($0E)-stream search via $83CF, $DFB9/$DFBD writeback paths, $DFD2/$DFD8/$DFEF/$DFF8/$E001/$E01B/$E024 bank-dispatch stubs. Gate A PASS |
| Asm: bank7 $E030 anim-timer cluster ($E030-$E19D) | done | Hand ca65 asm (366 bytes): $E030 $29-based timer loop via $E070, $E04E 34B table, $E079 stage-check chain ($8520/$8521/$8522/$851F/$851A/$851C/$851B/$851D $03 compares), $E0E6/$E0FC paths, $E12B $5F/$13 coordinate pair via $E1BE, $E16F/$E179 state clears + $B6 rescan. Gate A PASS |
| Asm: bank7 $E19E timer check + $E1B8 probe + $E1E6 clamp ($E19E-$E291) | done | Hand ca65 asm (244 bytes): $13/$29/$19 stage gate -> inc $0736, $E1B8 $EAE8/$850C probe loop with $E04E mask OR, $E1E6 $0480/$80 clamp vs $5D/$4B/$0429/$0424 mirrors, $E292 entry point. Gate A PASS |
| Asm: bank7 $E292 allocator + $E2F4 damage routine ($E292-$E369) | done | Hand ca65 asm (216 bytes): $E292 slot allocator ($041A scan -> $042E/$0433/$0438 mirror writes, overlapping $E2AE dmg table), $E2AF-$E2EE tables, $E2F4 damage resolution ($6DD5/$6DF9 gates, $E399 knockback, $E2AE dmg calc mirroring staging::e2ef_damage, $050C/$0518/$0400/$A7/$057D status writes). Gate A PASS |
| Asm: bank7 $E36A knockback tables + $E371/$E3B9/$E442 ($E36A-$E468) | done | Hand ca65 asm (255 bytes): $E36A knockback tables, $E371/$E399 $DC91-facing handlers (php/eor carry flip at $E3B9), $E3B9 collision dispatch ($E469/$E9D8/$E9F9, $0710/$D9 gates), $E413/$E431 handlers via $E42E,y table ($60/$F8/$08 head bytes), $E442 tail ($E975/$6D17 gates, $E30D, jmp $E3B1). Gate A PASS |
| Asm: bank7 $E469 box setup + $E490 scan + $E4D9 dispatch ($E469-$E555) | done | Hand ca65 asm (237 bytes): $E469 $87/$6D17 box setup ($06/$05/$07/$04), $E48A $B6/$040E scan loop ($8D,y gate, $E4BC box params -> $E694 -> $E38C), $E4D9 $A1/$0707 dispatch with carry-flip, $E942/$E975/$E9F9 probes, $A8 bit4 set/clear paths, $E538 $E771 + $049C/$057D/$70/$049D writes. Gate A PASS |
| Asm: bank7 $E556 dispatch + $E5BA box builder ($E556-$E66C) | done | Hand ca65 asm (279 bytes): $E556 $0710/$A1 dispatch ($E5F3 box, $E9D8/$E975 probes, $E2EF hit, $E556,y overlapping table -> $70), $E59C/$E5A3/$E5AA/$E5B1/$E5B7 tables + $E5BA builder, $E5F3 $91,x box, $E617 $C8/$C9 scan ($E4BC/$E9F9/$E6E8 loop, pla/pla, $80 cmp #$09 -> $057D/$E371). Gate A PASS |
| Asm: bank7 $E66D table + $E677 dispatcher ($E66D-$E770) | done | Hand ca65 asm (260 bytes): $E66D 10B table (also $E66C,y overlapping jmp tail), $E677 $0480/$6E41/$B6 gates -> $E9A2/$E942/$E9F9 probes, $E6AE $0B/$6DD5/$6DF9 paths ($E654 jmp, $05CA/$7D,y/$8D,y release), $E6F3 $80 bands ($057D), $E723 touch timer ($0777 index $E66C,y sbc -> $C2,x, $E371/$E880 exits), $E755 $AF band clears (outward branches to $E771 byte-encoded). Gate A PASS |
| Asm: bank7 $E771 pickup subroutine ($E771-$E86F) | done | Hand ca65 asm (255 bytes): $E771 $AF bmi/$3C tax + $C295 slot resolve, $E77D $AF&$7F bands (<8: $074B/$EB/$0785,y; =8: $0728/$07FB/$0793; 9-13: $E7F4 $E880 + $E7E6,y -> $0414,x; $0E/$0F: $0775,x counter/`$079D` bit3/$06FE,x; >=$10: $E80C spell flags $079C/$0798/$079A/$0700 + $05E2/$05E3/$070C XP path), all exits jmp $DD47/$E797. Gate A PASS |
| Asm: bank7 $E870 table + $E880/$E8D5/$E8E7 routines ($E870-$E8F9) | done | Hand ca65 asm (138 bytes): $E870 16B table, $E880 $6DD5/$6DF9 type resolve ($0414,x, $05DE,x counter to 6, ror $0414,x, $051B,x&7 (+7 if y=2) indexed $E870 -> $048E,x) + $E8BF tail ($0504,x=$25, $B6=2, $EF=4, sec), $E8D5 box ($E9A2 -> jmp $E6A1), $E8E7 facing flip ($60,x^3, $71,x negate+1). Gate A PASS |
| Asm: bank7 $E8FA tables + $E942 box builder ($E8FA-$E970) | done | Hand ca65 asm (119 bytes): $E8FA-$E941 72B tables (.byte data, read as $E8FA/$E8FB/$E8FC/$E8FD,y quartets), $E942 $6E1D,y<<2 index -> $CD/$2A,x + table adds -> $04/$06/$05/$07 box, $04+$06 carry -> $06=$04^$FF adjust. Gate A PASS |
| Asm: bank7 $E971 table + $E975/$E9A2/$E9D8 box builders ($E971-$EA31) | done | Hand ca65 asm (193 bytes): $E971 4B table, $E975 box ($CC+9/$29+$E971,y), $E99C table + $E9A2 box ($047E vs $CC pha/iny, $80 bands), $E9D4/$E9D6 tables + $E9D8 box ($9F/$17 indexed), $E9F9 $04,x-$00,x+$06,x overlap scan, $EA14 $30,x cmp #$90 gate -> slot+7 $EAE8/$850C. Gate A PASS |
| Asm: bank7 $EA32 routine + $EAA0 tables + $EAE8 ($EA32-$EB24) | done | Hand ca65 asm (243 bytes): $EA32 $6E41,y&$0F -> $09, $A7,x mask, $E1BE probes x3 ($15/$14/$70,x-sign $10-add pair) -> $044B/$DA/$DB/$DC/$DD/$D9 mirrors, $EAA0-$EAE7 72B tables (.byte data, $EAA0/$EAC0/$EAE0/$EAE4 indexed), $EAE8 ($4D,x+$EAA0,y -> $0E ptr, $3B,x page vs $EAE0/$EAE4, $29,x+$EAC0,y&$F0 -> $02, cpy #$D0 -> $40/bit-trick vs ($0E),y -> $03). Gate A PASS |
| Asm: bank7 $EB25 tables + $EBB8 OAM writer ($EB25-$EBEF) | done | Hand ca65 asm (203 bytes): $EB25-$EBB7 147B tables (.byte data, $F5-pattern pairs + $EBB0 8-entry table), $EBB8 ($C8&$06 gate -> $EBEF rts, $12&$38>>3 index $EBB0,y +$08 -> $0208, $CC+$0C -> $020B, $12&$04>>1+$68 -> $0209, $050C>>1&3 -> $020A). Gate A PASS |
| Asm: bank7 $EBF0 sprite updater ($EBF0-$ED77) | done | Hand ca65 asm (392 bytes): $EBF0 $048D gate -> $F27D bank switch, $29,x/$0479/$80,x box ($00/$0480,x, $13 -> $EBB8 tail, $0752/$29/$70/$12 -> $EBB0,y adjust), $EC40 $EB97,x type dispatch ($C8/$0752/$070E/$ED7A calls), $EC6B $0209,y $F5 sweep, $EC96 $9F,x type 5/7/8 paths ($0219/$0218/$021B writes, $EBAB,x/$EBAD,y tables), $ED02 $80 cmp #$09/$0C paths ($ECEA, $EE7F/$EE80,y + $F0FC,y OAM $0220-$0227 writes), $ED67 $0218/$021B -> $0480/$047E tail jmp $ED02. Gate A PASS |
| Asm: bank7 $ED78 tail + $ED7A OAM builder ($ED78-$EE50) | done | Hand ca65 asm (217 bytes): $ED78 $F8/$08 table tail ($ED77,x indexed), $ED7A sty/stx save, $EB25/$EB26/$EB27,x -> $0201/$0205/$0209,y, $C8/$CC/$9F/$80,x setup, $80==4 path ($ED77,x + $F2D3 >>3/dec $D9 -> $0B), $9F lsr flip path (asl $0B, swapped $0209/$0201, $02+8, $01=$40), $050C/$0752/$B5 attribute byte -> $0202/$0206/$020A/$020E,y + $00 tiles, $0B bit loop ($F8 cull, lsr $0A) -> $0203/$0207/$020B,y, inx3/$0C return. Gate A PASS |
| Asm: bank7 $EE51 tables + $EEB2 sprite head ($EE51-$EF10) | done | Hand ca65 asm (192 bytes): $EE51-$EEB1 97B tables (.byte data incl. $EEAD,x OAM offsets), $EEB2 cpy #$18 gate (tya -> $040E,x, $91,x+15/$EF11 probe with pha restore), $EEC7 main ($6E1D,y pha, $2A,x/$CD/$02/$12-bit -> $00-$03, $0504,x>>3 $EEAD,x -> $F216 + $EF08, pla sign -> dex dex second $F216), $EF08 $01FE,y|$40 tail. Gate A PASS |
| Asm: bank7 $EF11 builder dispatch + tails ($EF11-$F026) | done | Hand ca65 asm (278 bytes): $EF11 $040E,x dec, $2A,x/$CD/$60,x -> $00-$03, $6DD5,y rol pair/$6E65/$6E66,y<<1 ptr -> jmp ($000E), $EF4C tail ($F216 x2, $0200/$01F4/$01F7/$0203 writes, $C9&$02 tile $AC/$F5), $EF90 tail ($81,x/$26, $AF/$12 -> $01FB/$01FF/$01FE,x), $EFC4 tail jmp $EF03, $EFD2 $AF band -> jmp $F0C6, $EFE9 table + $EFF2 ($71,x sign/$12&$10 -> $F216, $0207,y-$EFE9,x adjust). Gate A PASS |
| Asm: bank7 $F027 builder tails ($F027-$F10B) | done | Hand ca65 asm (229 bytes): $F027 ($03/$AF ora #$80, inc $00 x2 on bmi, $12>>3&1 -> $02, jsr $F0C6; $C9&$0C/$AF/$2A,x-$05DD gates, /3 loop -> $00, $0208-$0213 tile writes $BE/$01), $F0A8 ($00 cmp #$B5 -> $03|$0753, lda #$12 dead-branch -> $05, $12&$08>>2+$05 tax -> $F0C6 $F216), $F0CC ($F1F4 variant), $F0E0 ($C9&$08 gate, $12&$38>>3 $EBB0,x -> $0200/$0203/$0202/$0201,y). Gate A PASS |
| Asm: bank7 $F10C table + $F113/$F13C/$F17E tails ($F10C-$F1B4) | done | Hand ca65 asm (169 bytes): $F10C 6B table, $F113 ($AF&$7F tax/pha, $F0FC,x -> $03 if >=$10, (a<<1)+$2E -> $F0C6, $01FD,y cmp #$F5 -> $01FC,y, jmp $EF08), $F13C ($C9&$08 gate, dec $00 chain -> $0200/$0204/$0208,y, $76/$74/$01 tiles), $F17E ($A1 cmp #$0A/$AF gates, $03|$80, $81,x asl -> $F0BB/$F0C6, $F1AD $F216->$F0C6). Gate A PASS |
| Asm: bank7 $F1B5 attr helper + $F1F4 builder ($F1B5-$F26B) | done | Hand ca65 asm (183 bytes): $F1B5 ora $03/$040E,x attr mask -> $0202/$0206,y, $F1D7 $C9-bit cull loop ($F8), $F1F4 dual-table tile builder ($6ED4/$6ED5 then $EE51/$EE52 by $02 lsr sign, $40/$00 attr via $F1B5, $C9&$F0 gate -> $0200/$0204/$0203/$0207,y + $F1D7 call, $00+$10/y+$08 tail). Gate A PASS |
| Asm: bank7 $F26C tables + $F27D/$F2D3 routines ($F26C-$F2FF) | done | Hand ca65 asm (148 bytes): $F26C/$F270/$F274 overlapping tables (.byte data), $F27D ($4D,x+$F274,y 16-bit vs $072C/$072A loop -> $F270,y bits into $C8,y, $29,x+$10/$19,x cmp #$01 -> $F0 or into $C8,y, $4D,x-$072C -> $CC,y), $F2D3 ($02 bit accumulator over 8 probes via $F26C,y). Gate A PASS |
| Asm: bank7 $F300 sprite data slice 1 ($F300-$F3FF) | done | Hand ca65 asm (256 bytes): $F300-$F3FF sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact vs original). Data region continues past $F400 (scanned to $FD50+, repeating/patterned tile data). Gate A PASS |
| Asm: bank7 $F400 sprite data slice 2 ($F400-$F4FF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $F500. Gate A PASS |
| Asm: bank7 $F500 sprite data slice 3 ($F500-$F5FF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $F600. Gate A PASS |
| Asm: bank7 $F600 sprite data slice 4 ($F600-$F6FF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $F700. Gate A PASS |
| Asm: bank7 $F700 sprite data slice 5 ($F700-$F7FF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $F800. Gate A PASS |
| Asm: bank7 $F800 sprite data slice 6 ($F800-$F8FF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $F900. Gate A PASS |
| Asm: bank7 $F900 sprite data slice 7 ($F900-$F9FF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $FA00 (repeating frame data scanned). Gate A PASS |
| Asm: bank7 $FA00 sprite data slice 8 ($FA00-$FAFF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $FB00 (repeating frames). Gate A PASS |
| Asm: bank7 $FB00 sprite data slice 9 ($FB00-$FBFF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). Region continues past $FC00 (repeating frames). Gate A PASS |
| Asm: bank7 $FC00 sprite data slice 10 ($FC00-$FCFF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). 624 bytes remain to $FF70 reset block. Gate A PASS |
| Asm: bank7 $FD00 sprite data slice 11 ($FD00-$FDFF) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, Gate A verifies byte-exact). 368 bytes remain to $FF70 reset block. Gate A PASS |
| Asm: bank7 $FE00 final tail ($FE00-$FF6F) — bank7 COMPLETE | done | Hand ca65 asm (368 bytes): $FE00-$FE86 data (.byte rows incl. $FE82,x 5-byte table), $FE87 ($07B0 timer -> $FE82,x copy to $0302,x reversed, $04 mask -> $0305=$FF; else inc $0738), $FF padding, $FED0 ($FFC9 bank switch loop x13: $0464,x ptr build via $8500/$8501,y, $0740/$01/$05/$03 rotate-shift variants -> $03A7/$03A8,x + $0471,y|$03 accumulation, jmp $FFC5), $FF padding to $FF70. Bank7 PRG incbin tail removed. Gate A PASS |
| Asm: bank0 $8000 data + $80E5 routine ($8000-$813F) | done | Hand ca65 asm (320 bytes): $8000-$80E4 data (.byte rows generated from ROM dump, incl. $80D5,x 16B table), $80E5 ($0707|$0561|$0706 gate -> rts, $80D5,x copy loop $0250,x, $12&$04 -> $41 tiles, $58/$A0-$072C chain with $072A borrow -> $F8 culls at $0250-$025F). Gate A PASS |
| Asm: bank0 $8140 routines ($8140-$8228) | done | Hand ca65 asm (233 bytes): $8140 stage set ($0725=5/inc $073D), $8149 ($BF9D/$BFB1/$E01B calls, $FC/$81, $74-$08/$73-$0B -> $76/$75, $DF01/$DF3F unpack -> $FC/$FD/$0747, zero clears, $71=$17/$0725=$0A/inc counters), $81AC table overlap, $81B1 ($8222/$81F6/$8728 probes, $0201/$0202/$0205/$0206 tiles via $81AE,y), $81F6 ($07A9-indexed $81AC,y add), $8206 sei/inc $80 chain ($8204,y compare), $8222 $12&$0F gate. Gate A PASS |
| Asm: bank0 $8229 tables + $8284 tile spawn ($8229-$8331) | done | Hand ca65 asm (265 bytes): $8229-$8283 overlapping tables (.byte rows generated from ROM dump; $8229/$8231/$8238/$823F/$8246/$824D/$8265 indexed bases), $8284 ($0706/$73/$26/$0516 gates -> $DFEF probe, $8231,y match loop), $82B0 setup ($823F,y -> $0516, $051C&3, $8238,y<<2|3, $824D,y scan -> $08), $82ED free-slot scan + spawn writes ($8229,y nibbles -> $2A,x/$4E,x, $8246,y -> $050E,x, $8265,y -> $82,x). Gate A PASS |
| Asm: bank0 $8332 slot updater ($8332-$841A) | done | Hand ca65 asm (233 bytes): $8336 slot loop ($050E,x/$82,x gates -> jmp $840B), $8342 position integrate ($056D/$0575 vel, $0280-$0287 OAM writes), tile select ($8281,x/$8275,x/$8276,x, $12&$08, $42 override), hit window ($64-$76/$7A-$86, $870F probe, $0563 gates -> $0748/$0759/$075A + jmp $85D5), $83FD cull ($F8) / $8412 dex loop. Gate A PASS |
| Asm: bank0 $841B velocity logic + $84BF ($841B-$8527) | done | Hand ca65 asm (269 bytes): $841B clear-velocity loop gate ($12&$0F -> jmp $8332), $8435/$8464 chase velocity ($82<3, $12>=$40, $70/$0203 windows -> $056D/$0575 = $01/$FF), $8488 $051B sign/bit2 split, $84AD-$84BE tables (18B, $84AD/$84B6 indexed), $84BF ($0562-indexed $73/$74 offset via $8A0D, $0568/$0567/$DFF8 path, $F5 $80/$40 spell gates -> $ED/$EC + $E024/$DFD2). Gate A PASS |
| Asm: bank0 $8528 tables + $8558 encounter ($8528-$8600) | done | Hand ca65 asm (217 bytes): $8528-$8557 tables (.byte rows generated from ROM dump; $8528/$852A/$8553/$8555 indexed), $8558 (clear $07AC/$07AD, inc $0729, $8284/$841B/$8726 probes, $7D -> jmp $86AF; $70==0 -> jmp $8601), $857D ($8A07, $6A00/$6A3F,x scan vs $73/$74, $29 special-case), $85A9 ($8528/$852A,x pair scan -> $C0/$81/$0729/$0736 encounter setup, $8553/$8555,y fallback -> $07AD). Outward branches to $8601 byte-encoded. Gate A PASS |
| Asm: bank0 $8601 directional probe ($8601-$8725) | done | Hand ca65 asm (293 bytes): $8601 $F7&$0F direction dispatch (4 probes via $870F: $74+1/$74-1/$73+1/$73-1 with $0562=1/2/4/8, $DF01 unpack tails -> $86AF), $86AF ($0563==7/$12 gate, dec $7D/inc $26, $FD/$FC-$7F scroll adjust with $F0/$FF wraps + $0747 flip, jmp $88B3/$88C7), $870F ($8A07/$0D/$0788/$0B compare -> clc/$70=0 carry exits). Gate A PASS |
| Asm: bank0 $8726 OAM init ($8726-$87A2) | done | Hand ca65 asm (125 bytes): $84/$6D/$F5/$40 tile base writes $0200-$0207, $0562 cmp #$04 split (lsr/ror attr -> $0202, $77/$7B tile via $7D&$08, $40 variant), $877C 15-entry $0208-$020B,y fill loop ($00+$10 steps, $FF/$F8/$01). Gate A PASS |
| Asm: bank0 $87A3 tables + $87F3 routine ($87A3-$88B2) | done | Hand ca65 asm (272 bytes): $87A3-$87F2 tables (.byte rows generated from ROM dump), $87F3 ($0E/$0F=$007C ptr build loop x$4B via $8C30 -> $6000,x SRAM writes), $882C ($76/$75 -> $88B3/$D2EC uploads, $7E==6/$71 countdown loop with $DF3F/$C1B6 tile advance), tail clears ($82,y=0, $26, $0516=8, $8A07, $07AA/$07AD gates -> $EB=2/$EA=0/$EE, $0736=$04/$18). Gate A PASS |
| Asm: bank0 $88B3 data + $88E8 routines ($88B3-$8A06) | done | Hand ca65 asm (340 bytes): $88B3-$88E7 overlapping code/data (.byte rows generated from ROM dump; decodes as illegal opcodes from $88B9), $88E8 ($0562 lsr probe, $04D0,x fill loop, $85-$0A scan via $8C48/$E001 -> $04D0,x), $894B ($0302/$0303 build, $04D0,x/$87A3,x stream loop -> $0305,y, $18-count exit -> $7E/$7C adjust rts), $89C8 ($0E/$0F+$40 advance, $03/$C0 checks -> jmp $895E / $0304 exit writes). Gate A PASS |
| Asm: bank0 $8A07 routines ($8A07-$8B39) | done | Hand ca65 asm (307 bytes): $8A07 ($DFEF -> $0563), $8A18 table overlap + $8A1A ($0562&4/$77 gates -> $8A4B copy + $8A18,y adjust -> jmp $8BFE), $8A4B ($0470,y copy), $8A57 ($76&$0F row copy), $8A79 (stream build via $87E3,x + $8BEF-$8BF5 helpers, rol-pack $0305,x), $8B02 ($76 parity adjust, $04D0,x copy -> $88E8, $8B2C,y table adjust). Gate A PASS |
| Asm: bank0 $8B3A build loop ($8B3A-$8C47) | done | Hand ca65 asm (270 bytes): $8B3A ($0B-count loop via $8B76 per row, $77&$0F==$0E double-step, $DF3F tile advance), $8B6E long variant ($18 count), $8BA8 ($04D0/$04E8,y stream via $87E3,x + shift-pack helpers $8BEF-$8BF5, $76 lsr nibble-swap variant), $8BFE ($048B,x=$0C fill, $0477,x=$0B/$0C by $0706, $8C48/$E001 scan loop -> $0480,x). Absolute LDY $0072 byte-encoded. Gate A PASS |
| Asm: bank0 $8C48 routines ($8C48-$8D7A) | done | Hand ca65 asm (307 bytes): $8C48 ($6000,y ptr -> $0E/$0F), $8C57 ($0302-$0304 header, $00+$10 row loop via $8A57/$87A3,x stream -> $0305,y, $FF/$0325 + $20 advance exits), $8CDD (asl $21C5 overlap table -> $0200,y, $0300/$0400,y zero fills, $6989-$69BA,y field copies -> $0732-$0746/$072C/$0721, $99D4, $051A/$0727, nop-pad -> jmp $C72D). Absolute LDA $007E / STA $00FD byte-encoded. Gate A PASS |
| Asm: bank0 $8D7B tables + $8DC3 routine ($8D7B-$8E9B) | done | Hand ca65 asm (289 bytes): $8D7B-$8DC2 data/bit tables (.byte rows generated from ROM dump; $8D7A/$8DBB indexed), $8DC3 ($074C/$0524/$DE gates, $0749 counter vs $077B,y/$0778 table -> $0773 adjust, $8DBB,y bit accumulation -> $076F/$074A/$074F/$074B/$EC), $8E1F ($9235 + $8DBB,y bit loop via $8E44), $8E44 (tya/$D385, $588E/$8E5D stores, .byte $73), $8E5D ($076F&$FB, $070D+$30 clamp), $8E73 ($0707/$0561 gates -> jmp $8ED8/$91AF, $69DE/$070F writes). Gate A PASS |
| Asm: bank0 $8E9C data + $8ED8 routine ($8E9C-$8F57) | done | Hand ca65 asm (188 bytes): $8E9C-$8ED7 data (.byte rows generated from ROM dump; $8ED2/$8ED3 ptr pairs, $8EBA table), $8ED8 ($0763 cmp #$10/$0F gates -> $DE=0 rts / jsr $8F84), $8EEB ($049F/$EC setup, $60BD=$54, $12&$0F gate -> $8F57 rts), $8F0F loop ($8ED2,y ptrs -> $8F58, $01-$20 advance, $0763 countdown), $8F3E $8EBA,x copy to $0363,x + $FF terminator. Gate A PASS |
| Asm: bank0 $8F58 routines ($8F58-$9039) | done | Hand ca65 asm (226 bytes): $8F58 ($0363,x header + ($02),y 10-byte copy), $8F7A-$8F83 tables + $8F84 fragment ($0E/$0F/$02 setup, $DF56 compare loop vs $8F7A/$8F7F,x), $8FAA-$8FB7 tables ($8FB2/$8FB3/$8FB4 indexed), $8FB8 (and-mask entry, $2A/$CC/$CD/$80/$81/$A0/$91 setup, $EC02 double-call, $0012 absolute gate, $8FAA,x copy -> $0302,x, $0484 cycle -> $0306/$0307/$0308, $29 cmp #$E8 -> $0736 stage). Gate A PASS |
| Asm: bank0 $903A data + $9045 routines ($903A-$918D) | done | Hand ca65 asm (340 bytes): $903A-$9044 data (.byte row), $9045 (php/cld setup, $87,x clear loop, $075C/$0701 spawn-id via $9045,y table / $05D3/$05CC, $90ED/$E030 probes, $070E/$0736 stage writes), $90ED ($0759/$0757/$0758 gates, $C2A6 check -> $3D/$4F/$2B setup, $912F $0759 variant), $9150 (asl/rol $3C unpack -> $4E/$A1, $914E,y table -> $2A/$29). Mid-instruction bpl $9110 byte-encoded. Gate A PASS |
| Asm: bank0 $918E routines ($918E-$92A8) | done | Hand ca65 asm (283 bytes): $918E (abs $0014 store byte-encoded, $29 cmp #$D0 -> inc $0494, jsr $93AC -> jmp $EBF0), $91A4 ($29 cmp #$20 -> $13=8), $91AF ($076F&$BF loop: $B6,x/$6DF9 gates -> $F27D child spawn clears $71/$057E/$0504/$C2, $A1=4), $91E3 ($076F&$7F, dead lda #$0A beq-skip, $87,x clear loop via $F27D/$E726), $9236 ($0751->$69CC, $074B asl gate), $9245 ($0301 count< $19 spawn writes via $69CE/$69D4/$69DA/$69C8,y tables). Gate A PASS |
| Asm: bank0 $92A9 tables + $92BF routine ($92A9-$9340) | done | Hand ca65 asm (152 bytes): $92A9-$92BE tables (.byte rows; $92AA/$92B4 indexed), $92BF (stx $0014 byte-encoded, $070E countdown vs #$38 -> $0752/$80 + jmp $EBF0 / inc $075B + jmp $E187), $92E9 ($DE/$0752/$0753 gates, abs LDA $0013 byte-encoded -> beq $9341 byte-encoded, $F7 nibble dispatch via $92AA/$92B4,y -> $70/$057D, $E070/$9610/$D20A tail). Gate A PASS |
| Asm: bank0 $9341 routines ($9341-$949D) | done | Hand ca65 asm (349 bytes): $9341 ($049C/$07FB/$29 counter -> $80/$9F), $936B ($050C/$0503 dispatch via $94C5/$93A3/$93BC/$9483 -> $E070 tail), $93A3/$93BC ($93B1/$93B3/$93B5/$93B7 tables, $70 adjust loops -> $942B), $942B ($9610/$0742/$0479/$AE gates -> $93B7,y -> $0501), $9470 tables + $9483 ($0400/$0495/$050A gates, $947B,y -> $80; outward beqs to $94C2/$949E byte-encoded). Gate A PASS |
| Asm: bank0 $949E routines ($949E-$959B) | done | Hand ca65 asm (254 bytes): $949E ($9481,x/$9478,y table advance -> $960B exit), $94B6 setup, $94C5 ($0754 gate, $A7&$04/$0479 state machine, $057D/$0497/$0400 clears, $70+$13 direction select via $9470/$9474,y -> $057D/$03E6, $960B/$D19B integrator tail with $0796/$17 -> $80). Gate A PASS |
| Asm: bank0 $959C routine ($959C-$960F) | done | Hand ca65 asm (116 bytes): $F7&$87/$0400==4/$0479 gates -> $70 clear, $F7&$0C -> $0743 + $04 bit -> abs STY $0017 (byte-encoded), $F7&$03 -> $0742/$9F, $F5&$C0 -> $0741 + $40-bit path ($044A, $0479/$0502/$70 gates, $0400==4 jsr $960B fragment, $050A=6/$0495), $960B fragment ($ED=$20), $960F rts. Gate A PASS |
| Asm: bank0 $9610 routine + $962E data ($9610-$9677) | done | Hand ca65 asm (104 bytes): $9610 ($0752/$12 lsr&$03/$70 gates -> $EE=$20, $D1CE -> $14, shared rts), $962E-$9677 interleaved code/data (.byte rows generated from ROM dump; decodes as illegal opcodes, kept as data pending entry analysis). Gate A PASS |
| Asm: bank0 $9678 fragment data ($9678-$971E) | done | Hand ca65 asm (167 bytes): .byte rows generated from ROM dump (fragment decodes unreliably in da65 with mid-instruction entries at $9689/$96F9; kept as data pending entry analysis, ends with jmp $97BB bytes). Gate A PASS |
| Asm: bank0 $971F routines ($971F-$97F0) | done | Hand ca65 asm (210 bytes): $971F outward bmi/bvc byte-encoded into prior data block, $9723 ($074F&$BF, $9641,x copy loop, $A5A4 pair calls -> $0311-$0318,y writes, $0784/$0774 fill loops $C8/$C7 -> jmp $970E), $97B9 (sed/.byte $02, ($00),y pointer-pair writes via $9689/$968B,x tables). Gate A PASS |
| Asm: bank0 $97F1 routines ($97F1-$9907) | done | Hand ca65 asm (279 bytes): $97F1 slot scan ($0400/$0495/$050A gates -> $981B spawn writes via $9815/$9818 tables, abs LDY $0017 byte-encoded), $9845 entry fragment + $9847 ($076F/$0784/$0774 probe via $97FA, $9817,y -> $36,x, $EF|$08), $9888 loop ($9845,x table -> $9D,x, $05CA counter vs #$F2, $D1CE/$F27D update, bmi $9908 byte-encoded), $98C0 OAM writes ($0200-$0203,y via $12 bits), $9901 ($ED|$40). Gate A PASS |
| Asm: bank0 $9908 routines ($9908-$99E5) | done | Hand ca65 asm (222 bytes): $9908 ($98A6/$D55E calls, $0200/$0203,y writes, inc $8D,x x2), $9925 ($D1/$0728 gates, abs LDA $0014 byte-encoded, $69C1/$69C4,y compare -> $99D4 tail with $CC+$20/-$20 checks), $9977 ($00/$0721 scroll adjust via $071F/$0720, $9A30 calls, $072C/$072A/$0746 updates). Gate A PASS |
| Asm: bank0 $99E6 routines ($99E6-$9A76) | done | Hand ca65 asm (145 bytes): $99E6 ($0740/$0721 scroll step vs #$20 -> $99E5 rts / $99FC merge, dec $0740 wrap clear $0471,x), $9A18 ($D385 + raw-byte/jump-table fragment .byte $13,$9B/$30,$9A bmi byte-encoded, clv/txs pairs), $9A30 ($0720 lsr direction counters $0734/$0732 inc/dec loops vs $071B). Gate A PASS |
| Asm: bank0 $9A77 routines ($9A77-$9B59) | done | Hand ca65 asm (227 bytes): $9A77 ($0720 lsr select -> $9AA8 ptr pair -> $0464,x stream copy), $9AA0/$9AA4 tables + $9AA8 selector, $9AB6 ($AD24/$2907/ora ($A8,x), $0734/$0732 parity -> $071D/$071E, $FED0 call -> $03A4-$03A6,y writes), $9B0E tail, $9B12 ($072C nibble -> $01 anchor, $0785,y loop -> $0204-$0207,x writes). Gate A PASS |
| Asm: bank0 $9B5A pattern data slice ($9B5A-$9C59) | done | Hand ca65 asm (256 bytes): sprite pattern data (.byte rows generated from ROM dump, repeating CB/CC/CF/F4 patterns; code resumes ~$9D4F). Gate A PASS |
| Asm: bank0 $9C5A pattern data slice 2 ($9C5A-$9D4E) | done | Hand ca65 asm (245 bytes): sprite pattern data (.byte rows generated from ROM dump, repeating CC/CF/F4 patterns; code resumes $9D4F sei). Gate A PASS |
| Asm: bank0 $9D4F routine ($9D4F-$9DCC) | done | Hand ca65 asm (126 bytes): sei/lda $BB78/sei delay loops (y=$50/$10), $2002 vblank waits, $FF|$0746 -> $2000/$2005 PPU writes, $0524/$D385 call + $9D7B-$9D90 data (.byte rows), $9D91 ($0524 gate -> byte-encoded bne $9DCD, $0744&$10 vs $F7&$10 -> inc $0524 + repeat wait/write tail). Gate A PASS |
| Asm: bank0 $9DCD routine + $9E1F data ($9DCD-$9E81) | done | Hand ca65 asm (181 bytes): $9DCD ($9DB0 call, $0524 cmp #$05/#$07 -> $9B19, .byte data $9DE3-$9DF4, $0744&$0C/$F7&$0C bit/cmp gates with corrected branch targets $9E16/$9E1D -> sty $0487 sec / clc rts exits), $9E1F-$9E81 pattern data (.byte rows generated from ROM dump). Gate A PASS |
| Asm: bank0 $9E82 routines ($9E82-$9FBC) | done | Hand ca65 asm (315 bytes): $9E82 ($074E counter loop vs $9670/$9658 tables, $A0CE probe), $9ECA ($9E1F,x stream copy, $072C/$072A/$01 coordinate writes -> $0302-$0312), $9F34 ($074E cycle, $F7/$0744 gates with outward beq $9FBD byte-encoded, $CB18 call, $0777,x adjust via $9670/$9658,y), $9F87 ($A08B call, $9D4E/$9D4F,y ptr fill loops). Gate A PASS |
| Asm: bank0 $9FBD routines ($9FBD-$A0F0) | done | Hand ca65 asm (308 bytes): $9FBD ($A088 call -> jmp $9FB9 inc $0524 loop), $9FC3 ($0700 inc/dec -> $9F87), $9FC9 ($9E26/$9E27/$9E2C/$9E2D,y ptr pairs, $9670/$9658,y subtracts -> $074E + ($00),y/$02),y copy loops via $9D32/$9D40/$9E61/$9E49/$9E31,x, $9D4E/$9D4F,y fill loops), $A056/$A088/$A0CE ($0770/$0771 min-tracking loops over $9670/$9658,y with $02-$04 flags). Gate A PASS |
| Asm: bank0 $A0F1 routines ($A0F1-$A26A) | done | Hand ca65 asm (378 bytes): $A0F1 (dec $0487/$07FB cmp #$10 -> $A325, $0301/$0525 gates via $A647/$A35F), $A144 ($074A/$0362 clears, $0793/$0794/$0700/$0778 -> $7881/$788F/$7803 writes, $A5A4 loop -> $7818-$781A,x), $A19B ($A256/$D24C/$D03D init sequence, $CB18 loop), $A1DD ($F8 cmp #$88, $077B,y ora scan, $9DF6 probe, $0749 scan loop, $0302-$0305,y writes). Gate A PASS |
| Asm: bank0 $A26B routines ($A26B-$A328) | done | Hand ca65 asm (190 bytes): $A26B ($072C+$78 ptr via $9AA8, $00/$01/$02 nested loops via $A2D4 tile pack -> $0526,x, $0E/$0F+$D0 advance), $A2F5/$A2FB entries ($A647/$A5E3 -> $A301 $A35F call, inc $0525 cmp #$0A -> $A325), $A31B ($EA=1 / $0566=$88 variants -> $A325; $A31C $074F/$EE setup fallthrough), $A325 inc $0524 tail. Gate A PASS |
| Asm: bank0 $A329 routines ($A329-$A3DE) | done | Hand ca65 asm (182 bytes): $A329 (dec $0566 cmp #$FF -> $A325 tail), $A336 clears, $A345 copy loops ($9C1A/$9D1A,y -> $7800/$7900,y), $A35F ($A546/$A3B3/$A558/$A56B chain, $05/$06/$04 select logic -> $0526,x via $A589), $A3B3 ($01+$78 php-split -> $03/$0363,y, inc $0525 -> $02), $A3D7 dec/bpl/jmp $A267 tail. Gate A PASS |
| Asm: bank0 $A3DF routines ($A3DF-$A545) | done | Hand ca65 asm (359 bytes): $A3DF ($9AA8 ptr, $055A,x stream copy, $DFDB/$C24F pair loops), $A44C ($A3B3/$A558/$A56B chain, $06 selects via $072C/$04, $0526,x via $A589 -> jmp $A3A5), $A49F ($0362 loop, $072C/$072A coord math, $0525<<5 rol pack -> $0363-$0365,y writes, $053E,x copy loops). Gate A PASS |
| Asm: bank0 $A546 routines ($A546-$A642) | done | Hand ca65 asm (253 bytes): $A546 ($A49F call, $072A/$072C -> $00/$01), $A558 ($0364/$0365,y writes), $A56B ($072C+$78 & $F0/$E0 vs $07), $A57E ptr add, $A589 ($0366,y + $20 advance), $A5A4 (div/mod loops $E8/$64/$0A -> $00/$01), $A5E3 ($0525 ptr pairs $9B5A/$9B6E,y -> $053E/$054C,y copies, $077B scan -> $054D=$FA). Gate A PASS |
| Asm: bank0 $A643 routines ($A643-$A6B9) | done | Hand ca65 asm (119 bytes): $A643 table (02 05 07 01), $A647 ($0525<<1 ptr pairs $9B82/$9B96,y -> $053E/$054C,y copies, $074E/$0525 match -> $0552/$0544 exits), $A688 table (04 06 09) + $A68B ($074E==3 variant $20, else $0525 swap via $A647/$A35F -> $0487=$60/$074F|$C0 -> jmp $A325). Gate A PASS |
| Asm: bank0 $A6BA tables + $A6D4 routines ($A6BA-$A7A0) | done | Hand ca65 asm (231 bytes): $A6BA-$A6D1 tables (.byte rows; $A6BA-$A6BD indexed), $A6D2 loop head (ldx #$04/stx $10/jsr $A6DD), $A6DD ($041A,x state machine: $12/$20/$30 compares -> $0433/$0438 ptr + $42 store, or $A6BA,y table writes -> $0366-$036D,x via $041F/$0429/$0424 coords). Gate A PASS |
| Asm: bank0 $A7A1 routine ($A7A1-$A829) | done | Hand ca65 asm (137 bytes): $A7A1-$A7AA data (.byte row), $A7AB (y=$F0 nop delay, $2002 vblank waits, $FF|$0746 -> $2000/$2005 writes, abs INC/LDA $0012 byte-encoded &7 gate), $A7D9 ($A7A1,y copy -> $0302,y, $0303-$0762 adjust, $0762&$0F==0 fill loops via ($00),y -> $0524/$0796). Gate A PASS |
| Asm: bank0 $A82A routines ($A82A-$A89D) | done | Hand ca65 asm (116 bytes): $A82A ($073D/$D385 call + $A830-$A859 data .byte rows), $A85A ($D24C call, $0725=6/inc $073D tail), $A866 table byte + $A867 ($BFB1 call, $2000/$2006/$2007 PPU fill loops via $A866,x, inc $0736 tail; loop label at sta $2007 corrected via SHA diff). Gate A PASS |
| Asm: bank0 $A89E padding + $A980 data ($A89E-$AA07) | done | Hand ca65 asm (362 bytes): $FF padding run $A89E-$A97F (226B) + pattern/table data $A980-$AA07 (136B), .byte rows generated from ROM dump. Code resumes $AA08. Gate A PASS |
| Asm: bank0 $AA08 routine + $AA40 FF slice ($AA08-$AB3F) | done | Hand ca65 asm (312 bytes): $AA08 (flag clears $0738-$0701 via sta chain, $CB18 loop x2, $A057 call, $A97F,y copy -> $6957,y), $AA40-$AB3F $FF padding slice (.byte rows). FF run continues to $BF6F (5424B total, code at $BF70). Gate A PASS |
| Asm: bank0 $AB40 FF padding slice 2 ($AB40-$AC3F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows generated; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $AC40 FF padding slice 3 ($AC40-$AD3F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $AD40 FF padding slice 4 ($AD40-$AE3F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $AE40 FF padding slice 5 ($AE40-$AF3F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $AF40 FF padding slice 6 ($AF40-$B03F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B040 FF padding slice 7 ($B040-$B13F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B140 FF padding slice 8 ($B140-$B23F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B240 FF padding slice 9 ($B240-$B33F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B340 FF padding slice 10 ($B340-$B43F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B440 FF padding slice 11 ($B440-$B53F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B540 FF padding slice 12 ($B540-$B63F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B640 FF padding slice 13 ($B640-$B73F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B740 FF padding slice 14 ($B740-$B83F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B840 FF padding slice 15 ($B840-$B93F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $B940 FF padding slice 16 ($B940-$BA3F) | done | Hand ca65 asm (256 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS |
| Asm: bank0 $BA40 FF padding slice 17 ($BA40-$BC3F) | done | Hand ca65 asm (512 bytes): $FF padding (.byte rows; larger 512B slices per resync plan, run continues to $BF6F). Gate A PASS + checker PASS |
| Asm: bank0 $BC40 FF padding slice 18 ($BC40-$BE3F) | done | Hand ca65 asm (512 bytes): $FF padding (.byte rows; run continues to $BF6F). Gate A PASS + checker PASS |
| Asm: bank0 $BE40 FF padding final slice ($BE40-$BF6F) | done | Hand ca65 asm (304 bytes): $FF padding completes run $AA40-$BF6F (5424B total). Code resumes $BF70. Gate A PASS + checker PASS |
| Asm: bank0 $BF70 reset tail ($BF70-$BFFF) — bank0 COMPLETE | done | Hand ca65 asm (144 bytes): sei/cld, $2000=0, double-vblank wait, TXS, MMC1 soft-reset (X=0 to $8000-$E000), ctrl=$0F via $BF9D serial, PRG bank0 via $BFB1, CHR $E000=7 via $BFCC (0769 latch variant), jmp $C000; $FF padding + tail bytes to $BFFF. PRG0 incbin removed. Gate A PASS + checker PASS |
| Asm: bank1 $8000 data + $80EE routine ($8000-$8106) | done | Hand ca65 asm (263 bytes): $8000-$80ED data (.byte rows generated from ROM dump; $8000 extra-record pointer table $8C3C/$8C54/$8C68/$8C7C/$8C96/$8CA8), $80EE (txa>>4/dex, $0730&$F0 cmp #$F0 -> +$0F adjust, jsr $D385 dispatch). Gate A PASS + checker PASS |
| Asm: bank1 $8107 data + $81A7 routine ($8107-$81F5) | done | Hand ca65 asm (239 bytes): pointer/pattern data (.byte rows generated; $81F3/$81F6/$8204 table bases), $81A7 (lda $819B,x -> $0C/$0D ptr, ($0C),y=$08 -> $010D attr row), following data. Entry at $81A6 corrected via checker diff. Gate A PASS + checker PASS |
| Asm: bank1 $81F6 routines ($81F6-$8263) | done | Hand ca65 asm (110 bytes): $81F6 (lda $00->$0112, $DF4C, jmp $8204), $81FC/$8217/$8247 selector calls (txa<<1 indexes $81D5/$81B7,x + $81D6/$81B8,x carry-select -> $0112/$00), $8204/$8234 $0731&$0F loops via $C944/$DEE7/$DF56 -> $0112, $821D dec $0731 variant. Gate A PASS + checker PASS |
| Asm: bank0 $88B3 debt decode ($88B3-$88E7) | done | Hand ca65 asm (53 bytes, was .byte data): $88B3 abs LDA $007E + jsr $D385 inline dispatch table (words $8BFE/$8C57/$8C57/$8A1A/$8A57/$8AD1 + $DF pad), $88C7 entry (lda $7D cmp #$0E bcs $88B2 shared rts, lda $7E/jsr $D385, inx/dey/pha + $89/$48 pad pairs + second table). Overlap-debt list updated. Gate A PASS + checker PASS |
| Asm: bank1 $8265 routines ($8265-$838E) | done | Hand ca65 asm (298 bytes): $8265 ($C947/$0730/$0731/$47-$46 ($0E),y column writes), $828B ($0112/$DEE7/$DF4C loops vs $D0), $82B6/$82BE stores, $82C9 ($49/$48 writes), $82E9/$82FB ($82F6,x table), $8304 table + $8313 loops ($DEE7/$DF4C vs $FF/$0E), $8332/$8342/$8354/$836C gates ($0706==2/$73/$74/$0563 -> $DF79). Gate A PASS + checker PASS |
| Asm: bank0 $903A debt decode ($903A-$9044) | done | Hand ca65 asm (11 bytes, was .byte data): lda $B5 + jsr $D385 inline dispatch table (.byte $47,$90,$BF,$92,$8E,$91; words $BF90/$8E92 via $D385 ret+1 indexing). Entry proven by tools/xref.py (bank7 $D4F3 JSR $903A). DEBT marker removed. Gate A PASS + checker PASS |
| Asm: bank1 $838F routines + tables ($838F-$84FF) | done | Hand ca65 asm (369 bytes): $838F jsr $83A1/jmp $DF79 wrapper, $8395 12B table, $83A1 copy loop ($8395,y->$0301,y, $79/$7A->$0302/$0307/$0303/$0308, $76/$75->$00/$01), $83CF ($00/$01 vs $40/$4B gates, jsr $93AC, ($0E),y nibble loop -> $8404/$8408), $8409 222B table + $FF run to $84FF. Gate A PASS + checker PASS |
| Asm: bank1 $8500 pointers + $850D tail + $8520 table ($8500-$85A0) | done | Hand ca65 asm (161 bytes): $8500 pointer words ($8417/$8417/$849F/$937D), $8508 overlap head bytes kept as data (no xref entry; $850B ldx $48 overlap), $850D tail decoded (and #$C0/clc/rol a x3/tay/dey/pla/cmp $93A9,y/rts), $851A pad bytes, $8520-$85A0 record-pointer table rows ($8523[39]=$8D21 verified). Gate A PASS + checker PASS |
| Asm: bank1 $85A1 extra-record pointer table ($85A1-$861E) | done | Hand ca65 asm (126 bytes): 63 words $7000-$71xx (.byte rows from ROM; pattern-verified every high byte $70/$71), parallel to $8523 main table. Slice ends at pattern break $861F. Gate A PASS + checker PASS |
| Asm: bank1 $861F data blob + $879B routine ($861F-$87C5) | done | Hand ca65 asm (423 bytes): $861F-$879A 380B data blob (.byte rows; $878F/$8797 sub-tables), $879B routine (ldx #$02 loop: lda $8797,x cmp #$FF, $0785,y/$078D,y gates, ptr via $878F,y/$8790,y -> $0E/$0F, sta ($0E),y #$0B). Gate A caught a 3B-short incbin resume ($87C6 FF run start) the slice checker missed; fixed. Gate A PASS + checker PASS |
| Asm: bank1 $87C6 FF run + $88A0 enemy table ($87C6-$8C9F) | done | Hand ca65 asm (1242 bytes): .res $DA,$FF padding run $87C6-$889F, $88A0 1K enemy table .byte rows (boot-copy source -> SRAM $7000, extent from ported boot_copy_enemy_table 1024B). Gate A PASS (byte-identical) + checker PASS; sync state $8C9B is listing-tail heuristic, true end $8C9F |
| Asm: bank1 $8CA0 record data ($8CA0-$8D20) | done | Hand ca65 asm (129 bytes): .byte rows of screen-record staging streams (interpreters ported in staging.rs); contains spawn record $8CB5, ends at verified screen39 record boundary $8D21 ($8523[39]). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $8D21 screen records ($8D21-$8D98) | done | Hand ca65 asm (120 bytes): .byte rows for records $8D21 (screen39, 20B), $8D35 (34B), $8D57 (66B); boundaries from $8523 pointer table (next record $8D99). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $8D99 screen records ($8D99-$8ED7) | done | Hand ca65 asm (319 bytes): .byte rows for 9 records $8D99/$8DB5/$8DD0/$8DF5/$8E14/$8E33/$8E62/$8E78/$8EA6; boundaries from $8523 table (next $8ED8). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $8ED8 screen records ($8ED8-$901C) | done | Hand ca65 asm (325 bytes): .byte rows for 10 records $8ED8/$8EEE/$8F28/$8F5C/$8F6F/$8F9D/$8FAB/$8FCA/$8FDD/$8FF0; boundaries from $8523 table (next $901D). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $901D records + data ($901D-$912C) | done | Hand ca65 asm (272 bytes): .byte rows; records $901D (34B)/$903F (10B) table-verified, $9049 last $8523 record + following record/data blob (stream extents TBD). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $912D data blob + $93AC routine ($912D-$93FF) | done | Hand ca65 asm (723 bytes): $912D-$93AB 639B data blob .byte rows, $93AC routine decoded (asl/tay/lda $6000,y/lda $6001,y -> $0E/$0F pointer fetch; entry jsr from $83CF), $93BB-$93FF .res $45,$FF. Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $9400 dispatch/data tables + $95AD rts ($9400-$95AD) | done | Hand ca65 asm (430 bytes): $9400-$95AC .byte rows (word tables $9639/$9647/$965A/$9634/$963E/$9664 at $9400, $70xx/$03xx byte tables, $95AD/$984E/$9631/$986C init-dispatch word runs $944C-$948B, $9Exx/$D9xx update word tables), $95AD type33 init rts (1B code). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $95AE data + $9620 init bodies ($95AE-$96EA) | done | Hand ca65 asm (317 bytes): $95AE-$961F data rows, $9620 lda #$11/sta $AF,x, $9625 ($2A,x->$05DD/$05DC), $9631 dec $AF,x, $9634 jsr $9EB2->$9639 ($0584,x clamp, jmp $96FF), $9647 ($044C,x/$77,x), $965A jsr $96EB, $9660 table bytes, $9664 main body (jsr $96EB/$96FF, $E94C/$E469/$E9F9 calls) to rts $96EA. Gate A PASS + checker PASS |
| Asm: bank1 $96EB routines ($96EB-$9754) | done | Hand ca65 asm (106 bytes): $96EB (beq shared rts $96EA), $96FF jsr $DED4 gate, $970D jsr $9718/jsr $E48A/jmp $E3B9, $9715 overlap bytes $40/$00 byte-encoded (table base overlaps jmp operand), $9718 sprite-pointer routine (lda $6EC0/$6EAD/$6EB6 tables, ora bytes $19,$15,$97 byte-encoded, jmp ($0E)). Gate A PASS + checker PASS (caught incbin len hex slip) |
| Asm: bank1 $9755 routines ($9755-$984D) | done | Hand ca65 asm (249 bytes): $9755 table/overlap head byte-encoded, $975B OAM-attr routine (adc $9755,x, ora overlap bytes $19/$02/$02), $9789 ($040E,x save/jsr $F0D7), $97A4 4B table + $97A8 facing routine, $97C0 ($12-bit attr), $97EE overlap bytes ($97EF table), $97F2 slot-init routine (adc $97EF,y, $97ED,y table) to shared rts $984D. Labels x9794/x97b6 (b9794/b97b6 collide bank0). Gate A PASS + checker PASS |
| Asm: bank1 $984E dedup + bodies ($984E-$98C0) | done | Hand ca65 asm (115 bytes): $984E dedup scan ($B6,y/$A1,y vs $A1,x -> jsr $DD3D), $986D body ($AF,x/$60,x/$81,x), $9877 overlap head bytes, $987B main (jsr $DA02/$DAC7/$E8EB/$DC91, $987C/$987A tables, jmp $D6C1). Gate A PASS + checker PASS (checker missed incbin len slip $272F/$273F; Gate A caught) |
| Asm: bank1 $98C1 routines ($98C1-$994E) | done | Hand ca65 asm (142 bytes): $98C1 (jsr $DA02/$D6C1/$DE3D/$DC91, $71,x/$60,x save-restore, $0504,x gate, lda $98C1,y overlap table), $992A/$992C rts+table, $992D entry (bpl $991F back-branch, $05C9 gate, jsr $9B31, lda $992C,y) to rts $994E. Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $994F routines + $9A03 table ($994F-$9A12) | done | Hand ca65 asm (196 bytes): $994F ($0504,x=$08, jsr chain $DA02/$DE3D/$E563/$D6C1/$9B22/$DEBE), $9970/$9972 spawn routine (jsr $DBCE, $9970,x overlap table, jmp $99EE/$99F2 literals), $99C9 type-counter (jsr $97F2), $99F2 facing select, $9A03 16B table. Gate A PASS (byte-identical; jmp-to-label VMA trap caught+fixed) + checker PASS |
| Asm: bank1 $9A13 routines ($9A13-$9B09) | done | Hand ca65 asm (247 bytes): $9A13 (jsr $9AD1, $05E5/$05E6 from $A1,x, jsr $9B0A, lda $9A13,y overlap table), $9A6B (lda $99F7,y/$99EF,y tables, $9A82 facing select), $9AD1 ($81,x counter, cmp $9AB8,y overlap, jsr $EF11/$E558/$DBCE). Label x9b05 (collision). Gate A PASS (byte-identical; incbin len slip caught again) + checker PASS |
| Asm: bank1 $9B0A routines ($9B0A-$9B93) | done | Hand ca65 asm (138 bytes): $9B0A ($043E,x countdown, pla pla, jmp $9B22), $9B22 ($A8,x&3 gate), $9B2A (jsr $30E0, $B6,x free-slot scan, sec/rts $9B44), $9B48 spawn-init (inc $B6,x, abs,X stores byte-encoded, $9B2D,y overlap adc) to rts $9B93. Label x9b30 (collision). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $9B94 routines ($9B94-$9C42) | done | Hand ca65 asm (175 bytes): $9B94 (jsr $DA02, $2A,x vs $29, lda $9B2A,y overlap, jsr $DEC8/$DEB8/$DE40, jmp $D6C1), $9BB3 table bytes FF 01, $9BB5 ($AF,x gate, adc/sbc $9BB3,y, $0504,x/$81,x logic, jsr $E9A2/$E9F9/$E975/$E2EF) to jmp $D6C1 $9C42. Gate A PASS (byte-identical, first try w/ computed incbin) + checker PASS |
| Asm: bank1 $9C43 routines ($9C43-$9D58) | done | Hand ca65 asm (278 bytes): $9C43 ($12-bit -> $81,x, jsr $9CA4), $9C6F (jmp $F0D7 tails), $9C95 15B table, $9CA4 main (lda $9C95,x/$9C9F,x/$9C9B,x overlap tables, jsr $F1F4 x2/$F0D7, $05E4 state) to rts $9D58. Label x9d56 (collision). Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $9D59 routines ($9D59-$9E09) | done | Hand ca65 asm (177 bytes): $9D59-$9D6D head/table bytes as data, $9D6E main routine ($A8,x/$71,x gates, jsr $F1F4 x2, $9D59,x/$9D5C,x/$9D5F,x overlap tables, adc $01FB/$01FF,y) rts $9DF0, $9DF1/$9DF6 jmp $F0CC tails, $9DFB facing tail, shared rts $9E09. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $9E0A routines + FF run ($9E0A-$9FFF) | done | Hand ca65 asm (502 bytes): $9E0A table bytes, $9E0C OAM-fill routine (bne $9E09 byte-encoded, $0200-$0207,y writes, adc $9E0A,x), $9EB2 attr routine, $9EB9-$9FFF .res $147,$FF (327B run to bank halfway). Gate A PASS (byte-identical; jmp-literal trap fixed) + checker PASS |
| Asm: bank1 $A000 pointer tables ($A000-$A0FD) | done | Hand ca65 asm (254 bytes): $A000 63-word idx2 main record-pointer table ($8C96-$A5F6) + $A07E 63-word extra table ($71D8-$737E) as .byte rows; word-range pattern-verified, ends at pattern break $A0FE. Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $A0FE data ($A0FE-$A26B) | done | Hand ca65 asm (366 bytes): .byte rows of byte tables + zero run preceding first idx2 record; ends at verified boundary $A26C ($A000 table[0]). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $A26C idx2 records ($A26C-$A431) | done | Hand ca65 asm (454 bytes): .byte rows for 12 records $A26C(2B)/$A26E/$A298/$A2BA/$A2DC/$A31E/$A33E/$A362/$A398/$A3B8/$A3DC/$A408; boundaries from $A000 idx2 table (next $A432). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $A432 idx2 records ($A432-$A59A) | done | Hand ca65 asm (361 bytes): .byte rows for 12 records $A432/$A458/$A4A4/$A4C0/$A4D4/$A4EC/$A505/$A515/$A52B/$A53B/$A55F/$A57E; boundaries from $A000 table (next $A59B; last start $A5F6). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $A59B final idx2 records ($A59B-$A5F5) | done | Hand ca65 asm (91 bytes): .byte rows for records $A59B (27B) and $A5B6 (64B), last table-verified idx2 records; $A5F6 is final table record (extent TBD by $C755 stream parse). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $A5F6 last-record data blob ($A5F6-$A7F5) | done | Hand ca65 asm (512 bytes): .byte rows of final $A000-table record $A5F6 + following blob (no texture boundary; stream extents TBD). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $A7F6 data blob end ($A7F6-$A932) | done | Hand ca65 asm (317 bytes): .byte rows ending the record-stream blob at verified $FF-run boundary $A933 (run $A933-$BF6F len 5693 by ROM scan). Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $A933 FF padding chunk 1 ($A933-$AB32) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 1 of run $A933-$BF6F (5693B by ROM scan). Gate A PASS (byte-identical; hex-add resume slip caught) + checker PASS |
| Asm: bank1 $AB33 FF padding chunk 2 ($AB33-$AD32) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 2 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $AD33 FF padding chunk 3 ($AD33-$AF32) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 3 of run $A933-$BF6F. Gate A PASS (byte-identical) + checker PASS |
| Asm: bank1 $AF33 FF padding chunk 4 ($AF33-$B132) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 4 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $B133 FF padding chunk 5 ($B133-$B332) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 5 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $B333 FF padding chunk 6 ($B333-$B532) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 6 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $B533 FF padding chunk 7 ($B533-$B732) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 7 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $B733 FF padding chunk 8 ($B733-$B932) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 8 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $B933 FF padding chunk 9 ($B933-$BB32) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 9 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $BB33 FF padding chunk 10 ($BB33-$BD32) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 10 of run $A933-$BF6F. Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $BD33 FF padding chunk 11 ($BD33-$BF32) | done | Hand ca65 asm (512 bytes): .res $200,$FF slice 11 of run $A933-$BF6F (61B remain). Bank1 tail $BF70+ is reset-stub code (vectors NMI $C07B/reset $BF70). Gate A PASS (byte-identical, first try) + checker PASS |
| Asm: bank1 $BF33 FF remainder + $BF70 reset tail ($BF33-$BFFF) | done | Hand ca65 asm (205 bytes): .res $3D,$FF, $BF70 reset stub (sei/cld, PPU poll loop, MMC1 bank clears $8000-$E000, jsr $BF9D/$BFB1/$BFCC, jmp $C000), $BF9D/$BFB1/$BFCC lsr-store routines, .res $1A,$FF, vectors .word $C07B/$BF70/$FFF0. **Bank1 COMPLETE** (incbin 0). Gate A PASS (byte-identical) + checker PASS |
| ROM loader (strict iNES, Mapper 1, SHA256 assert) + MMC1 serial/banking/mirroring | done | unit tests in `rom.rs`/`mmc1.rs` |
| 6502 CPU (official opcodes, interrupts, cycle counts) | done* | unit tests; *cycle counts not yet validated vs hardware traces |
| Bus: RAM mirrors, SRAM, joypad strobe/shift, PPU regs/VRAM state, APU write log | done* | unit tests; *see Limitations |
| Trace runner + golden compare (first-diff) + synthetic-ROM determinism | done | `synthetic_trace.rs`, `golden.rs` tests |
| wgpu app shell (clear-colour window; no simulation wired yet) | done | builds; launches to event loop (manual smoke only, not a gate) |
| Independent-oracle cross-check harness (FCEUX Lua dump + compare) | done | NT/PAL/SRAM match; see Gates |
| CPU bugfix: stores no longer bus-read their operand (phantom $2007/$4016 side effects) | done | regression test `stores_do_not_read_operand_address`; found by cross-check |
| PPU scanline renderer (BG tiles/attributes, sprites, sprite-0 hit, dot-256 Y-inc/X-copy, $2007-during-rendering Y quirk) + OAM DMA ($4014, 513-cycle stall) | done* | unit tests + FCEUX FB cross-check; *split-line fetch timing residual (see Limitations) |
| Renderer bugfix: attribute byte index is coarseX>>2 | done | regression test `attribute_byte_index_uses_coarse_x_div_4`; found by FB cross-check |
| Input-trace goldens: `boot_zero` (180f) + `start_file_select` (360f, Start pulse @150) | done | `tests/goldens/*.txt` + `golden_boot.rs`; Start transition cross-checked vs FCEUX (NT/PAL converge, SRAM transient-only diff) |
| Shared renderer moved to z2-core (z2-nes delegates); Mirroring/digest unified | done | single renderer implementation; z2-nes tests unchanged |
| Vertical slice in z2-core: boot phases → title loop (split, attr animation) → file-select transition + cursor, golden-exact | done* | `core.rs`/`machine.rs`/`assets.rs` + port golden tests; *boot/transition are trace-timed phase tables (see Limitations) |
| Name-registration screen (formerly mislabelled new-game/overworld) | done* | golden + port state renamed `NameEntry`; *exit-to-gameplay condition not yet found (see Limitations) |
| Gameplay entry + spawn overworld walk (letters→exit→load→walk) | done* | `gameplay_entry` golden (950f) + port Gameplay state; *load/walk via diff+scroll assets (see Limitations) |
| Overworld beyond spawn: jump (fitted arc physics), attack, pause/unpause, walk-to-edge | done* | `overworld_walk` golden (1600f) + port Paused state + jump physics; *post-unpause rendering diverges vs FCEUX (see Limitations) |
| Next-screen transition + chained walk (minimal script) | done* | `next_screen` golden (2400f) + port Gameplay diff/scroll assets extended; *NT/scroll/enemies still diff-driven (see Limitations) |
| $D2EC upload engine port (Machine::upload_stream) | done | unit tests (blocks/$4C jump/inc32/count-256); screen-data staging via $C4CB tables next |
| $C755+$C89D screen staging port (spawn record, $0707=0) | done | z2-core `staging.rs`: Python sim + Rust port reproduce all 832 SRAM buffer bytes of z2-nes probe dump (arm-level trace: bank1 $8CB5 record — bank5 reading was wrong bank); buffer→stream step next |
| Load stream builders: $D082 palette + $9AEA/$FED0 strip builder | done | write-watch trace (bus.watch + trace_stream example); Python sim exact 52/52 stream bytes (f594+f595); Rust ports in staging.rs with probe-vector tests; $96A8 initial builder + $0736 stage machine next |
| $96A8 initial-stream builder (bank0) | done | Python sim exact 42/42 stream bytes + $02F8 tail + registers vs probe f593 (two $D0FC passes $074F=$80/$40, $A5A4 divider); Rust port build_initial_stream + probe test; $9A04 stage-9 driver mapped next |
| $9A04 stage-9 driver + $D120 loop | done | staging.rs stage9_frame: $0740 dispatch (desc $9A77/$9A89, strip $9AB8, scroll $9A30, $9B13 flag), $0722 countdown advances $0736; probe-exact f594/f595 streams+state, advance after countdown; load-path wiring next |
| Load path wired in z2-core (spawn) | done* | core.rs gameplay_load_builders: buffers (progressive 10+1/32+1/55+1 placements), palette $D082, initial $96A8+ROM $D0D1 (mid-block split upload), stage9 frames + $FD82 attr upload; 3889 load diffs removed; next_screen golden PASSES; FCEUX steady frames NT/SRAM/PAL exact (f650/700/2000/2300); *NT rel124/130 clear uploads + walk diffs remain (see Limitations) |
| NT clear uploads + generic $0770 load state | done | $D2BD clears wired rel130 ($24)/rel131 ($20); rel124 = H->V mirroring flip (scroll assets, zero physical writes); build_load_state generic (save template copy + derived $0773/$0774 + min-table $0770/$0771); ~5.7k more diffs removed, golden+FCEUX still green |
| $99BD walk scroll accumulator | done | staging::scroll_accumulate (pushed-delta entry, $00=0 traced); unit test vs traced f705-720 $FD series; delta source (bank6 object dispatch velocity) next |
| Walk scroll step + Link velocity + integrator | done | staging::walk_scroll_step ($9928 edge limits/fraction/direction), link_velocity_step ($93BC ramp, tables embedded), integrate_object X/Y ($D1CE 8.4 fixed-point); all validated vs traced f700-729 series; wiring into render/sprite composition next |
| Walk chain wired into render scroll (rel166-507) | done* | core.rs walk_chain (velocity->integrate->scroll step, $0742 joypad-lag) + computed (t,fine_x) from $072A:$072C/$FD with sub-frame phase rule ($0740==0 exit); mapping validated 342/342 vs probe; *Link sprite X + transitions still diffs (see Limitations) |
| Link sprite X from integrator | done | core.rs link_sprite_x (entries 2,5 +0/+8, 3,6 +8/+16 by moving state, rel167-507); X diffs removed in window; golden green. Y/tile still diffs+jump arc |
| Link Y integrator (jump arc retired) | done | staging::{link_y_update,integrate_y_gravity} ($94C5 manager/$952D frac select/$D19B integrator with frac-carry gravity); unit test exact vs probe jump series f801-834; core walk_chain drives it ($0741 edge lag, $A7-contact via $479/ground sync); sprite Y from $29. next_screen golden green (no-jump script); overworld_walk port replay remains superseded (script-specific diffs) |
| Enemy spawn: $C9A5 record spawn + $D625 check + init dispatch | done* | staging::{spawn_object_c9a5,enemy_spawn_check,enemy_init_dispatch,dd3d_release} wired ($C89D $0F path; $D120 loop in stage9_frame and per-frame in walk_chain rel166-507/890-988); $6D45[type] bank1 init bodies ported ($95AD rts, $9620, $9625, $9631, $984E dedup+$DD3D, $986C) from disassembly, unit-tested vs probe activations f1322/f1326/f1339 (type13 $05DC/$05DD, type33 dedup unconsumes $8F->$0F); *per-frame $6D8D[type] dispatch PORTED (staging::enemy_update_dispatch wired in walk_chain; $D5F1 by $B6 -> $D6CA -> word; bodies $992F type33 incl $9B31 child spawn, $994F type34, $D6DF type13 incl helpers $DA02/$DE40-release/$DEB8/$DEC8/$DEBE/$DAC1/$DC91; unit-tested vs probe f1326; $D5FB index fixed to (entry>>4)&7); collision boxes PORTED (staging::{box_overlap_e9f9,box_enemy_e5f3,box_link_e9d8,box_link_e975,e563_step,enemy_sprite_dispatch_ef11}: $E563 hit flow with $EC/$0B writes + knockback tail, $EF11 head incl $040E tick + $6DD5/$6E65 lookups; unit tests vs hardware math/probe f1326); PORTED builders $F0DD (type0) + $F027 (type13, incl $F216 first half at pattern $10) wired in enemy_sprite_dispatch_ef11; $F216 composer family PORTED (staging::{f216_writer,f1f4_writer,f236_tail,f1b5_attr,f1d7_hide,f0c6_pair} + $EE51/$EE52 ROM tables); $9C43 type34 builder PORTED (staging::builder_9c43/builder_9ca4: $81 state from $12 bit4, $9C95/$9C9F/$9C9B phase tables, tail jmp $F0D7 = NMOS illegal-NOP landing on ldx $10/rts — vestigial); $E371/$E399/$E2EF damage handlers ported (knockback tables $E369/$E36C/$E2AE, HP $0774 calc) + type0 update $D91E ported (probe slot1 frozen series f1351-1420 path verified); $B6>=2 states PORTED (staging::{upd_b6_2_dcae,upd_b6_3_dd6c,dd34_release}: $DCAE arm/$68-special/takeover with $EEB2/$EC02/$CF30 tails stubbed, $DD6C death-spin sprite writer incl operand-landing $DDEC entry as ef11-only, $DD34 gated unconsuming release; synthetic tests from disassembly — no $B6>=2 occurrence exists in any recorded trace (combat never triggers in scripts)); $051B has no direct writers in ROM (array-indexed; probe values vary per frame, type13 paths read it) |
| $C690 scroll params + $7000 boot-copy chunk | done | staging::{compute_scroll_params,boot_copy_enemy_table} wired (rel124/rel5); probe-value tests; rel124 $697x diffs + rel5 $7000 diffs removed; *$7C00/$6A00/$CE17 chunks + enemy dispatch bodies pending |
| Rust port: $C4CB record selection | done | staging::select_screen_records (bank7 $C4BD/$C4C3/$C4C7 tables -> bank1 $D4/$D6 ptrs, extra via $8000 table by rec[3]&7) + synthetic-bank unit test (spawn $8CB5/no-extra, screen39 $8D21/$8C54, mode0706=1 idx2 $A26C); wired in core.rs gameplay_load_builders (spawn rel124-128 + screen39 rel846+, const fallback). Goldens green. Remaining: $C5F9 tail constants traced |
| Rust port: palette mode>=3 variant | done | staging::boot_copy_chunk chunk1: $CD35[($0706<<2)+$056C] row -> $8470,y head copy (16B), $BF00,y repeat-block fill (to $80), $84D8+(row>>2) 4B tail -> $79C5/$79D5; $60-row skip path matches asm beq. Unit test with synthetic bank. Goldens green (variant inactive in current traces, modes 0) |
| Boot-copy chunks 2-3 (progressive) | done | staging::boot_copy_chunk rel5-8 ($7C00 type pages 896B BPL-last-page, $6A00 ptr pages via $CD23, palette $800E->$7919, $6D00 673B from $9400); diffs removed rel5-8 ranges; golden green. *enemy dispatch bodies pending |
| Screen39 transition load wired (rel846-889) | done* | Two-pass builders (extra $8C54 + main $8D21, $C5DA tail staged buf0-1+buf2half/full), palette rot64, initial split upload, stage9 frames; ~3.7k diffs removed (PAL rel856 diffs kept: hardware writes on top of builder palette); golden green. *walk rel890+ still diffs (chain window ends rel507) |
| Walk chain extended to screen39 walk (rel890-988) | done | walk_chain wired rel890-988 + render override + sprite X (rel891+); order per traced RAM series velocity→integrate→walk_scroll→sprite-capture; $D1=0 entry write at rel891 (f1351 traced, walk_scroll early-out, scroll $0100 all walk); $CC=relx per frame; render_next = frame-end scroll (uniform). next_screen golden PASSES full 2400f; FCEUX f1400-1449 NT/SRAM/PAL exact (diverges f1450 = post-rel988 transition, next unit) |
| Trace search harness (Q2) | done* | z2-nes example `search_inputs`: seed replay + greedy direction hold/rotate-on-stall (walking stages only), screen/stage transition logging, town-candidate stop, record_golden-format script output; env knobs SEARCH_PROBE/STAGE5/STAGE5_PULSE/FIRST/JUMP_AT. Reproduces golden spawn->39 (f1305). *Town/third-screen still blocked: screen39 bird encounter kills Link ~f1632 under 12 tried policies (see Limitations) |
| PC-watch entry evidence (plan item 4 cont.) | done | Runner::set_pc_watch (bank-keyed fetch counts + first-hit frame, off by default) + example `pc_watch`: 2400f minimal walk shows bank0 `$9678-$971E` heavily executed (entries `$96A8` f593, `$968D` f627) while bank0 `$962E`/`$9D7B`/`$A830` never fetch (same-addr hits are bank1/bank6). Debt list + Q5 updated |

## Limitations / unverified (do not build claims on these)

- **Split-line fetch timing:** rendering is scanline-snapshot based. On the sprite-0
  split line (title: line 143, `$2006` writes at dots 275/287) hardware fetches straddle
  the scroll change; ours differs on that one line (190px/frame vs FCEUX). All other
  lines pixel-match. Fix needs tile-fetch-level simulation (queued follow-up).
- Frame timing: dot-based (341/line, 262 lines) but odd-frame dot skip ignored and
  DMA stall fixed at 513 cycles (514 odd-cycle variant unmodelled).
- `$2007` reads return immediately; hardware buffers VRAM reads (except palette). Unmodelled.
- **Transition requires Link alive:** walking off the spawn right edge completes
  (loader stages `$0736` 5→11→2→5→9→11, `$0561`=39 next screen, chained
  transitions every ~300f of walking) with a minimal Right-hold script in both
  emulators. Earlier scripts that attack-walk into the bird enemy at ~f900
  kill Link (`$70` magic→0) and deadlock at `$0736`=5 (game-over state) in
  both emulators — script artefact, not an emulator bug. FCEUX FB diverges
  from z2-nes during/after transitions (scroll phase during uploads; NT exact).
- **Post-unpause rendering diverges vs FCEUX:** after unpause z2-nes keeps
  pause-style single-segment rendering (static scroll) while FCEUX resumes
  segmented gameplay rendering (FB diff ~30k px at steady frames; NT exact).
  Port matches z2-nes goldens; investigate $2005 handling in exit wipe next.
- **Screen staging partially ported:** `$C755`+`$C89D` interpreters are
  ported and byte-validated for the spawn record (`$0707`=0; record is
  bank1 `$8CB5` per live trace). Stream builders traced: `$D082`
  palette (ported), bank0 `$96A8` initial stream (ported), bank0
  `$9AEA`+`$FED0` strip builder (ported), `$9A04` stage-9 driver
  (ported), `$FD82` attr upload (ported), `$D2BD` NT clears +
  rel124 mirroring flip (wired), `$0770` load state (generic
  construction ported). Remaining: `$0732-$0735` still traced
  values ($C690 generic computation pending), `$D625` enemy loop
  skipped in driver, walk scroll/enemy diffs still asset-driven,
  `$C4CB` record selection now PORTED (`staging::select_screen_records`,
  wired in `core.rs` for spawn/screen39; remaining: `$C5F9` tail constants
  (`$071B/$0720/$0732-$0735` via `$C690` x-index) are still traced values —
  generalization needs a third-screen trace).
- **Gameplay movement is diff/series-driven:** load phases, walk scrolling and
  enemy sprites in `z2-core` come from trace-derived per-frame diffs and scroll
  series (assets.rs provenance), not yet routine ports. Link world physics
  (collision, camera) is reproduced behaviorally for the spawn area only;
  `$2007` read buffering still unmodelled (may affect later areas).
  `$D2EC` engine itself is ported (unit-tested); screen staging traced:
  NMI handler (`$C0D9`) calls `$D2EC` every frame with ptr from `$C03D`
  table by `$0725` (RAM buffers e.g. `$0302` staged by `$C4CB` setups from
  ROM via `$BA40` copier; one fixed-bank stream `$C449` at `$0725`=12).
  Interpreters+builders since ported and wired for spawn load;
  walk chain now drives render scroll rel166-507 and rel890-988
  (screen39 walk) + Link sprite X/Y integrator (jump arc retired);
  hardware order velocity→integrate($14 same-frame)→walk_scroll→
  sprite capture; screen39 entry traced $D1 2->0 at f1351 (so
  walk_scroll early-outs; scroll stays $0100 all walk) and $CC=relx
  each frame; enemy spawn-check wired; $C690 + boot-copy chunks
  wired (rel5-8). FCEUX steady screen39-walk frames f1400-1449
  NT/SRAM/PAL exact. $6D45 init dispatch ported+wired (see enemy
  row). Post-rel988 divergence characterized: z2-nes vs FCEUX
  stage sequences identical but FCEUX one frame ahead from
  f1447 ($0736 0B->10->01->02->03 shifted; transient NT/SRAM
  diffs on wipe/staging frames only; port matches golden).
  Next: $C4CB tail-constant generalization (needs a third-screen trace), palette variant
  mode>=3, z2-nes transition phase lag root-cause, $EEB2 death
  sprite builder + $EC02/$CF30/$DE00-transform tails. Live walk updates verified frame-by-
  frame vs probe seeds: type34 f1842->1843 (slot2: $4E/$2A/
  $57E + shadow tiles), type13 f1753->1754 (slot4: $71/$4E
  frac-carry), type0 frozen series; type33 walk = $05C9
  early-out path (unit-tested).
  Frame-by-frame update verification in traces is bounded:
  types 13/33/34 never update in golden traces (frozen in
  load, cleared at stage-11 entry) — synthetic tests are the
  ceiling until a trace with live walk updates is recorded.
- **Slice scaffolding:** boot/transition in `z2-core` are trace-timed phase tables
  (`assets.rs` provenance noted) reproducing write timing frame-exactly, not yet
  ports of the original routines. Replace per-routine as asm/per-system units land;
  work-RAM is not part of the port observable digest until then.
- **Town-entry golden (blocked on screen39 bird combat):** blind
  Right-hold transitions spawn(0)->screen39 at f1306 and stalls there.
  Q2 `search_inputs` harness (2026-12-10) reproduces the transition
  (f1305) then dies in the screen39 bird encounter (stage11 contact
  f1449 -> stages 16,1,2,3,4,5; $70->0 ~f1632) under every tried policy
  (passive, A-hold, Right+A, sword/walk pulses, B-jump hold, timed
  jump-attacks $CC=60..E0, Up+A variants, stage5 overrides 01/03/11/20/
  40/81; zero/A input freezes stage 5). Town needs frame-timed combat
  search (walk-stage B+A timing / stage-9 window study), not direction
  rotation alone. Harness env knobs documented in its docstring.
- **Overlap-debt (asm kept as data, entry analysis pending):** regions whose
  bytes decode unreliably in da65 (mid-instruction entries / illegal opcodes)
  are hand-kept as `.byte` rows pending entry analysis: `$962E-$9677`, `$9678-$971E`, `$9D7B-$9D90`, `$A830-$A859` (`$903A` decoded 2026-12-10 via xref: bank7 $D4F3 JSR entry). PC-watch evidence 2026-12-10 (`pc_watch` example, 2400f minimal walk): bank0 `$9678-$971E` executes heavily from f593 (entries `$96A8` 853 hits, `$968D` 845 — decode next); bank0 `$962E`/`$9D7B`/`$A830` have zero bank0 fetches in traced paths (hits at those CPU addrs are bank1/bank6) — remain debt pending other-scenario traces.
  Gate A passes on these (bytes verified); semantics are NOT yet decoded.
  da65 labels in overlap regions can be off by ±2 — verify branch targets
  against ROM bytes, never against da65 label names alone.
- APU: register writes logged + digested, but no synthesis/frame-counter state.
- MMC1 SRAM-enable bit semantics unverified — bus currently always allows SRAM access.
- Joypad 2 always reports no buttons. Open-bus behaviour unmodelled.
- `$2007` read path clones CHR per access (correct, slow) — optimise when rendering lands.

## Next units (in order; "continue" = first unfinished)

1. ~~**Independent-oracle cross-check**~~ — done (see Gates). Re-run after each emulation
   change: `tools/oracle/run_cross_check.sh [frames] [start_frame]`.
2. ~~**PPU rendering + sprite-0 hit**~~ — done (see Gates). Follow-up when a screen
   needs it: fetch-level split timing for the one-line residual.
3. ~~**Input trace goldens**~~ — done (see Gates). Extend the same way per screen
   (new file + scenario assertions in `golden_boot.rs` + FCEUX cross-check).
4. ~~**Vertical slice in z2-core (boot/title/file-select/name)**~~ — done (see Gates).
   Next: routine-port the name/load/movement code (replace diff assets),
   then asm replacement per-system. Gameplay entry found: letters + Select-
   cycle to $19=3 + Start exits name→SELECT (slot created); Start on created
   slot0 loads gameplay (stages $0736 17/20/9/10/11).
5. **Asm replacement** — banks bank0, bank1, bank7 COMPLETE; in progress: none; remaining banks interleaved with Gate B work (item 6), one routine/table per session under Gate A + `tools/check_asm_slice.py`.
6. **Queue** (first unfinished = next unit; at least 1 PORT/TRACE/DEBT unit per 3 ASM units):
   - Q3 [PORT] third-screen trace -> `$C4CB` tail-constant generalization (needs passing screen39 bird encounter — see Limitations)
   - Q4 [ASM] bank2 $8000 cluster (bank1 COMPLETE)
   - Q4b [ASM-REFACTOR] per-bank .include split of asm/zelda2.s (plan item 6 trigger: bank1 complete; update checker/sync parsers)
   - Q5 [DEBT] `$9678` fragment decode (PC-watch proven entries $96A8/$968D), then `$962E`/`$9D7B`/`$A830` need other-scenario traces
   - Q6 [TRACE] town-entry golden via combat-timing search (blocked, see Limitations)
7. **Gate B backlog**: `$EEB2/$EC02/$CF30` tails, live `$B6>=2` trace, f1447
   transition phase-lag root-cause, palette mode>=3 *verification trace*
   (variant ported in chunk1, inactive in current goldens), **APU state
   model**, towns/dungeons/bosses/endings.

## Blockers

None.
