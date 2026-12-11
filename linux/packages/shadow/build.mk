# shadow, by the SHA-256 of the release whose signature checked good,
# Alejandro Colomar's key the same from keyserver.ubuntu.com and
# keys.openpgp.org
SHADOW_VER   := 4.20.4
SHADOW_URL   := https://github.com/shadow-maint/shadow/releases/download/$(SHADOW_VER)/shadow-$(SHADOW_VER).tar.xz
SHADOW_SHA   := 639d03cd7821b4086deba50485a1b8041acbb0d1d3c33c20ebd4708e0eeb9bc7

$(eval $(call tarball,shadow,SHADOW,tar.xz))

# shadow: login, su, passwd, useradd and the rest, into build/shadow-root.
# No PAM, logind, subordinate IDs or NLS, and none of the libraries it can
# use (ACL, audit, SELinux, libbsd, nscd, sssd, tcb); login's and su's
# utmp and wtmp through utmps, as musl's functions do nothing. Its manual
# pages are made from DocBook only, by xsltproc and DocBook's stylesheets,
# so none yet.
$(B)/shadow-root/usr/sbin/useradd: $(B)/dl/shadow-$(SHADOW_VER).tar.xz $(LIBC) $(MR)/usr/lib/libutmps.a
	rm -rf $(B)/shadow-$(SHADOW_VER) $(B)/shadow-build $(B)/shadow-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/shadow-build
	cd $(B)/shadow-build && $(B)/shadow-$(SHADOW_VER)/configure --host=riscv64-linux-musl \
		--build=$(shell cc -dumpmachine) --prefix=/usr --sysconfdir=/etc --disable-shared \
		--disable-nls --disable-logind --disable-subordinate-ids --without-libpam \
		--without-audit --without-selinux --without-acl --without-btrfs --without-tcb \
		--without-nscd --without-sssd --without-libbsd \
		CC="$(UCCL)" CFLAGS="-O2 $(UTMPS_CFLAGS)" LIBS="$(UTMPS_LIBS)" \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/shadow-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/shadow-build install DESTDIR=$(B)/shadow-root >/dev/null

# The card's of it, as Debian's passwd and login packages have them (and su,
# which Debian's is util-linux's, PAM's here): the accounts' and groups'
# tools, login, su, newgrp and sg; all in /usr. passwd, su, chsh, chfn,
# newgrp and gpasswd set-user-ID root, as Debian's. login.defs as shadow
# has it, but for passwords' hashes, SHA-512, the strongest musl's crypt()
# has, as the card's are, in place of the DES shadow takes without PAM.
# They take over ubase's login, su and passwd
SHADOW_BIN  := login su passwd chage chfn chsh gpasswd newgrp sg faillog
SHADOW_SBIN := useradd userdel usermod groupadd groupdel groupmod chpasswd chgpasswd newusers \
	pwck grpck pwconv pwunconv grpconv grpunconv vipw vigr
SHADOW_SUID := passwd su chsh chfn newgrp gpasswd
$(P)/shadow.stamp: $(B)/shadow-root/usr/sbin/useradd
	rm -rf $(P)/shadow
	mkdir -p $(P)/shadow/usr/bin $(P)/shadow/usr/sbin $(P)/shadow/etc
	cd $(B)/shadow-root && for p in $(SHADOW_BIN); do \
		cp -P $$(ls -d bin/$$p usr/bin/$$p 2>/dev/null) $(P)/shadow/usr/bin/ || exit 1; done
	cd $(B)/shadow-root && cp -P $(addprefix usr/sbin/,$(SHADOW_SBIN)) $(P)/shadow/usr/sbin/
	cd $(P)/shadow/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin sbin -type f)
	cd $(P)/shadow/usr/bin && chmod 4755 $(SHADOW_SUID)
	sed 's/^#\{0,1\}[[:space:]]*ENCRYPT_METHOD[[:space:]].*/ENCRYPT_METHOD SHA512/' \
		$(B)/shadow-root/etc/login.defs > $(P)/shadow/etc/login.defs
	grep -q '^ENCRYPT_METHOD SHA512$$' $(P)/shadow/etc/login.defs
	touch $@
$(eval $(call package,shadow,$(SHADOW_VER),r1,Tools for accounts and groups; login and su,BSD-3-Clause,\
	https://github.com/shadow-maint/shadow,,-I replaces:ubase))

CLEAN += $(B)/shadow-$(SHADOW_VER) $(B)/shadow-build $(B)/shadow-root
