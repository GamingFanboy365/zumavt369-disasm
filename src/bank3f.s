; ============================================================================
; PRG bank $3F (ROM $7E000-$7FFFF), mapped at CPU $E000-$FFFF
; ============================================================================

.include "vt369.inc"
.include "ram.inc"

.segment "BANK3F"

; $E000-$FFF9: zero fill (unused space)
        .res    $1FFA, $00

.segment "VECTORS"
        .addr   NMI_Trampoline          ; $0100: JMP set up by SetNMIHandler
        .addr   Reset
        .addr   IRQ_Trampoline          ; $0103: JMP set up by SetIRQHandler
