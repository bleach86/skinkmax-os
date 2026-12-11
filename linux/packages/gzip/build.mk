# GNU gzip, by the SHA-256 of the release whose signature checked good,
# Jim Meyering's key 155D3FC500C834486D1EEA677FD9FCCB000BEEEE (GNU's keyring)
GZIP_VER := 1.15
GZIP_URL := https://ftpmirror.gnu.org/gnu/gzip/gzip-$(GZIP_VER).tar.xz
GZIP_SHA := 9aa0cc780dec156b8282844833b342ab7cb08c25d2cd9a1869cdd0df31deff48

$(eval $(call tarball,gzip,GZIP,tar.xz))

# GNU gzip, as upstream builds it, into build/gzip-root: gzip, and its
# scripts, gunzip, zcat, zgrep, zless and the rest
$(B)/gzip-root/usr/bin/gzip: $(B)/dl/gzip-$(GZIP_VER).tar.xz $(LIBC)
	rm -rf $(B)/gzip-$(GZIP_VER) $(B)/gzip-build $(B)/gzip-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/gzip-build
	cd $(B)/gzip-build && $(B)/gzip-$(GZIP_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/gzip-configure.log
	$(MAKE) -C $(B)/gzip-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/gzip-build install DESTDIR=$(B)/gzip-root >/dev/null

# gzip as it installs, but for its info manual, which the system has no
# reader for
$(P)/gzip.stamp: $(B)/gzip-root/usr/bin/gzip
	rm -rf $(P)/gzip
	mkdir -p $(P)/gzip
	cp -R $(B)/gzip-root/. $(P)/gzip/
	rm -r $(P)/gzip/usr/share/info
	llvm-strip$(LLVM_SUFFIX) $(P)/gzip/usr/bin/gzip
	touch $@
$(eval $(call package,gzip,$(GZIP_VER),r0,GNU's compressor,GPL-3.0-or-later,\
	https://www.gnu.org/software/gzip/))

CLEAN += $(B)/gzip-$(GZIP_VER) $(B)/gzip-build $(B)/gzip-root $(B)/gzip-configure.log
