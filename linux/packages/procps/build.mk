# procps-ng, by the SHA-256 of the release whose signature checked good,
# Craig Small's key 5D2FB320B825D93904D205193938F96BDF50FEA5 (from
# keyring.debian.org)
PROCPS_VER := 4.0.8
PROCPS_URL := https://downloads.sourceforge.net/project/procps-ng/Production/procps-ng-$(PROCPS_VER).tar.xz
PROCPS_SHA := a809a371a568a35d7d827ab585061e0cea344b2967c3af864cfd3d3ba3c2d0b3

$(eval $(call tarball,procps,PROCPS,tar.xz))

# procps-ng, as upstream builds it, into build/procps-root, without
# translations, or kill: util-linux's is the system's. Its configure can't
# run its malloc(0) and realloc(p, 0) tests in a cross build, so takes
# them to return NULL and wants rpl_malloc and rpl_realloc, which nothing
# has; musl's return a pointer, which configure is told. w and uptime read
# the login records through utmps, linked in as Alpine does
$(B)/procps-root/usr/bin/ps: $(B)/dl/procps-$(PROCPS_VER).tar.xz $(MR)/usr/lib/libncursesw.so \
		$(MR)/usr/lib/libutmps.a
	rm -rf $(B)/procps-ng-$(PROCPS_VER) $(B)/procps-build $(B)/procps-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/procps-build
	cd $(B)/procps-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/procps-ng-$(PROCPS_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		--disable-nls --disable-kill CC="$(UCCL)" CFLAGS="-O2 $(UTMPS_CFLAGS)" LIBS="$(UTMPS_LIBS)" \
		ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/procps-configure.log
	$(MAKE) -C $(B)/procps-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/procps-build install DESTDIR=$(B)/procps-root >/dev/null

# procps as it installs, with its library, libproc2, which only its
# programs use, but not what's for building with that (its headers,
# pkg-config file, static library and manual pages, section 3), its
# documents, or its manual pages' translations, as the system has no
# others. Its ps, free, uptime, watch, pidof, sysctl and pwdx take over
# ubase's
$(P)/procps.stamp: $(B)/procps-root/usr/bin/ps
	rm -rf $(P)/procps
	mkdir -p $(P)/procps
	cp -R $(B)/procps-root/. $(P)/procps/
	cd $(P)/procps/usr && rm -rf include lib/pkgconfig lib/libproc2.so lib/libproc2.a lib/*.la share/doc \
		share/man/man3 $$(find share/man -mindepth 1 -maxdepth 1 ! -name 'man[0-9]')
	cd $(P)/procps/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin sbin -type f 2>/dev/null | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/procps/usr/lib/libproc2.so.*.*
	touch $@
$(eval $(call package,procps,$(PROCPS_VER),r1,The /proc tools (ps and top and pgrep and w),\
	GPL-2.0-or-later AND LGPL-2.1-or-later,https://gitlab.com/procps-ng/procps,,-I replaces:ubase))

CLEAN += $(B)/procps-ng-$(PROCPS_VER) $(B)/procps-build $(B)/procps-root $(B)/procps-configure.log
