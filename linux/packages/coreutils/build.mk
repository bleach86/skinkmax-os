# GNU coreutils, by the SHA-256 of the release whose signature checked
# good, Pádraig Brady's key 6C37DC12121A5006BC1DB804DF6FD971306037D9 (GNU's
# keyring)
COREUTILS_VER := 9.12
COREUTILS_URL := https://ftp.gnu.org/gnu/coreutils/coreutils-$(COREUTILS_VER).tar.xz
COREUTILS_SHA := a480198559733e9b3da999e90543ac6f888a2caa544d8d664c5a1f17e528e210

$(eval $(call tarball,coreutils,COREUTILS,tar.xz))

# GNU coreutils as upstream builds them, one program each (measured on the
# board against its single binary, which starts 9 ms slower a command),
# into build/coreutils-root: no translations (musl has no locales'
# messages), SELinux, OpenSSL (its own hashes) or GMP (factor's own
# arithmetic); who, users and pinky read the login records through utmps,
# linked in as Alpine does
$(B)/coreutils-root/usr/bin/ls: $(B)/dl/coreutils-$(COREUTILS_VER).tar.xz $(LIBC) $(MR)/usr/lib/libutmps.a
	rm -rf $(B)/coreutils-$(COREUTILS_VER) $(B)/coreutils-build $(B)/coreutils-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/coreutils-build
	cd $(B)/coreutils-build && $(B)/coreutils-$(COREUTILS_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls --without-selinux \
		--without-openssl --without-libgmp CC="$(UCCL)" CFLAGS="-O2 $(UTMPS_CFLAGS)" LIBS="$(UTMPS_LIBS)" \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/coreutils-configure.log
	$(MAKE) -C $(B)/coreutils-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/coreutils-build install DESTDIR=$(B)/coreutils-root >/dev/null

# coreutils as it installs, but for its info manual, which the system has
# no reader for. It takes over sbase's commands, and ubase's that it has
# too (df, id, stat, truncate, who), which the ubase package leaves out
$(P)/coreutils.stamp: $(B)/coreutils-root/usr/bin/ls
	rm -rf $(P)/coreutils
	mkdir -p $(P)/coreutils
	cp -R $(B)/coreutils-root/. $(P)/coreutils/
	rm -r $(P)/coreutils/usr/share/info
	cd $(P)/coreutils/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin libexec -type f | while read -r f; do \
		head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,coreutils,$(COREUTILS_VER),r1,GNU's basic file and text tools,GPL-3.0-or-later,\
	https://www.gnu.org/software/coreutils/,,-I "replaces:sbase ubase"))

CLEAN += $(B)/coreutils-$(COREUTILS_VER) $(B)/coreutils-build $(B)/coreutils-root $(B)/coreutils-configure.log
