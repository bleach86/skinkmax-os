# iputils, by the SHA-256 of the release whose signature checked good,
# Petr Vorel's key the same from keys.openpgp.org and keyserver.ubuntu.com
IPUTILS_VER  := 20250605
IPUTILS_URL  := https://github.com/iputils/iputils/releases/download/$(IPUTILS_VER)/iputils-$(IPUTILS_VER).tar.xz
IPUTILS_SHA  := 6f213700dbf96b5cc4499ca70cb15ecd69c09f405b06785bb4a1a10b572b6276

$(eval $(call tarball,iputils,IPUTILS,tar.xz))

# iputils: ping, tracepath and arping (clockdiff left out), with no libcap
# (root runs them), libidn2 or gettext; into build/iputils-root
$(B)/iputils-root/usr/bin/ping: $(B)/dl/iputils-$(IPUTILS_VER).tar.xz $(B)/meson-cross.ini $(LIBC)
	rm -rf $(B)/iputils-$(IPUTILS_VER) $(B)/iputils-build $(B)/iputils-root
	tar -C $(B) -xf $<
	meson setup $(B)/iputils-build $(B)/iputils-$(IPUTILS_VER) --cross-file $(B)/meson-cross.ini \
		--prefix=/usr --buildtype=plain -DUSE_CAP=false -DUSE_IDN=false \
		-DUSE_GETTEXT=false -DBUILD_CLOCKDIFF=false -DBUILD_MANS=true -DSKIP_TESTS=true >/dev/null
	ninja -C $(B)/iputils-build >/dev/null
	DESTDIR=$(B)/iputils-root meson install -C $(B)/iputils-build --no-rebuild >/dev/null

$(P)/iputils.stamp: $(B)/iputils-root/usr/bin/ping
	rm -rf $(P)/iputils
	mkdir -p $(P)/iputils
	cp -R $(B)/iputils-root/usr $(P)/iputils/
	cd $(P)/iputils/usr/bin && llvm-strip$(LLVM_SUFFIX) ping tracepath arping
	touch $@
$(eval $(call package,iputils,$(IPUTILS_VER),r0,ping and tracepath and arping,BSD-3-Clause AND GPL-2.0-or-later,https://github.com/iputils/iputils))

CLEAN += $(B)/iputils-$(IPUTILS_VER) $(B)/iputils-build $(B)/iputils-root
