# skalibs, by the SHA-256 of the release file whose SHA-512 is Alpine's
# (aports main/skalibs/APKBUILD); it has no signature, and its files are
# those of Debian testing's skalibs_2.16.0.0.orig.tar.gz (Sources, InRelease
# checked good with Debian's archive keys), but for git's placeholders
SKALIBS_VER := 2.16.0.0
SKALIBS_URL := https://skarnet.org/software/skalibs/skalibs-$(SKALIBS_VER).tar.gz
SKALIBS_SHA := 90a3deda94a40d7d6a4495fe6feaf91c0185e0428d59cbd150a1a468741269aa

$(eval $(call tarball,skalibs,SKALIBS,tar.gz))

# skalibs, skarnet's C library (libskarnet) that s6 and utmps are built
# on, by its own configure: what it can't find out without running a
# program on the target given by hand, as Alpine's are (Linux's and musl's
# answers). Shared, and static, for the programs utmps' library is linked
# into (UTMPS_LIBS). Into the sysroot, with its sysdeps, which s6's and
# utmps' builds read, and build/skalibs-root for the card
SKARNET_MAKE := AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) STRIP=llvm-strip$(LLVM_SUFFIX)
$(MR)/usr/lib/libskarnet.so: $(B)/dl/skalibs-$(SKALIBS_VER).tar.gz $(LIBC)
	rm -rf $(B)/skalibs-$(SKALIBS_VER) $(B)/skalibs-root
	tar -C $(B) -xf $<
	cd $(B)/skalibs-$(SKALIBS_VER) && CC="$(UCCL)" CFLAGS=-O2 ./configure --target=$(TRIPLE) \
		--prefix=/usr --with-sysdep-devurandom=yes \
		--with-sysdep-posixspawnearlyreturn=no --with-sysdep-procselfexe=/proc/self/exe \
		--with-sysdep-selectinfinite=yes > $(B)/skalibs-configure.log
	$(MAKE) -C $(B)/skalibs-$(SKALIBS_VER) -j$(JOBS) $(SKARNET_MAKE) >/dev/null
	$(MAKE) -C $(B)/skalibs-$(SKALIBS_VER) install DESTDIR=$(B)/skalibs-root $(SKARNET_MAKE) >/dev/null
	$(MAKE) -C $(B)/skalibs-$(SKALIBS_VER) install DESTDIR=$(MR) $(SKARNET_MAKE) >/dev/null
	touch $@

# The library, as Alpine's skalibs-libs has it
$(P)/skalibs.stamp: $(MR)/usr/lib/libskarnet.so
	rm -rf $(P)/skalibs
	mkdir -p $(P)/skalibs/usr/lib
	cp -P $(B)/skalibs-root/usr/lib/libskarnet.so.* $(P)/skalibs/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/skalibs/usr/lib/libskarnet.so.$(SKALIBS_VER)
	touch $@
$(eval $(call package,skalibs,$(SKALIBS_VER),r0,skarnet's C library (libskarnet),ISC,\
	https://skarnet.org/software/skalibs/))

CLEAN += $(B)/skalibs-$(SKALIBS_VER) $(B)/skalibs-root $(B)/skalibs-configure.log
