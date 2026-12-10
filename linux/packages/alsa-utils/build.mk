# ALSA's utilities, by the SHA-256 of the release # signed by the ALSA Release Team's key,
# F04DF50737AC1A884C4B3D718380596DA6E59C91
ALSA_UTILS_VER := 1.2.16
ALSA_UTILS_URL := https://www.alsa-project.org/files/pub/utils/alsa-utils-$(ALSA_UTILS_VER).tar.bz2
ALSA_UTILS_SHA := 092399d5e8749a1d5e188e393157521cec4b75693b60ebb79bbce728cff2232c

$(eval $(call tarball,alsa-utils,ALSA_UTILS,tar.bz2))

# ALSA's utilities (aplay, amixer, alsamixer, aplaymidi, aconnect, alsactl
# and the rest), alsamixer on ncurses; no NLS, no alsaconf (ISA cards'),
# alsabat or NHLT (Intel's ACPI tables); their manual pages are the ones
# in the release, not made again; into build/alsa-utils-root
$(B)/alsa-utils-root/usr/bin/aplay: $(B)/dl/alsa-utils-$(ALSA_UTILS_VER).tar.bz2 \
    $(MR)/usr/lib/libasound.so $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/alsa-utils-$(ALSA_UTILS_VER) $(B)/alsa-utils-build $(B)/alsa-utils-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/alsa-utils-build
	cd $(B)/alsa-utils-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/alsa-utils-$(ALSA_UTILS_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		--sysconfdir=/etc --disable-nls --disable-alsaconf --disable-bat --disable-nhlt \
		--disable-xmlto --disable-rst2man --disable-alsatest --with-curses=ncursesw \
		--with-udev-rules-dir=/usr/lib/udev/rules.d CC="$(UCCL)" CFLAGS=-O2 >/dev/null
	$(MAKE) -C $(B)/alsa-utils-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/alsa-utils-build install DESTDIR=$(B)/alsa-utils-root >/dev/null

# ALSA's utilities, as the card has them: no udev rule (there's no udev),
# the programs stripped
$(P)/alsa-utils.stamp: $(B)/alsa-utils-root/usr/bin/aplay
	rm -rf $(P)/alsa-utils
	mkdir -p $(P)/alsa-utils/usr
	cp -R $(B)/alsa-utils-root/usr/bin $(B)/alsa-utils-root/usr/sbin $(B)/alsa-utils-root/usr/share \
		$(P)/alsa-utils/usr/
	cd $(P)/alsa-utils/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin sbin -type f ! -name '*.sh')
	touch $@
$(eval $(call package,alsa-utils,$(ALSA_UTILS_VER),r1,ALSA's utilities,GPL-2.0-or-later,https://www.alsa-project.org))

CLEAN += $(B)/alsa-utils-$(ALSA_UTILS_VER) $(B)/alsa-utils-build $(B)/alsa-utils-root
