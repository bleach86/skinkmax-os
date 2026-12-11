# XZ Utils, by the SHA-256 of the release whose signature checked good,
# Lasse Collin's key 3690C240CE51B4670D30AD1C38EE757D69184620
XZ_VER := 5.8.5
XZ_URL := https://github.com/tukaani-project/xz/releases/download/v$(XZ_VER)/xz-$(XZ_VER).tar.xz
XZ_SHA := 753b33d20371fc0765e202763ef7771000b255fcb0b73951cf8c2baa86be47d2

$(eval $(call tarball,xz,XZ,tar.xz))

# XZ Utils' liblzma, which Python's lzma uses; into the sysroot, and
# build/xz-root for the card. The package is the library, not xz's programs
$(MR)/usr/lib/liblzma.so: $(B)/dl/xz-$(XZ_VER).tar.xz $(LIBC)
	rm -rf $(B)/xz-$(XZ_VER) $(B)/xz-build $(B)/xz-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/xz-build
	cd $(B)/xz-build && $(B)/xz-$(XZ_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/xz-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/xz-build install DESTDIR=$(B)/xz-root >/dev/null
	$(MAKE) -C $(B)/xz-build install DESTDIR=$(MR) >/dev/null
	rm -f $(MR)/usr/lib/liblzma.la
	touch $@

$(P)/xz.stamp: $(MR)/usr/lib/liblzma.so
	rm -rf $(P)/xz
	mkdir -p $(P)/xz/usr/lib
	cp -P $(B)/xz-root/usr/lib/liblzma.so.* $(P)/xz/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/xz/usr/lib/liblzma.so.*.*
	touch $@
$(eval $(call package,xz,$(XZ_VER),r0,XZ Utils' compression library,0BSD,https://tukaani.org/xz/))

CLEAN += $(B)/xz-$(XZ_VER) $(B)/xz-build $(B)/xz-root
