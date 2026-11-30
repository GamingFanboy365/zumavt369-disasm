# Zuma (VT369) disassembly
#
#   make          build build/zuma.nes and check it against the original
#   make status   rebuild and update the progress table in STATUS.md
#   make dump     extract all graphics, palettes, paths and samples (plus
#                 previews) from baserom.nes into dump/, leaving assets/ alone.
#                 make dump ADPCM_TABLE=path/to/ADPCM_VT369.cpp also writes
#                 the samples as WAV (see tools/adpcm.py)
#   make wavs ADPCM_TABLE=...   add assets/sound/sampleN.wav to edit the
#                 samples; then build with ADPCM_TABLE=... to encode edits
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

.PHONY: all check clean status dump wavs FORCE port-host lockstep
all: check

$(ROM): $(OBJS) zuma.cfg tools/vtcrypt.py tools/vt6502.py
	$(LD) -C zuma.cfg -o $@ --dbgfile build/zuma.dbg -m build/zuma.map $(OBJS)
	$(PYTHON) tools/vtcrypt.py $@ build/zuma.dbg

# Data: assets/ (editable, extracted once from baserom.nes) -> build/data/*.bin
ASSET_FILES = $(shell find assets -type f -not -path 'assets/preview/*' 2>/dev/null)

assets/.extracted: | baserom.nes
	$(PYTHON) tools/assets.py extract baserom.nes assets

# Rebuild the data when ADPCM_TABLE changes (it decides whether edited WAVs
# are encoded).  The stamp is only rewritten when the value differs.
build/data/.table: FORCE
	@mkdir -p build/data
	@echo '$(ADPCM_TABLE)' | cmp -s - $@ || echo '$(ADPCM_TABLE)' > $@

build/data/.built: assets/.extracted $(ASSET_FILES) tools/assets.py tools/adpcm.py build/data/.table | build
	ADPCM_TABLE='$(ADPCM_TABLE)' $(PYTHON) tools/assets.py build assets build/data

build/main.o: $(SRCS) $(wildcard include/*.inc) build/data/.built | build
	$(AS) $(ASFLAGS) -I src -o $@ src/main.s

build:
	mkdir -p build

check: $(ROM)
	@echo "$(SHA1)  $(ROM)" | sha1sum -c -

status: check
	$(PYTHON) tools/status.py build/zuma.dbg STATUS.md

dump: | baserom.nes
	rm -rf dump
	$(PYTHON) tools/assets.py extract baserom.nes dump $(if $(ADPCM_TABLE),--adpcm-table $(ADPCM_TABLE))

wavs: assets/.extracted
ifeq ($(ADPCM_TABLE),)
	@echo "make wavs needs ADPCM_TABLE=path/to/step-table (see tools/adpcm.py)" >&2; exit 1
else
	$(PYTHON) tools/assets.py wavs assets --adpcm-table $(ADPCM_TABLE)
endif

# ---- C port (port/) ---------------------------------------------------------
PORT_CORE := port/core/zuma.c port/core/zuma.h

build/port/romdata.c: $(ROM) tools/gen_port.py include/ram.inc
	$(PYTHON) tools/gen_port.py build/port

port-host: build/port/zuma_host

build/port/zuma_host: build/port/romdata.c $(PORT_CORE) port/host/zuma_host.c
	$(CC) -std=c99 -O2 -Wall -Wextra -Iport/core -Ibuild/port -o $@ \
	    port/host/zuma_host.c port/core/zuma.c build/port/romdata.c

# make lockstep FURB=path/to/furb_cli: compare the port with the original
FRAMES ?= 9000
lockstep: build/port/zuma_host
ifeq ($(FURB),)
	@echo "make lockstep needs FURB=path/to/furb_cli (Furbtendulator's headless build)" >&2; exit 1
else
	$(PYTHON) tools/lockstep.py --furb $(FURB) --frames $(FRAMES) --demo
endif

baserom.nes:
	@echo "baserom.nes missing: copy the original ROM here (sha1 $(SHA1))" >&2; exit 1

clean:
	rm -rf build
