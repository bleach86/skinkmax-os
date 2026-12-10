# iproute2, its release for the kernel's 6.18, by the SHA-256 of the
# release whose signature (Stephen Hemminger's, over the uncompressed tar)
# checked good, his key the same from kernel.org's pgpkeys and
# keys.openpgp.org
IPROUTE2_VER := 6.18.0
IPROUTE2_URL := https://mirrors.edge.kernel.org/pub/linux/utils/net/iproute2/iproute2-$(IPROUTE2_VER).tar.xz
IPROUTE2_SHA := 6ba520e1975e4c50dc931eeae91ea37c198b8a173744885f8895b84325f9d456

$(eval $(call tarball,iproute2,IPROUTE2,tar.xz))

# iproute2: ip, ss and misc's others (tc and the rest left out), with
# packages/iproute2/patches; into build/iproute2-root. Its configure tries the
# compiler with links, so the linker's flags go in CC.
$(B)/iproute2-root/sbin/ip: $(B)/dl/iproute2-$(IPROUTE2_VER).tar.xz $(wildcard packages/iproute2/patches/*.patch) $(LIBC)
	rm -rf $(B)/iproute2-$(IPROUTE2_VER) $(B)/iproute2-root
	tar -C $(B) -xf $<
	for p in $(sort $(wildcard packages/iproute2/patches/*.patch)); do \
		patch -s -d $(B)/iproute2-$(IPROUTE2_VER) -p1 < $$p || exit 1; done
	cd $(B)/iproute2-$(IPROUTE2_VER) && CC="$(UCCL)" AR=llvm-ar$(LLVM_SUFFIX) PKG_CONFIG=false \
		./configure --prefix=/usr --libbpf_force off >/dev/null
	$(MAKE) -C $(B)/iproute2-$(IPROUTE2_VER) -j$(JOBS) SUBDIRS="lib ip misc" CC="$(UCCL)" \
		AR=llvm-ar$(LLVM_SUFFIX) HOSTCC=cc >/dev/null
	$(MAKE) -C $(B)/iproute2-$(IPROUTE2_VER)/man/man8 >/dev/null
	$(MAKE) -C $(B)/iproute2-$(IPROUTE2_VER) install SUBDIRS="lib ip misc" CC="$(UCCL)" \
		DESTDIR=$(B)/iproute2-root >/dev/null
	mkdir -p $(B)/iproute2-root/usr/share/man/man8
	cd $(B)/iproute2-$(IPROUTE2_VER)/man/man8 && cp ip.8 ip-*.8 ss.8 ifstat.8 nstat.8 \
		lnstat.8 rtacct.8 rtmon.8 routel.8 $(B)/iproute2-root/usr/share/man/man8/

$(P)/iproute2.stamp: $(B)/iproute2-root/sbin/ip
	rm -rf $(P)/iproute2
	mkdir -p $(P)/iproute2/usr/sbin $(P)/iproute2/usr/share
	cp $(B)/iproute2-root/sbin/* $(P)/iproute2/usr/sbin/
	cp -R $(B)/iproute2-root/usr/share/iproute2 $(B)/iproute2-root/usr/share/man $(P)/iproute2/usr/share/
	llvm-strip$(LLVM_SUFFIX) $(P)/iproute2/usr/sbin/ip $(P)/iproute2/usr/sbin/ss
	touch $@
$(eval $(call package,iproute2,$(IPROUTE2_VER),r0,ip and ss,GPL-2.0-or-later,https://wiki.linuxfoundation.org/networking/iproute2))

CLEAN += $(B)/iproute2-$(IPROUTE2_VER) $(B)/iproute2-root
