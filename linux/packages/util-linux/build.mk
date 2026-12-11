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
# run as root. The packages below take what the system has of it: its
# libuuid (for Python's uuid and e2fsprogs), libblkid, libsmartcols,
# libfdisk and libmount (cfdisk's); fdisk, sfdisk and cfdisk; partx, addpart, delpart and
# resizepart; and cal, column, flock, kill, logger, renice, rev and setsid.
# (Its --disable-all-programs turns off flock, renice, rev, setsid and
# column, which have no switch to turn them on again.) The libraries go
# into the sysroot by hand
UL_ROOT := $(B)/util-linux-root
UL_LIBS := uuid blkid smartcols fdisk mount
$(MR)/usr/lib/libuuid.so: $(B)/dl/util-linux-$(UTIL_LINUX_VER).tar.xz $(MR)/usr/lib/libncursesw.so \
		$(MR)/usr/lib/libreadline.so
	rm -rf $(B)/util-linux-$(UTIL_LINUX_VER) $(B)/util-linux-build $(UL_ROOT)
	tar -C $(B) -xf $<
	mkdir -p $(B)/util-linux-build
	cd $(B)/util-linux-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/util-linux-$(UTIL_LINUX_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --libdir=/usr/lib --bindir=/usr/bin --sbindir=/usr/sbin --disable-nls \
		--disable-makeinstall-chown --disable-makeinstall-setuid --without-python \
		--without-systemd --without-udev \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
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

# A programs' package: $(1) its name, $(2) its programs, $(3) what it is,
# $(4) the folder in /usr they're in (bin or sbin), $(5) their manual
# pages' section, $(6) its release, $(7) more for mkpkg
define ul_prog
$(P)/$(1).stamp: $(MR)/usr/lib/libuuid.so
	rm -rf $(P)/$(1)
	mkdir -p $(P)/$(1)/usr/$(4) $(P)/$(1)/usr/share/man/man$(5)
	cd $(UL_ROOT)/usr && for p in $(2); do cp $(4)/$$$$p $(P)/$(1)/usr/$(4)/ && \
		cp share/man/man$(5)/$$$$p.$(5) $(P)/$(1)/usr/share/man/man$(5)/ || exit 1; done
	llvm-strip$(LLVM_SUFFIX) $(addprefix $(P)/$(1)/usr/$(4)/,$(2))
	touch $$@
$$(eval $$(call package,$(1),$(UTIL_LINUX_VER),$(6),$(3),GPL-2.0-or-later,https://github.com/util-linux/util-linux,,$(7)))
endef
$(eval $(call ul_prog,fdisk,fdisk sfdisk cfdisk,util-linux's partition table editors,sbin,8,r1))
$(eval $(call ul_prog,partx,partx addpart delpart resizepart,util-linux's tools telling the kernel of partitions,sbin,8,r0))
# These take over sbase's (its cols as column)
$(eval $(call ul_prog,util-linux,cal column flock kill logger renice rev setsid,util-linux's everyday tools,bin,1,r0,\
	-I replaces:sbase))

CLEAN += $(B)/util-linux-$(UTIL_LINUX_VER) $(B)/util-linux-build $(UL_ROOT) $(B)/libuuid-build $(B)/libuuid-root
