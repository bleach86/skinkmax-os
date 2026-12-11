# GNU grep, by the SHA-256 of the release whose signature checked
# good, Jim Meyering's key 155D3FC500C834486D1EEA677FD9FCCB000BEEEE (GNU's keyring)
GREP_VER := 3.12
GREP_URL := https://ftp.gnu.org/gnu/grep/grep-$(GREP_VER).tar.xz
GREP_SHA := 2649b27c0e90e632eadcd757be06c6e9a4f48d941de51e7c0f83ff76408a07b9

$(eval $(call tarball,grep,GREP,tar.xz))

# GNU grep (egrep and fgrep too), without -P, which needs PCRE2, as upstream builds it, without translations (musl has no
# locales' messages), into build/grep-root
$(B)/grep-root/usr/bin/grep: $(B)/dl/grep-$(GREP_VER).tar.xz $(LIBC)
	rm -rf $(B)/grep-$(GREP_VER) $(B)/grep-build $(B)/grep-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/grep-build
	cd $(B)/grep-build && $(B)/grep-$(GREP_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls --disable-perl-regexp CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/grep-configure.log
	$(MAKE) -C $(B)/grep-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/grep-build install DESTDIR=$(B)/grep-root >/dev/null

# grep as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's commands
$(P)/grep.stamp: $(B)/grep-root/usr/bin/grep
	rm -rf $(P)/grep
	mkdir -p $(P)/grep
	cp -R $(B)/grep-root/. $(P)/grep/
	rm -r $(P)/grep/usr/share/info
	cd $(P)/grep/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,grep,$(GREP_VER),r0,GNU's pattern searcher,GPL-3.0-or-later,https://www.gnu.org/software/grep/,,-I replaces:sbase))

CLEAN += $(B)/grep-$(GREP_VER) $(B)/grep-build $(B)/grep-root $(B)/grep-configure.log
