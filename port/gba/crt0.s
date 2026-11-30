@ GBA start-up code and ROM header for the Zuma port.
@ tools/gbafix.py fills in the header checksum (and the boot logo, if given).

    .section .crt0, "ax"
    .arm
    .global _start
_start:
    b       start
    .fill   156, 1, 0               @ boot logo: gbafix.py --logo copies it from a GBA ROM
    .ascii  "ZUMA VT369  "          @ title (12)
    .ascii  "CZUE"                  @ game code (4)
    .ascii  "00"                    @ maker (2)
    .byte   0x96                    @ fixed value
    .byte   0x00                    @ main unit
    .byte   0x00                    @ device type
    .fill   7, 1, 0
    .byte   0x00                    @ version
    .byte   0x00                    @ header checksum (gbafix.py)
    .fill   2, 1, 0

start:
    mov     r0, #0x12               @ IRQ mode stack
    msr     cpsr_c, r0
    ldr     sp, =0x03007FA0
    mov     r0, #0x1F               @ system mode stack
    msr     cpsr_c, r0
    ldr     sp, =0x03007F00
    ldr     r0, =0x03007FFC         @ interrupt handler for the BIOS
    ldr     r1, =irq_handler
    str     r1, [r0]
    ldr     r0, =__data_lma         @ copy .data to IWRAM
    ldr     r1, =__data_start
    ldr     r2, =__data_end
1:  cmp     r1, r2
    ldrlt   r3, [r0], #4
    strlt   r3, [r1], #4
    blt     1b
    ldr     r1, =__bss_start        @ clear .bss
    ldr     r2, =__bss_end
    mov     r3, #0
2:  cmp     r1, r2
    strlt   r3, [r1], #4
    blt     2b
    ldr     r0, =main
    bx      r0

@ Acknowledge interrupts and tell the BIOS (for VBlankIntrWait).
irq_handler:
    mov     r2, #0x04000000
    add     r2, r2, #0x200          @ r2 = &IE
    ldr     r1, [r2]                @ IE | IF << 16
    and     r0, r1, r1, lsr #16
    strh    r0, [r2, #2]            @ acknowledge in IF
    ldr     r1, =0x03007FF8
    ldrh    r3, [r1]
    orr     r3, r3, r0
    strh    r3, [r1]
    bx      lr
    .ltorg
