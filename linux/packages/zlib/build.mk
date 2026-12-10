# zlib, by the SHA-256 of the release whose signature checked good, Mark
# Adler's key the same from keyserver.ubuntu.com and keys.openpgp.org
ZLIB_VER     := 1.4
ZLIB_URL     := https://zlib.net/zlib-$(ZLIB_VER).tar.gz
ZLIB_SHA     := 02dd159783677a749c04adbdd02b55b8a2bcc7e054f51b76b549199a916ad584

$(eval $(call tarball,zlib,ZLIB,tar.gz))

# zlib, which mandoc links (it reads gzipped manual pages), into the
# sysroot, and build/zlib-root for the card
$(MR)/usr/lib/libz.so: $(B)/dl/zlib-$(ZLIB_VER).tar.gz $(LIBC)
	rm -rf $(B)/zlib-$(ZLIB_VER) $(B)/zlib-root
	tar -C $(B) -xf $<
	cd $(B)/zlib-$(ZLIB_VER) && CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) \
		RANLIB=llvm-ranlib$(LLVM_SUFFIX) ./configure --prefix=/usr >/dev/null
	$(MAKE) -C $(B)/zlib-$(ZLIB_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/zlib-$(ZLIB_VER) install DESTDIR=$(B)/zlib-root >/dev/null
	$(MAKE) -C $(B)/zlib-$(ZLIB_VER) install DESTDIR=$(MR) >/dev/null
	touch $@

$(P)/zlib.stamp: $(MR)/usr/lib/libz.so
	rm -rf $(P)/zlib
	mkdir -p $(P)/zlib/usr/lib
	cp -P $(B)/zlib-root/usr/lib/libz.so.* $(P)/zlib/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/zlib/usr/lib/libz.so.$(ZLIB_VER)
	touch $@
$(eval $(call package,zlib,$(ZLIB_VER),r0,The compression library,Zlib,https://zlib.net))

CLEAN += $(B)/zlib-$(ZLIB_VER) $(B)/zlib-root
