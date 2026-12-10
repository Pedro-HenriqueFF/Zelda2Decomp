# Gate A: rebuild must be byte-identical to the original ROM.
# Toolchain: ca65/ld65 from PATH, else tools/cc65/usr/bin (gitignored local
# extraction of the Ubuntu cc65 2.19 package — see docs/STATUS.md), else
# override CA65=/LD65= explicitly. System install: sudo apt install cc65.
ROM ?= ../Zelda II - The Adventure of Link (USA).nes
EXPECTED_SHA256 := ad8c0fbcf092bf84b48e69fd3964eea4ed91bfe62abc352943d537979782680c

LOCAL65 := ../tools/cc65/usr/bin
CA65 ?= $(shell command -v ca65 2>/dev/null || echo $(LOCAL65)/ca65)
LD65 ?= $(shell command -v ld65 2>/dev/null || echo $(LOCAL65)/ld65)

.PHONY: check clean
check: build/rebuilt.nes
	python3 ../tools/check_asm_slice.py --rom "$(ROM)" --asm zelda2.s
	@actual=$$(sha256sum build/rebuilt.nes | cut -d' ' -f1); \
	if [ "$$actual" != "$(EXPECTED_SHA256)" ]; then \
		echo "GATE A FAIL: rebuilt SHA256 $$actual != expected $(EXPECTED_SHA256)"; \
		cmp "$(ROM)" build/rebuilt.nes | head -5; exit 1; \
	fi
	@echo "GATE A PASS: rebuilt ROM SHA256 matches original"

build/rebuilt.nes: zelda2.s zelda2.cfg build/rom.nes
	$(CA65) -o build/zelda2.o zelda2.s
	$(LD65) -C zelda2.cfg -o build/rebuilt.nes build/zelda2.o

# FORCE: $(ROM) contains spaces, so it cannot be a normal prerequisite.
# The copy is 256 KiB; refreshing it every build is trivial and keeps the
# recipe's quoting simple and correct.
build/rom.nes: FORCE
	mkdir -p build
	cp -- "$(ROM)" build/rom.nes

FORCE:

clean:
	rm -rf build
