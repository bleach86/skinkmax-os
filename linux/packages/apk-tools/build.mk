# apk for the card, from the tree host/build.mk unpacks (APK_SRC), with
# its options (APK_OPTS); into build/apk-root
$(B)/apk-root/usr/bin/apk: $(APK_SRC)/meson.build $(B)/meson-cross.ini $(MR)/usr/lib/libcrypto.so \
    $(MR)/usr/lib/libz.so $(HOST_LUA)
	rm -rf $(B)/apk-build $(B)/apk-root
	meson setup $(B)/apk-build $(APK_SRC) --cross-file $(B)/meson-cross.ini --prefix=/usr \
		--sysconfdir=/etc -Darch=riscv64 $(APK_OPTS) >/dev/null
	ninja -C $(B)/apk-build >/dev/null
	DESTDIR=$(B)/apk-root meson install -C $(B)/apk-build --no-rebuild >/dev/null

# apk; its trusted key is skinkmax-base's
$(P)/apk-tools.stamp: $(B)/apk-root/usr/bin/apk
	rm -rf $(P)/apk-tools
	mkdir -p $(P)/apk-tools/usr/bin
	cp $(B)/apk-root/usr/bin/apk $(P)/apk-tools/usr/bin/
	llvm-strip$(LLVM_SUFFIX) $(P)/apk-tools/usr/bin/apk
	touch $@
$(eval $(call package,apk-tools,$(APK_VER),r0,Alpine's package manager,GPL-2.0-only,https://gitlab.alpinelinux.org/alpine/apk-tools))

CLEAN += $(B)/apk-build $(B)/apk-root
