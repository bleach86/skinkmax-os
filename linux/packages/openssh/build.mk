# OpenSSH, portable, by the SHA-256 of the release whose signature checked
# good, Damien Miller's key the same from OpenBSD's RELEASE_KEY.asc and
# keyserver.ubuntu.com
OPENSSH_VER  := 10.6p2
OPENSSH_URL  := https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-$(OPENSSH_VER).tar.gz
OPENSSH_SHA  := 9ae44872090cf2f06b3cf9ff147e7f16f309671340763ed2f99248398ae29d5b

$(eval $(call tarball,openssh,OPENSSH,tar.gz))

# OpenSSH: sshd, which rc.init starts, its sftp-server, and ssh, scp, sftp
# and ssh-keygen and the rest; into build/openssh-root. With its own crypto,
# no OpenSSL; no zlib, so no compression; no lastlog or wtmp, which musl
# doesn't keep. Its configuration in /etc/ssh, sshd's unprivileged half in
# /var/empty as user sshd. With packages/openssh/patches. Stripped by llvm-strip,
# not install's strip.
$(B)/openssh-root/usr/sbin/sshd: $(B)/dl/openssh-$(OPENSSH_VER).tar.gz $(wildcard packages/openssh/patches/*.patch) $(LIBC)
	rm -rf $(B)/openssh-$(OPENSSH_VER) $(B)/openssh-build $(B)/openssh-root
	tar -C $(B) -xf $<
	for p in $(sort $(wildcard packages/openssh/patches/*.patch)); do \
		patch -s -d $(B)/openssh-$(OPENSSH_VER) -p1 < $$p || exit 1; done
	mkdir -p $(B)/openssh-build
	cd $(B)/openssh-build && $(B)/openssh-$(OPENSSH_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --sysconfdir=/etc/ssh --libexecdir=/usr/lib/ssh --with-pid-dir=/run \
		--with-privsep-path=/var/empty --with-privsep-user=sshd --with-mantype=man \
		--without-openssl --without-zlib --disable-lastlog --disable-wtmp --disable-wtmpx \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/openssh-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/openssh-build install-nokeys DESTDIR=$(B)/openssh-root STRIP_OPT= >/dev/null

$(P)/openssh.stamp: $(B)/openssh-root/usr/sbin/sshd
	rm -rf $(P)/openssh
	mkdir -p $(P)/openssh
	cp -R $(B)/openssh-root/. $(P)/openssh/
	cd $(P)/openssh/usr && llvm-strip$(LLVM_SUFFIX) sbin/sshd lib/ssh/* \
		$(addprefix bin/,ssh scp sftp ssh-add ssh-agent ssh-keygen ssh-keyscan)
	touch $@
$(eval $(call package,openssh,$(subst p,_p,$(OPENSSH_VER)),r0,OpenSSH's server and client,SSH-OpenSSH,https://www.openssh.com))

CLEAN += $(B)/openssh-$(OPENSSH_VER) $(B)/openssh-build $(B)/openssh-root
