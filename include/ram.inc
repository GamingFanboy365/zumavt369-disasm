; =============================================================================
; RAM map (main CPU)
;
; $0000-$07FF  internal RAM
; $0800-$0FFF  VT09+ extra internal RAM
; $4800-$4FFF  RAM shared with the sound CPU (see vt369.inc)
;
; Variables are still mostly referred to by address in the code; name them
; here as they are identified.
; =============================================================================

.ifndef RAM_INC
RAM_INC = 1

NMI_Trampoline  = $0100         ; 3-byte JMP written by SetNMIHandler (stack page!)
IRQ_Trampoline  = $0103         ; 3-byte JMP written by SetIRQHandler

.endif
