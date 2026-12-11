# kbd, by the SHA-256 of the release whose signature (of the uncompressed
# tar) checked good, Alexey Gladkov's key
# 7F2A3D07298149A0793C9A4EA45ABA544CFFD434 (kernel.org's keys)
KBD_VER := 2.10.0
KBD_URL := https://www.kernel.org/pub/linux/utils/kbd/kbd-$(KBD_VER).tar.xz
KBD_SHA := 6e5ca4f8d76ee9e3a8db700b667f13e12aac9933828a64e1aaad93d26be9b479

$(eval $(call tarball,kbd,KBD,tar.xz))

# kbd, the console's keyboard and font tools (loadkeys, setfont, and the
# rest) and its keymaps and fonts, as upstream builds them, with the
# sysroot's compression libraries for compressed keymaps, as it finds
# them; into build/kbd-root. Not vlock, which needs PAM, which the system
# doesn't use (shadow is built without it)
$(B)/kbd-root/usr/bin/loadkeys: $(B)/dl/kbd-$(KBD_VER).tar.xz $(MR)/usr/lib/libz.so \
		$(MR)/usr/lib/libbz2.so $(MR)/usr/lib/libzstd.so
	rm -rf $(B)/kbd-$(KBD_VER) $(B)/kbd-build $(B)/kbd-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/kbd-build
	cd $(B)/kbd-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/kbd-$(KBD_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		--disable-vlock CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) \
		> $(B)/kbd-configure.log
	$(MAKE) -C $(B)/kbd-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/kbd-build install DESTDIR=$(B)/kbd-root >/dev/null

# kbd as it installs, but for chvt and its manual page, which ubase's are
# in the system
$(P)/kbd.stamp: $(B)/kbd-root/usr/bin/loadkeys
	rm -rf $(P)/kbd
	mkdir -p $(P)/kbd
	cp -R $(B)/kbd-root/. $(P)/kbd/
	rm $(P)/kbd/usr/bin/chvt $(P)/kbd/usr/share/man/man1/chvt.1
	cd $(P)/kbd/usr/bin && llvm-strip$(LLVM_SUFFIX) $$(for f in *; do \
		head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,kbd,$(KBD_VER),r0,The console's keyboard and font tools,GPL-2.0-or-later,https://kbd-project.org))

CLEAN += $(B)/kbd-$(KBD_VER) $(B)/kbd-build $(B)/kbd-root $(B)/kbd-configure.log
