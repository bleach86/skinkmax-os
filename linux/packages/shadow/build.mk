# shadow, by the SHA-256 of the release whose signature checked good,
# Alejandro Colomar's key the same from keyserver.ubuntu.com and
# keys.openpgp.org
SHADOW_VER   := 4.20.4
SHADOW_URL   := https://github.com/shadow-maint/shadow/releases/download/$(SHADOW_VER)/shadow-$(SHADOW_VER).tar.xz
SHADOW_SHA   := 639d03cd7821b4086deba50485a1b8041acbb0d1d3c33c20ebd4708e0eeb9bc7

$(eval $(call tarball,shadow,SHADOW,tar.xz))

# shadow: useradd and the rest, into build/shadow-root, of which the card
# takes the tools for accounts and groups (SHADOW_TOOLS) and login.defs;
# ubase's login, passwd and su stay. No PAM, logind, subordinate IDs or
# NLS, and none of the libraries it can use (ACL, audit, SELinux, libbsd,
# nscd, sssd, tcb). Its manual pages are made from DocBook only, by
# xsltproc and DocBook's stylesheets, so none yet.
SHADOW_TOOLS := useradd userdel usermod groupadd groupdel groupmod
$(B)/shadow-root/usr/sbin/useradd: $(B)/dl/shadow-$(SHADOW_VER).tar.xz $(LIBC)
	rm -rf $(B)/shadow-$(SHADOW_VER) $(B)/shadow-build $(B)/shadow-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/shadow-build
	cd $(B)/shadow-build && $(B)/shadow-$(SHADOW_VER)/configure --host=riscv64-linux-musl \
		--build=$(shell cc -dumpmachine) --prefix=/usr --sysconfdir=/etc --disable-shared \
		--disable-nls --disable-logind --disable-subordinate-ids --without-libpam \
		--without-audit --without-selinux --without-acl --without-btrfs --without-tcb \
		--without-nscd --without-sssd --without-libbsd --without-su \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/shadow-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/shadow-build install DESTDIR=$(B)/shadow-root >/dev/null

$(P)/shadow.stamp: $(B)/shadow-root/usr/sbin/useradd
	rm -rf $(P)/shadow
	mkdir -p $(P)/shadow/usr/sbin $(P)/shadow/etc
	cd $(B)/shadow-root && cp $(addprefix usr/sbin/,$(SHADOW_TOOLS)) $(P)/shadow/usr/sbin/ && \
		cp etc/login.defs $(P)/shadow/etc/
	llvm-strip$(LLVM_SUFFIX) $(addprefix $(P)/shadow/usr/sbin/,$(SHADOW_TOOLS))
	touch $@
$(eval $(call package,shadow,$(SHADOW_VER),r0,Tools for accounts and groups,BSD-3-Clause,https://github.com/shadow-maint/shadow))

CLEAN += $(B)/shadow-$(SHADOW_VER) $(B)/shadow-build $(B)/shadow-root
