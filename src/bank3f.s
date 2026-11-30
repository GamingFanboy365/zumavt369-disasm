; ============================================================================
; PRG bank $3F (ROM $7E000-$7FFFF), mapped at CPU $E000-$FFFF
; ============================================================================

.include "vt369.inc"
.include "ram.inc"

.segment "BANK3F"

; Bank $3F is empty apart from the vectors; ld65 fills it with zeros.

.segment "VECTORS"
        .addr   NMI_Trampoline          ; $0100: JMP set up by SetNMIHandler
        .addr   Reset
        .addr   IRQ_Trampoline          ; $0103: JMP set up by SetIRQHandler
