# GNU dbm, by the SHA-256 of the release whose signature checked good,
# Sergey Poznyakoff's key 4BE4E62655488EB92ABB468F79FFD94BFCE230B1
GDBM_VER := 1.26
GDBM_URL := https://ftp.gnu.org/gnu/gdbm/gdbm-$(GDBM_VER).tar.gz
GDBM_SHA := 6a24504a14de4a744103dcb936be976df6fbe88ccff26065e54c1c47946f4a5e

$(eval $(call tarball,gdbm,GDBM,tar.gz))

# GNU dbm's library, which Python's dbm.gnu uses; into the sysroot, and
# build/gdbm-root for the card. The package is the library, not gdbmtool
$(MR)/usr/lib/libgdbm.so: $(B)/dl/gdbm-$(GDBM_VER).tar.gz $(LIBC)
	rm -rf $(B)/gdbm-$(GDBM_VER) $(B)/gdbm-build $(B)/gdbm-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/gdbm-build
	cd $(B)/gdbm-build && $(B)/gdbm-$(GDBM_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/gdbm-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/gdbm-build install DESTDIR=$(B)/gdbm-root >/dev/null
	$(MAKE) -C $(B)/gdbm-build install DESTDIR=$(MR) >/dev/null
	rm -f $(MR)/usr/lib/libgdbm.la
	touch $@

$(P)/gdbm.stamp: $(MR)/usr/lib/libgdbm.so
	rm -rf $(P)/gdbm
	mkdir -p $(P)/gdbm/usr/lib
	cp -P $(B)/gdbm-root/usr/lib/libgdbm.so.* $(P)/gdbm/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/gdbm/usr/lib/libgdbm.so.*.*
	touch $@
$(eval $(call package,gdbm,$(GDBM_VER),r0,GNU dbm's library,GPL-3.0-or-later,https://www.gnu.org.ua/software/gdbm/))

CLEAN += $(B)/gdbm-$(GDBM_VER) $(B)/gdbm-build $(B)/gdbm-root
