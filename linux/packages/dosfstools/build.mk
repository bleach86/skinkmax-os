# dosfstools, by the SHA-256 of the release whose signature checked good,
# Andreas Bombe's key FDF277140B6DF9E8CDC8A9823164705B1DA31D4C (a subkey of
# 25714AECDBFDACEE1CE95FE77F6022516E869F64, from keyserver.ubuntu.com)
DOSFSTOOLS_VER := 4.2
DOSFSTOOLS_URL := https://github.com/dosfstools/dosfstools/releases/download/v$(DOSFSTOOLS_VER)/dosfstools-$(DOSFSTOOLS_VER).tar.gz
DOSFSTOOLS_SHA := 64926eebf90092dca21b14259a5301b7b98e7b1943e8a201c7d726084809b527

$(eval $(call tarball,dosfstools,DOSFSTOOLS,tar.gz))

# dosfstools, the FAT tools (fsck.fat, mkfs.fat, fatlabel), as upstream
# builds them, into build/dosfstools-root. dinit's early-fs checks the
# card's FAT partition with fsck.fat before it's mounted
$(B)/dosfstools-root/usr/sbin/fsck.fat: $(B)/dl/dosfstools-$(DOSFSTOOLS_VER).tar.gz $(LIBC)
	rm -rf $(B)/dosfstools-$(DOSFSTOOLS_VER) $(B)/dosfstools-build $(B)/dosfstools-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/dosfstools-build
	cd $(B)/dosfstools-build && $(B)/dosfstools-$(DOSFSTOOLS_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr CC="$(UCCL)" CFLAGS=-O2 \
		> $(B)/dosfstools-configure.log
	$(MAKE) -C $(B)/dosfstools-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/dosfstools-build install DESTDIR=$(B)/dosfstools-root >/dev/null

$(P)/dosfstools.stamp: $(B)/dosfstools-root/usr/sbin/fsck.fat
	rm -rf $(P)/dosfstools
	mkdir -p $(P)/dosfstools
	cp -R $(B)/dosfstools-root/. $(P)/dosfstools/
	cd $(P)/dosfstools/usr/sbin && llvm-strip$(LLVM_SUFFIX) $$(for f in *; do \
		[ -L $$f ] || { head -c 4 $$f | grep -q ELF && echo $$f; }; done)
	touch $@
$(eval $(call package,dosfstools,$(DOSFSTOOLS_VER),r0,The FAT filesystem tools,GPL-3.0-or-later,https://github.com/dosfstools/dosfstools))

CLEAN += $(B)/dosfstools-$(DOSFSTOOLS_VER) $(B)/dosfstools-build $(B)/dosfstools-root $(B)/dosfstools-configure.log
