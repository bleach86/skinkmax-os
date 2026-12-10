# ALSA's tools, by the SHA-256 of the release # signed by the ALSA Release Team's key,
# F04DF50737AC1A884C4B3D718380596DA6E59C91
ALSA_TOOLS_VER := 1.2.15
ALSA_TOOLS_URL := https://www.alsa-project.org/files/pub/tools/alsa-tools-$(ALSA_TOOLS_VER).tar.bz2
ALSA_TOOLS_SHA := 800498d35233672ef67f4bf74cc6e1d37e1fe70c0540e2d2e062f2319e7b5df7

$(eval $(call tarball,alsa-tools,ALSA_TOOLS,tar.bz2))

# ALSA's tools: sbiload, which loads FM instruments into an OPL3's synth
# port, with its instrument files; the others are for other cards'
# hardware, or need GTK or FLTK. Into build/alsa-tools-root
$(B)/alsa-tools-root/usr/bin/sbiload: $(B)/dl/alsa-tools-$(ALSA_TOOLS_VER).tar.bz2 \
    $(MR)/usr/lib/libasound.so
	rm -rf $(B)/alsa-tools-$(ALSA_TOOLS_VER) $(B)/sbiload-build $(B)/alsa-tools-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/sbiload-build
	cd $(B)/sbiload-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/alsa-tools-$(ALSA_TOOLS_VER)/seq/sbiload/configure --host=riscv64-linux-musl \
		--prefix=/usr CC="$(UCCL)" CFLAGS=-O2 >/dev/null
	$(MAKE) -C $(B)/sbiload-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/sbiload-build install DESTDIR=$(B)/alsa-tools-root >/dev/null

# sbiload and its instruments
$(P)/alsa-tools.stamp: $(B)/alsa-tools-root/usr/bin/sbiload
	rm -rf $(P)/alsa-tools
	mkdir -p $(P)/alsa-tools
	cp -R $(B)/alsa-tools-root/usr $(P)/alsa-tools/
	llvm-strip$(LLVM_SUFFIX) $(P)/alsa-tools/usr/bin/sbiload
	touch $@
$(eval $(call package,alsa-tools,$(ALSA_TOOLS_VER),r0,sbiload,GPL-2.0-or-later,https://www.alsa-project.org))

CLEAN += $(B)/alsa-tools-$(ALSA_TOOLS_VER) $(B)/sbiload-build $(B)/alsa-tools-root
