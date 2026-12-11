# GNU patch, by the SHA-256 of the release whose signature checked good,
# Andreas Gruenbacher's key 259B3792B3D6D319212CC4DCD5BF9FEB0313653A
# (GNU's keyring); the same as Debian's patch_2.8.1.orig.tar.xz
PATCH_VER := 2.8.1
PATCH_URL := https://ftpmirror.gnu.org/gnu/patch/patch-$(PATCH_VER).tar.xz
PATCH_SHA := 3240c7959c5347c8ed347e3c4201c0337bf4240d5cf09d68889e58eeaba30e17

$(eval $(call tarball,patch,PATCH,tar.xz))

# GNU patch, as upstream builds it, into build/patch-root
$(B)/patch-root/usr/bin/patch: $(B)/dl/patch-$(PATCH_VER).tar.xz $(LIBC)
	rm -rf $(B)/patch-$(PATCH_VER) $(B)/patch-build $(B)/patch-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/patch-build
	cd $(B)/patch-build && $(B)/patch-$(PATCH_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) \
		> $(B)/patch-configure.log
	$(MAKE) -C $(B)/patch-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/patch-build install DESTDIR=$(B)/patch-root >/dev/null

$(P)/patch.stamp: $(B)/patch-root/usr/bin/patch
	rm -rf $(P)/patch
	mkdir -p $(P)/patch
	cp -R $(B)/patch-root/. $(P)/patch/
	llvm-strip$(LLVM_SUFFIX) $(P)/patch/usr/bin/patch
	touch $@
$(eval $(call package,patch,$(PATCH_VER),r0,GNU's patch,GPL-3.0-or-later,https://www.gnu.org/software/patch/))

CLEAN += $(B)/patch-$(PATCH_VER) $(B)/patch-build $(B)/patch-root $(B)/patch-configure.log
