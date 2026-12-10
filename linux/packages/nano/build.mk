# nano, by the SHA-256 of the release whose signature checked good, Benno
# Schulenberg's key the same from keyserver.ubuntu.com, keys.openpgp.org
# and GNU's keyring
NANO_VER     := 9.3
NANO_URL     := https://www.nano-editor.org/dist/v9/nano-$(NANO_VER).tar.xz
NANO_SHA     := a9affc52c9596ee0682bcdd4ceb3c0b235eb221d83d733dfd9b0dff45897cb0d

$(eval $(call tarball,nano,NANO,tar.xz))

# nano, on ncurses, found by pkg-config in the sysroot; no libmagic or NLS;
# into build/nano-root
$(B)/nano-root/usr/bin/nano: $(B)/dl/nano-$(NANO_VER).tar.xz $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/nano-$(NANO_VER) $(B)/nano-build $(B)/nano-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/nano-build
	cd $(B)/nano-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/nano-$(NANO_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		--sysconfdir=/etc --disable-nls --disable-libmagic --enable-utf8 \
		CC="$(UCCL)" CFLAGS=-O2 >/dev/null
	$(MAKE) -C $(B)/nano-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/nano-build install DESTDIR=$(B)/nano-root >/dev/null

# nano; its sample.nanorc as /etc/nanorc, as Debian has it, with its line
# loading the syntax colouring for every kind of file turned on
$(P)/nano.stamp: $(B)/nano-root/usr/bin/nano
	rm -rf $(P)/nano
	mkdir -p $(P)/nano/usr/share $(P)/nano/etc
	cp -R $(B)/nano-root/usr/bin $(P)/nano/usr/
	cp -R $(B)/nano-root/usr/share/nano $(B)/nano-root/usr/share/man $(P)/nano/usr/share/
	sed 's|^# include /usr/share/nano/\*\.nanorc$$|include /usr/share/nano/*.nanorc|' \
		$(B)/nano-build/doc/sample.nanorc > $(P)/nano/etc/nanorc
	grep -qx 'include /usr/share/nano/\*\.nanorc' $(P)/nano/etc/nanorc
	llvm-strip$(LLVM_SUFFIX) $(P)/nano/usr/bin/nano
	touch $@
$(eval $(call package,nano,$(NANO_VER),r0,The nano text editor,GPL-3.0-or-later,https://www.nano-editor.org))

CLEAN += $(B)/nano-$(NANO_VER) $(B)/nano-build $(B)/nano-root
