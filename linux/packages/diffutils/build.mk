# GNU diffutils, by the SHA-256 of the release whose signature checked
# good, Jim Meyering's key 155D3FC500C834486D1EEA677FD9FCCB000BEEEE (GNU's keyring)
DIFFUTILS_VER := 3.12
DIFFUTILS_URL := https://ftp.gnu.org/gnu/diffutils/diffutils-$(DIFFUTILS_VER).tar.xz
DIFFUTILS_SHA := 7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd

$(eval $(call tarball,diffutils,DIFFUTILS,tar.xz))

# GNU diff, diff3, sdiff and cmp, as upstream builds them, without
# translations (musl has no locales' messages), into build/diffutils-root.
# gnulib's check that strcasecmp works runs a program, and has no answer
# for a cross build, which stops configure; it's given the one it comes to
# on the board, where musl has no fr_FR locale to test with: its guess
$(B)/diffutils-root/usr/bin/diff: $(B)/dl/diffutils-$(DIFFUTILS_VER).tar.xz $(LIBC)
	rm -rf $(B)/diffutils-$(DIFFUTILS_VER) $(B)/diffutils-build $(B)/diffutils-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/diffutils-build
	cd $(B)/diffutils-build && $(B)/diffutils-$(DIFFUTILS_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls \
		gl_cv_func_strcasecmp_works="guessing yes" CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/diffutils-configure.log
	$(MAKE) -C $(B)/diffutils-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/diffutils-build install DESTDIR=$(B)/diffutils-root >/dev/null

# diffutils as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's commands
$(P)/diffutils.stamp: $(B)/diffutils-root/usr/bin/diff
	rm -rf $(P)/diffutils
	mkdir -p $(P)/diffutils
	cp -R $(B)/diffutils-root/. $(P)/diffutils/
	rm -r $(P)/diffutils/usr/share/info
	cd $(P)/diffutils/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,diffutils,$(DIFFUTILS_VER),r0,GNU's file comparison tools,GPL-3.0-or-later,https://www.gnu.org/software/diffutils/,,-I replaces:sbase))

CLEAN += $(B)/diffutils-$(DIFFUTILS_VER) $(B)/diffutils-build $(B)/diffutils-root $(B)/diffutils-configure.log
