; =============================================================================
; RAM map (main CPU)
;
; $0000-$07FF  internal RAM
; $0800-$0FFF  VT09+ extra internal RAM (ball chain arrays)
; $3000-$3FFF  VT369: CPU window onto nametable VRAM ($2000-$2FFF)
; $4800-$4FFF  RAM shared with the sound CPU (see vt369.inc)
;
; tools/name_ram.py replaces raw addresses in src/ with these names.  It reads
; every "NAME = $XXXX" line below; "; [N]" after the value marks an array of N
; bytes, so addresses inside it become NAME+k.  Names whose comment starts
; with UNUSED are written or read only by unused code or are never used
; meaningfully (see docs/unused.md).
; =============================================================================

.ifndef RAM_INC
RAM_INC = 1

; ---- zero page ----------------------------------------------------------------
LCDTmp0         = $02           ; LCD_SetBus* scratch
LCDTmp1         = $03
Tmp0            = $04           ; general scratch (digit counts, distances, ...)
Tmp1            = $05
Tmp2            = $06
Tmp3            = $07
Tmp4            = $08           ; CloseGap: set when the gap is at the chain's front
JoyTmp1         = $0A           ; ReadJoypad: controller 1, second data line
JoyTmp2         = $0B           ; ReadJoypad: controller 2, second data line
PathPtr         = $0C ; [2]     ; GetPathXY: pointer into the path table
FrameCounter    = $14           ; incremented every NMI
ScreenIndex     = $15           ; selects VideoModeTable / DMA source entries (= StageLayout)
NametableSelect = $16           ; DMA_LoadNametable: target nametable
OAMDMASelect    = $17           ; UNUSED: never written; selects VT_SPRBASE_LO/2023 values in UploadOAM
IRQSplitCount   = $18           ; IRQ_Split: splits done this frame
IRQSplitTotal   = $19           ; IRQ_Split: splits per frame (always 0: no splits)
IRQSplitPtr     = $1A ; [2]     ; UNUSED: only set by unused_SetupSplitIRQ
Shadow_HIRES    = $1C           ; copied to VT369_HIRES every NMI
Shadow_ENHANCED = $1D           ; copied to VT369_ENHANCED; bit 2 = planar OAM format
Shadow_SPRMODE  = $1E           ; copied to VT369_SPRMODE; bit 0 = 512-byte OAM
Shadow_PPUMODE  = $1F           ; copied to VT_PPU_MODE
Shadow_PPUMASK  = $20           ; copied to PPUMASK
ScrollX         = $21           ; never written: always 0
ScrollY         = $22           ; never written: always 0
MSpr_Unused     = $24           ; UNUSED: written by UpdateShooter, never read
MSpr_Ptr        = $25 ; [2]     ; DrawMetasprite: pointer to metasprite data
MSpr_X          = $27 ; [2]     ; DrawMetasprite: X (9 bit)
MSpr_Y          = $29 ; [2]     ; DrawMetasprite: Y (9 bit)
MSpr_RowX       = $2B ; [2]     ; DrawMetasprite: X at the start of the row
MSpr_Attr       = $2D           ; DrawMetasprite: palette / attribute bits
MSpr_DX         = $2E           ; DrawMetasprite: cell width
MSpr_DY         = $2F           ; DrawMetasprite: row height
MSpr_TileOfs    = $30           ; DrawMetasprite: tile offset (old 4-byte OAM format only)
MSpr_EndSlot    = $31           ; DrawMetasprite: hide unused sprites up to this slot
Joy1            = $32           ; controller 1: A B Sel Start Up Down Left Right (bit 7..0)
Joy1Old         = $33           ; UNUSED: only used by unused_JoypadEdges
Joy2            = $34           ; controller 2: read every frame, never used
Joy2Old         = $35           ; UNUSED: only used by unused_JoypadEdges
AbsTmp          = $36           ; AbsA scratch
StageLayout     = $37           ; path layout 0-3 (= Level & 3)
PathPos         = $38 ; [2]     ; GetPathXY argument: distance along the path
StepTimer       = $3A           ; frames since the chain last moved
AnimTimer       = $3B           ; frame counter for insert / pop animations
SpawnTimer      = $3C           ; chain steps since the last ball entered
StepDelay       = $3D           ; frames per chain step: 1 (fast roll-in) up to 8
BallsSpawned    = $3E           ; balls that entered this level (max Level + 32)
BallCount       = $3F           ; balls in the chain
OldBallCount    = $40           ; BallCount before the last removal
ShooterX        = $43 ; [2]     ; shooter X position (9 bit)
ShotState       = $45           ; 0 = ready, 1 = flying, 2 = wait for fire release
NextColor       = $46           ; colour of the ball in the shooter (0-3)
GameState       = $47           ; see GS_* below
BallIndex       = $48           ; chain index of the ball that was hit / inserted
MatchStart      = $49           ; first ball of the matched run
MatchEnd        = $4A           ; one past the last ball of the matched run
FX_Active       = $4B           ; UNUSED: match effect (unused_MatchEffect) ...
FX_4C           = $4C
FX_4D           = $4D
FX_X            = $4E
FX_4F           = $4F
FX_50           = $50
FX_Ptr          = $51 ; [2]
MatchColor      = $53           ; colour of the matched run (only read by unused_MatchEffect)
FX_54           = $54
FX_55           = $55
FX_56           = $56
FX_57           = $57
FX_58           = $58
FX_Dir          = $5B           ; ... end of the unused match-effect variables
MainRequest     = $5C           ; to the main loop: 1 = level cleared, 2 = game over
PathEnd         = $5D ; [2]     ; path length: the chain loses when it gets here
LeftoverA       = $5F           ; UNUSED: updated by AddScore but never read; always ends at 7
LeftoverB       = $60           ; UNUSED: updated by AddScore but never read; always ends at 10
IntroTimer      = $61           ; GS_INTRO: frames shown

; ---- stack page (survives soft reset) -----------------------------------------
NMI_Trampoline  = $0100         ; 3-byte JMP written by SetNMIHandler
IRQ_Trampoline  = $0103         ; 3-byte JMP written by SetIRQHandler
RandomSeed      = $0106         ; Random state; set to $5A if 0 at boot
Level           = $0107         ; level number, 0-based (shown +1 on the HUD)
Score           = $0108 ; [4]   ; score, 4 decimal digits, ones digit first
PathY           = $010C         ; GetPathXY result: Y
PathX           = $010D         ; GetPathXY result: X

; ---- unused RAM (cleared by ClearRAM, never used) ----------------------------
ZeroPage        = $00 ; [256]   ; ClearRAM clears page 0 through this name
FreeRAM_0400    = $0400 ; [1024] ; UNUSED: $0400-$07FF
FreeRAM_0C00    = $0C00 ; [1023] ; UNUSED: $0C00-$0FFE

; ---- unused effect objects (only read by unused_MatchEffect, never written) ---------
FX_Obj0         = $06C8 ; [18]  ; UNUSED
FX_Obj1         = $06DA ; [18]  ; UNUSED

; ---- extra RAM -----------------------------------------------------------------
LCDReadyFlag    = $0FFF         ; $55 at reset = LCD already set up: skip LCD_Init.
                                ; Never written by the game (set by a menu/loader?)

; ---- shadow OAM (VT369 512-byte OAM, four 128-byte planes) --------------------
; Planar format used by the game: Y, tile, attribute, X in separate planes.
; Slot 0 is the shot ball, slots 1-3 the shooter, 4-5 the level digits on the
; intro screen, slots $10+ one per chain ball.
OAM_Y           = $0200 ; [16]
BallSprY        = $0210 ; [112]
OAM_Tile        = $0280 ; [16]
BallSprTile     = $0290 ; [112]
OAM_Attr        = $0300 ; [16]
BallSprAttr     = $0310 ; [112]
OAM_X           = $0380 ; [16]
BallSprX        = $0390 ; [112]

; ---- ball chain (index 0 = front of the chain, nearest the hole) ---------------
BallPosLo       = $0800 ; [256] ; distance along the path, low
BallPosHi       = $0900 ; [256] ; distance along the path, high
BallColor       = $0A00 ; [256] ; 0-3
BallFlag        = $0B00 ; [256] ; $00 = normal, $FE = matched, $FF = empty

; ---- constants -------------------------------------------------------------------
GS_PLAY         = $00           ; chain rolls, player aims and shoots
GS_INSERT       = $01           ; shot ball is being inserted into the chain
GS_FINDMATCH    = $02           ; find the run of same-coloured balls
GS_POP1         = $03           ; pop animation, 3 frames of 4 ticks
GS_POP2         = $04
GS_POP3         = $05
GS_REMOVE       = $06           ; remove the run, score it
GS_CLOSEGAP     = $07           ; pull the front part back to close the gap
GS_LOSE         = $0F           ; chain reached the hole: roll it all in
GS_INTRO        = $FF           ; level intro: blinking level number

.endif
