# GNU cpio, by the SHA-256 of the release whose signature checked good,
# Sergey Poznyakoff's key 325F650C4C2B6AD58807327A3602B07F55D0C732 (GNU's
# keyring)
CPIO_VER := 2.15
CPIO_URL := https://ftpmirror.gnu.org/gnu/cpio/cpio-$(CPIO_VER).tar.bz2
CPIO_SHA := 937610b97c329a1ec9268553fb780037bcfff0dcffe9725ebc4fd9c1aa9075db

$(eval $(call tarball,cpio,CPIO,tar.bz2))

# GNU cpio, as upstream builds it, without translations, into
# build/cpio-root; for tapes on another machine, GNU tar's rmt, which the
# system has, not a second one of cpio's
$(B)/cpio-root/usr/bin/cpio: $(B)/dl/cpio-$(CPIO_VER).tar.bz2 $(LIBC)
	rm -rf $(B)/cpio-$(CPIO_VER) $(B)/cpio-build $(B)/cpio-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/cpio-build
	cd $(B)/cpio-build && $(B)/cpio-$(CPIO_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		--disable-nls --with-rmt=/usr/libexec/rmt CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/cpio-configure.log
	$(MAKE) -C $(B)/cpio-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/cpio-build install DESTDIR=$(B)/cpio-root >/dev/null

# cpio as it installs, but for its info manual, which the system has no
# reader for
$(P)/cpio.stamp: $(B)/cpio-root/usr/bin/cpio
	rm -rf $(P)/cpio
	mkdir -p $(P)/cpio
	cp -R $(B)/cpio-root/. $(P)/cpio/
	rm -r $(P)/cpio/usr/share/info
	llvm-strip$(LLVM_SUFFIX) $(P)/cpio/usr/bin/cpio
	touch $@
$(eval $(call package,cpio,$(CPIO_VER),r0,GNU's cpio archiver,GPL-3.0-or-later,https://www.gnu.org/software/cpio/))

CLEAN += $(B)/cpio-$(CPIO_VER) $(B)/cpio-build $(B)/cpio-root $(B)/cpio-configure.log
