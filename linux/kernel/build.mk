# The kernel and OpenSBI: build/SKINKMAX.BIN, OpenSBI with the device tree
# and Linux, with our drivers and patches (kernel/patches).

# Linux, the long-term 6.18 release, by its SHA-256 from kernel.org's
# sha256sums.asc
KVER := 6.18.67
KSHA := 5101aecb9198c8153f6915b5f5186333b8e5f01b7f19ae465f39c14dc3a0a54c
KURL := https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-$(KVER).tar.xz

# OpenSBI v1.9, by its commit
OSBI_URL    := https://github.com/riscv-software-src/opensbi.git
OSBI_COMMIT := cbf9f6734dd85a982c63e3cb5db7ffe09da839ca

K   := $(B)/linux-$(KVER)
KO  := $(B)/kernel
OS  := $(B)/opensbi
OSO := $(B)/opensbi-build
KMAKE := $(MAKE) -C $(K) O=$(KO) ARCH=riscv LLVM=$(LLVM_SUFFIX)

$(B)/linux-$(KVER).tar.xz:
	@mkdir -p $(B)
	curl -sSfL -o $@.part $(KURL)
	echo "$(KSHA)  $@.part" | sha256sum -c --quiet
	mv $@.part $@

$(K)/Makefile: $(B)/linux-$(KVER).tar.xz
	tar -C $(B) -xf $<
	touch $@

# Our changes to Linux's own files, patches/linux. The files the patches
# touched last time, and touch now, come fresh from the tarball first, so
# a patch changed or dropped leaves nothing behind; tar's -m dates them
# now, so kbuild rebuilds what they're in. .patched lists them.
KPATCHES := $(sort $(wildcard kernel/patches/*.patch))
$(K)/.patched: $(K)/Makefile $(KPATCHES)
	f="$$(cat $@ 2>/dev/null; sed -n 's|^+++ b/||p' /dev/null $(KPATCHES) | cut -f1)"; \
	if [ -n "$$f" ]; then \
		tar -C $(B) -xmf $(B)/linux-$(KVER).tar.xz $$(printf 'linux-$(KVER)/%s\n' $$f | sort -u); \
	fi
	for p in $(KPATCHES); do patch -d $(K) -p1 -s < $$p || exit 1; done
	sed -n 's|^+++ b/||p' /dev/null $(KPATCHES) | cut -f1 | sort -u > $@

$(OS)/Makefile:
	rm -rf $(OS)
	git clone -q $(OSBI_URL) $(OS)
	git -C $(OS) checkout -q $(OSBI_COMMIT)

# Our drivers go into the kernel's tree beside its own of their kind, each
# with its Kconfig entry (kernel/Kconfig.<driver>): the card's with the MMC hosts,
# the mouse and pads' with the miscellaneous input drivers, the sound's with
# the generic sound drivers, the random number generator's with the others,
# the framebuffer's with the fbdev drivers
DRIVERS :=

# $(1) the driver, $(2) its directory in the tree, $(3) its Kconfig symbol
define driver
$(K)/$(2)/$(1).c: kernel/$(1).c kernel/Kconfig.$(1) $(K)/Makefile
	cp $$< $$@
	grep -q $(3) $(K)/$(2)/Kconfig || cat kernel/Kconfig.$(1) >> $(K)/$(2)/Kconfig
	grep -q $(3) $(K)/$(2)/Makefile || echo 'obj-$$$$(CONFIG_$(3)) += $(1).o' >> $(K)/$(2)/Makefile
DRIVERS += $(K)/$(2)/$(1).c
endef
$(eval $(call driver,skinkmax_sd,drivers/mmc/host,MMC_SKINKMAX))
$(eval $(call driver,skinkmax_input,drivers/input/misc,INPUT_SKINKMAX))
$(eval $(call driver,skinkmax_sound,sound/drivers,SND_SKINKMAX))
$(eval $(call driver,skinkmax_opl3,sound/drivers,SND_SKINKMAX_OPL3))
$(eval $(call driver,skinkmax_rng,drivers/char/hw_random,HW_RANDOM_SKINKMAX))
$(eval $(call driver,skinkmax_fb,drivers/video/fbdev,FB_SKINKMAX))

$(KO)/.config: kernel/kernel.config $(DRIVERS)
	@mkdir -p $(KO)
	cp kernel/kernel.config $(B)/kernel.fragment
	$(KMAKE) KCONFIG_ALLCONFIG=$(B)/kernel.fragment allnoconfig >/dev/null
	@# Every option asked for must have stuck
	@grep '^CONFIG_' $(B)/kernel.fragment | while read -r l; do \
		grep -qxF "$$l" $@ || { echo "kernel config: $$l didn't stick" >&2; rm -f $@; exit 1; }; \
	done
	@# allnoconfig leaves .config alone when nothing in it changed, which
	@# left it older than what it's made from, and made again every time
	touch $@

$(KO)/arch/riscv/boot/Image: $(KO)/.config $(DRIVERS) $(K)/.patched
	$(KMAKE) -j$(JOBS) Image

$(B)/skinkmax.dtb: kernel/skinkmax.dts
	@mkdir -p $(B)
	dtc -q -I dts -O dtb -o $@ $<

OSBI_PLATFORM := $(wildcard ../opensbi/skinkmax/*)

$(B)/SKINKMAX.BIN: $(KO)/arch/riscv/boot/Image $(B)/skinkmax.dtb $(OS)/Makefile $(OSBI_PLATFORM)
	$(MAKE) -C $(OS) O=$(OSO) LLVM=$(LLVM_SUFFIX) \
		PLATFORM_DIR=$(abspath ../opensbi) PLATFORM=skinkmax \
		FW_PAYLOAD_PATH=$(KO)/arch/riscv/boot/Image FW_FDT_PATH=$(B)/skinkmax.dtb
	cp $(OSO)/platform/skinkmax/firmware/fw_payload.bin $@

CLEAN += $(KO) $(OSO) $(B)/skinkmax.dtb $(B)/SKINKMAX.BIN
