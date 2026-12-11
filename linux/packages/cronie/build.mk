# cronie, by the SHA-256 of Debian's cronie_1.7.2.orig.tar.gz (the same
# file), in Debian testing's Sources index, whose InRelease checked good,
# Debian's archive keys: the release has no signature of its own
CRONIE_VER := 1.7.2
CRONIE_URL := https://github.com/cronie-crond/cronie/releases/download/cronie-$(CRONIE_VER)/cronie-$(CRONIE_VER).tar.gz
CRONIE_SHA := f1da374a15ba7605cf378347f96bc8b678d3d7c0765269c8242cfe5b0789c571

$(eval $(call tarball,cronie,CRONIE,tar.gz))

# cronie, as upstream builds it, into build/cronie-root: crond, crontab and
# cronnext, reading users' crontabs from /var/spool/cron, and /etc/crontab
# and /etc/cron.d. Not anacron, which Debian's cron hasn't either, and
# which needs cronie's contrib/ scripts to run it. With
# packages/cronie/patches: upstream's commits since 1.7.2 to crontab's
# backup of the crontab it replaces or removes, in their order (01 b3a54d0,
# 02 fd466b6, 03 3d187a4, 04 fd56df9, 05 855519a). Without the last two,
# a crontab -r or a new crontab with no ~/.cache crashes: its mkdir fails,
# and the way out reads an unset umask, which Clang takes as a way that
# can't happen, and writes into an unset FILE
$(B)/cronie-root/usr/sbin/crond: $(B)/dl/cronie-$(CRONIE_VER).tar.gz $(wildcard packages/cronie/patches/*.patch) $(LIBC)
	rm -rf $(B)/cronie-$(CRONIE_VER) $(B)/cronie-build $(B)/cronie-root
	tar -C $(B) -xf $<
	for p in $(sort $(wildcard packages/cronie/patches/*.patch)); do \
		patch -s -d $(B)/cronie-$(CRONIE_VER) -p1 < $$p || exit 1; done
	mkdir -p $(B)/cronie-build
	cd $(B)/cronie-build && $(B)/cronie-$(CRONIE_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-anacron \
		CC="$(UCCL)" CFLAGS=-O2 > $(B)/cronie-configure.log
	$(MAKE) -C $(B)/cronie-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/cronie-build install DESTDIR=$(B)/cronie-root >/dev/null

# cronie as it installs, with crontab set-user-ID root, as Fedora's has
# it, to write users' crontabs into /var/spool/cron (root's alone);
# /etc/cron.d for packages' crontabs; and an empty /etc/cron.deny, as
# Fedora's, which lets every user have a crontab (with neither cron.allow
# nor cron.deny, only root may). With crond's dinit service,
# packages/cronie/dinit.d, which the package enables
$(P)/cronie.stamp: $(B)/cronie-root/usr/sbin/crond $(wildcard packages/cronie/dinit.d/* packages/cronie/dinit.d/*/*)
	rm -rf $(P)/cronie
	mkdir -p $(P)/cronie/etc/cron.d $(P)/cronie/var/spool/cron
	cp -R $(B)/cronie-root/. $(P)/cronie/
	llvm-strip$(LLVM_SUFFIX) $(P)/cronie/usr/sbin/crond $(P)/cronie/usr/bin/crontab $(P)/cronie/usr/bin/cronnext
	: > $(P)/cronie/etc/cron.deny
	chmod 4755 $(P)/cronie/usr/bin/crontab
	chmod 700 $(P)/cronie/var/spool/cron
	mkdir -p $(P)/cronie/usr/lib && cp -R packages/cronie/dinit.d $(P)/cronie/usr/lib/
	touch $@
$(eval $(call package,cronie,$(CRONIE_VER),r2,The cron daemon (crond and crontab),\
	ISC AND BSD-3-Clause AND GPL-2.0-or-later,https://github.com/cronie-crond/cronie))

CLEAN += $(B)/cronie-$(CRONIE_VER) $(B)/cronie-build $(B)/cronie-root $(B)/cronie-configure.log
