# GNU which, by the SHA-256 of the release whose signature checked
# good, Carlo Wood's key 8020B2666305EE2FD53E6827C155A4EEE4E527A2 (GNU's keyring)
WHICH_VER := 2.26
WHICH_URL := https://ftp.gnu.org/gnu/which/which-$(WHICH_VER).tar.gz
WHICH_SHA := 758dc7d6fb44b9a2812a2884cacc6d19227dd3258d165357381a752cfa94f4b2

$(eval $(call tarball,which,WHICH,tar.gz))

# GNU which, as upstream builds it, without translations (musl has no
# locales' messages), into build/which-root
$(B)/which-root/usr/bin/which: $(B)/dl/which-$(WHICH_VER).tar.gz $(LIBC)
	rm -rf $(B)/which-$(WHICH_VER) $(B)/which-build $(B)/which-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/which-build
	cd $(B)/which-build && $(B)/which-$(WHICH_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/which-configure.log
	$(MAKE) -C $(B)/which-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/which-build install DESTDIR=$(B)/which-root >/dev/null

# which as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's commands
$(P)/which.stamp: $(B)/which-root/usr/bin/which
	rm -rf $(P)/which
	mkdir -p $(P)/which
	cp -R $(B)/which-root/. $(P)/which/
	rm -r $(P)/which/usr/share/info
	cd $(P)/which/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,which,$(WHICH_VER),r0,GNU which,GPL-3.0-or-later,https://savannah.gnu.org/projects/which/,,-I replaces:sbase))

CLEAN += $(B)/which-$(WHICH_VER) $(B)/which-build $(B)/which-root $(B)/which-configure.log
