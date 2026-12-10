# OpenSSL, its long-term 3.5 release, by the SHA-256 of the release signed
# by OpenSSL's key B146647E45A7B33947AB226B2A2C87D161692D40
# (openssl-library.org's pubkeys.asc)
OPENSSL_VER := 3.5.10
OPENSSL_URL := https://github.com/openssl/openssl/releases/download/openssl-$(OPENSSL_VER)/openssl-$(OPENSSL_VER).tar.gz
OPENSSL_SHA := 809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03

$(eval $(call tarball,openssl,OPENSSL,tar.gz))

# OpenSSL's libraries, libcrypto and libssl, which apk links (signatures,
# and HTTPS); no openssl command, documents or tests. Into the sysroot, and
# build/openssl-root for the card
$(MR)/usr/lib/libcrypto.so: $(B)/dl/openssl-$(OPENSSL_VER).tar.gz $(LIBC)
	rm -rf $(B)/openssl-$(OPENSSL_VER) $(B)/openssl-root
	tar -C $(B) -xf $<
	cd $(B)/openssl-$(OPENSSL_VER) && ./Configure linux64-riscv64 --prefix=/usr --libdir=lib \
		--openssldir=/etc/ssl shared no-apps no-docs no-tests \
		CC="$(UCCL)" AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/openssl-$(OPENSSL_VER) -j$(JOBS) build_libs >/dev/null
	$(MAKE) -C $(B)/openssl-$(OPENSSL_VER) install_runtime_libs DESTDIR=$(B)/openssl-root >/dev/null
	$(MAKE) -C $(B)/openssl-$(OPENSSL_VER) install_dev DESTDIR=$(MR) >/dev/null
	touch $@

$(P)/openssl.stamp: $(MR)/usr/lib/libcrypto.so
	rm -rf $(P)/openssl
	mkdir -p $(P)/openssl/usr/lib
	cp $(B)/openssl-root/usr/lib/libcrypto.so.3 $(B)/openssl-root/usr/lib/libssl.so.3 $(P)/openssl/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/openssl/usr/lib/libcrypto.so.3 $(P)/openssl/usr/lib/libssl.so.3
	touch $@
$(eval $(call package,openssl,$(OPENSSL_VER),r0,OpenSSL's libraries,Apache-2.0,https://www.openssl.org))

CLEAN += $(B)/openssl-$(OPENSSL_VER) $(B)/openssl-root
