# GNU findutils, by the SHA-256 of the release whose signature checked
# good, James Youngman's key 0CF4E8D871593224842832B888DD9E08C5DDACB9 (GNU's keyring)
FINDUTILS_VER := 4.11.0
FINDUTILS_URL := https://ftp.gnu.org/gnu/findutils/findutils-$(FINDUTILS_VER).tar.xz
FINDUTILS_SHA := bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd

$(eval $(call tarball,findutils,FINDUTILS,tar.xz))

# GNU find and xargs; not locate and updatedb, which Debian leaves out of
# its findutils too, as upstream builds it, without translations (musl has no
# locales' messages), into build/findutils-root
$(B)/findutils-root/usr/bin/find: $(B)/dl/findutils-$(FINDUTILS_VER).tar.xz $(LIBC)
	rm -rf $(B)/findutils-$(FINDUTILS_VER) $(B)/findutils-build $(B)/findutils-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/findutils-build
	cd $(B)/findutils-build && $(B)/findutils-$(FINDUTILS_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls --without-selinux CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/findutils-configure.log
	$(MAKE) -C $(B)/findutils-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/findutils-build install DESTDIR=$(B)/findutils-root >/dev/null

# findutils as it installs, but for its info manual, which the system has no
# reader for, and what's left out above. It takes over sbase's commands
$(P)/findutils.stamp: $(B)/findutils-root/usr/bin/find
	rm -rf $(P)/findutils
	mkdir -p $(P)/findutils
	cp -R $(B)/findutils-root/. $(P)/findutils/
	rm -r $(P)/findutils/usr/share/info $(P)/findutils/usr/bin/locate $(P)/findutils/usr/bin/updatedb $(P)/findutils/usr/libexec $(P)/findutils/usr/share/man/man1/locate.1 $(P)/findutils/usr/share/man/man1/updatedb.1 $(P)/findutils/usr/share/man/man5
	cd $(P)/findutils/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,findutils,$(FINDUTILS_VER),r0,GNU's find and xargs,GPL-3.0-or-later,https://www.gnu.org/software/findutils/,,-I replaces:sbase))

CLEAN += $(B)/findutils-$(FINDUTILS_VER) $(B)/findutils-build $(B)/findutils-root $(B)/findutils-configure.log
