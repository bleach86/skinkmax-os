# util-linux, by the SHA-256 of the release whose signature (of the
# uncompressed tar) checked good, Karel Zak's key
# B0C64D14301CC6EFAEDF60E4E4B71D5EEC39C284
UTIL_LINUX_VER := 2.42.4
UTIL_LINUX_URL := https://www.kernel.org/pub/linux/utils/util-linux/v$(basename $(UTIL_LINUX_VER))/util-linux-$(UTIL_LINUX_VER).tar.xz
UTIL_LINUX_SHA := fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec

$(eval $(call tarball,util-linux,UTIL_LINUX,tar.xz))

# util-linux's libuuid, which Python's uuid uses, and nothing else of
# util-linux; into the sysroot, and build/libuuid-root for the card. In
# /usr/lib with the rest, not the /lib util-linux picks for prefix /usr;
# into the sysroot by hand, as its install makes empty folders for the
# programs it didn't build
$(MR)/usr/lib/libuuid.so: $(B)/dl/util-linux-$(UTIL_LINUX_VER).tar.xz $(LIBC)
	rm -rf $(B)/util-linux-$(UTIL_LINUX_VER) $(B)/libuuid-build $(B)/libuuid-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/libuuid-build
	cd $(B)/libuuid-build && $(B)/util-linux-$(UTIL_LINUX_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --libdir=/usr/lib --disable-all-programs --enable-libuuid CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/libuuid-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/libuuid-build install DESTDIR=$(B)/libuuid-root >/dev/null
	mkdir -p $(MR)/usr/include $(MR)/usr/lib/pkgconfig
	cd $(B)/libuuid-root/usr && cp -R include/uuid $(MR)/usr/include/ && \
		cp -P lib/libuuid.so* $(MR)/usr/lib/ && cp lib/pkgconfig/uuid.pc $(MR)/usr/lib/pkgconfig/
	touch $@

$(P)/libuuid.stamp: $(MR)/usr/lib/libuuid.so
	rm -rf $(P)/libuuid
	mkdir -p $(P)/libuuid/usr/lib
	cp -P $(B)/libuuid-root/usr/lib/libuuid.so.* $(P)/libuuid/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/libuuid/usr/lib/libuuid.so.*.*
	touch $@
$(eval $(call package,libuuid,$(UTIL_LINUX_VER),r0,util-linux's UUID library,BSD-3-Clause,https://github.com/util-linux/util-linux))

CLEAN += $(B)/util-linux-$(UTIL_LINUX_VER) $(B)/libuuid-build $(B)/libuuid-root
