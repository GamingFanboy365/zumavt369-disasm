"""6502 opcode table + VT369 'Cube Tech' opcode decryption (bits D1<->D4 swapped).

Only opcode bytes are scrambled; operand bytes are stored as-is.
The transform is an involution, so encrypt == decrypt.
"""

def swap_d1_d4(b: int) -> int:
    return (b & 0xED) | ((b & 0x02) << 3) | ((b & 0x10) >> 3)

crypt = swap_d1_d4

# mode: (operand length, ca65 format)
MODES = {
    'imp': (0, '{m}'),
    'acc': (0, '{m}     a'),
    'imm': (1, '{m}     #{v}'),
    'zp':  (1, '{m}     {v}'),
    'zpx': (1, '{m}     {v},x'),
    'zpy': (1, '{m}     {v},y'),
    'izx': (1, '{m}     ({v},x)'),
    'izy': (1, '{m}     ({v}),y'),
    'abs': (2, '{m}     {v}'),
    'abx': (2, '{m}     {v},x'),
    'aby': (2, '{m}     {v},y'),
    'ind': (2, '{m}     ({v})'),
    'rel': (1, '{m}     {v}'),
}

_T = """
00 brk imp|01 ora izx|05 ora zp|06 asl zp|08 php imp|09 ora imm|0A asl acc|0D ora abs|0E asl abs
10 bpl rel|11 ora izy|15 ora zpx|16 asl zpx|18 clc imp|19 ora aby|1D ora abx|1E asl abx
20 jsr abs|21 and izx|24 bit zp|25 and zp|26 rol zp|28 plp imp|29 and imm|2A rol acc|2C bit abs|2D and abs|2E rol abs
30 bmi rel|31 and izy|35 and zpx|36 rol zpx|38 sec imp|39 and aby|3D and abx|3E rol abx
40 rti imp|41 eor izx|45 eor zp|46 lsr zp|48 pha imp|49 eor imm|4A lsr acc|4C jmp abs|4D eor abs|4E lsr abs
50 bvc rel|51 eor izy|55 eor zpx|56 lsr zpx|58 cli imp|59 eor aby|5D eor abx|5E lsr abx
60 rts imp|61 adc izx|65 adc zp|66 ror zp|68 pla imp|69 adc imm|6A ror acc|6C jmp ind|6D adc abs|6E ror abs
70 bvs rel|71 adc izy|75 adc zpx|76 ror zpx|78 sei imp|79 adc aby|7D adc abx|7E ror abx
81 sta izx|84 sty zp|85 sta zp|86 stx zp|88 dey imp|8A txa imp|8C sty abs|8D sta abs|8E stx abs
90 bcc rel|91 sta izy|94 sty zpx|95 sta zpx|96 stx zpy|98 tya imp|99 sta aby|9A txs imp|9D sta abx
A0 ldy imm|A1 lda izx|A2 ldx imm|A4 ldy zp|A5 lda zp|A6 ldx zp|A8 tay imp|A9 lda imm|AA tax imp|AC ldy abs|AD lda abs|AE ldx abs
B0 bcs rel|B1 lda izy|B4 ldy zpx|B5 lda zpx|B6 ldx zpy|B8 clv imp|B9 lda aby|BA tsx imp|BC ldy abx|BD lda abx|BE ldx aby
C0 cpy imm|C1 cmp izx|C4 cpy zp|C5 cmp zp|C6 dec zp|C8 iny imp|C9 cmp imm|CA dex imp|CC cpy abs|CD cmp abs|CE dec abs
D0 bne rel|D1 cmp izy|D5 cmp zpx|D6 dec zpx|D8 cld imp|D9 cmp aby|DD cmp abx|DE dec abx
E0 cpx imm|E1 sbc izx|E4 cpx zp|E5 sbc zp|E6 inc zp|E8 inx imp|E9 sbc imm|EA nop imp|EC cpx abs|ED sbc abs|EE inc abs
F0 beq rel|F1 sbc izy|F5 sbc zpx|F6 inc zpx|F8 sed imp|F9 sbc aby|FD sbc abx|FE inc abx
"""
OPS = {}
for tok in _T.replace('\n', '|').split('|'):
    tok = tok.strip()
    if tok:
        h, m, md = tok.split()
        OPS[int(h, 16)] = (m, md)

def oplen(op):
    return 1 + MODES[OPS[op][1]][0]

# ---------------------------------------------------------------------------
# VT369 sound CPU: standard NMOS 6502 plus these extra opcodes (from the
# NintendulatorNRS / Furbtendulator sound CPU core).  The sound CPU does NOT
# decrypt opcodes.
#   PHX/PHY/PLX/PLY   push / pull X and Y (65C02 mnemonics, other opcodes)
#   TAD / TDA         A -> data bank register / data bank -> A
#   LDAD  abs,x       A = PRG ROM[(data bank << 16 | abs + X)]
#   LDAXD (zp),y      A = PRG ROM[(data bank << 16 | (zp) + Y)]
#   ADX   abs         X = X + mem + C (flags like ADC)
SOUND_OPS = dict(OPS)
SOUND_OPS.update({
    0xC2: ('phx', 'imp'), 0xD2: ('phy', 'imp'),
    0x3C: ('plx', 'imp'), 0x34: ('ply', 'imp'),
    0x5A: ('tad', 'imp'), 0x7A: ('tda', 'imp'),
    0xBF: ('ldad', 'abx'), 0xA7: ('ldaxd', 'izy'),
    0x62: ('adx', 'abs'),
})
