# sudo, by the SHA-256 of the release whose signature checked good, Todd
# C. Miller's key the same from keyserver.ubuntu.com and keys.openpgp.org
SUDO_VER     := 1.9.17p2
SUDO_URL     := https://www.sudo.ws/dist/sudo-$(SUDO_VER).tar.gz
SUDO_SHA     := 4a38a1ab3adb1199257edc2a7c4a2bd714665eb605b04368843b06dada2cfcfb

$(eval $(call tarball,sudo,SUDO,tar.gz))

# sudo: its sudoers policy built in (no plugins to load), passwords checked
# against /etc/shadow (no PAM), its log /var/log/sudo.log (no syslog daemon
# here), no mail; into build/sudo-root, owners left to mkcard.sh (the
# builder isn't root), and the card takes sudo, sudoedit and visudo
$(B)/sudo-root/usr/bin/sudo: $(B)/dl/sudo-$(SUDO_VER).tar.gz $(LIBC)
	rm -rf $(B)/sudo-$(SUDO_VER) $(B)/sudo-build $(B)/sudo-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/sudo-build
	cd $(B)/sudo-build && $(B)/sudo-$(SUDO_VER)/configure --host=riscv64-linux-musl \
		--build=$(shell cc -dumpmachine) --prefix=/usr --sysconfdir=/etc --libexecdir=/usr/lib \
		--with-rundir=/run/sudo --with-vardir=/var/lib/sudo --with-logging=file \
		--with-logpath=/var/log/sudo.log --with-secure-path=/usr/sbin:/usr/bin --with-env-editor \
		--without-pam --without-sendmail --disable-nls --enable-zlib=no \
		--enable-static-sudoers --disable-shared-libutil --disable-shared \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/sudo-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/sudo-build install DESTDIR=$(B)/sudo-root INSTALL_OWNER= >/dev/null

# sudo, set-user-ID root; its stock sudoers, with the line letting the wheel
# group's members run anything (with their own password) turned on
$(P)/sudo.stamp: $(B)/sudo-root/usr/bin/sudo
	rm -rf $(P)/sudo
	mkdir -p $(P)/sudo/usr/bin $(P)/sudo/usr/sbin $(P)/sudo/etc/sudoers.d \
		$(P)/sudo/usr/share/man/man5 $(P)/sudo/usr/share/man/man8
	cd $(B)/sudo-root && cp -P usr/bin/sudo usr/bin/sudoedit $(P)/sudo/usr/bin/ && \
		cp usr/sbin/visudo $(P)/sudo/usr/sbin/ && cp etc/sudo.conf $(P)/sudo/etc/ && \
		cp usr/share/man/man8/sudo.8 usr/share/man/man8/sudoedit.8 usr/share/man/man8/visudo.8 \
			$(P)/sudo/usr/share/man/man8/ && \
		cp usr/share/man/man5/sudoers.5 usr/share/man/man5/sudo.conf.5 \
			usr/share/man/man5/sudoers_timestamp.5 $(P)/sudo/usr/share/man/man5/
	sed 's/^# %wheel ALL=(ALL:ALL) ALL$$/%wheel ALL=(ALL:ALL) ALL/' $(B)/sudo-root/etc/sudoers \
		> $(P)/sudo/etc/sudoers
	grep -qx '%wheel ALL=(ALL:ALL) ALL' $(P)/sudo/etc/sudoers
	llvm-strip$(LLVM_SUFFIX) $(P)/sudo/usr/bin/sudo $(P)/sudo/usr/sbin/visudo
	chmod 4755 $(P)/sudo/usr/bin/sudo
	chmod 440 $(P)/sudo/etc/sudoers
	touch $@
$(eval $(call package,sudo,$(subst p,_p,$(SUDO_VER)),r0,Run commands as another user,ISC,https://www.sudo.ws))

CLEAN += $(B)/sudo-$(SUDO_VER) $(B)/sudo-build $(B)/sudo-root
