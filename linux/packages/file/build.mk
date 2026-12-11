# file, Christos Zoulas's, by the SHA-256 of the release whose signature
# checked good, his key BE04995BA8F90ED0C0C176C471112AB16CB33B3A (from
# keys.openpgp.org)
FILE_VER := 5.48
FILE_URL := https://astron.com/pub/file/file-$(FILE_VER).tar.gz
FILE_SHA := ed14656883b23a364b4057c05595d93252da9bc473d30106519519d0da141283

$(eval $(call tarball,file,FILE,tar.gz))

# file for this machine, from the same release, in build/file-host: a cross
# build compiles its magic database with a file of its own version
# (magic/Makefile.am, FILE_COMPILE)
$(B)/file-host/src/file: $(B)/dl/file-$(FILE_VER).tar.gz
	rm -rf $(B)/file-host
	mkdir -p $(B)/file-host
	tar -C $(B)/file-host --strip-components=1 -xf $<
	cd $(B)/file-host && ./configure --disable-shared >/dev/null
	$(MAKE) -C $(B)/file-host -j$(JOBS) >/dev/null

# file, as upstream builds it, into build/file-root: file, its library,
# libmagic, which reads into files compressed by zlib, bzip2, XZ Utils and
# Zstandard with their libraries, and its database, magic.mgc
$(B)/file-root/usr/bin/file: $(B)/dl/file-$(FILE_VER).tar.gz $(B)/file-host/src/file $(MR)/usr/lib/libz.so \
		$(MR)/usr/lib/libbz2.so $(MR)/usr/lib/liblzma.so $(MR)/usr/lib/libzstd.so
	rm -rf $(B)/file-$(FILE_VER) $(B)/file-build $(B)/file-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/file-build
	cd $(B)/file-build && $(B)/file-$(FILE_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) \
		> $(B)/file-configure.log
	$(MAKE) -C $(B)/file-build -j$(JOBS) FILE_COMPILE=$(B)/file-host/src/file >/dev/null
	$(MAKE) -C $(B)/file-build install DESTDIR=$(B)/file-root FILE_COMPILE=$(B)/file-host/src/file >/dev/null

# file as it installs, but not what's for building with libmagic (its
# header, pkg-config file and manual page, section 3)
$(P)/file.stamp: $(B)/file-root/usr/bin/file
	rm -rf $(P)/file
	mkdir -p $(P)/file
	cp -R $(B)/file-root/. $(P)/file/
	cd $(P)/file/usr && rm -rf include lib/pkgconfig lib/libmagic.so lib/*.la share/man/man3
	llvm-strip$(LLVM_SUFFIX) $(P)/file/usr/bin/file
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/file/usr/lib/libmagic.so.*.*
	touch $@
$(eval $(call package,file,$(FILE_VER),r0,The file type identifier (file and libmagic),BSD-2-Clause,\
	https://www.darwinsys.com/file/))

CLEAN += $(B)/file-$(FILE_VER) $(B)/file-build $(B)/file-root $(B)/file-host $(B)/file-configure.log
