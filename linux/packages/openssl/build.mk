# OpenSSL, its long-term 3.5 release, by the SHA-256 of the release signed
# by OpenSSL's key B146647E45A7B33947AB226B2A2C87D161692D40
# (openssl-library.org's pubkeys.asc)
OPENSSL_VER := 3.5.10
OPENSSL_URL := https://github.com/openssl/openssl/releases/download/openssl-$(OPENSSL_VER)/openssl-$(OPENSSL_VER).tar.gz
OPENSSL_SHA := 809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03

$(eval $(call tarball,openssl,OPENSSL,tar.gz))

# OpenSSL as upstream builds it, with its openssl command and manual
# pages, but no tests: its libraries, libcrypto and libssl, which apk
# links (signatures, and HTTPS), into the sysroot, and they, the command,
# its configuration (/etc/ssl, its OPENSSLDIR) and its manual pages into
# build/openssl-root for the card
$(MR)/usr/lib/libcrypto.so: $(B)/dl/openssl-$(OPENSSL_VER).tar.gz $(LIBC)
	rm -rf $(B)/openssl-$(OPENSSL_VER) $(B)/openssl-root
	tar -C $(B) -xf $<
	cd $(B)/openssl-$(OPENSSL_VER) && ./Configure linux64-riscv64 --prefix=/usr --libdir=lib \
		--openssldir=/etc/ssl shared no-tests \
		CC="$(UCCL)" AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/openssl-$(OPENSSL_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/openssl-$(OPENSSL_VER) install_programs install_ssldirs install_man_docs \
		DESTDIR=$(B)/openssl-root >/dev/null
	$(MAKE) -C $(B)/openssl-$(OPENSSL_VER) install_dev DESTDIR=$(MR) >/dev/null
	touch $@

# The libraries, as Debian's libssl3 has them: what the system's programs
# link. They were the openssl package's, before the command was
$(P)/libssl3.stamp: $(MR)/usr/lib/libcrypto.so
	rm -rf $(P)/libssl3
	mkdir -p $(P)/libssl3/usr/lib
	cp $(B)/openssl-root/usr/lib/libcrypto.so.3 $(B)/openssl-root/usr/lib/libssl.so.3 $(P)/libssl3/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/libssl3/usr/lib/libcrypto.so.3 $(P)/libssl3/usr/lib/libssl.so.3
	touch $@
$(eval $(call package,libssl3,$(OPENSSL_VER),r0,OpenSSL's libraries,Apache-2.0,https://www.openssl.org,,\
	-I replaces:openssl))

# The openssl command, as Debian's openssl package has it: openssl, its
# configuration, /etc/ssl/openssl.cnf and ct_log_list.cnf, and its manual
# pages (sections 1 and 5; the libraries' 3 and 7 are for programming
# with them). Not c_rehash, CA.pl or tsget, which are Perl's
$(P)/openssl.stamp: $(MR)/usr/lib/libcrypto.so
	rm -rf $(P)/openssl
	mkdir -p $(P)/openssl/usr/bin $(P)/openssl/usr/share/man $(P)/openssl/etc/ssl
	cp $(B)/openssl-root/usr/bin/openssl $(P)/openssl/usr/bin/
	llvm-strip$(LLVM_SUFFIX) $(P)/openssl/usr/bin/openssl
	cp $(B)/openssl-root/etc/ssl/openssl.cnf $(B)/openssl-root/etc/ssl/ct_log_list.cnf $(P)/openssl/etc/ssl/
	cp -R $(B)/openssl-root/usr/share/man/man1 $(B)/openssl-root/usr/share/man/man5 $(P)/openssl/usr/share/man/
	rm $(addprefix $(P)/openssl/usr/share/man/man1/,c_rehash.1ossl CA.pl.1ossl tsget.1ossl)
	touch $@
$(eval $(call package,openssl,$(OPENSSL_VER),r1,OpenSSL's command (openssl),Apache-2.0,https://www.openssl.org))

CLEAN += $(B)/openssl-$(OPENSSL_VER) $(B)/openssl-root
