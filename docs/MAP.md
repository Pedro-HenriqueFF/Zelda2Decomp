# MAP — labels and addresses

Only verified facts belong here (ROM byte, trace, or byte-identical rebuild).
Public-disassembly names stay in code comments as `BankN_$AAAA_Name` until verified.

## Interrupt vectors (verified: bytes at fixed bank 7, PRG file offset $1C000+$3FFA)

| Vector | CPU addr | Target | Evidence |
|---|---|---|---|
| NMI | `$FFFA` | `$C07B` | ROM bytes at bank 7 offset $3FFA |
| RESET | `$FFFC` | `$FF70` | ROM bytes at bank 7 offset $3FFC. Hand asm replaced $FF70-$FFDF (reset + MMC1 serial helpers $FF9D/$FFB1/$FFC5/$FFC9/$FFCC) in asm/zelda2.s; Gate A byte-identical. Reset: SEI/CLD, $2000=0, double-vblank wait ($FF78 loop), TXS, MMC1 soft-reset (X=0 to $8000-$E000), control=$0F via $FF9D, PRG bank0 via $FFB1(A=0), CHR $E000=7 via $FFCC, JMP $C000 |
| IRQ/BRK | `$FFFE` | `$FFF0` | ROM bytes at bank 7 offset $3FFE |

## CPU memory map (hardware, mapper 1)

| Range | Content |
|---|---|
| `$0000-$1FFF` | 2K work RAM, mirrored |
| `$2000-$3FFF` | PPU registers, mirrored every 8 |
| `$4000-$4017` | APU + joypad 1 (`$4016`) / joypad 2 (`$4017` read) |
| `$6000-$7FFF` | SRAM (battery) |
| `$8000-$BFFF` | switchable 16K PRG bank (MMC1 PRG bank reg) |
| `$C000-$FFFF` | fixed last PRG bank (bank 7) in PRG mode 3 |

## Runtime observations (provisional — stub PPU timing, see STATUS)

- Zero-input boot reaches a steady two-state loop at PC `$A73D/$A740` by ~frame 9.
  Which screen this is (presumably title idle) is **not yet verified** — do not label it yet.

## Code facts (byte-verified disassembly via da65; interpretation from asm listing)

| Address (bank) | Fact |
|---|---|
| bank7 `$C000` boot head | Boot entry + $C032 select + $C03D table + save/restore tails (HAND ASM, $C000-$C07A). Gate A PASS. |
| bank7 `$FFE0` tail | "LEGEND OF ZELDA2" string + data + vectors; **bank7 COMPLETE** (HAND ASM, $FFE0-$FFFF). Gate A PASS. |
| bank7 `$CE77` | Generic-copy tail (HAND ASM, $CE77-$CF20): $9400/$A900 -> $6D00 x673 copy loop, $9624-table -> $6DE2 fill, stage tails ($0736/$075F). Completes boot_copy_chunk. Gate A PASS. |
| bank7 `$DC45`/`$DC91`/`$DCAE` | Tables + facing (HAND ASM, $DC45-$DCC1): $DC45/$DC47 offset tables, $DC4F $DBFB-probe writer, $DC91 facing helper, $DCAE arm head. Gate A PASS. |
| bank7 `$DA54`/`$DACD`/`$DB4F`/`$DBCE` | Type-16/17 tails + helpers (HAND ASM, $DA54-$DC44): $DA54 pattern/snap logic, $DACD bounce via $70+$DACD table, $DB4F $20E0 dispatch + altitude writer, $DBCE/$DBFD slot search helpers, $DC15 counter. Gate A PASS. |
| bank7 `$D91E`/`$DA02` | Type-0 body + dead-check (HAND ASM, $D91E-$DA53): $C9/$81 arm gate, $DE40 tail, touch/release paths, $E371 hit path, $DA02 pla/pla tail-jump to $DE40. Gate A PASS. |
| bank7 `$D78B`/`$D7E1`/`$D886`/`$D8C0` | Type-15/16/17 updates (HAND ASM, $D78B-$D91D): spawn-child scan+init, despawn gates, gravity loops, $DBCE facing check, $E8EB hooks, stage tails. Gate A PASS. |
| bank7 `$D6DB` | Type-13 update body (HAND ASM, $D6DB-$D78A): jsr $08F0 + sed, $DA02/$D6C1 gates, $AF state machine with $D750 launched path. Mirrors staging upd_type13_d6df. Gate A PASS. |
| bank7 `$D625`/`$D6C1`/`$D6CA` | Spawn check (HAND ASM, $D625-$D6DA): $D6-table scan + activation (matches staging::enemy_spawn_check incl. (entry>>4)&7 $D5FB index), $D6C1 $E2EF gate, $D6CA $6D8D[type] dispatch to $D6D6 tail. Gate A PASS. |
| bank7 `$D58F`/`$D5A7`/`$D603` | Frame loop (HAND ASM, $D58F-$D624): $D58F/$D59B pattern tables, $D5A7 loop ($0485 counter, $91/$97 writes, $D5DA $B6 dispatch), $D603 spawn guard. Gate A PASS. |
| bank7 `$DF5E`/`$DF79` | Tables + search (HAND ASM, $DF5E-$E02C): $DF5E/$DF62/$DF66 tables, $DF79 ($0E)-stream search via $83CF, bank-dispatch stubs ($FFC9 tails). Gate A PASS. |
| bank0 `$A0F1` routines | Gate/init routines (HAND ASM, $A0F1-$A26A): $0487/$0525 gates, $A144 writes, $A19B init, $A1DD scan/writes. Gate A PASS. |
| bank0 `$A26B` routines | Tile-pack routines (HAND ASM, $A26B-$A328): $9AA8 ptr loops via $A2D4, $A301 call chain, $A31B/$A325 tails. Gate A PASS. |
| bank0 `$BF70` reset tail | Reset tail (HAND ASM, $BF70-$BFFF): sei/cld, vblank wait, MMC1 soft-reset + serial helpers $BF9D/$BFB1/$BFCC, jmp $C000 — **bank0 complete**. Gate A PASS. |
| bank0 `$BE40` FF padding | FF final slice (HAND ASM, $BE40-$BF6F): 304B .byte $FF rows; run complete, code resumes $BF70. Gate A PASS. |
| bank0 `$BC40` FF padding | FF slice 18 (HAND ASM, $BC40-$BE3F): 512B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$BA40` FF padding | FF slice 17 (HAND ASM, $BA40-$BC3F): 512B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B940` FF padding | FF slice 16 (HAND ASM, $B940-$BA3F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B840` FF padding | FF slice 15 (HAND ASM, $B840-$B93F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B740` FF padding | FF slice 14 (HAND ASM, $B740-$B83F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B640` FF padding | FF slice 13 (HAND ASM, $B640-$B73F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B540` FF padding | FF slice 12 (HAND ASM, $B540-$B63F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B440` FF padding | FF slice 11 (HAND ASM, $B440-$B53F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B340` FF padding | FF slice 10 (HAND ASM, $B340-$B43F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B240` FF padding | FF slice 9 (HAND ASM, $B240-$B33F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B140` FF padding | FF slice 8 (HAND ASM, $B140-$B23F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$B040` FF padding | FF slice 7 (HAND ASM, $B040-$B13F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$AF40` FF padding | FF slice 6 (HAND ASM, $AF40-$B03F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$AE40` FF padding | FF slice 5 (HAND ASM, $AE40-$AF3F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$AD40` FF padding | FF slice 4 (HAND ASM, $AD40-$AE3F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$AC40` FF padding | FF slice 3 (HAND ASM, $AC40-$AD3F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$AB40` FF padding | FF slice 2 (HAND ASM, $AB40-$AC3F): 256B .byte $FF rows; run continues to $BF6F. Gate A PASS. |
| bank0 `$AA08`/`$AA40` | Routine + padding (HAND ASM, $AA08-$AB3F): flag clears, $CB18 loop, $A97F,y copy, $FF slice (run to $BF6F). Gate A PASS. |
| bank0 `$A89E` padding/data | Padding + data (HAND ASM, $A89E-$AA07): 226B $FF run + 136B pattern data; code resumes $AA08. Gate A PASS. |
| bank0 `$A82A` routines | PPU fill routines (HAND ASM, $A82A-$A89D): $073D/$D385 call + data, $D24C tail, $A867 PPU fill loops. Gate A PASS. |
| bank0 `$A7A1` routine | PPU/fill routine (HAND ASM, $A7A1-$A829): data head, $2002 waits/writes, abs $0012 gate, fill loops. Gate A PASS. |
| bank0 `$A6BA` routines | Tables + state machine (HAND ASM, $A6BA-$A7A0): indexed tables, $A6D4 loop, $A6DD $041A,x state compares/writes. Gate A PASS. |
| bank0 `$A643` routines | Ptr-copy routines (HAND ASM, $A643-$A6B9): $A647 copies, $A68B swap/variant tails. Gate A PASS. |
| bank0 `$A546` routines | Ptr/divide/copy routines (HAND ASM, $A546-$A642): $A558/$A56B/$A57E helpers, $A589 advance, $A5A4 div/mod, $A5E3 copy/scan. Gate A PASS. |
| bank0 `$A3DF` routines | Stream/copy routines (HAND ASM, $A3DF-$A545): $055A stream, $A44C select chain, $A49F coord writes. Gate A PASS. |
| bank0 `$A329` routines | Counter/copy routines (HAND ASM, $A329-$A3DE): $0566 countdown, $A345 copies, $A35F select chain, $A3B3 php-split. Gate A PASS. |
| bank0 `$9FBD` routines | Min-tracking/fill routines (HAND ASM, $9FBD-$A0F0): $A088 wrapper, $9FC9 ptr/copy loops, $A056/$A0CE min loops. Gate A PASS. |
| bank0 `$9E82` routines | Counter/stream routines (HAND ASM, $9E82-$9FBC): $074E loop, $9ECA stream/coordinate writes, $9F34 gates, $9F87 fill loops. Gate A PASS. |
| bank0 `$9DCD` routine | Routine + data (HAND ASM, $9DCD-$9E81): $9DB0 call, $0524 compares, $0744/$F7 gates, pattern data. Gate A PASS. |
| bank0 `$9D4F` routine | PPU wait/write routine (HAND ASM, $9D4F-$9DCC): sei delays, $2002 waits, $2000/$2005 writes, $D385 call + data. Gate A PASS. |
| bank0 `$9C5A` pattern data | Pattern data slice 2 (HAND ASM, $9C5A-$9D4E): 245B .byte data; code resumes $9D4F. Gate A PASS. |
| bank0 `$9B5A` pattern data | Pattern data slice (HAND ASM, $9B5A-$9C59): 256B .byte data; code resumes ~$9D4F. Gate A PASS. |
| bank0 `$9A77` routines | Selector/stream routines (HAND ASM, $9A77-$9B59): $9AA8 ptr selector, $9AB6 parity writes, $9B12 anchor loop. Gate A PASS. |
| bank0 `$99E6` routines | Scroll/counter routines (HAND ASM, $99E6-$9A76): $0740/$0721 step, $9A18 fragment, $9A30 direction counters. Gate A PASS. |
| bank0 `$9908` routines | Object/scroll routines (HAND ASM, $9908-$99E5): $98A6/$D55E writes, $9925 compare gates, $9977 scroll adjust. Gate A PASS. |
| bank0 `$97F1` routines | Slot scan/spawn (HAND ASM, $97F1-$9907): $981B writes, $9847 probe, $9888 loop, $98C0 OAM writes. Gate A PASS. |
| bank0 `$971F` routines | Copy/fill routines (HAND ASM, $971F-$97F0): $9641,x copy, $A5A4 pair writes, $C8/$C7 fills, $97B9 pointer writes. Gate A PASS. |
| bank0 `$9678` fragment | Head data ($9678-$968C, no coherent entry) + decoded $968D+ routines (HAND ASM, $9678-$971E). Gate A PASS. |
| bank0 `$9610`/`$962E` | Routine + data (HAND ASM, $9610-$9677): $0752/$12 gates -> $D1CE, interleaved data kept as .byte rows. Gate A PASS. |
| bank0 `$959C` routine | Input/flag routine (HAND ASM, $959C-$960F): $F7/$F5 bit gates, $0743/$0742/$0741 writes, $960B $ED fragment. Gate A PASS. |
| bank0 `$949E` routines | Advance/state routines (HAND ASM, $949E-$959B): table advance, $94C5 state machine via $D19B integrator tail. Gate A PASS. |
| bank0 `$9341` routines | Counter/dispatch routines (HAND ASM, $9341-$949D): $9341 counter, $936B dispatch, $93BC table adjust, $942B gates, $9483 table select. Gate A PASS. |
| bank0 `$92A9`/`$92BF` | Tables + routine (HAND ASM, $92A9-$9340): $92AA/$92B4 tables, $070E countdown, $92E9 nibble dispatch via $E070/$9610. Gate A PASS. |
| bank0 `$918E` routines | Stage/spawn routines (HAND ASM, $918E-$92A8): $93AC tail, $91AF/$91E3 slot loops via $F27D, $9245 spawn writes. Gate A PASS. |
| bank0 `$903A`/`$9045` | Data + routines (HAND ASM, $903A-$918D): data head, $9045 spawn setup, $90ED gates, $9150 unpack. Gate A PASS. |
| bank0 `$8F58` routines | Copy/fragment/setup (HAND ASM, $8F58-$9039): $0363 header/copy, $8F84 $DF56 loop, $8FB8 setup + $EC02 calls + $0484 cycle. Gate A PASS. |
| bank0 `$8E9C`/`$8ED8` | Data + routine (HAND ASM, $8E9C-$8F57): ptr/data tables, $8ED8 gates, $8EEB setup, $8F0F countdown loop via $8F58, $8EBA copy. Gate A PASS. |
| bank0 `$8D7B`/`$8DC3` | Tables + routine (HAND ASM, $8D7B-$8E9B): data/bit tables, $8DC3 counter/table adjust, $8E1F bit loop, $8E44/$8E5D/$8E73 tails. Gate A PASS. |
| bank0 `$8C48` routines | Ptr helper + stream + init (HAND ASM, $8C48-$8D7A): $6000,y ptr, $8C57 row stream, $8CDD table/zero-fill/field copies -> $99D4 -> jmp $C72D. Gate A PASS. |
| bank0 `$8B3A` build loop | Build loop (HAND ASM, $8B3A-$8C47): $8B42 row loop, $8B76 header, $8BA8 stream pack, $8BEF shift helpers, $8BFE fill/scan. Gate A PASS. |
| bank0 `$8A07` routines | Probe/copy/stream routines (HAND ASM, $8A07-$8B39): $8A1A gates, $8A4B/$8A57 copies, $8A79 $87E3 stream build, $8B02 adjust/copy. Gate A PASS. |
| bank0 `$88B3`/`$88E8` | Data decoded + routines (HAND ASM, $88B3-$8A06): $88B3 $D385 dispatch entry + inline table, $88C7 entry (cmp $0E/shared rts), $88E8 fill/scan via $8C48/$E001, $894B stream build, $89C8 advance/exit. Gate A PASS. |
| bank0 `$87A3`/`$87F3` | Tables + routine (HAND ASM, $87A3-$88B2): 80B tables, $87F3 ptr build/SRAM loop, $882C upload/countdown loop, tail clears. Gate A PASS. |
| bank0 `$8726` OAM init | OAM init (HAND ASM, $8726-$87A2): $0200-$0207 base tiles, $0562 split tile/attr selects, 15-entry fill loop. Gate A PASS. |
| bank0 `$8601` probe | Directional probe (HAND ASM, $8601-$8725): $F7 direction dispatch x4 via $870F/$DF01, $86AF scroll adjust + $88B3/$88C7 exits, $870F compare helper. Gate A PASS. |
| bank0 `$8528`/`$8558` | Tables + encounter (HAND ASM, $8528-$8600): $8528-$8557 tables, $8558 probes, $857D $6A00 scan, $85A9 pair scan/encounter setup. Gate A PASS. |
| bank0 `$841B`/`$84BF` | Velocity logic (HAND ASM, $841B-$8527): clear loop, chase windows -> $056D/$0575, $051B split, $84AD/$84B6 tables, $84BF spell gates. Gate A PASS. |
| bank0 `$8332` slot updater | Slot loop (HAND ASM, $8332-$841A): integrate/OAM writes, tile select tables, hit window via $870F, cull/dex loop. Gate A PASS. |
| bank0 `$8229`/`$8284` | Tables + tile spawn (HAND ASM, $8229-$8331): overlapping indexed tables, $8284 $DFEF probe/match, $82B0 setup, $82ED slot scan/spawn writes. Gate A PASS. |
| bank0 `$8140` routines | Stage/probe routines (HAND ASM, $8140-$8228): $8149 $DF01/$DF3F unpack, $81B1/$81F6/$8206 probe chain via $81AC/$81AE/$8204 tables, $8222 gate. Gate A PASS. |
| bank1 `$81F6` routines | Selector routines (HAND ASM, $81F6-$8263): $8247 txa<<1 table select, $8204/$8234 loops via $C944. Gate A PASS. |
| bank1 `$8265` routines | Column-write routines (HAND ASM, $8265-$838E): $C947/$C944 entries, ($0E),y writes, $82F6/$8304 tables, $836C gates. Gate A PASS. |
| bank1 `$838F` routines | $838F wrapper, $83A1 copy routine + $8395 table, $83CF ($0E),y loop, $8409 table (HAND ASM, $838F-$84FF). Gate A PASS. |
| bank1 `$8500` pointers/table | $8500 pointer words, $850D tail routine, $8523 record-pointer table (HAND ASM, $8500-$85A0). Gate A PASS. |
| bank1 `$85A1` pointer table | 63-word $70xx/$71xx extra-record pointer table, parallel to $8523 (HAND ASM, $85A1-$861E). Gate A PASS. |
| bank1 `$861F` data + `$879B` | $861F-$879A data blob (incl. $878F/$8797 sub-tables), $879B table-walk routine ending rts $87C5 (HAND ASM, $861F-$87C5). Gate A PASS. |
| bank1 `$88A0` enemy table | 1K boot-copy source -> SRAM $7000 (HAND ASM, $88A0-$8C9F; preceded by $87C6 $FF run as .res). Gate A PASS. |
| bank1 `$8CA0` record data | Screen-record staging streams incl. spawn record $8CB5; slice ends at screen39 record $8D21 (HAND ASM, $8CA0-$8D20). Gate A PASS. |
| bank1 `$8D21` screen records | Screen39 record $8D21 (20B) + records $8D35/$8D57 (HAND ASM, $8D21-$8D98). Gate A PASS. |
| bank1 `$8D99` screen records | Records $8D99-$8EA6 (9 records, HAND ASM, $8D99-$8ED7). Gate A PASS. |
| bank1 `$8ED8` screen records | Records $8ED8-$8FF0 (10 records, HAND ASM, $8ED8-$901C). Gate A PASS. |
| bank1 `$901D` records/data | Last $8523 records $901D/$903F/$9049 + following data blob (HAND ASM, $901D-$912C). Gate A PASS. |
| bank1 `$93AC` | SRAM pointer-fetch routine (asl a/tay/lda $6000,y -> $0E/$0F), HAND ASM $93AC-$93BA within $912D-$93FF slice. Gate A PASS. |
| bank1 `$9400` dispatch tables | Enemy init/update word tables + byte tables; $95AD type33-init rts (HAND ASM, $9400-$95AD). Gate A PASS. |
| bank1 `$9620` init bodies | Enemy init-body routines $9620/$9625/$9631/$9634/$9647/$965A/$9664 (HAND ASM, $9620-$96EA; $95AE-$961F data prepended). Gate A PASS. |
| bank1 `$96EB`/`$9718` | $96EB facing-check, $96FF gate, $9718 sprite-pointer/OAM routine (HAND ASM, $96EB-$9754). Gate A PASS. |
| bank1 `$9755` routines | OAM-attr/slot routines $975B/$9789/$97A8/$97C0/$97F2 (HAND ASM, $9755-$984D). Gate A PASS. |
| bank1 `$984E` dedup | Enemy dedup scan + $986D body + $987B type-update routine (HAND ASM, $984E-$98C0). Gate A PASS. |
| bank1 `$98C1` routines | $98C1 facing/velocity routine + $992D entry (HAND ASM, $98C1-$994E). Gate A PASS. |
| bank1 `$994F` routine | $994F dispatch + $9970 spawn routine + $9A03 table (HAND ASM, $994F-$9A12). Gate A PASS. |
| bank1 `$9A13` routines | $9A13 facing routine + $9A6B/$9AD1 routines (HAND ASM, $9A13-$9B09). Gate A PASS. |
| bank1 `$9B0A` routines | $9B0A countdown + $9B2A free-slot scan + $9B48 spawn-init (HAND ASM, $9B0A-$9B93). Gate A PASS. |
| bank1 `$9B94` routines | $9B94/$9BB5 type-update routines (HAND ASM, $9B94-$9C42). Gate A PASS. |
| bank1 `$9C43` routines | $9C43/$9C6F routines + $9C95 table + $9CA4 main routine (HAND ASM, $9C43-$9D58). Gate A PASS. |
| bank1 `$9D59` routines | $9D6E main routine + $9DF1/$9DF6/$9DFB tails (HAND ASM, $9D59-$9E09). Gate A PASS. |
| bank1 `$9E0A` routines | $9E0C OAM-fill routine + $9EB2 routine; $FF run to $9FFF (HAND ASM, $9E0A-$9FFF). Gate A PASS. |
| bank1 `$A000` pointer tables | idx2 main (63w) + extra (63w) record-pointer tables (HAND ASM, $A000-$A0FD). Gate A PASS. |
| bank1 `$A0FE` data | Byte tables + zero run before first idx2 record $A26C (HAND ASM, $A0FE-$A26B). Gate A PASS. |
| bank1 `$A26C` idx2 records | Records $A26C-$A408 (12 records, HAND ASM, $A26C-$A431). Gate A PASS. |
| bank1 `$A432` idx2 records | Records $A432-$A57E (12 records, HAND ASM, $A432-$A59A). Gate A PASS. |
| bank1 `$A59B` idx2 records | Final table-verified idx2 records $A59B/$A5B6 (HAND ASM, $A59B-$A5F5). Gate A PASS. |
| bank1 `$A5F6` data blob | Final idx2 record + following record-stream blob (HAND ASM, $A5F6-$A7F5). Gate A PASS. |
| bank1 `$A7F6` blob end | Record-stream blob tail to $FF-run boundary $A933 (HAND ASM, $A7F6-$A932). Gate A PASS. |
| bank1 `$A933` FF run | $FF padding run $A933-$BF6F in 512B .res slices (complete) + $BF70 reset tail to $BFFF, vectors $C07B/$BF70/$FFF0. **Bank1 COMPLETE**. Gate A PASS. |
| bank2 `$8000` data/routine | $8000 ptr+pattern tables, $80EE $D385-dispatch routine (HAND ASM, $8000-$8132). Gate A PASS. |
| bank2 `$8133` data/routine | $8133 pointer/pattern data, $81A6 ($0C),y fetch routine (HAND ASM, $8133-$81F2). Gate A PASS. |
| bank2 `$81F3` routines | $81F3/$8204/$8217/$821D/$8247 routine cluster (HAND ASM, $81F3-$8264). Gate A PASS. |
| bank2 `$8265` routines | $8265-$838E column-write routines, byte-identical to bank1 $8265 slice (HAND ASM transplant, labels y-prefixed). Gate A PASS. |
| bank2 `$838F` routines | $838F wrapper/$83A1/$83CF routines + $8409 table, mirror of bank1 slice except jsr $93BA (HAND ASM transplant, $838F-$84FF). Gate A PASS. |
| bank2 `$8500` pointers/table | $8500 pointer words, $850D tail (cmp $938C,y), $851A table (HAND ASM, $8500-$85A0). Gate A PASS. |
| bank2 `$85A1` pointer table | 63-word $70xx/$71xx table (one $8CF4 embedded), parallel to bank1 $85A1 (HAND ASM, $85A1-$861E). Gate A PASS. |
| bank2 `$861F` blob/routine | $861F data blob + $879B variant routine (HAND ASM, $861F-$87D2). Gate A PASS. |
| bank2 `$87D3` FF run | Single .res $CD,$FF run to $889F (HAND ASM, $87D3-$889F). Gate A PASS. |
| bank2 `$88A0` enemy table | 1K boot-copy source table, bank2-specific data (HAND ASM, $88A0-$8C9F). Gate A PASS. |
| bank2 `$8CA0` records | Pre-record data + records $8CD8-$8D30 (HAND ASM, $8CA0-$8D51). Gate A PASS. |
| bank2 `$8D52` records | Records $8D52-$8E2E (7 records, HAND ASM, $8D52-$8E61). Gate A PASS. |
| bank2 `$8E62` records | Records $8E62-$8F8A (10 records, HAND ASM, $8E62-$8F9A). Gate A PASS. |
| bank2 `$8F9B` records | Final table-verified records $8F9B-$9004 (HAND ASM, $8F9B-$9018). Gate A PASS. |
| bank2 `$A000` tables + mirror span | idx2 pointer tables + bulk-transplanted $A0FE-$BFFF identical span (HAND ASM, $A000-$BFFF). **Bank2 COMPLETE**. Gate A PASS. |
| bank3 `$8000` data/routines | $8000 ptr/pattern data, $80EE/$8104/$813B routine chains (HAND ASM, $8000-$817D). Gate A PASS. |
| bank3 `$817E` routines | $817E/$8191/$81A4/$826C/$82B0 routine cluster (HAND ASM, $817E-$82C8). Gate A PASS. |
| bank3 `$82C9` routines | $82CF/$82F5/$830A/$833A/$8366/$83A3 routine cluster (HAND ASM, $82C9-$83C9). Gate A PASS. |
| bank3 `$83CA` blob/routine | Pattern-data blob + $850C tail routine (HAND ASM, $83CA-$8519). Gate A PASS. |
| bank3 `$851A` data/routines | $851A ptr/pattern data + $8647 routine cluster (HAND ASM, $851A-$86A1). Gate A PASS. |
| bank3 `$86A2` blob end | Pattern-data blob tail + $FF run to $889F (HAND ASM, $86A2-$889F). Gate A PASS. |
| bank3 `$88A0` enemy table | Bank3 boot-copy table to $FF-run start $8BB1 (HAND ASM, $88A0-$8BB0). Gate A PASS. |
| bank3 `$8BB1` FF padding | Whole $FF run to $90EF (HAND ASM, `.res $53F,$FF`). Gate A PASS. |
| bank3 `$90F0` record + FF | $90F0 idx0-table record blob (68B) + $FF run to $93FF (HAND ASM, $90F0-$93FF). Gate A PASS. |
| bank3 `$9400` tables + `$95AD` rts | Dispatch word runs ($95AD shared rts) + byte tables (HAND ASM, $9400-$95AD). Gate A PASS. |
| bank3 `$95AE` data | Zero run + $95C0 word/byte tables to $96A7 (HAND ASM, $95AE-$96A7). Gate A PASS. |
| bank3 `$96A8` routines | $96A8 gate/dedup scan, $96F0 spawn-init, $9743 facing, $976B init tail (HAND ASM, $96A8-$9780). Gate A PASS. |
| bank3 `$9781` routines | $9783/$97A9 update variants, $97D4 main $AF-band update, $983F approach, $9870 tail (HAND ASM, $9781-$9877). Gate A PASS. |
| bank3 `$9878` routines + death data | $9878 capture update, $98BC band dispatch, $98F9 helper, $9922 death-stream data (HAND ASM, $9878-$9945). Gate A PASS. |
| bank3 `$9946` death writer | $9946/$994A/$994E entries, $9922/$9934 stream copy to $030x (HAND ASM, $9946-$99AF). Gate A PASS. |
| bank3 `$99B0` routines | $99B9 contact check, $9A1D alt path, $9A50/$9A68/$9A8A/$9A9B helpers, $9ABD tail (HAND ASM, $99B0-$9AC7). Gate A PASS. |
| bank3 `$9AC8` sprite gate | $049E countdown + $9AE8 builder select to jsr $F1F4/jmp $F0D7 (HAND ASM, $9AC8-$9B47). Gate A PASS. |
| bank3 `$9B48` data tables | Pointer/pattern data pointed to by $856B table run (HAND ASM, $9B48-$9B82). Gate A PASS. |
| bank3 `$9B86` twins | $9B86/$9BCB $D385-dispatch twins + inline tables (HAND ASM, $9B83-$9C10). Gate A PASS. |
| bank3 `$9C11` routines | $9C11/$9C32 $0730-update routines + $9C28 data (HAND ASM, $9C11-$9C55). Gate A PASS. |
| bank3 `$9C56` routines | $9C5C/$9C6D/$9C8C column-fill routines (HAND ASM, $9C56-$9CA0). Gate A PASS. |
| bank3 `$9CA1` routine + blob + FF | $9CA1 routine, $9CC2 record blob, $FF run to $9FFF (HAND ASM, $9CA1-$9FFF). Gate A PASS. |
| bank3 `$A000` stream blob | Record-stream data run to $A3A3 (HAND ASM, $A000-$A3A3). Gate A PASS. |
| bank3 `$A3A4` records | 14 $FF-terminated stream records (HAND ASM, $A3A4-$A552). Gate A PASS. |
| bank3 `$A553` records cont. | 12 more $FF-terminated stream records (HAND ASM, $A553-$A6D0). Gate A PASS. |
| bank3 `$A6D1` records cont. | 11 more $FF-terminated stream records (HAND ASM, $A6D1-$A84C). Gate A PASS. |
| bank3 `$A84D` records cont. | 10 more $FF-terminated stream records (HAND ASM, $A84D-$A9C3). Gate A PASS. |
| bank3 `$A9C4` records cont. | 15 more $FF-terminated stream records (HAND ASM, $A9C4-$AB38). Gate A PASS. |
| bank3 `$AB39` records cont. | 11 more $FF-terminated stream records (HAND ASM, $AB39-$ACA3). Gate A PASS. |
| bank3 `$ACA4` records cont. | 11 more $FF-terminated stream records (HAND ASM, $ACA4-$AE18). Gate A PASS. |
| bank3 `$AE19` records cont. | 12 more $FF-terminated stream records (HAND ASM, $AE19-$AF94). Gate A PASS. |
| bank3 `$AF95` terminal record | Final record; remainder = ptr table + code + FF run + reset tail (HAND ASM, $AF95-$AFBD). Gate A PASS. |
| bank3 `$AFBE` pointer table | 98 monotonic record-start words $A380-$AF95 (HAND ASM, $AFBE-$B081). Gate A PASS. |
| bank3 `$B082` code | $B082 dispatch + $D385 table + $B0D2-$B18B routines (HAND ASM, $B082-$B24A). Gate A PASS. |
| bank3 `$B24B` routines | $B24B routine + $B2F2-$B335 helpers + $B350 routine (HAND ASM, $B24B-$B3B8). Gate A PASS. |
| bank3 `$B3B9` dispatcher | $B3B9 routine + $B3DD/$B3F3 tables + $B480 dispatcher (HAND ASM, $B3B9-$B4ED). Gate A PASS. |
| bank3 `$B4EE` dispatch targets | $B4EE-$B5B9 targets + $B5C7 common tail (HAND ASM, $B4EE-$B624). Gate A PASS. |
| bank3 `$B625` final code | Bit table + $B62D-$B7B2 routines; bank3 code complete (HAND ASM, $B625-$B802). Gate A PASS. |
| bank3 `$B803` FF run | Single `.res $76D,$FF` to $BF6F (HAND ASM, $B803-$BF6F). Gate A PASS. |
| bank3 `$BF70` reset tail | Reset stub + MMC1 serial + vectors; **bank3 COMPLETE** (HAND ASM, $BF70-$BFFF). Gate A PASS. |
| bank4 `$8000` opening | Data + $80EE/$812F $D385 dispatchers + $816A routine (HAND ASM, $8000-$817A). Gate A PASS. |
| bank4 `$817B` selector | $817B table + $8199 entries + $81F0 selector + $820E routine (HAND ASM, $817B-$823D). Gate A PASS. |
| bank4 `$823E` clusters | $823E stubs + $8259/$8297/$82CF clusters (HAND ASM, $823E-$82E4). Gate A PASS. |
| bank4 `$82E5` blob + FF | $82E5 $C755 record blob + $FF run to $846F (HAND ASM, $82E5-$846F). Gate A PASS. |
| bank4 `$8470` palette/routine | $8470 entry table + $8500 words + $850C routine (HAND ASM, $8470-$851D). Gate A PASS. |
| bank4 `$851E` pointer tables | $851E prefix + $8523 main (odd-aligned) + $85A1 extra tables (HAND ASM, $851E-$861E). Gate A PASS. |
| bank4 `$861F` records | $861F records + FF separator (HAND ASM, $861F-$871A). Gate A PASS. |
| bank4 `$871B` FC sub-table | FC-marker table + FF run to $889F (HAND ASM, $871B-$889F). Gate A PASS. |
| bank4 `$88A0` enemy page 1 | First 256B copy page of $88A0 region (HAND ASM, $88A0-$899F). Gate A PASS. |
| bank4 `$89A0` enemy page 2 | Second 256B copy page -> $7100 (HAND ASM, $89A0-$8A9F). Gate A PASS. |
| bank4 `$8AA0` enemy page 3 | Third 256B copy page -> $7200 (HAND ASM, $8AA0-$8B9F). Gate A PASS. |
| bank4 `$8BA0` enemy page 4 | Fourth/last copy page -> $7300 (HAND ASM, $8BA0-$8C9F). Gate A PASS. |
| bank4 `$8CA0` records | $8C86 record tail + pointed records (HAND ASM, $8CA0-$8D45). Gate A PASS. |
| bank4 `$8D46` records + FF | Remaining pointed records + FF run to $93FF (HAND ASM, $8D46-$93FF). Gate A PASS. |
| bank4 `$9400` tables + `$95AD` rts | Dispatch word runs + byte tables + shared rts (HAND ASM, $9400-$95AD). Gate A PASS. |
| bank4 `$95AE` data | Lead data + word runs + byte tables (HAND ASM, $95AE-$9659). Gate A PASS. |
| bank4 `$965A` init bodies | $965A gate + $966B main init body (HAND ASM, $965A-$9700). Gate A PASS. |
| bank4 `$9701` update bodies | $9701 stub + $9704/$972E/$973D/$9798 bodies (HAND ASM, $9701-$97A2). Gate A PASS. |
| bank4 `$97A3` update bodies | $97A3/$97B5/$97CC/$97E1/$981C bodies (HAND ASM, $97A3-$98A9). Gate A PASS. |
| bank4 `$98AA` init bodies | $98AA/$98B9/$98F8 bodies + $996A sprite routine (HAND ASM, $98AA-$99D0). Gate A PASS. |
| bank4 `$99D1` update bodies | $99D1 main body + $9A28/$9A46/$9A73/$9A8B routines (HAND ASM, $99D1-$9AA9). Gate A PASS. |
| bank4 `$9B89` writer/routine | $9B89 data + $9B95 writer + $9BDD routine (HAND ASM, $9B89-$9C3E). Gate A PASS. |
| bank4 `$9C3F` routines/overlap | $9C3F/$9C45 routines + $9C7D overlap + $9CE3 group (HAND ASM, $9C3F-$9DED). Gate A PASS. |
| bank4 `$9DEE` sprite builder | Variants + $9E17 builder + FF run (HAND ASM, $9DEE-$9FFF). Gate A PASS. |
| bank4 `$A000` pointer tables | $A000/$A080 tables + $A0FC stub (HAND ASM, $A000-$A0FD). Gate A PASS. |
| bank4 `$A0FE` records + FF | Stream records + FF separator (HAND ASM, $A0FE-$A1F7). Gate A PASS. |
| bank4 `$A1F8` small-int tables | FC/00-separated int tables to $A2F5 (HAND ASM, $A1F8-$A2F5). Gate A PASS. |
| bank4 `$A2F6` records + FF | Stream records + FF run (HAND ASM, $A2F6-$A43F). Gate A PASS. |
| bank4 `$A440` records + FF | Stream records + FF run to $A63F (HAND ASM, $A440-$A63F). Gate A PASS. |
| bank4 `$A640` records + FF | Stream records + FF run to $A8FF (HAND ASM, $A640-$A8FF). Gate A PASS. |
| bank4 `$A900` pointer tables | Word-run table data (reader unproven) (HAND ASM, $A900-$A9B3). Gate A PASS. |
| bank4 `$A9B4` dispatch/data tables | Table continuation + $AAAD shared rts (HAND ASM, $A9B4-$AAAD). Gate A PASS. |
| bank4 `$AAAE` tables cont. | Table continuation to $ABA1 head (HAND ASM, $AAAE-$ABA0). Gate A PASS. |
| bank4 `$ABA1` init bodies | $ABA1 scan body + $ABE9 stubs + $AC00 main body (HAND ASM, $ABA1-$ACA1). Gate A PASS. |
| bank4 `$ACA2` stub/bodies | $ACA2 stub + $ACAD/$ACDA/$AD0E/$AD90 bodies (HAND ASM, $ACA2-$ADD6). Gate A PASS. |
| bank4 `$ADD7` variants/builder | $ADD7 stub + $ADE0/$AE11/$AE51 bodies (HAND ASM, $ADD7-$AED2). Gate A PASS. |
| bank4 `$AED3` init/update bodies | $AED3/$AF12/$AF26/$AF53/$AF5F bodies (HAND ASM, $AED3-$AF90). Gate A PASS. |
| bank4 `$AF91` init/update bodies | $AF91/$AFBA/$B003 bodies + $AFB4 overlap span (HAND ASM, $AF91-$B04C). Gate A PASS. |
| bank4 `$B04D` init/update bodies | $B04D/$B08D/$B0AA/$B0FE bodies (HAND ASM, $B04D-$B114). Gate A PASS. |
| bank4 `$B115` overlap/bodies | Overlap chunk + $B11F/$B140/$B154/$B16A dispatch bodies (HAND ASM, $B115-$B1BE). Gate A PASS. |
| bank4 `$B1BF` init/update bodies | $B1BF/$B1C8/$B1DE/$B20D/$B23F bodies (HAND ASM, $B1BF-$B265). Gate A PASS. |
| bank4 `$B266` tables/bodies | $B266 tables + $B292/$B33C/$B343 bodies (HAND ASM, $B266-$B361). Gate A PASS. |
| bank4 `$B362` init/update bodies | $B362/$B38A/$B3A8 bodies + $B398 table (HAND ASM, $B362-$B42B). Gate A PASS. |
| bank4 `$B42C` init/update bodies | $B42C/$B439/$B47D/$B485/$B48B/$B4AD bodies (HAND ASM, $B42C-$B53A). Gate A PASS. |
| bank4 `$B53B` init/update bodies | $B53B/$B5AE bodies + $B55D data span (HAND ASM, $B53B-$B655). Gate A PASS. |
| bank4 `$B656` init/update bodies | $B656/$B72C bodies (HAND ASM, $B656-$B7A7). Gate A PASS. |
| bank4 `$B7A8` FF padding | $FF run .res $8 (HAND ASM, $B7A8-$B7AF). Gate A PASS. |
| bank4 `$B7B0` dispatch/tick blocks | $B7B0 dispatch routine + tick blocks (HAND ASM, $B7B0-$B96C). Gate A PASS. |
| bank4 `$B96D` tick blocks | $B96D/$B991/$B9BF/$B9F4/$BA20 tick blocks (HAND ASM, $B96D-$BA53). Gate A PASS. |
| bank4 `$BA54` tick blocks | $BA54/$BAC0/$BADA tick blocks (HAND ASM, $BA54-$BB54). Gate A PASS. |
| bank4 `$BB55` tick blocks | $BB55/$BB5F/$BB71 tick blocks (HAND ASM, $BB55-$BC10). Gate A PASS. |
| bank4 `$BC11` tick blocks | $BC11-$BDCD tick blocks + overlap tables (HAND ASM, $BC11-$BDCD). Gate A PASS. |
| bank4 `$BDCE` tick blocks | $BDCE-$BEF5 tick blocks + overlap zones (HAND ASM, $BDCE-$BEF5). Gate A PASS. |
| bank4 `$BEF6` final code/table | $BEF6 routine + $BF00 table (HAND ASM, $BEF6-$BF5F). Gate A PASS. |
| bank4 `$BF60` FF padding | $FF run .res $10 (HAND ASM, $BF60-$BF6F). Gate A PASS. |
| bank4 `$BF70` reset tail | $BF70 reset entry + vectors (HAND ASM, $BF70-$BFFF). **BANK4 COMPLETE.** Gate A PASS. |
| bank4 `$9AAA` data/routines | Triplet data + $9AD4/$D385 bodies (HAND ASM, $9AAA-$9B88). Gate A PASS. |
| bank5 `$8000` opening | Data + $80EE/$812F $D385 routines + $817E routine (HAND ASM, $8000-$818E). Gate A PASS. |
| bank5 `$818F` routines | $818F tables + $81AD cluster + $8201 selector + $826A chain (HAND ASM, $818F-$82C6). Gate A PASS. |
| bank5 `$82C7` tables/records | $82C7 sub-tables + pointed records (HAND ASM, $82C7-$838F). Gate A PASS. |
| bank5 `$8390` records + FF | 8 record chunks + $FF run to $84CF (HAND ASM, $8390-$84CF). Gate A PASS. |
| bank5 `$84D0` pointers/routine | $84D0 chunk + $8500 ptr words + $850D tail + $851A table (HAND ASM, $84D0-$85A0). Gate A PASS. |
| bank5 `$85A1` extra table/records | 63-word $70xx table + $861F records + FF run (HAND ASM, $85A1-$871A). Gate A PASS. |
| bank5 `$871B` pattern/records | FC-group pattern table + records + FF run (HAND ASM, $871B-$889F). Gate A PASS. |
| bank5 `$88A0` copy page 0 | First 256B page of $88A0 1K copy region (HAND ASM, $88A0-$899F). Gate A PASS. |
| bank5 `$89A0` copy page 1 | Second 256B copy page -> $7100 (HAND ASM, $89A0-$8A9F). Gate A PASS. |
| bank5 `$8AA0` copy page 2 | Third copy page -> $7200 (code-like tail flagged) (HAND ASM, $8AA0-$8B9F). Gate A PASS. |
| bank5 `$8BA0` copy page 3 | Fourth/last copy page -> $7300; mid-instruction resume (HAND ASM, $8BA0-$8C9F). Gate A PASS. |
| bank5 `$8CA0` sta tail/routines | Operand tail + $8CA2/$8CBB/$8CE3/$8D64 routines (HAND ASM, $8CA0-$8D8C). Gate A PASS. |
| bank5 `$8D8D` overlap/copy | Dual-use table bytes + $8DBA/$8DD5/$8E0A routines (HAND ASM, $8D8D-$8E6E). Gate A PASS. |
| bank5 `$8E6F` routines/tables | $8E6F routine + $8EA1/$8EFB tables + $8F1B/$8F6B routines (HAND ASM, $8E6F-$8F8E). Gate A PASS. |
| bank5 `$8F8F` table/routines | $8F8F table + $8F9E/$8FB4/$8FF6 routines (HAND ASM, $8F8F-$9041). Gate A PASS. |
| bank5 `$9042` D385 routines | $9042 dispatch + $9058/$90AE tables + routines (HAND ASM, $9042-$9167). Gate A PASS. |
| bank5 `$9168` table/routines | $9168 table + $9173-$9255 routines (HAND ASM, $9168-$9258). Gate A PASS. |
| bank5 `$9259` ptr table/records | 18-word pointer table + records + FF run (HAND ASM, $9259-$93FF). Gate A PASS. |
| bank5 `$9400` tables + `$95AD` rts | Dispatch word runs + byte tables + shared rts (HAND ASM, $9400-$95AD). Gate A PASS. |
| bank5 `$95AE` tables/routines | $95AE tables + $962C/$963B/$9665 routines (HAND ASM, $95AE-$9694). Gate A PASS. |
| bank5 `$9695` routines | $9695 stubs + $969F builder + $9764/$9796 routines (HAND ASM, $9695-$97C3). Gate A PASS. |
| bank5 `$97C4` D385 dispatch | $97C6 dispatch head + 8-word table + idx bodies (HAND ASM, $97C4-$98E6). Gate A PASS. |
| bank5 `$98EB` D385 dispatch | $98EB index dispatch + 6-word table + bodies (HAND ASM, $98EB-$99DB). Gate A PASS. |
| bank5 `$99DC` table/routines | $99DC table + $99E2/$9A0F/$9A50/$9A77 routines (HAND ASM, $99DC-$9A84). Gate A PASS. |
| bank5 `$9E38` routines | $9E38/$9E42/$9E6B/$9EBF routines (HAND ASM, $9E38-$9FC3). Gate A PASS. |
| bank5 `$9FC4` table/routines | $9FC4 table + $9FD4 routine + $A058 stub (HAND ASM, $9FC4-$A05A). Gate A PASS. |
| bank5 `$A05B` routines | $A05B stub + $A075 dispatch routine (HAND ASM, $A05B-$A132). Gate A PASS. |
| bank5 `$A133` routine/table | $A133 routine + $A17B table + $A180 routine (HAND ASM, $A133-$A1C9). Gate A PASS. |
| bank5 `$A2A7` routines | $A2A7/$A2C4/$A31D/$A33B routines (HAND ASM, $A2A7-$A34E). Gate A PASS. |
| bank5 `$A34F` overlap/routines | Overlap table + $A35E/$A3C2 routines (HAND ASM, $A34F-$A46B). Gate A PASS. |
| bank5 `$A46C` overlap/routines | Overlap head/table + $A472/$A4C4/$A4E9/$A521 routines (HAND ASM, $A46C-$A54E). Gate A PASS. |
| bank5 `$A54F` FF padding | $FF run .res $B1 (HAND ASM, $A54F-$A5FF). Gate A PASS. |
| bank5 `$A600` S1 NMI/routines | Pointer table + $A610 NMI routine + $D385 dispatch routines (HAND ASM, $A600-$A7C0). Gate A PASS. |
| bank5 `$A7C1` S2 data table | Pure .byte data table (HAND ASM, $A7C1-$A8C0). Gate A PASS. |
| bank5 `$A8C1` S3 routines/data | $A8C1/$A8CF/$A918 routines + $A932 data records (HAND ASM, $A8C1-$A9A5). Gate A PASS. |
| bank5 `$A9A6` data records | $FD-terminated data records (HAND ASM, $A9A6-$AAE4). Gate A PASS. |
| bank5 `$AAE5` data/routines | Data span + $AB6D delay routine + $ABE5 dispatch routine (HAND ASM, $AAE5-$AC06). Gate A PASS. |
| bank5 `$AC07` routines/data | $AC07/$AC31/$ACFA routines + $AC11 data span (HAND ASM, $AC07-$AD5D). Gate A PASS. |
| bank5 `$AD5E` routines/data | $AD5E/$AD7C/$ADE0 routines + $AD64 data span (HAND ASM, $AD5E-$AE14). Gate A PASS. |
| bank5 `$AE15` routines/table | $AE15/$AE4A dispatch routines + $AEC1/$AEEE helpers (HAND ASM, $AE15-$AF18). Gate A PASS. |
| bank5 `$AF19` dispatch/records | $AF19/$AF1F dispatch head + $AF3D records (HAND ASM, $AF19-$AFEC). Gate A PASS. |
| bank5 `$AFED` records | $FF-terminated record + sub-records (HAND ASM, $AFED-$B08F). Gate A PASS. |
| bank5 `$B090` records | $2A/$2B sub-record run to $FF terminator (HAND ASM, $B090-$B226). Gate A PASS. |
| bank5 `$B227` routines | $D385 dispatch routines + $B24E/$B262 routine group (HAND ASM, $B227-$B302). Gate A PASS. |
| bank5 `$B303` routines | $B303 state machine + $D385 dispatch routines (HAND ASM, $B303-$B420). Gate A PASS. |
| bank5 `$B421` routines | Overlap head + state routines (HAND ASM, $B421-$B4FC). Gate A PASS. |
| bank5 `$B4FD` table/routines | $B4FD table + $B502/$B529/$B574/$B596 routines (HAND ASM, $B4FD-$B5B4). Gate A PASS. |
| bank5 `$B5B5` routines | $B5B5/$B5D8/$B603/$B63C routines (HAND ASM, $B5B5-$B677). Gate A PASS. |
| bank5 `$B678` routines | $B678 state routine + input state machine (HAND ASM, $B678-$B830). Gate A PASS. |
| bank5 `$B831` routines | $B831 shared-tail + $B8D1 routines (HAND ASM, $B831-$B910). Gate A PASS. |
| bank5 `$B911` routines/data | $B911/$B931/$B960 decompressor routines + $B958 data (HAND ASM, $B911-$BA17). Gate A PASS. |
| bank5 `$BA18` routines/tables | $BA18 decompressor driver + $BAC5 tables (HAND ASM, $BA18-$BB14). Gate A PASS. |
| bank5 `$BB15` FF padding | $FF run .res $80 (HAND ASM, $BB15-$BB94). Gate A PASS. |
| bank5 `$BB95` sparse/records | Sparse table + $BBF5/$BC19 records (HAND ASM, $BB95-$BCBE). Gate A PASS. |
| bank5 `$BCBF` records | $BCBF/$BD55 records + $BD75 data (HAND ASM, $BCBF-$BDA0). Gate A PASS. |
| bank5 `$BDA1` FF padding | $FF run .res $1BF (HAND ASM, $BDA1-$BF5F). Gate A PASS. |
| bank5 `$BF60` data table | Bank5-unique 16B table (HAND ASM, $BF60-$BF6F). Gate A PASS. |
| bank5 `$BF70` reset tail | $BF70 reset entry + vectors (HAND ASM, $BF70-$BFFF). **BANK5 COMPLETE - ALL BANKS COMPLETE.** Gate A PASS. |
| bank5 `$A1CA` routines/table | $A1CA/$A234 routines + $A210 table (HAND ASM, $A1CA-$A2A6). Gate A PASS. |
| bank5 `$A133` routine/table | $A133 routine + $A17B table + $A180/$A188 routines (HAND ASM, $A133-$A1C9). Gate A PASS. |
| bank5 `$9A85` overlap/routines | Overlap table + $9A8D/$9AF5/$9B07 routines (HAND ASM, $9A85-$9B39). Gate A PASS. |
| bank5 `$9B3A` routines | $9B3A-$9BC8 routine chain (HAND ASM, $9B3A-$9BD1). Gate A PASS. |
| bank5 `$9BD2` routines | $9BD2-$9CC9 routines + $9C99 sprite routine (HAND ASM, $9BD2-$9CFA). Gate A PASS. |
| bank5 `$9CFB` routines | $9CFB stubs + $9D2C routine + $9D77-$9E37 group (HAND ASM, $9CFB-$9E37). Gate A PASS. |
| bank5 `$9E38` routines | $9E38/$9E42/$9E6B/$9EBF routines + $9E67 table (HAND ASM, $9E38-$9FC3). Gate A PASS. |
| bank6 `$8000` opening | APU-init routine + $8017 tables + $810F helpers (HAND ASM, $8000-$8159). Gate A PASS. |
| bank6 `$815A` sound | $815A-$821B sound entries/dispatcher (HAND ASM, $815A-$8269). Gate A PASS. |
| bank6 `$826A` song load | $826A update + $8289 song select + $82EF header load (HAND ASM, $826A-$8346). Gate A PASS. |
| bank6 `$8347` tick | $8347 channel tick + $84D9 rts/table overlap (HAND ASM, $8347-$84D9). Gate A PASS. |
| bank6 `$84DA` song tables | Index stream + 8 records + stream head (HAND ASM, $84DA-$863C). Gate A PASS. |
| bank6 `$863D` stream rest + FF | Stream spans to $878B + $FF run to $8FFF (HAND ASM, $863D-$8FFF). Gate A PASS. |
| bank6 `$9000` routines | $9000 driver + $9031/$9042/$907F helpers (HAND ASM, $9000-$90E8). Gate A PASS. |
| bank6 `$90E9` tables | Table region (bases $914D/$918F/$9190/$90F8/$917B) (HAND ASM, $90E9-$920A). Gate A PASS. |
| bank6 `$920B` dispatchers | $920B/$92F4 dispatchers + tick routines (HAND ASM, $920B-$93AD). Gate A PASS. |
| bank6 `$93AE` tick block | $93AE block + $9408/$9515 dispatchers (HAND ASM, $93AE-$954B). Gate A PASS. |
| bank6 `$954C` tick block | $954C block + $95B2 dispatcher (HAND ASM, $954C-$9639). Gate A PASS. |
| bank6 `$963A` tables | Table region (19 verified bases) (HAND ASM, $963A-$9793). Gate A PASS. |
| bank6 `$9794` tick blocks | $9794 routines + tick blocks (HAND ASM, $9794-$990A). Gate A PASS. |
| bank6 `$990B` dispatcher | $990B dispatcher + trampolines + $99A2 block (HAND ASM, $990B-$9A1F). Gate A PASS. |
| bank6 `$9A20` tick blocks | Five parallel tick blocks (HAND ASM, $9A20-$9B17). Gate A PASS. |
| bank6 `$9B18` loaders | $9B18 reset/select + 4 song loaders (HAND ASM, $9B18-$9C86). Gate A PASS. |
| bank6 `$9C87` tick complex | 4 channel blocks + FF run to $9FFF (HAND ASM, $9C87-$9FFF). Gate A PASS. |
| bank6 `$A000` song tables | Mode-0 index stream + records + stream head (HAND ASM, $A000-$A1A1). Gate A PASS. |
| bank6 `$A1A2` stream cont. | Stream blob spans to $A326 pointer (HAND ASM, $A1A2-$A325). Gate A PASS. |
| bank6 `$A326` stream rest | Mode-0 rest + mode-1/2 head (HAND ASM, $A326-$A41F). Gate A PASS. |
| bank6 `$A420` mode-1 streams | Mode-1 stream blob to $A57C pointer (HAND ASM, $A420-$A57B). Gate A PASS. |
| bank6 `$A57C` mode-3/4 head | Stream rest + mode-3/4 head (HAND ASM, $A57C-$A6BD). Gate A PASS. |
| bank6 `$A6BE` streams S1 | Mode-3/4 streams to $A845 pointer (HAND ASM, $A6BE-$A844). Gate A PASS. |
| bank6 `$A845` stream rest/index | Blob rest + mode-4 index stream (HAND ASM, $A845-$A95F). Gate A PASS. |
| bank6 `$AB06` stream rest + transplant | Final streams + FF run + bank1-identical reset tail; **bank6 COMPLETE** (HAND ASM, $AB06-$BFFF). Gate A PASS. |
| bank6 `$A57C` mode-3/4 head | Stream rest + mode-3/4 index/records (HAND ASM, $A57C-$A6BD). Gate A PASS. |
| bank2 `$9019` blob/routines | Last-record blob + $938F loop routine + $93BA pointer fetch (HAND ASM, $9019-$93FF). Gate A PASS. |
| bank2 `$9400` dispatch tables | Enemy init/update word tables + byte tables; $95AD type33-init rts (HAND ASM, $9400-$95AD). Gate A PASS. |
| bank2 `$96B3` routines | $96B3/$96BF/$96F3 routines + $9709 dedup + $9732 main (HAND ASM, $96B3-$97F2). Gate A PASS. |
| bank2 `$97F3` routines | $97F3/$9805/$98BA/$98C7 routine cluster (HAND ASM, $97F3-$990D). Gate A PASS. |
| bank2 `$990E` routines | $9910/$9950/$9960/$9987 routine cluster (HAND ASM, $990E-$99D1). Gate A PASS. |
| bank2 `$9B88` routines | $9B8B/$9B96/$9BCB/$9C1C/$9C66 routines (HAND ASM, $9B88-$9C89). Gate A PASS. |
| bank2 `$9C8A` routines | $9C8A/$9CA3 facing routines + $9CBE state machine (HAND ASM, $9C8A-$9D0C). Gate A PASS. |
| bank2 `$9D0D` routines | $9D13 countdown + $9D33 main routine (HAND ASM, $9D0D-$9DDD). Gate A PASS. |
| bank2 `$9DDE` routines | $9DDE/$9DEB/$9DFC tails + $9E0E main routine (HAND ASM, $9DDE-$9E7B). Gate A PASS. |
| bank2 `$9E7C` routines | $9E7C/$9E84/$9EE1/$9F7D routine cluster (HAND ASM, $9E7C-$9F84). Gate A PASS. |
| bank2 `$9F85` FF run | Single .res $7B,$FF run to $9FFF (HAND ASM, $9F85-$9FFF). Gate A PASS. |
| bank2 `$99D2` routines | $99D2-$9AF0 routine cluster (HAND ASM, $99D2-$9B08). Gate A PASS. |
| bank2 `$9B09` routines | $9B09/$9B24/$9B3F/$9B56 routines (HAND ASM, $9B09-$9B87). Gate A PASS. |
| bank2 `$9610` routines | $9610/$961B bodies + $9627/$9632/$9648 variants + $967E sprite routine (HAND ASM, $95AE-$96B2). Gate A PASS. |
| bank1 `$8107`/`$81A7` | Data + routine (HAND ASM, $8107-$81F5): pointer/pattern data, $81A7 attr-row fetch via $819B,x ptr. Gate A PASS. |
| bank1 `$8000`/`$80EE` | Extra table + routine (HAND ASM, $8000-$8106): $8000 pointer table, pattern data, $80EE $0730 gate -> $D385. Gate A PASS. |
| bank0 `$8000`/`$80E5` | Data + routine (HAND ASM, $8000-$813F): 229B data ($80D5,x table), $80E5 gate/copy/$58-$A0 chain -> $0250-$025F. Gate A PASS. |
| bank7 `$FE00`/`$FED0` | Final tail (HAND ASM, $FE00-$FF6F): data + $FE87 timer copy, $FED0 x13 accumulator loop, $FF padding — **bank7 complete**. Gate A PASS. |
| bank7 `$FD00` sprite data | Sprite pattern data slice 11 (HAND ASM, $FD00-$FDFF): 256B .byte data; 368B remain to $FF70. Gate A PASS. |
| bank7 `$FC00` sprite data | Sprite pattern data slice 10 (HAND ASM, $FC00-$FCFF): 256B .byte data; 624B remain to $FF70. Gate A PASS. |
| bank7 `$FB00` sprite data | Sprite pattern data slice 9 (HAND ASM, $FB00-$FBFF): 256B .byte data; region continues beyond $FC00. Gate A PASS. |
| bank7 `$FA00` sprite data | Sprite pattern data slice 8 (HAND ASM, $FA00-$FAFF): 256B .byte data; region continues beyond $FB00. Gate A PASS. |
| bank7 `$F900` sprite data | Sprite pattern data slice 7 (HAND ASM, $F900-$F9FF): 256B .byte data; repeating frame region continues beyond $FA00. Gate A PASS. |
| bank7 `$F800` sprite data | Sprite pattern data slice 6 (HAND ASM, $F800-$F8FF): 256B .byte data; region continues beyond $F900. Gate A PASS. |
| bank7 `$F700` sprite data | Sprite pattern data slice 5 (HAND ASM, $F700-$F7FF): 256B .byte data; region continues beyond $F800. Gate A PASS. |
| bank7 `$F600` sprite data | Sprite pattern data slice 4 (HAND ASM, $F600-$F6FF): 256B .byte data; region continues beyond $F700. Gate A PASS. |
| bank7 `$F500` sprite data | Sprite pattern data slice 3 (HAND ASM, $F500-$F5FF): 256B .byte data; region continues beyond $F600. Gate A PASS. |
| bank7 `$F400` sprite data | Sprite pattern data slice 2 (HAND ASM, $F400-$F4FF): 256B .byte data; region continues beyond $F500. Gate A PASS. |
| bank7 `$F300` sprite data | Sprite pattern data slice 1 (HAND ASM, $F300-$F3FF): 256B .byte data; region continues beyond $F400. Gate A PASS. |
| bank7 `$F26C`/`$F27D`/`$F2D3` | Tables + probe routines (HAND ASM, $F26C-$F2FF): $F26C/$F270/$F274 tables, $F27D $C8,y bit builder + $CC,y, $F2D3 $02 accumulator. Gate A PASS. |
| bank7 `$F1B5`/`$F1F4` | Attr helper + builder (HAND ASM, $F1B5-$F26B): $F1B5 $040E,x attr, $F1D7 cull loop, $F1F4 dual-table ($6ED4/$EE51) tile builder -> $F1B5/$F1D7. Gate A PASS. |
| bank7 `$F10C`/`$F113` | Table + tails (HAND ASM, $F10C-$F1B4): 6B table, $F113 $F0C6/$EF08 dispatch, $F13C tile chain, $F17E $0A/$AF variant tails. Gate A PASS. |
| bank7 `$F027`/`$F0C6` | Builder tails (HAND ASM, $F027-$F10B): $F027 ore/inc/$F0C6 + $05DD divide tiles, $F0A8/$F0CC $F216/$F1F4 entries, $F0E0 $EBB0,x OAM writes. Gate A PASS. |
| bank7 `$EF11` | Builder dispatch + tails (HAND ASM, $EF11-$F026): $6DD5 rol/$6E65 ptr -> jmp ($000E) tails $EF4C/$EF90/$EFC4/$EFD2/$EFF2, $EFE9 table adjust. Gate A PASS. |
| bank7 `$EE51`/`$EEB2` | Tables + sprite head (HAND ASM, $EE51-$EF10): 97B tables ($EEAD,x offsets), $EEB2 $18 gate/$EF11 probe, $EEC7 $F216 composer dispatch, $EF08 tail. Gate A PASS. |
| bank7 `$ED7A` | OAM builder (HAND ASM, $ED78-$EE50): $EB25,x tiles -> $0201/y, $80==4 $F2D3 pixel path, $9F flip path, attribute/tile/bit-loop writes $0200-$020E,y. Gate A PASS. |
| bank7 `$EBF0`/`$ED02` | Sprite updater (HAND ASM, $EBF0-$ED77): $F27D switch, box adjust, $EB97,x dispatch, $0209,y sweep, type 5/7/8 OAM paths, $ED02/$ED67 tails. Gate A PASS. |
| bank7 `$EB25`/`$EBB8` | Tables + OAM writer (HAND ASM, $EB25-$EBEF): 147B tables ($F5 patterns, $EBB0 table), $EBB8 $0208-$020B OAM writes gated by $C8/$12/$050C. Gate A PASS. |
| bank7 `$EA32`/`$EAE8` | Probe builder + tables (HAND ASM, $EA32-$EB24): $EA32 $E1BE probes x3 + mirrors, $EAA0-$EAE7 tables, $EAE8 ptr builder ($EAA0/$EAE0/$EAE4/$EAC0 indexed, bit-trick $40 path). Gate A PASS. |
| bank7 `$E971`/`$E975`/`$E9A2`/`$E9D8` | Box builders (HAND ASM, $E971-$EA31): $E971/$E99C/$E9D4 tables, $E975/$E9A2/$E9D8 box variants, $E9F9 overlap scan, $EA14 slot+7 probe gate. Gate A PASS. |
| bank7 `$E8FA`/`$E942` | Tables + box builder (HAND ASM, $E8FA-$E970): 72B quartet tables, $E942 $6E1D,y<<2 -> $04/$05/$06/$07 box from $CD/$2A,x. Gate A PASS. |
| bank7 `$E870`/`$E880` | Table + type resolve (HAND ASM, $E870-$E8F9): $E870 16B table, $E880 $6DD5/$6DF9 resolve ($05DE,x counter, $048E,x), $E8D5 box, $E8E7 facing flip. Gate A PASS. |
| bank7 `$E771` | Pickup subroutine (HAND ASM, $E771-$E86F): $AF&$7F band dispatch (<8/$0728/=8/9-13 via $E880+$E7E6,y/$0E-$0F counters/>=`$10` spell flags + XP), exits via $DD47. Gate A PASS. |
| bank7 `$E66D`/`$E677` | Table + dispatcher (HAND ASM, $E66D-$E770): $E66D table, $E677 gates/probes, $E6AE release paths, $E723 touch timer ($E66C,y table), $E755 band clears. Gate A PASS. |
| bank7 `$E556`/`$E5BA` | Dispatch + box builder (HAND ASM, $E556-$E66C): $E556 dispatch ($E5F3/$E9D8/$E975/$E2EF, $E556,y table), $E59C tables + $E5BA builder, $E617 scan. Gate A PASS. |
| bank7 `$E469`/`$E4D9` | Box setup + dispatch (HAND ASM, $E469-$E555): $87/$6D17 box setup, $E48A scan ($E4BC params), $E4D9 dispatch ($E942/$E975/$E9F9, $A8 bit4, $E538 $E771 path). Gate A PASS. |
| bank7 `$E36A`/`$E371`/`$E3B9` | Knockback + collision dispatch (HAND ASM, $E36A-$E468): $E36A tables, $E371/$E399 facing ($DC91), $E3B9 dispatch ($E469/$E9D8/$E9F9), $E413/$E431 via $E42E,y table, $E442 tail. Gate A PASS. |
| bank7 `$E292`/`$E2F4` | Allocator + damage (HAND ASM, $E292-$E369): $041A slot scan -> $042E/$0433/$0438 mirrors; $E2F4 damage resolution ($6DD5/$6DF9 gates, $E2AE dmg table overlapping allocator rts). Gate A PASS. |
| bank7 `$E19E`/`$E1B8`/`$E1E6` | Timer check + clamp (HAND ASM, $E19E-$E291): $13/$29/$19 gate -> inc $0736, $E1B8 probe loop, $E1E6 $0480 clamp vs $5D/$4B mirrors. Gate A PASS. |
| bank7 `$E030`/`$E079` | Anim-timer cluster (HAND ASM, $E030-$E19D): $29 timer loop via $E070, $E04E table, $E079 stage-check chain ($03 vs $8520-series), $E0E6/$E0FC paths, $E12B coordinate pair, $E16F state clears. Gate A PASS. |
| bank7 `$DEBE`/`$DF01` | Integrator wrappers + unpack (HAND ASM, $DEBE-$DF5D): $DEC8/$DECE wrappers, $DED4 dual-integrate, $DEE7 stream tail, $DF01 coordinate unpack, $DF3F divide, store tails. Gate A PASS. |
| bank7 `$D477`/`$D548`/`$D56D` | Death/anim cluster (HAND ASM, $D477-$D58E): $05E8 countdown + $074F bit, vblank-wait scroll latch, $CF30/$903A/$D5A7 call chain, $D548 sprite writer, $D56D dispatch tail. Gate A PASS. |
| bank7 `$D39A`/`$D3CC`/`$D3E9` | Death-check cluster (HAND ASM, $D39A-$D476): $FF padding, $D3CA stub, $D3CC $0494 gate, $D3E9 anim timers, $D433 lifecounter chain. Gate A PASS. |
| bank7 `$D346`/`$D367`/`$D382` | Joypad poll (HAND ASM, $D346-$D399): double-read debounce ($F5/$F7), controller shift reader, $D385 dispatcher entries ($D382 index=$073D*2, $D385 index=A). Gate A PASS. |
| bank7 `$D2EC` | Stream upload engine (HAND ASM, $D2EC-$D345): ($00) ptr blocks [hi,lo,ctrl,data...]; $FF=end (to $D2EB rts), $4C=new ptr; ctrl bit7->$2000 inc32, bit6=RLE (pre-increment), bits5-0 count (0=256). Mirrors Machine::upload_stream. Gate A PASS. |
| bank7 `$D19B`/`$D1CE`/`$D205`/`$D24C`/`$D266`/`$D280`/`$D2BE` | Integrators + clears (HAND ASM, $D19B-$D2EC): gravity/X/Y integrators (match staging integrate_object), shadow hide, screen clear stubs, zero-fill pages, VRAM clear routine. Gate A PASS. |
| bank7 `$D0B8`/`$D120`/`$D15C` | Stream + stage-9 loop (HAND ASM, $D0B8-$D19A): fixed $0302 stream data, $96A8 double-call tail, $D120 loop ($9A04 + $D625 spawn checks), detectors $D15C/$D168/$D174. Gate A PASS. |
| bank7 `$CFFC`/`$D04D` | Link + palette builder (HAND ASM, $CFFC-$D0B7): $8817 unpack, $C690/$CFEC calls; $D04D bank6 dispatch (3-word table) + $7919/$79A9 palette stream builder with $FF replacement. Gate A PASS. |
| bank7 `$CF21`/`$CF52` | Stubs + screen-link (HAND ASM, $CF21-$CFFB): bank-cycle stub; $CF2F index helper; $CF3B $D382 stub (5-word table); $CF52 link routine ($6AFC selects, $0748 adjust, $D03D gate, $CFB2 alternate). Gate A PASS. |
| bank7 `$CD40` | Boot-copy head (HAND ASM, $CD40-$CE76): bank select ($C4B7/$0706/$070A -> $FFCC), $CD23 ptr setup, $88A0 pages -> $7000, $8508 pages -> $7C00, ($00) pages -> $6A00, $800E palette + mode>=3 variant. Matches staging::boot_copy_chunk. Gate A PASS. |
| bank7 `$CCAF`/`$CD1F` | Link-adjust cluster (HAND ASM, $CCAF-$CD3F): $6A00/$6ABD bit adjusts on $73/$74 converging at $CCF9; $CD1F stub by $0738-series ($D15C/$D385, 3-word table) + $CD2A byte table. Gate A PASS. |
| bank7 `$CC0F`/`$CC97` | Link routine (HAND ASM, $CC0F-$CCAE): $CB32-table compare -> $8409/$6A7E link record, $CC50 stage-init block, $CC89 alternate; $CC97 $6A7E unpack helper. Gate A PASS. |
| bank7 `$CB32`/`$CB38` | Screen-link cluster (HAND ASM, $CB32-$CC0E): jmp-$C920 stub; $CB38 link setup from $6A3F/$6A00/$6ABD tables indexed by $0748 (screen-transition link selection feeding $0561 successors via $0706/$0707). Gate A PASS. |
| bank7 `$CA85`/`$CB18` | Input-edge cluster (HAND ASM, $CA85-$CB31): $F7 vs $0744 nibble compare -> clears/$CF30 gate/$C358 params or $6974 copy + $0488 toggle; $CB18 $0783 helper; $CB27 bank tail. Gate A PASS. |
| bank7 `$CA1B`/`$CA24` | Stub + reset routine (HAND ASM, $CA1B-$CA84): jsr $D382/rti + table bytes; $CA24 clears stage state ($074C/$0524/$0525/$DE/$048D, $05C3 fill), $0700 countdown path ($0501=$F0, inc $0726/$073D, $0725=9 via $CA17, $0775/$0776/$0756/$0755=0); $CA6C/$CA72 tails. Gate A PASS. |
| bank7 `$C9A5` | Spawn routine (HAND ASM, $C9A5-$CA1A): free $B6 slot scan (5..0), $C2A6 gate, slot init fields; $C9ED tail routine with overlapped $C9EA mask table. Gate A PASS. |
| bank7 `$C944`/`$C95D`/`$C989` | Buffer-select (HAND ASM, $C941-$C9A4): ptr from $C93C/$C940 tables by $0717&3 (overlaps table tail at $C941); $C95D jsr $C988 (rts-tail no-op) + $0730/$010A bit merge; $C989 $E0-nibble expand. Gate A PASS. |
| bank7 `$C89D`/`$C912`/`$C927` | Pairs interpreter (HAND ASM, $C89D-$C940): ($D4) pair walk via $C988/$C95F, $D0-continue, hi-nibble dispatch: $C912 (6-word $80EE/$9B86 bank1 table), $0F -> $C9A5 spawn, else $C927 (7-word $812F/$9BCB/$D000 table). Gate A PASS. |
| bank7 `$C819`/`$C82B` | Buffer-select + placement (HAND ASM, $C819-$C89C): $D385 by $0707 (6-word bank1 table), placement windows via $C735 masks/$010E, $40-skip/$42-write-only rules, $010D attr row. Gate A PASS. |
| bank7 `$C755` | Record interpreter (HAND ASM, $C755-$C818): header unpack from rec[2] ($0731/$0486/$010C), jsr $C819, column loop via $C95C/$C947 with $0F-skip + dey backtracks, $C82B placement, 64-col bound. Gate A PASS. |
| bank7 `$C722`/`$C735` | Tails (HAND ASM): $073D=0/inc $0726 -> jmp $CF05; $0726=0 -> jmp $CF05. $C735 tile-pattern table 32B (HAND .byte). Gate A PASS. |
| bank7 `$C62F`/`$C643`/`$C690` | Tail cluster (HAND ASM): bank-switch tails ($FFB1/$FFC5/$FFC9), inc-$0736 stub, $C643 screen-link ($6AFC,y by $0561*4+1+($0743==8) -> $0561/$3B/$072A/$0733/$0732, jsr $C690, inc $0705, jmp $C722), $C690 scroll params (port in staging::compute_scroll_params), $C6EF/$C70B/$C718 stage tails. Gate A PASS. |
| bank7 `$C4CB` | Screen-setup dispatcher (HAND ASM, $C4CB-$C62E): $2000=$30, MMC1 ctrl $0F via $FF9D, $FFC9 bank latch, $D29C -> $FD/$0747/scroll-state zero, tables $C4BD/$C4C3/$C4C7 by ($0707,$0706) -> $D4/$D6 words by $0561, $075A>=2 table-offset add + unconsuming loop, 4x$D0 buffer fill ($40/$42 by rec[2]&$70), extra-record pre-pass via $8000,x ptrs (rec[3]&7), $C755+$C89D, $C947 tail-fill loop by rec[1]&$1C ($C4AF/$C4A7), epilogue ($071B/$071F/$0720/$071C/$0721/$0740/$0722, $697B/$6982 -> $0732-$0735), jmp $C722. Gate A PASS. |
| bank7 `$C449` | Fixed streams (HAND .byte data): 4 palette/screen $D2EC streams at $C449/$C458/$C47C/$C490 (all $3F00 uploads); $C4A4 jmp $C722 stub; $C4A7/$C4AF overlay tables for $C5DA tail fill. Gate A PASS. |
| bank7 `$C3B5`/`$C3E6`/`$C410` | Copy routine (HAND ASM): $6958->$0302 (20B rev), $07A1->$0305 (8B rev), $0314=$0700+$D0, $0501=$70, inc $0738/rts. $C3E6: $0726=0 -> inc tail; else $C3F5 Link placement ($29=$50,$CC=$78,$80=3, halves $9F/$C8/$13/$11/$90) jmp $EC02. $C410 stub by $0738-series (4-word table); $C41E body $075F select -> jmp $C3F5. Gate A PASS. |
| bank7 `$C38D`/`$C397` | Dispatch stubs (HAND ASM): by $0736 (2-word table $CD19/$C33C) and by $0738-series via $D15C (4-word table $C3A5/$C3B5/$C3E6/$C3ED); $C3A5 body sets $0725=$0C/$0760=0/inc $0726 -> jmp $C3E2. Gate A PASS. |
| bank7 `$C34F`/`$C364`/`$C388` | $C34F body (HAND ASM): $FFC5/$D293/$AA08, $0700=3, inc counters. $C364 dispatch stub by $0736 (6-word table) with $C378/$C37C/$C382 tails via $C388 (lda #5; jmp $FFCC) to $8B50/$8B69/$8BBF. Gate A PASS. |
| bank7 `$C31E` | Stage dispatch stub (HAND ASM): jsr $D168, jsr $D385, 12-word inline table; $C33C target (bank5 via $FFCC, $FFB1, $0100=$80, $076C=0). Gate A PASS. |
| bank7 `$C2E6` | Stage dispatch by $0736 (HAND ASM): jsr $D168 (stage-change detector, returns $0736 in A), jsr $D385, 25-word inline table (idx $0736). $D168/$D174 helpers decoded: cmp+store stage vars ($0736/$0737, $076C/$076D), on change clear $073B/$0738/$073D (and $073C/$0736 for $076C path via $D24C). Gate A PASS. |
| bank7 `$C2CA` | Stage-dispatch stub (HAND ASM): $0727/$0729=0, jsr $D174, jsr $D385 with 7-word inline table ($C34F $C2E6 $C31E $CB27 $C364 $C38D $C410). Gate A PASS. |
| bank7 `$C245`/`$C258`/`$C2B3` | Router (HAND ASM): cmp #$05; bcs $C220; jmp $B082 via $FFC9. Copy helper $C258: ($0E),y -> $053E,x/$054C,x. $C265 ptr table ($0600 page, idx via $CF30), mask tables $C285-$C291. $C295/$C2A5: fetch byte via $C2B3 ($00),y bit by $0561>>1, AND mask (store variant). Gate A PASS. |
| bank7 `$C1B6`/`$C1CD` | CHR cycler (HAND ASM): $07AB+=$D8; on overflow bank6 via $FFCC, jsr $9000, jmp $FFC5. Walk check (HAND ASM): jsr $FFC5; $0736==$0B -> jsr $C1DD (gate: $CF30==1, $056B==2, $0561==6, $3B>=2, $0796 bit0 -> $0524=1, jmp $A7AB) then jmp $FFC9; else $C220: $D385 inline tables by $0524 (bank0 words) or $C233 cmp/$9D54. Gate A PASS. |
| bank7 `$C07B` | NMI handler (vector), HAND ASM in asm/zelda2.s ($C07B-$C1B5, Gate A PASS): php/bit $0100 guard -> $C060 save-tail / $C077 plp+jmp $A610; $FF ctrl bits | $0747 -> $2000; $FE mask ($0726/$0768 select) -> $2001; scroll zero + $4014 DMA; $FD82 if $07AE; stream ptr $C03D[$0725*2] -> jsr $D2EC; palette addr $3F00 latch; scroll $FD/$FC -> $2005 (unless $0768); $FE -> $2001; $0725 dec + $0301+x=0/$0302+x=$FF (x=$C05D[y]); jsr $C1C1 (bank6 + $9000), $F7->/bin/bash744, jsr $D346; $DE/$0729 gates -> jsr $C1CD; $074C/$0524-gated $0500 counters + inc $0012 + $051A ror flags; jsr $D250/$C2CA; exit: latch, $FF|=$80 -> $FF/$2000, pla/rti |
| bank7 `$C182` | `INC $12` — gated frame-counter increment in NMI handler (path via `$074C`/`$0524` checks at `$C14E-$C169`). |
| bank0 `$A7B1` | Main-loop sprite-0 wait: `BIT $2002 / BVC` (V = sprite-0-hit flag), then scroll writes and `INC $12` at `$A7CD`, every-8th-frame sprite-shadow update. Explains stall without PPU rendering (see STATUS). |
| `$FF` (zp) | PPU control shadow + NMI flag (bit7 handshake between NMI handler and main loop). |
| `$12` (zp) | Per-frame counter incremented in both NMI (gated) and main-loop paths above. |
| bank5 `$A73D` | Sprite-0 wait variant in bank5 main loop: `BIT $2002 / BVC $A73D`, delay loops, then `$2000`/`$2006` split writes. |
| OAM sprite 0 (title) | Shadow `$0200`: y=127, tile=240, attr=1, x=248 (verified via DMA'd OAM dump). Hit at scanline 128; split `$2006` writes land line 143 dots 275/287 ($2006=$2A00, $2000=$32→$B2 pattern-table switch) — from bus write log with dot timestamps. |
| Title data tables (bank5) | Palette 32B @ `$AF40`; OAM shadow 256B @ `$A7C1` (DMA source). Title sprite attr animation: entries 53-63 every 8 frames, 26-52 every 16 (attr low-2 bits +1). Title NT stream @ `$AF61` (ptr `$A600[4]` via `$A610`/`$0725`=4; `$D2EC` blocks to `$FF` @ `$B22C`) PORTED in z2-core `upload_bank5_stream` (f8 `$AF61-$AF74` partial, f9 remainder; Python sim byte-exact vs former `TITLE_NT_*` statics, goldens PASS). Boot OAM stage-1 = `$D24C` shadow-hide (`$F8` every 4th `$0200` byte) PORTED (was `OAM_STAGE1` static). File-select NT stream @ bank5 `$BC19` (copied to SRAM `$7F00` by `$B24E`, run via `$A600[5]`/`$D2EC`; patched at `$B5EA`/`$B623`/`$B663`, `$B8D2` divmod) PORTED in z2-core (rel6 `$D2BE` fill, rel8/rel9 mid-blk5 split; sim-exact vs former `FS_NT_*` statics). FS OAM: rel1 `$D250` hide-from-entry1, rel9 `$B384` builders (`$B574` sprite0/`$B596` entries3-5/`$B5B5` entries6-8) PORTED (probe OAM byte-equal f151/f159). Created-slot entry re-runs stage0: `$BA18` commit (rel2-4, markers `$69/$A5` at `$7400/$7498/$773A`) + `$BA40` refresh (rel7-9 `$5A`) + `$B24E` fill/stream PORTED (scout block001; `$BCBF/$BD55` never execute). Boot SRAM = `$B960` fresh init (`$BAE3` template + `$BB15` stream → $74xx slots, phased f1/f2) PORTED (scout block003; not `$CD40`). |
| Name registration (REGISTER YOUR NAME) | Entered via Start on SELECT default cursor ($19=3 REGISTER, $073E=2 select → $073E=1 name). Routine bank5 `$B677+`: cursor grid col `$1F` (0-10), row `$20` (0-3), name pos `$1E` (0-7 wraps), repeat `$22`, held `$21`; letter table bank5 `$BD75` (44 entries: A-Z, symbols, `$F4` at (3,10)); A (`$F5&$80`) stores letter to SRAM name buffer (ptr table `$B23C`, slot `$19`); cursor sprite = OAM 17 (`$23/$25` pix coords), name-pos indicator = OAM 1. Ruled out by probing: A on (3,10)/(2,5), Start after full name, B after wrap. Exit condition in `$073E` stage machine (`$B433`, `$B3F0`) — TBD. Decorative sprites 1/17 animate (series assets). PORTED 2026-12-11 (scout block002): rel3 `$B24E` pristine recopy + `$D2BE` fill, rel4/5 `$BCBF` stream split 71/112, rel5 `$B678` interactive OAM build, letters via `$BD75` store + `$B529` at `$20CD` (tap+1); `$BD55` never runs in name entry. Select (`$F5&$20`) cycles `$19` in name mode; Start+`$19`=3 exits name→SELECT (probed). |
| Pause (gameplay Start) | Status screen: single-segment scroll (t=0x081E at entry, ctrl 0x32→0xB2 at line32, mask 0x18, CHR bank16). Unpause Start → 50-frame wipe back; rendering stays pause-style while scroll static (z2-nes) — FCEUX resumes segmented sooner (divergence documented in STATUS). Jump: vy=-4px/f, gravity tick every 4th frame, ground y=176, overshoot landing; sprite Y offset -4 while rising with tile72. |
| Spawn right-edge transition | Completes with minimal Right-hold script (no jump/attack/pause): loader stages `$0736` 5→11→2→5→9→11, `$0561`=39 (next screen), chained transitions every ~300f walking (backdrop windows in z2-core render_gameplay). Earlier deadlock (`$0736`=5, checkerboard NT) was Link death from attack-walking into the bird enemy (~f900, `$70` magic→0) — game-over state in both emulators, not a loader bug. |
| Gameplay entry flow | Name exit: letters entered, Select-cycle `$19`→3, Start → SELECT with slot created (NT variant, fairy slot0 y=64). Start on created slot0 → load stages (`$0736` 17→20→9→10→11, NT uploads, CHR bank 2, mirroring→vertical during load). Gameplay render: status segment lines0-31 (scroll 0, ctrl 0x30), main from line32 (series scroll/ctrl48), NMI bit at line143. Link camera-fixed x=120 while walking right at spawn (tree collision in both emulators). |
| Screen sequencer (`$B433`, bank5) | `$073E` stages: 0→`$0725`=6 (select setup), 1→`$0725`=7 (name setup, `$19`=0), 2=interactive select (Start+`$19`=3 → `$0736`=1 name; Start+file → load-file path `$B462`). Dispatcher `$C4CB` (bank7) runs screen setups when `$0736`=8/`$14`: tables `$C4BD` (index by `$0725` via `$0707/$0706`) → routine ptrs `$C4C3/$C4C7` + data ptrs indexed by `$0561`, loaded to `$D4/$D6`. Gameplay init `$C443` sets `$0736`=7. `$073B` stage dispatch at `$B3F0` (via `$D385` jump table): stages call `$BA18`/`$BA40` copy loops, `$0736`=0 routine, `$0726` inc routine. Name→gameplay trigger not yet located (likely `$073B` stage completion). |
| $D2EC upload engine (bank7) | Stream blocks [hi,lo,ctrl,data...]: ctrl bit7=inc32, bit6=RLE repeat-single-byte (disasm $D2EC: asl/pha/asl chain), bits5-0=count (0=256); $FF=end, $4C=new ptr (lo,hi). Per block: $2002 read (toggle reset), $2006 pair, $2000 bit2 from ctrl bit7. Ported in z2-core Machine::upload_stream (+unit tests). Screen streams staged via $C4CB setups into RAM buffers ($00 ptr from $C03D table by $0725 in NMI handler, called per frame from $C0D9; ptr resets to buffer start each call — setups rewrite buffer contents per stage). |
| Screen staging ($C4CB + interpreters) | $C4CB dispatcher: $D4/$D6 ptrs from tables $C4C3/$C4C7 (selected by $C4BD[$0707-or-4]) indexed by $0561*$2. For spawn ($0561=0,$0707=0): $D4=$8CB5 (**bank1**, traced live at $C755 entry — earlier bank5 $861F reading was the wrong bank), $D6=$7000. $C4CB fills 4 SRAM buffers $6000/$60D0/$61A0/$6270 (each $D0) with $40 (rec[2]&$70!=0) else $42, calls $C755 then $C89D, then tail (reads rec[1]&$1C → $C4AF/$C4A7 overlay loop; no-op for spawn as $C4AF[0]=0), then sets load params from $697B/$6982 by $075C. $D2EC uploads staged RAM stream ($0302, built from buffers by later loader stages) per-NMI from $C0D9. Fixed stream $C449 at $0725=12 = palette upload. $BA40 is the *save-file* copier, not screen staging. Interpreters PORTED in z2-core `staging.rs` (spawn-validated, see next row); buffer→stream step not yet ported. |
| $C755/$C89D interpreters (bank7) | $D385 dispatcher: ASL index, pop JSR return addr into $0C/$0D, read word at ret+1+2*idx into $0E/$0F, JMP ($0E). $C819 ($0707=0) → bank1 $81A3: $0C=$8100+mem[$819B+$010C], $010D=mem[$0C+8] (attr). $C755 loop: $0730=rec[Y] via $C95C (=$C988 E0-reset $010A=(cmd&3)<<4,Y+=2 + $C95F accumulator $010A+=cmd&$F, cmd=(cmd&$F0)|($010A&$F), $0717=$010A>>4); $C947 selects buffer $6000+($0717&3)*$D0 into $0E (lo table $C93C, hi $C940); compare $010A/$010B (signed BPL): equal→$D0-cmd ($0731/$0486 from next byte) or skip data byte ($0F escape), less→skip to next cmd; $C82B placement: pattern $C735[$0731*2..] bit-windows (mask $E0 cnt5..0, or $38 cnt3..0 when $0486, then second byte) → look table ($0C), 12 tiles down the column + attr $010D at row12; $40=skip, $42=write-only-onto-$40. $C89D pairs (cmd,param): $D0=same-position continue; param&$F0→$C912→$80EE table $8107 idx=(param>>4)-1 (+15 if cmd&$F0==$F0) → bank1 $81F3 (2×$DEE7 runs, $DF4C between) / $8201 ($DEE7 run) / $821D (1 $DF56 tile, $0730=A=y+$10, then $DF56 run of $00-value) / $8217 ($DF56 run); param==$0F→$C9A5 object spawn; else $C927→$812F table $8133[param] → $8340 (writes $4E,$4F). Setup $8247 (bank1): X=dispatch idx, tables $81B7 (rec[1] carry0)/$81D5 (carry1) → $0112/$00. Spawn record bank1 $8CB5 len $36: $C755 fills 64 cols, $C89D 24 pairs; sim+Rust port reproduce dump buffers 832/832 bytes. |
| Load stream builders ($D082/$96A8/$9AEA+$FED0) | Three $0300-page sub-buffers $0302/$0363/$03A4 selected by $0725 (words $C03D[0..2]; NMI $C0D9 decrements $0725, writes $0301+x=0/$0302+x=$FF with x=$C05D[y]=0/$61/$A2). $D082 (bank7) palette: SRAM $7919+$79A9 16+16B → $3F00 block at $0302; $FF in 2nd half replaced by palette[0] (A=$0305 on FF path) + $0751:=palette[0]. Bank0 $96A8 (called from bank7 $D0FC stage code after fixed ROM stream $D0D1+$4C→$0302) builds initial $0302 stream (tables $962E/$9641, state $074F/$0750/$0770-$0783): PORTED in staging.rs (`build_initial_stream`, probe-exact 42/42 bytes + $02F8 tail; $A5A4 divider ported as `divide_a5a4`). Bank0 $9AEA+$FED0 strip builder (per frame, $0736=9): two ctrl-$9A inc32 blocks of 26 tiles at $03A4/$03C1, header [hi=$071D, lo=entry A, $9A]; $FED0 switches bank to $0769 ($FFC9)/$FFC5 restores bank0, per column desc $0464[x] (&$C0 twiddled asl/rol/rol/asl → $8500 ptr table in $0769 bank; ($0E)+((desc&$3F)<<2)+((($0740&1)^1)<<1) → 2 stream bytes; $0471[$04]|=twiddled $03 variant by $05/$01 bit0). Callers advance lo +1, $0740 -1 per block. $D082+$9AEA/$FED0+$96A8 PORTED in staging.rs (probe-validated f592-f595). Stage-9 driver $9A04 (bank0, called from $D120 loop): dec $0740 (reset $08 + zero $0471[1..7] on underflow), $D385 dispatch table $9A1E by $0740 → $9B13/$99BC/$99C4/$9B77; desc copy at $9A89: $0464[x] = buffer[$0732&3 or $0733&3 via $9AA0 table][$0734 or $0735 + x*$10] for x<13 (buffer ptrs $6000/$60D0/$61A0/$6270); scroll col counters $9A38/$9A5A by $0720 bit0. $0770-$0785 state written f461 by bank5 $B2B6/$B916 (load-file path). Driver PORTED in staging.rs (`stage9_frame`, probe-exact f594/f595 + countdown advance). WIRED in core.rs gameplay_load_builders: spawn load rel124-165 (progressive buffers, palette, initial split, stage9+attr) and screen39 transition rel846-889 (two-pass $C4CB: extra $8C54 then main $8D21 records from $8523[$0561=39] + $8002 extra ptr, $C5DA tail staged, palette rot64, initial split, stage9). NT clears $D2BD rel130/131; rel124 H->V flip. ~13k load diffs removed; golden green. |
| Boot copier ($CD9A bank7) + $C690 scroll params | $CD9A: bank1 $88A0 1K->$7000 (enemy table, chunk done rel5); $8508[$CD27[$0706]] 896B->$7C00 (last page 128B BPL loop) and ($00 via $C4BD/$CD23) ->$6A00; $CE17 palette $800E->$7919 (mode<3 plain; variant pending) — all WIRED progressive rel5-8 (boot_copy_chunk). $C690: $69B3=$FD&F0, $69BA=$071F, $69AC=$072C&F0, $6997/$6982 from ($69AC-0x60|0x10)>>4, $69A5=$072A, $6989/$697B=($072A-borrow)&3, $699E=($69AC+0x60)&E0>>4, $6990=($072A+1+carry)&3, $05CC=$3B, $05D3=$4D&F0 (x-indexed SRAM/RAM). Ported: staging::{compute_scroll_params,boot_copy_enemy_table,boot_copy_tables}. |
| Enemy spawn ($C9A5 bank7, $D625 bank7) | $C9A5: free $B6 slot (5..0), $3C=buffer $0717, $C2A6 gate ($CF30 idx=$0706*5+$0707 -> $C265 ptrs -> RAM flag & $C291/$C28D mask by $0717), ror $BC, $4E=(cmd<<4)+3, $2A=(cmd&$F0)+$20, $1A/$B6/$A1/$057E=1, $AF=next rec byte. $D625: scan $D6 table (SRAM $7000…, boot-copied from bank1 $88A0) by ($0732 buf, $0734 col); entry match activates slot ($B6++, mark bit7, $2A=$D5FB[(byte>>4)&7] (pushed post-asl byte, lsr*5), $BC=entry, $3C=buf, $4E=col<<4, $A1=next&$3F type, $DC91 facing->$60/$71=$D5F9[facing-1], flags zero, $C2=$6D21[type] SRAM) then dispatch via $6D45[type] (init bodies PORTED: staging::enemy_init_dispatch reads sram word, bank1 bodies $95AD/$9620/$9625/$9631/$984E/$986C; $984E dedup releases older same-type slot via $DD3D). Spawn screen: table[0]=1 -> never activates (traced). Screen39 activates types 33/13/34 in load (f1322-1346) and type34 in walk (f1842, $D120 loop runs per-frame). Per-frame update dispatch PORTED: $D5F1 table by $B6,x (0->$D603 spawn-guard, 1->$D6CA, 2->$DCAE, 3->$DD6C) -> jmp ($6D8D[type]); bodies for types 13 ($D6DF bank7 $AF state machine), 33 ($992F + $9B31 child spawn type30->34), 34 ($994F) ported in staging::enemy_update_dispatch with helpers $DA02/$DE40/$DEB8/$DEC8/$DEBE/$DAC1/$D6C1/$9B22; tile-collision boxes PORTED ($E9F9 overlap, $E5F3 enemy box from shadow $0210/$0213[$91,x], $E9D8/$E975 Link boxes from $CC/$29 + tables $E9D4/$E9D6/$E971/$E973, $E563 hit flow -> $EC=2/$0B=0 + knockback tail $057D<<=1/$70=$E556[facing]); $EF11 head ported ($040E tick, $00-$03 stage, $6DD5[type]->$03, $6E65[type] word) builders $F0DD (type0), $F027 (type13 incl $F216 first half pattern $10), $9C43 (type34: $9CA4 pairs via $F1F4 + phase adjusts, tail jmp $F0D7 = illegal-NOP -> ldx $10/rts) PORTED (staging::{builder_f0dd,builder_f027,builder_9c43,builder_9ca4,f216_writer,f1f4_writer,f236_tail,f1b5_attr,f1d7_hide}, wired by word in enemy_sprite_dispatch_ef11); $95AD type33=rts. Damage handlers PORTED: $E371 (Link-hit: $0502=$18 + $E399 knockback + $043E enemy knockback from $E369), $E399 ($70 from $E36C by facing/$A7&3/$00), $E2EF (enemy damage: $05E8 from $6DD5 bit4, $0C=$6DF9&$0F, dmg=$E2AE[(dmg0<<3)+$0779] halved if $070F, HP $0774-=dmg, status writes, carry out). Type0 update $D91E ported (arm/touch/release paths via $DD47). $051B ground-flag byte: no direct sta in ROM (indexed/indirect; probe values vary per frame). Updates run only in walk main loop (load-phase slots frozen, probe f1322-1332). Ported: staging::{spawn_object_c9a5,enemy_spawn_check,enemy_init_dispatch,enemy_update_dispatch,dc91_facing,upd_b6_2_dcae,upd_b6_3_dd6c,dd34_release}. |
| Link Y manager/integrator ($94C5/$952D bank0, $D19B bank7) | $94C5: $0754 busy gate; $A7 bit2 ground-contact landcheck (vel>=0: vel>=5 sets $0497=8; land clears $0479/$057D/$0400); $94F8 snap $29&=$F0 + $0741&$80 jump trigger (power by $70+$13 vs $26, $D0 bonus; vel/frac from $9470/$9474[y]); $952D: frac_lo $30 if A held && vel<0 else $48, $02=5, $D19B integrator: $29+=vel, $19+=$07+carry, $03E6+=frac_lo, $057D+=frac_carry (gravity), vel==5 -> frac=0. $95D5 sets $0741=$80 on A edge. Ported: staging::{link_y_update,integrate_y_gravity}; wired in walk_chain (contact via $479/ground sync, $0741 edge lag). |
| Link velocity + integrator ($93BC bank0, $D1CE bank7) | $93BC: $0503!=0 -> $70=$93B5[$0701]<<1; $93DC: $17!=0 -> ramp-up with y=$0742-1 (tables $93B1 delta/$93B3 threshold, $5F limit, $938A sets $5F by $70 sign after); else decel $-=$93B1[$5F-1]. $D1CE integrator: vel byte 8.4 fixed (hi sign-extended via $F0 mask, frac<<4), pos arrays X($70,$03D6,$4D,$3B) Y($057D,$03E6,$29,$19), returns integer delta ($14 for X; gate $9626: $0752==0 -> every frame). Ported: staging::{link_velocity_step,integrate_x,integrate_y,walk_scroll_step}. |
| Walk scroll accumulator ($99B8/$99BD, bank0) | Entry $99BD (PLA delta; $99B8 variant zeroes $0740 first): $072C+=delta (carry->$072A via adc $00, $00=0 traced), $FD=$072C, $0746=$072A&1, $072D=$072C-1, $072B=$072A+carry. Called from walk path (bank6 $9980 dispatch table jmp $99B8; bank0 $99AA cmp-chain entry). Deltas traced f705-720: mostly 1, sometimes 2 (velocity fraction from bank6 object engine $9817/$9860 routines — Link physics port pending). PORTED as staging::scroll_accumulate. WIRED in core.rs (rel166-507 spawn + rel890-988 screen39): walk_chain order traced velocity->integrate($14 same-frame)->walk_scroll($9928)->sprite capture; render (t,fine_x) from frame-end $072A:$072C/$FD uniform (no phase rule; $14 lag was the earlier mis-model). Screen39: $D1 cleared 2->0 at f1351 entry placement so $9928 early-outs (scroll $0100 whole walk), $CC=relx written per frame in capture. Link sprite X entries 2,5: rel+0/+8, 3,6: rel+8/+16 by moving state. next_screen golden green full 2400f; FCEUX f1400-1449 exact. Walk NT columns rel166-507 build via bank7 $D477 tail -> $99E6 head ($0740==0 gate on $0721) -> one $9A04 dispatch/frame (staging::walk_column_step, wired after walk_scroll_step): mode1 drain $0363, $FD82 attr upload on the attr-arm frame itself, mode2 $03A4 ctrl-$9A stream upload; 622 NT diffs deleted 2026-12-11 (OAM diffs retained). $A35F/$A546/$A3B3 family refuted for walk (0 pc_watch hits). Walker anim state: $959C sets $17 (0 iff Down) / $0742=$F7&3 / $0743=$F7&$0C / $9F; $9045 spawn tail sets $5F=$9F=$0701+1 at walk entry; $93BC falls through $9419 -> $942B selector ($93B7 countdown table -> $0501 reload, $AE phase -> $80=$AE/3, airborne $479 holds phase) — PORTED in staging (link_velocity_step + anim80_*), probe-exact $80/$AE both walks. Status sprites entries62/63 rewritten per frame by the $97BB tail ([$0F,$9689[x],$21,($0564[x]>>2)+$968B[x]] via $968D); shadow $D250 hide + $97BB before builders. Shadow->machine selective copy (entries2-7,62/63) in walk windows — Link/status region-3 diffs deleted rel167-507/893-988 (2026-12-11); enemy entries remain diff-carried pending builder fidelity/full DMA. Walk1 entries20-23 owned by bank0 $80E5 (spawn-gated shadow init: $80D5 table copy + $12&4 $41 fixups + chained-sbc scroll hides) — diffs deleted rel167-507. |
| $0770 load state (bank5 $B2B4/$B911, bank7 $CB1E, bank0 $A055) | $0772=$19 (slot); $B911: $BA6C ptr setup by $0772 (tables $BAC5 src $7402+slot*$32) then copy 50B ($00)->$0777; $CB1E: $0773[x]=($0783[x]<<5)-1 (x=0,1); $A055: $0770/$0771=$FF init, min over x=2,1,0 of word ($9658[y],$9670[y]) with y=(x<<3)+$0777[x]. Ported as staging::build_load_state (tables embedded). |
| Joypad layout (`$D372` reader) | `$F7` current: bit0 Right,1 Left,2 Down,3 Up,4 Start,5 Select,6 B,7 A. `$F5` newly-pressed edge mask, same layout. |
| File-select screen | Palette 32B @ bank5 `$BBF8`. No sprite-0 split; pattern switch $2000 0x30→0xB0 at line 32. Rendering off press+2..+9, on at +10. Cursor = sprite0 tile 104↔106 toggled every 4 frames from press+12. Transition phases (SRAM/NT/OAM) documented in z2-core `assets.rs` provenance. |

## Game RAM map / routine map

Not started. Add entries only with bank+address+evidence per AGENTS.md.
