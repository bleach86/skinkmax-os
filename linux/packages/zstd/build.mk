# Zstandard, by the SHA-256 of the release whose signature checked good,
# the Zstandard Release Signing Key 4EF4AC63455FC9F4545D9B7DEF8FE99528B52FFD
ZSTD_VER := 1.6.0
ZSTD_URL := https://github.com/facebook/zstd/releases/download/v$(ZSTD_VER)/zstd-$(ZSTD_VER).tar.gz
ZSTD_SHA := 2ba599ae2a257976278e7e71e998433a387bfd18aa7b78678229fd5d84f5e9b8

$(eval $(call tarball,zstd,ZSTD,tar.gz))

# Zstandard's libzstd, which Python's compression.zstd uses, by lib/'s
# Makefile; into the sysroot, and build/zstd-root for the card
ZSTD_MAKE := CC="$(UCCL)" AR=llvm-ar$(LLVM_SUFFIX) PREFIX=/usr
$(MR)/usr/lib/libzstd.so: $(B)/dl/zstd-$(ZSTD_VER).tar.gz $(LIBC)
	rm -rf $(B)/zstd-$(ZSTD_VER) $(B)/zstd-root
	tar -C $(B) -xf $<
	$(MAKE) -C $(B)/zstd-$(ZSTD_VER)/lib -j$(JOBS) $(ZSTD_MAKE) lib-release >/dev/null
	$(MAKE) -C $(B)/zstd-$(ZSTD_VER)/lib $(ZSTD_MAKE) install DESTDIR=$(B)/zstd-root >/dev/null
	$(MAKE) -C $(B)/zstd-$(ZSTD_VER)/lib $(ZSTD_MAKE) install DESTDIR=$(MR) >/dev/null
	touch $@

$(P)/zstd.stamp: $(MR)/usr/lib/libzstd.so
	rm -rf $(P)/zstd
	mkdir -p $(P)/zstd/usr/lib
	cp -P $(B)/zstd-root/usr/lib/libzstd.so.* $(P)/zstd/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/zstd/usr/lib/libzstd.so.$(ZSTD_VER)
	touch $@
$(eval $(call package,zstd,$(ZSTD_VER),r0,Zstandard's compression library,BSD-3-Clause OR GPL-2.0-only,https://facebook.github.io/zstd/))

CLEAN += $(B)/zstd-$(ZSTD_VER) $(B)/zstd-root
