# libffi, which has no signature, by the SHA-256 of the release that
# matches GitHub's digest for the asset
LIBFFI_VER := 3.8.3
LIBFFI_URL := https://github.com/libffi/libffi/releases/download/v$(LIBFFI_VER)/libffi-$(LIBFFI_VER).tar.gz
LIBFFI_SHA := ec4eced49619165c5a18a66b00a0a501250e74eb1b0e7b6547c8beabf95a98e2

$(eval $(call tarball,libffi,LIBFFI,tar.gz))

# libffi, the foreign function call library Python's ctypes calls C with;
# into the sysroot, and build/libffi-root for the card
$(MR)/usr/lib/libffi.so: $(B)/dl/libffi-$(LIBFFI_VER).tar.gz $(LIBC)
	rm -rf $(B)/libffi-$(LIBFFI_VER) $(B)/libffi-build $(B)/libffi-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/libffi-build
	cd $(B)/libffi-build && $(B)/libffi-$(LIBFFI_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/libffi-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/libffi-build install DESTDIR=$(B)/libffi-root >/dev/null
	$(MAKE) -C $(B)/libffi-build install DESTDIR=$(MR) >/dev/null
	rm -f $(MR)/usr/lib/libffi.la
	touch $@

$(P)/libffi.stamp: $(MR)/usr/lib/libffi.so
	rm -rf $(P)/libffi
	mkdir -p $(P)/libffi/usr/lib
	cp -P $(B)/libffi-root/usr/lib/libffi.so.* $(P)/libffi/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/libffi/usr/lib/libffi.so.*.*
	touch $@
$(eval $(call package,libffi,$(LIBFFI_VER),r0,The foreign function call library,MIT,https://sourceware.org/libffi/))

CLEAN += $(B)/libffi-$(LIBFFI_VER) $(B)/libffi-build $(B)/libffi-root
