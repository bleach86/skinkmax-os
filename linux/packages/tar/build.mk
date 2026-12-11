# GNU tar, by the SHA-256 of the release whose signature checked
# good, Sergey Poznyakoff's key 325F650C4C2B6AD58807327A3602B07F55D0C732 (GNU's keyring)
TAR_VER := 1.35
TAR_URL := https://ftp.gnu.org/gnu/tar/tar-$(TAR_VER).tar.xz
TAR_SHA := 4d62ff37342ec7aed748535323930c7cf94acf71c3591882b26a7ea50f3edc16

$(eval $(call tarball,tar,TAR,tar.xz))

# GNU tar, with rmt, as upstream builds it, without translations (musl has no
# locales' messages), into build/tar-root
$(B)/tar-root/usr/bin/tar: $(B)/dl/tar-$(TAR_VER).tar.xz $(LIBC)
	rm -rf $(B)/tar-$(TAR_VER) $(B)/tar-build $(B)/tar-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/tar-build
	cd $(B)/tar-build && $(B)/tar-$(TAR_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls --without-selinux CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/tar-configure.log
	$(MAKE) -C $(B)/tar-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/tar-build install DESTDIR=$(B)/tar-root >/dev/null

# tar as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's commands
$(P)/tar.stamp: $(B)/tar-root/usr/bin/tar
	rm -rf $(P)/tar
	mkdir -p $(P)/tar
	cp -R $(B)/tar-root/. $(P)/tar/
	rm -r $(P)/tar/usr/share/info
	cd $(P)/tar/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,tar,$(TAR_VER),r0,GNU's tape archiver,GPL-3.0-or-later,https://www.gnu.org/software/tar/,,-I replaces:sbase))

CLEAN += $(B)/tar-$(TAR_VER) $(B)/tar-build $(B)/tar-root $(B)/tar-configure.log
