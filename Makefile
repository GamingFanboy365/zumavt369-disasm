# Zuma (VT369) disassembly
#
#   make          build build/zuma.nes and check it against the original
#   make status   rebuild and update the progress table in STATUS.md
#   make clean
#
# Needs cc65 (ca65/ld65), python3 and baserom.nes (the original ROM,
# sha1 5213b5b9f4fe0db26f3ea552a9f8a9374d22eefa) in this directory.

AS      := ca65
LD      := ld65
PYTHON  := python3
ASFLAGS := -g -I include -I . --cpu 6502

SRCS    := $(wildcard src/*.s)
OBJS    := build/main.o
ROM     := build/zuma.nes
SHA1    := 5213b5b9f4fe0db26f3ea552a9f8a9374d22eefa

.PHONY: all check clean status
all: check

$(ROM): $(OBJS) zuma.cfg tools/vtcrypt.py tools/vt6502.py
	$(LD) -C zuma.cfg -o $@ --dbgfile build/zuma.dbg -m build/zuma.map $(OBJS)
	$(PYTHON) tools/vtcrypt.py $@ build/zuma.dbg

build/main.o: $(SRCS) $(wildcard include/*.inc) baserom.nes | build
	$(AS) $(ASFLAGS) -I src -o $@ src/main.s

build:
	mkdir -p build

check: $(ROM)
	@echo "$(SHA1)  $(ROM)" | sha1sum -c -

status: check
	$(PYTHON) tools/status.py build/zuma.dbg STATUS.md

baserom.nes:
	@echo "baserom.nes missing: copy the original ROM here (sha1 $(SHA1))" >&2; exit 1

clean:
	rm -rf build
