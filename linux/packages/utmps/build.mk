# utmps, by the SHA-256 of the release file whose SHA-512 is Alpine's
# (aports main/utmps/APKBUILD); it has no signature
UTMPS_VER := 0.1.3.4
UTMPS_URL := https://skarnet.org/software/utmps/utmps-$(UTMPS_VER).tar.gz
UTMPS_SHA := 12dcc102ad6ac81f81aecc4950733db94f35081947054b9b1473cac5c90810bc

$(eval $(call tarball,utmps,UTMPS,tar.gz))

# utmps: who's logged in (utmp) and the logins' history (wtmp), which
# musl's own utmpx functions don't keep (they do nothing), kept by two
# daemons the programs ask over Unix sockets, as Alpine has it. Its
# library static, as Alpine links it, as utmps' author would have it, a few
# kB in each program that reads or writes the records, with libskarnet's
# (UTMPS_LIBS), and its headers in /usr/include/utmps (UTMPS_CFLAGS: its
# utmpx.h before musl's); into the sysroot, and build/utmps-root for the
# card
UTMPS_CFLAGS := -I$(MR)/usr/include/utmps
UTMPS_LIBS := $(MR)/usr/lib/libutmps.a $(MR)/usr/lib/libskarnet.a
UTMPS := $(MR)/usr/lib/libutmps.a
$(UTMPS): $(B)/dl/utmps-$(UTMPS_VER).tar.gz $(MR)/usr/lib/libskarnet.so
	rm -rf $(B)/utmps-$(UTMPS_VER) $(B)/utmps-root
	tar -C $(B) -xf $<
	cd $(B)/utmps-$(UTMPS_VER) && CC="$(UCCL)" CFLAGS=-O2 ./configure --target=$(TRIPLE) --prefix=/usr \
		--disable-allstatic --disable-shared --enable-utmp \
		--with-sysdeps=$(MR)/usr/lib/skalibs/sysdeps --with-include=$(MR)/usr/include \
		--with-lib=$(MR)/usr/lib --with-dynlib=$(MR)/usr/lib > $(B)/utmps-configure.log
	$(MAKE) -C $(B)/utmps-$(UTMPS_VER) -j$(JOBS) $(SKARNET_MAKE) >/dev/null
	$(MAKE) -C $(B)/utmps-$(UTMPS_VER) install DESTDIR=$(B)/utmps-root $(SKARNET_MAKE) >/dev/null
	$(MAKE) -C $(B)/utmps-$(UTMPS_VER) install DESTDIR=$(MR) $(SKARNET_MAKE) >/dev/null
	touch $@

# The daemons, utmps-utmpd and utmps-wtmpd, and utmps-write, which
# writes the boot's records, with their services (packages/utmps/dinit.d,
# and the scripts two of them run, libexec), Alpine's OpenRC ones as
# dinit's: utmp-prepare, utmpd, wtmpd and utmp-init, which the system
# starts (boot.d). They run as their own user, utmp, which
# packages/utmps/pre-install makes if the system lacks it (a new card has
# it, packages/skinkmax-base/root/etc/passwd)
UTMPS_DINIT := $(wildcard packages/utmps/dinit.d/* packages/utmps/dinit.d/*/* packages/utmps/libexec/*)
$(P)/utmps.stamp: $(UTMPS) $(UTMPS_DINIT)
	rm -rf $(P)/utmps
	mkdir -p $(P)/utmps/usr/lib
	cp -R $(B)/utmps-root/usr/bin $(P)/utmps/usr/
	llvm-strip$(LLVM_SUFFIX) $(P)/utmps/usr/bin/*
	cp -R packages/utmps/dinit.d $(P)/utmps/usr/lib/
	mkdir -p $(P)/utmps/usr/libexec/utmps
	cp packages/utmps/libexec/* $(P)/utmps/usr/libexec/utmps/
	touch $@
$(eval $(call package,utmps,$(UTMPS_VER),r1,The utmps daemons: who's logged in and the logins' history,ISC,\
	https://skarnet.org/software/utmps/,s6-ipcserver shadow,\
	--script pre-install:packages/utmps/pre-install --script pre-upgrade:packages/utmps/pre-install))

CLEAN += $(B)/utmps-$(UTMPS_VER) $(B)/utmps-root $(B)/utmps-configure.log
