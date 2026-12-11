# psmisc, by the SHA-256 of the release whose signature checked good,
# Craig Small's key (subkey 5D3DF0F538B327C0AA7A77A2022166C0FF3C84E3 of
# 5D2FB320B825D93904D205193938F96BDF50FEA5, from keyring.debian.org); the
# same as Debian's psmisc_23.7.orig.tar.xz
PSMISC_VER := 23.7
PSMISC_URL := https://downloads.sourceforge.net/project/psmisc/psmisc/psmisc-$(PSMISC_VER).tar.xz
PSMISC_SHA := 58c55d9c1402474065adae669511c191de374b0871eec781239ab400b907c327

$(eval $(call tarball,psmisc,PSMISC,tar.xz))

# psmisc, as upstream builds it, without translations, into
# build/psmisc-root: killall, fuser, pstree, prtstat and the rest. Its
# configure, as procps-ng's, can't run its malloc(0) and realloc(p, 0)
# tests in a cross build and wants rpl_malloc and rpl_realloc; musl's
# return a pointer, which it's told
$(B)/psmisc-root/usr/bin/killall: $(B)/dl/psmisc-$(PSMISC_VER).tar.xz $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/psmisc-$(PSMISC_VER) $(B)/psmisc-build $(B)/psmisc-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/psmisc-build
	cd $(B)/psmisc-build && $(B)/psmisc-$(PSMISC_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --disable-nls CC="$(UCCL)" CFLAGS=-O2 \
		ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/psmisc-configure.log
	$(MAKE) -C $(B)/psmisc-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/psmisc-build install DESTDIR=$(B)/psmisc-root >/dev/null

# psmisc as it installs, but for its manual pages' translations, as the
# system has no others, and peekfd's page: peekfd is built only for the
# processors it knows, not RISC-V
$(P)/psmisc.stamp: $(B)/psmisc-root/usr/bin/killall
	rm -rf $(P)/psmisc
	mkdir -p $(P)/psmisc
	cp -R $(B)/psmisc-root/. $(P)/psmisc/
	cd $(P)/psmisc/usr && rm -rf $$(find share/man -mindepth 1 -maxdepth 1 ! -name 'man[0-9]')
	test -e $(P)/psmisc/usr/bin/peekfd || rm $(P)/psmisc/usr/share/man/man1/peekfd.1
	cd $(P)/psmisc/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,psmisc,$(PSMISC_VER),r0,The /proc tools killall and fuser and pstree,GPL-2.0-or-later,\
	https://gitlab.com/psmisc/psmisc))

CLEAN += $(B)/psmisc-$(PSMISC_VER) $(B)/psmisc-build $(B)/psmisc-root $(B)/psmisc-configure.log
