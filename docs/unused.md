# Unused content

Everything in the ROM that the game never uses, with how we know.
"Unreferenced" means no reachable code refers to it: the disassembler traced
every path from the reset/NMI/IRQ vectors and none of them leads there.
Unused code is marked in the source between `; UNUSED` and
`; ---- end of unused code ----`, and its labels start with `unused_`.

Addresses are CPU addresses (bank $3E at $C000, bank $3B at $6000) unless
they are written as 5-digit ROM offsets (`$xxxxx`, PRG ROM without header).

## Unused code

| Where | Label | What it is | Evidence |
|---|---|---|---|
| $C24D-$C2F6 | `unused_LCD_Shutdown` | Sends an LCD command, clears GPIO bits, then waits with a long run of NOPs. Probably powers the LCD panel down or puts it to sleep. | unreferenced |
| $C561-$C58C | body of `DeadCheck_C559` | Sets up a pointer in $25/$26 (like `sub_C5FD`, which draws a screen element) and draws something. | **Dead behind an impossible condition**: the routine does `lda $C4E9 / cmp #$02 / beq`, but $C4E9 is a constant opcode byte in ROM ($A9), so the branch is never taken. Probably a bug: the author meant a RAM variable. Confirmed in the emulator: $C561 never executes. |
| $C8B9-$C92E | `unused_C8B9` | Checks $06CD / $06DF, sets a pointer $51/$52 to $06C8 or $06DA, sets several RAM variables from $0800/$0900/$010C/$010D. | unreferenced; sits right after the `rts` at `sub_C8B8` |
| $CFD0-$CFF8 | `unused_JoypadEdges` | Computes newly-pressed / changed buttons from the joypad state in $32-$35. | unreferenced |
| $D148-$D182 | `unused_SetupSplitIRQ` | Sets up the scanline timer IRQ ($4101/$4102/$4104) and a scroll split. The used IRQ code does this elsewhere. | unreferenced |
| $D343-$D34D | `unused_WaitVBlankBroken` | "Wait for vblank", but it polls PPUCTRL ($2000), not PPUSTATUS ($2002), so it would not work. | unreferenced |
| $D34E-$D354 | `unused_WaitFrame` | Waits for the NMI frame counter ($14) to change. | unreferenced |
| $6027-$6033 | `unused_Sound_PlayCh3` | Play a sample on sound channel 3. The game only uses channels 0-2. | unreferenced |
| $6034-$604B | `unused_Sound_StopCh0`..`unused_Sound_StopCh3` | Stop channel 0-3. | unreferenced |
| $60BA-$60DA | `unused_Sound_Stop` | The routine behind the stop functions. | only called from unused code |
| $60DB-$60E1 | `unused_Sound_IsPlaying` | Returns whether channel X is busy. | unreferenced |

Interrupt handler table: `InterruptJumpTable` supports several NMI/IRQ handler
pairs (`SetNMIHandler`/`SetIRQHandler` take an index), but the game only ever
selects index 0.

## Unused / leftover data

| Where | What | Notes |
|---|---|---|
| $C3A2-$C3C8 | `"Cube Technology Company"` `"Write By Anthony"` | Developer credit, never displayed. It sits between the LCD init table and the reset code. |
| `SampleTable` bytes 3-7 of each entry | always $00 | Only the 3-byte sample address is read. |

## Empty space

| ROM range | Size | Notes |
|---|---|---|
| $64000-$75FFF (banks $32-$3A) | 72 KiB | all zero |
| $761CA-$77FFF (bank $3B after the sound interface code) | 7.6 KiB | all zero |
| $78000-$7BFFF (banks $3C-$3D) | 16 KiB | all zero; mapped at $8000-$BFFF at reset |
| $7D81D-$7DFFF (end of bank $3E) | 2 KiB | all zero |
| $7E000-$7FFF9 (bank $3F) | 8 KiB | all zero apart from the vectors |
| zero tails at the end of data banks | | bank $00 ($01000-, 4 KiB), $07 ($0F9C0-, 1.6 KiB), $0F ($1E400-, 7 KiB), $16 ($2D800-, 2 KiB), $1E ($3C400-, 7 KiB), $20 ($411B6-, 3.6 KiB), $31 ($63C45-, 1 KiB). Probably padding, but the graphics format is not analysed yet, so not confirmed. |

## Not checked yet

- Graphics in banks $00-$1E: are there tiles/screens that are never shown?
- Stage data in banks $1F/$20: are there stages the game cannot reach? (The game
  uses stage numbers 0-3; see `StageBankTable`.)
- The sound CPU driver (`SndCPU_Program`) has not been disassembled yet.
- Hidden inputs / debug features: none found in the main CPU code so far.
