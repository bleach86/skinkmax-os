# OpenSSH, portable, by the SHA-256 of the release whose signature checked
# good, Damien Miller's key the same from OpenBSD's RELEASE_KEY.asc and
# keyserver.ubuntu.com
OPENSSH_VER  := 10.6p2
OPENSSH_URL  := https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-$(OPENSSH_VER).tar.gz
OPENSSH_SHA  := 9ae44872090cf2f06b3cf9ff147e7f16f309671340763ed2f99248398ae29d5b

$(eval $(call tarball,openssh,OPENSSH,tar.gz))

# OpenSSH: sshd, its sftp-server, and ssh, scp, sftp and ssh-keygen and
# the rest; into build/openssh-root. With its own crypto, no OpenSSL; no
# zlib, so no compression. Sessions go in the login records through utmps,
# linked in, with Alpine's flags: utmpx and wtmpx, not utmp, wtmp or
# lastlog, which musl doesn't keep. utmps' headers come after OpenSSH's
# own (--with-cppflags, not Alpine's --with-cflags), as utmps has a
# config.h too, which would be taken for OpenSSH's in a build out of its
# tree. Its configuration in /etc/ssh, sshd's unprivileged half in
# /var/empty as user sshd. With packages/openssh/patches. Stripped by
# llvm-strip, not install's strip.
$(B)/openssh-root/usr/sbin/sshd: $(B)/dl/openssh-$(OPENSSH_VER).tar.gz $(wildcard packages/openssh/patches/*.patch) $(LIBC) \
		$(MR)/usr/lib/libutmps.a
	rm -rf $(B)/openssh-$(OPENSSH_VER) $(B)/openssh-build $(B)/openssh-root
	tar -C $(B) -xf $<
	for p in $(sort $(wildcard packages/openssh/patches/*.patch)); do \
		patch -s -d $(B)/openssh-$(OPENSSH_VER) -p1 < $$p || exit 1; done
	mkdir -p $(B)/openssh-build
	cd $(B)/openssh-build && $(B)/openssh-$(OPENSSH_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --sysconfdir=/etc/ssh --libexecdir=/usr/lib/ssh --with-pid-dir=/run \
		--with-privsep-path=/var/empty --with-privsep-user=sshd --with-mantype=man \
		--without-openssl --without-zlib --disable-utmp --disable-wtmp --disable-lastlog \
		--with-cppflags="$(UTMPS_CFLAGS)" --with-libs="$(UTMPS_LIBS)" \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/openssh-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/openssh-build install-nokeys DESTDIR=$(B)/openssh-root STRIP_OPT= >/dev/null

# OpenSSH as it installs, with its dinit services (packages/openssh/dinit.d):
# sshd, which the card enables (root.stamp makes its link in
# /etc/dinit.d/boot.d), with sshd-keygen, which makes its host keys first;
# and sshd-sessions, which the package enables, and which ends the
# sessions as the system stops (sshd-sessions-stop) while the network is
# still up. packages/openssh/post-upgrade enables sshd on a board coming
# from rc.init, which started it
OPENSSH_DINIT := $(wildcard packages/openssh/dinit.d/* packages/openssh/dinit.d/*/*)
$(P)/openssh.stamp: $(B)/openssh-root/usr/sbin/sshd $(OPENSSH_DINIT) packages/openssh/sshd-sessions-stop
	rm -rf $(P)/openssh
	mkdir -p $(P)/openssh
	cp -R $(B)/openssh-root/. $(P)/openssh/
	cd $(P)/openssh/usr && llvm-strip$(LLVM_SUFFIX) sbin/sshd lib/ssh/* \
		$(addprefix bin/,ssh scp sftp ssh-add ssh-agent ssh-keygen ssh-keyscan)
	cp -R packages/openssh/dinit.d $(P)/openssh/usr/lib/
	cp packages/openssh/sshd-sessions-stop $(P)/openssh/usr/lib/ssh/
	touch $@
$(eval $(call package,openssh,$(subst p,_p,$(OPENSSH_VER)),r1,OpenSSH's server and client,SSH-OpenSSH,\
	https://www.openssh.com,,--script post-upgrade:packages/openssh/post-upgrade))

CLEAN += $(B)/openssh-$(OPENSSH_VER) $(B)/openssh-build $(B)/openssh-root
