# e2fsprogs, by the SHA-256 of the release whose signature (of the
# uncompressed tar) checked good, Theodore Ts'o's key
# 3AB057B7E78D945C8C5591FBD36F769BC11804F0 (its subkey 2B69B954DBFE0879)
E2FSPROGS_VER := 1.47.4
E2FSPROGS_URL := https://www.kernel.org/pub/linux/kernel/people/tytso/e2fsprogs/v$(E2FSPROGS_VER)/e2fsprogs-$(E2FSPROGS_VER).tar.xz
E2FSPROGS_SHA := fd5bf388cbdbe006a3d3b318d983b2948382440acc85a87f1e7d108653e8db0b

$(eval $(call tarball,e2fsprogs,E2FSPROGS,tar.xz))

# e2fsprogs, the ext2/3/4 tools (e2fsck, mke2fs, resize2fs, tune2fs,
# debugfs and the rest), as upstream builds them, with util-linux's libuuid
# and libblkid, as it prefers when they're there; its own libraries linked
# in, its default. Into build/e2fsprogs-root, everything in /usr but its
# settings in /etc. No crontab for e2scrub_all: there's no cron, and
# configure would otherwise go by whether this machine has /etc/cron.d
$(B)/e2fsprogs-root/usr/sbin/resize2fs: $(B)/dl/e2fsprogs-$(E2FSPROGS_VER).tar.xz $(MR)/usr/lib/libuuid.so
	rm -rf $(B)/e2fsprogs-$(E2FSPROGS_VER) $(B)/e2fsprogs-build $(B)/e2fsprogs-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/e2fsprogs-build
	cd $(B)/e2fsprogs-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/e2fsprogs-$(E2FSPROGS_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --sbindir=/usr/sbin --bindir=/usr/bin --libdir=/usr/lib \
		--sysconfdir=/etc --without-crond-dir CC="$(UCCL)" CFLAGS=-O2 BUILD_CC=cc \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/e2fsprogs-configure.log
	$(MAKE) -C $(B)/e2fsprogs-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/e2fsprogs-build install DESTDIR=$(B)/e2fsprogs-root >/dev/null

# e2fsprogs as it installs, but for what's for building programs against
# its libraries: their headers, archives and pkg-config files, and
# compile_et and mk_cmds. Its programs stripped, found by their ELF magic
E2FS_DEV := include lib/libcom_err.a lib/libe2p.a lib/libext2fs.a lib/libss.a lib/pkgconfig \
	share/et share/ss share/man/man3 bin/compile_et bin/mk_cmds \
	share/man/man1/compile_et.1 share/man/man1/mk_cmds.1
$(P)/e2fsprogs.stamp: $(B)/e2fsprogs-root/usr/sbin/resize2fs
	rm -rf $(P)/e2fsprogs
	mkdir -p $(P)/e2fsprogs
	cp -R $(B)/e2fsprogs-root/. $(P)/e2fsprogs/
	cd $(P)/e2fsprogs/usr && rm -r $(E2FS_DEV)
	cd $(P)/e2fsprogs/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin sbin lib -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,e2fsprogs,$(E2FSPROGS_VER),r0,The ext2/3/4 filesystem tools,GPL-2.0-or-later,https://e2fsprogs.sourceforge.net))

CLEAN += $(B)/e2fsprogs-$(E2FSPROGS_VER) $(B)/e2fsprogs-build $(B)/e2fsprogs-root $(B)/e2fsprogs-configure.log
