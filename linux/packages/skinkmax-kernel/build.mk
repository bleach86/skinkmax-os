# The boot loader's picture, SKINKMAX.PIC (tools/mkpic.py), from
# packages/skinkmax-kernel/art/lizard.png: jimmiet's "lizard" (openclipart.org/detail/178417, public
# domain), packages/skinkmax-kernel/art/lizard.svg, as Inkscape draws it 400 pixels wide:
#   inkscape --export-type=png --export-area-drawing --export-width=400 \
#     --export-filename=packages/skinkmax-kernel/art/lizard.png packages/skinkmax-kernel/art/lizard.svg
$(B)/SKINKMAX.PIC: packages/skinkmax-kernel/art/lizard.png ../tools/mkpic.py
	../tools/mkpic.py $< $@

# skinkmax-kernel: SKINKMAX.BIN, OpenSBI with the device tree and Linux,
# and SKINKMAX.PIC, in /boot, the card's FAT32 partition, which the boot
# loader loads them from
$(P)/skinkmax-kernel.stamp: $(B)/SKINKMAX.BIN $(B)/SKINKMAX.PIC
	rm -rf $(P)/skinkmax-kernel
	mkdir -p $(P)/skinkmax-kernel/boot
	cp $(B)/SKINKMAX.BIN $(B)/SKINKMAX.PIC $(P)/skinkmax-kernel/boot/
	touch $@
$(eval $(call package,skinkmax-kernel,$(KVER),r9,Linux with OpenSBI and the device tree; the boot picture,GPL-2.0-only AND BSD-2-Clause AND LicenseRef-Public-Domain,https://www.kernel.org))
