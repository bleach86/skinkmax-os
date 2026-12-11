# util-linux, by the SHA-256 of the release whose signature (of the
# uncompressed tar) checked good, Karel Zak's key
# B0C64D14301CC6EFAEDF60E4E4B71D5EEC39C284
UTIL_LINUX_VER := 2.42.4
UTIL_LINUX_URL := https://www.kernel.org/pub/linux/utils/util-linux/v$(basename $(UTIL_LINUX_VER))/util-linux-$(UTIL_LINUX_VER).tar.xz
UTIL_LINUX_SHA := fbd62a100ab7bb8746ba0661255c3c48185b1e9021507c624da01fbc696330ec

$(eval $(call tarball,util-linux,UTIL_LINUX,tar.xz))

# util-linux as upstream builds it by default, into build/util-linux-root,
# everything in /usr, not the /lib and /sbin util-linux picks for prefix
# /usr; its install not making anything root's or set-user-ID, as it's not
# run as root. Its utmp and wtmp through utmps (agetty's, last's, wall's),
# as musl's functions do nothing: its library and headers (UTMPS_LIBS in
# LDFLAGS, as its configure empties LIBS), and Alpine's utmps.patch
# (packages/util-linux/patches/01), which gives last utmps' wtmp in place
# of musl's empty paths.h one. With upstream's d380eae (patches/02, after
# 2.42.4), without which agetty shows no /etc/issue on musl, which has no
# scandirat(), and draws its prompt again each time the network's
# addresses change. The packages below take what the system has
# of it: its libuuid (for Python's uuid and e2fsprogs), libblkid,
# libsmartcols, libfdisk and libmount (cfdisk's); fdisk, sfdisk and
# cfdisk; partx, addpart, delpart and resizepart; and the rest of its
# programs, those no other package has (coreutils', e2fsprogs' fsck), as
# Debian's util-linux and mount have them: not the filesystems' tools
# Debian moved to util-linux-extra (minix, cramfs, bfs), uuidd (a daemon
# of its own user), lastb (last of failed logins, which nothing here
# records), or lastlog2 and lslogins, which need liblastlog2 and SQLite.
# login, su and runuser it builds only with PAM: shadow's are the
# system's. (Its --disable-all-programs turns off flock, renice, rev,
# setsid and column, which have no switch to turn them on again.) The
# libraries go into the sysroot by hand
UL_ROOT := $(B)/util-linux-root
UL_LIBS := uuid blkid smartcols fdisk mount
$(MR)/usr/lib/libuuid.so: $(B)/dl/util-linux-$(UTIL_LINUX_VER).tar.xz $(MR)/usr/lib/libncursesw.so \
		$(MR)/usr/lib/libreadline.so $(MR)/usr/lib/libutmps.a $(wildcard packages/util-linux/patches/*.patch)
	rm -rf $(B)/util-linux-$(UTIL_LINUX_VER) $(B)/util-linux-build $(UL_ROOT)
	tar -C $(B) -xf $<
	for p in $(sort $(wildcard packages/util-linux/patches/*.patch)); do \
		patch -s -d $(B)/util-linux-$(UTIL_LINUX_VER) -p1 < $$p || exit 1; done
	mkdir -p $(B)/util-linux-build
	cd $(B)/util-linux-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/util-linux-$(UTIL_LINUX_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --libdir=/usr/lib --bindir=/usr/bin --sbindir=/usr/sbin --disable-nls \
		--disable-makeinstall-chown --disable-makeinstall-setuid --without-python \
		--without-systemd --without-udev \
		CC="$(UCCL)" CFLAGS="-O2 $(UTMPS_CFLAGS)" LDFLAGS="$(UTMPS_LIBS)" \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/util-linux-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/util-linux-build install DESTDIR=$(UL_ROOT) >/dev/null
	mkdir -p $(MR)/usr/include $(MR)/usr/lib/pkgconfig
	cd $(UL_ROOT)/usr && cp -R include/. $(MR)/usr/include/ && \
		cp -P $(foreach l,$(UL_LIBS),lib/lib$(l).so*) $(MR)/usr/lib/ && \
		cp lib/pkgconfig/*.pc $(MR)/usr/lib/pkgconfig/
	touch $@

# A library's package: $(1) its name after lib, $(2) what it is, $(3) its
# licence, $(4) its release
define ul_lib
$(P)/lib$(1).stamp: $(MR)/usr/lib/libuuid.so
	rm -rf $(P)/lib$(1)
	mkdir -p $(P)/lib$(1)/usr/lib
	cp -P $(UL_ROOT)/usr/lib/lib$(1).so.* $(P)/lib$(1)/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/lib$(1)/usr/lib/lib$(1).so.*.*
	touch $$@
$$(eval $$(call package,lib$(1),$(UTIL_LINUX_VER),$(4),$(2),$(3),https://github.com/util-linux/util-linux))
endef
$(eval $(call ul_lib,uuid,util-linux's UUID library,BSD-3-Clause,r2))
$(eval $(call ul_lib,blkid,util-linux's block device identification library,LGPL-2.1-or-later,r1))
$(eval $(call ul_lib,smartcols,util-linux's table and tree output library,LGPL-2.1-or-later,r1))
$(eval $(call ul_lib,fdisk,util-linux's partition table library,LGPL-2.1-or-later,r1))
$(eval $(call ul_lib,mount,util-linux's mount library (cfdisk's),LGPL-2.1-or-later,r0))

# A programs' package: $(1) its name, $(2) its programs, each from /usr/bin
# or /usr/sbin, where util-linux puts it, with its manual page, if it has
# one (linux32 and the rest of setarch's links have none), $(3) what it
# is, $(4) its release, $(5) more for mkpkg, $(6) those of its programs
# that are set-user-ID root, by their paths in /usr
define ul_prog
$(P)/$(1).stamp: $(MR)/usr/lib/libuuid.so
	rm -rf $(P)/$(1)
	cd $(UL_ROOT)/usr && for p in $(2); do \
		d=$$$$(for d in bin sbin; do test -e $$$$d/$$$$p && echo $$$$d; done); \
		test -n "$$$$d" || { echo "$$$$p: util-linux didn't build it" >&2; exit 1; }; \
		mkdir -p $(P)/$(1)/usr/$$$$d && cp -P $$$$d/$$$$p $(P)/$(1)/usr/$$$$d/ || exit 1; \
		for m in share/man/man*/$$$$p.[1-9]; do test -e $$$$m || continue; \
			mkdir -p $(P)/$(1)/usr/$$$${m%/*} && cp $$$$m $(P)/$(1)/usr/$$$$m || exit 1; done; \
	done
	cd $(P)/$(1)/usr && llvm-strip$(LLVM_SUFFIX) $$$$(find bin sbin -type f 2>/dev/null)
	$(if $(6),cd $(P)/$(1)/usr && chmod 4755 $(6))
	touch $$@
$$(eval $$(call package,$(1),$(UTIL_LINUX_VER),$(4),$(3),GPL-2.0-or-later,https://github.com/util-linux/util-linux,,$(5)))
endef
$(eval $(call ul_prog,fdisk,fdisk sfdisk cfdisk,util-linux's partition table editors,r1))
$(eval $(call ul_prog,partx,partx addpart delpart resizepart,util-linux's tools telling the kernel of partitions,r0))
# cal, column, flock, kill, logger, renice, rev and setsid take over
# sbase's (its cols as column); mount, umount and the rest ubase's (agetty
# its getty). mount and umount set-user-ID root, as util-linux installs
# them, for the mounts /etc/fstab lets users make
UL_PROGS := agetty bits blkdiscard blkid blkpr blkzone blockdev cal chcpu chmem choom chrt colcrt \
	colrm column copyfilerange coresched ctrlaltdel dmesg eject enosys exch fadvise fallocate fincore \
	findfs findmnt flock fsfreeze fstrim getino getopt hardlink hexdump hwclock ionice ipcmk ipcrm ipcs \
	irqtop isosize kill last ldattach linux32 linux64 logger look losetup lsblk lsclocks lscpu lsfd \
	lsipc lsirq lslocks lsmem lsns mcookie mesg mkfs mkswap more mount mountpoint namei nologin \
	nsenter pipesz pivot_root prlimit readprofile rename renice rev rfkill rtcwake script scriptlive \
	scriptreplay setarch setpgid setsid setterm sulogin swaplabel swapoff swapon switch_root taskset \
	uclampset ul umount uname26 unshare utmpdump uuidgen uuidparse waitpid wall wdctl whereis wipefs \
	zramctl
$(eval $(call ul_prog,util-linux,$(UL_PROGS),util-linux's tools,r3,-I "replaces:sbase ubase",bin/mount bin/umount))

CLEAN += $(B)/util-linux-$(UTIL_LINUX_VER) $(B)/util-linux-build $(UL_ROOT) $(B)/libuuid-build $(B)/libuuid-root
