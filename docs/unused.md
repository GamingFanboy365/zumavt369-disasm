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
| $C561-$C58C | body of `DrawGameOver_Dead` | **A "GAME OVER" banner that never appears.** Draws metasprite tiles $1A-$1F at the position of the level-intro banner. | **Dead behind an impossible condition**: the routine does `lda $C4E9 / cmp #$02 / beq`, but $C4E9 is a constant opcode byte in ROM ($A9), so the branch is never taken. The author almost certainly meant `MainRequest`, which is 2 at game over. Patching the operand to make the check pass shows a pink "GAME OVER" banner (the letters overlap because of the 8-pixel cell spacing). The emulator trace confirms $C561 never runs in the shipped game. |
| $C8B9-$C92E | `unused_MatchEffect` | A match effect: picks a free effect object ($06C8 or $06DA), places it at the removed run's position on the path and gives it the run's colour (`MatchColor`). | **Cut off**: `State_Remove` calls `MatchEffect_Stub` at $C8B8, which is a lone `RTS` directly in front of this code. The real routine was disabled by inserting that `RTS`. Nothing in the game ever starts the effect objects, so the variables it uses (`FX_*`, `MatchColor`) are dead too. |
| $CFD0-$CFF8 | `unused_JoypadEdges` | Computes newly-pressed / changed buttons from the joypad state in $32-$35. | unreferenced |
| $D148-$D182 | `unused_SetupSplitIRQ` | Sets up the scanline timer IRQ ($4101/$4102/$4104) and a scroll split. The used IRQ code does this elsewhere. | unreferenced |
| $D343-$D34D | `unused_WaitVBlankBroken` | "Wait for vblank", but it polls PPUCTRL ($2000), not PPUSTATUS ($2002), so it would not work. | unreferenced |
| $D34E-$D354 | `unused_WaitFrame` | Waits for the NMI frame counter ($14) to change. | unreferenced |
| $6027-$6033 | `unused_Sound_PlayCh3` | Play a sample on sound channel 3. The game only uses channels 0-2. | unreferenced |
| $6034-$604B | `unused_Sound_StopCh0`..`unused_Sound_StopCh3` | Stop channel 0-3. | unreferenced |
| $60BA-$60DA | `unused_Sound_Stop` | The routine behind the stop functions. | only called from unused code |
| $60DB-$60E1 | `unused_Sound_IsPlaying` | Returns whether channel X is busy. | unreferenced |
| $6183-$6186 | `unused_Sound_GetStatus54` | `lda $4854 / rts`: reads a mailbox byte that the sound driver never writes. | unreferenced |

Interrupt handler table: `InterruptJumpTable` supports several NMI/IRQ handler
pairs (`SetNMIHandler`/`SetIRQHandler` take an index), but the game only ever
selects index 0.

Unused paths inside used routines:

| Where | What | Evidence |
|---|---|---|
| `DrawMetasprite`, first half | Support for the old 4-byte OAM format | Only taken if `Shadow_ENHANCED` bit 2 is clear, but every `VideoModeTable` entry sets it. |
| `IRQ_Split` | Scanline IRQ raster splits | `IRQSplitTotal` is always 0 and the timer IRQ is never enabled by used code (only by `unused_SetupSplitIRQ`), so the IRQ handler never does anything. |
| `State_Pop` | Ball-count check | `lda BallCount / bcs` tests the carry left by an earlier `cmp` (always set), so the "too few balls" branch next to it is never taken from there. |

## Unused / leftover data

| Where | What | Notes |
|---|---|---|
| `VideoModeTable` entries 4-14 ($D3D2-$D3FD) | 11 more copies of the same video mode | `ScreenIndex` is always `Level & 3`, so only entries 0-3 are read. |
| `IRQSplitPtrTable` ($D3A7) | Pointers to scanline lists for raster splits | Only read by `unused_SetupSplitIRQ`. |
| `SndCPU_Vectors` $1FF4/$1FF6 entries | Two extra words before the 6502 vectors | Never used by a 6502; probably padding. |

## Sound CPU driver

The driver (`src/sndcpu.s`) is a general 4-channel ADPCM player; Zuma uses
only part of it.

| What | Notes |
|---|---|
| Channel 3 | The driver mixes 4 channels; the game only starts channels 0-2 (`unused_Sound_PlayCh3` would use channel 3). |
| Per-channel mute (`Snd_Mute`, $18F7-$18FA) and master mute (`Snd_MuteAll`, $18FB) | Checked every sample, but the main CPU never sets them. |
| Hardware adder ($2204-$2207) | Set up at init, never triggered. |
| `Snd_Unused37`, `Snd_Unused43`, `Snd_Unused4F`, `Snd_Status54` | Cleared, never read by anyone. |
| Vectors $1FF4/$1FF6 | Two words before the 6502 vectors, both pointing at the dummy NMI handler. |
| $05C5-$05FF of the upload block, and the 128 bytes copied after the boot stub | Uploaded but never executed (zero / the start of the driver). |
| **Bug in the loop restart** | `Snd_CheckLoop` resets a channel's position with `sta $4805,y`, the main CPU's address for it. On the sound CPU that is ROM, so the write is lost. It is harmless in practice: a sample only ends on a frame boundary, where the position is already 48. |

## Unused / dead RAM variables

| RAM | Name | Notes |
|---|---|---|
| $5F, $60 | `LeftoverA/B` | `AddScore` updates them on every match, but the arithmetic always returns them to 7 and 10 (confirmed in the emulator), and nothing else reads them. Possibly a planned speed or bonus system. |
| $17 | `OAMDMASelect` | Read by `UploadOAM`, never written (always 0). |
| $21, $22 | `ScrollX/Y` | Read by `WriteScroll`, never written (always 0). |
| $24 | `MSpr_Unused` | Written by `UpdateShooter`, never read. |
| $33, $35 | `Joy1Old/Joy2Old` | Only used by `unused_JoypadEdges`. |
| $4B-$58, $5B, $06C8-$06EB | `FX_*`, `FX_Obj0/1` | Only used by `unused_MatchEffect`. |
| $53 | `MatchColor` | Written by `State_FindMatch`, only read by `unused_MatchEffect`. |

## Other leftover data

| Where | What | Notes |
|---|---|---|
| $C3A2-$C3C8 | `"Cube Technology Company"` `"Write By Anthony"` | Developer credit, never displayed. It sits between the LCD init table and the reset code. |
| `SampleTable` bytes 3 and 5-7 of each entry | always $00 | Bytes 0-2 (address) and 4 (loop flag) are read; the rest is never read. |
| $613C-$6141 (bank $3B) | 6 bytes between `Sound_SetVolume` and `Sound_UploadDriver` | Nothing refers to them. |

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
- Stage data in banks $1F/$20: is there data beyond the 4 paths the game uses? (The
  layout is always `Level & 3`; later levels reuse the 4 paths with more balls.)
- The sound CPU driver (`SndCPU_Program`) has not been disassembled yet.
- Hidden inputs / debug features: none in the main CPU code. Controller 2 is read
  (`Joy2`) but never used.
