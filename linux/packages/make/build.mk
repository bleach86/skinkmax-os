# GNU make, by the SHA-256 of the release whose signature checked
# good, Paul D. Smith's key B2508A90102F8AE3B12A0090DEACCAAEDB78137A (GNU's keyring)
MAKE_VER := 4.4.1
MAKE_URL := https://ftp.gnu.org/gnu/make/make-$(MAKE_VER).tar.gz
MAKE_SHA := dd16fb1d67bfab79a72f5e8390735c49e3e8e70b4945a15ab1f81ddb78658fb3

$(eval $(call tarball,make,MAKE,tar.gz))

# GNU make, without Guile, as upstream builds it, without translations (musl has no
# locales' messages), into build/make-root
$(B)/make-root/usr/bin/make: $(B)/dl/make-$(MAKE_VER).tar.gz $(LIBC)
	rm -rf $(B)/make-$(MAKE_VER) $(B)/make-build $(B)/make-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/make-build
	cd $(B)/make-build && $(B)/make-$(MAKE_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls --without-guile CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/make-configure.log
	$(MAKE) -C $(B)/make-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/make-build install DESTDIR=$(B)/make-root >/dev/null

# make as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's commands
$(P)/make.stamp: $(B)/make-root/usr/bin/make
	rm -rf $(P)/make
	mkdir -p $(P)/make
	cp -R $(B)/make-root/. $(P)/make/
	rm -r $(P)/make/usr/share/info
	cd $(P)/make/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,make,$(MAKE_VER),r0,GNU make,GPL-3.0-or-later,https://www.gnu.org/software/make/,,-I replaces:sbase))

CLEAN += $(B)/make-$(MAKE_VER) $(B)/make-build $(B)/make-root $(B)/make-configure.log
