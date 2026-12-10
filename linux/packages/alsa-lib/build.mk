# ALSA's library, by the SHA-256 of the release # signed by the ALSA Release Team's key,
# F04DF50737AC1A884C4B3D718380596DA6E59C91
ALSA_LIB_VER   := 1.2.16.1
ALSA_LIB_URL   := https://www.alsa-project.org/files/pub/lib/alsa-lib-$(ALSA_LIB_VER).tar.bz2
ALSA_LIB_SHA   := f740db7f488255944ffd4428416ee3390a96742856916433df468c281436480e

$(eval $(call tarball,alsa-lib,ALSA_LIB,tar.bz2))

# ALSA's library, into the sysroot for programs to build with, and into
# build/alsa-lib-root for the card: no Python, and no topology library,
# which is for loading DSP firmware's descriptions
$(MR)/usr/lib/libasound.so: $(B)/dl/alsa-lib-$(ALSA_LIB_VER).tar.bz2 $(LIBC)
	rm -rf $(B)/alsa-lib-$(ALSA_LIB_VER) $(B)/alsa-lib-build $(B)/alsa-lib-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/alsa-lib-build
	cd $(B)/alsa-lib-build && $(B)/alsa-lib-$(ALSA_LIB_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --disable-python --disable-topology --disable-static \
		CC="$(UCCL)" CFLAGS=-O2 >/dev/null
	$(MAKE) -C $(B)/alsa-lib-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/alsa-lib-build install DESTDIR=$(B)/alsa-lib-root >/dev/null
	$(MAKE) -C $(B)/alsa-lib-build install DESTDIR=$(MR) >/dev/null
	rm -f $(MR)/usr/lib/libasound.la
	touch $@

# ALSA's library and its configuration
$(P)/alsa-lib.stamp: $(MR)/usr/lib/libasound.so
	rm -rf $(P)/alsa-lib
	mkdir -p $(P)/alsa-lib/usr/lib $(P)/alsa-lib/usr/share
	cp -P $(B)/alsa-lib-root/usr/lib/libasound.so.* $(P)/alsa-lib/usr/lib/
	cp -R $(B)/alsa-lib-root/usr/share/alsa $(P)/alsa-lib/usr/share/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/alsa-lib/usr/lib/libasound.so.2.*
	touch $@
$(eval $(call package,alsa-lib,$(ALSA_LIB_VER),r0,ALSA's library,LGPL-2.1-or-later,https://www.alsa-project.org))

CLEAN += $(B)/alsa-lib-$(ALSA_LIB_VER) $(B)/alsa-lib-build $(B)/alsa-lib-root
