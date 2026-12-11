# GNU sed, by the SHA-256 of the release whose signature checked
# good, Jim Meyering's key 155D3FC500C834486D1EEA677FD9FCCB000BEEEE (GNU's keyring)
SED_VER := 4.10
SED_URL := https://ftp.gnu.org/gnu/sed/sed-$(SED_VER).tar.xz
SED_SHA := b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7

$(eval $(call tarball,sed,SED,tar.xz))

# GNU sed, as upstream builds it, without translations (musl has no
# locales' messages), into build/sed-root
$(B)/sed-root/usr/bin/sed: $(B)/dl/sed-$(SED_VER).tar.xz $(LIBC)
	rm -rf $(B)/sed-$(SED_VER) $(B)/sed-build $(B)/sed-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/sed-build
	cd $(B)/sed-build && $(B)/sed-$(SED_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls --without-selinux CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/sed-configure.log
	$(MAKE) -C $(B)/sed-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/sed-build install DESTDIR=$(B)/sed-root >/dev/null

# sed as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's commands
$(P)/sed.stamp: $(B)/sed-root/usr/bin/sed
	rm -rf $(P)/sed
	mkdir -p $(P)/sed
	cp -R $(B)/sed-root/. $(P)/sed/
	rm -r $(P)/sed/usr/share/info
	cd $(P)/sed/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,sed,$(SED_VER),r0,GNU's stream editor,GPL-3.0-or-later,https://www.gnu.org/software/sed/,,-I replaces:sbase))

CLEAN += $(B)/sed-$(SED_VER) $(B)/sed-build $(B)/sed-root $(B)/sed-configure.log
