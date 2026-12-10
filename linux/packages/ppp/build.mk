# pppd, by its commit, v2.5.5's
PPP_URL      := https://github.com/ppp-project/ppp.git
PPP_COMMIT   := 4dc474cacfa045d1ee1b10c388d8c864e3ed3b30

$(eval $(call clone,ppp,$(PPP_URL),$(PPP_COMMIT)))

# pppd, for the link to the MiSTer's pppd (etc/ppp/peers/mister): no
# OpenSSL, PAM, pcap or plugins, so none of Microsoft's extensions or
# EAP-TLS; no IPv6, as the kernel has none. Its configure is made by
# autoreconf, in a clean checkout, as its autogen.sh does, but for the
# configure it runs there too (it ignores NOCONFIGURE), which stops one in
# build/ppp-build.
$(B)/ppp-build/pppd/pppd: $(B)/ppp/.cloned $(LIBC)
	git -C $(B)/ppp clean -fdxq -e .cloned
	cd $(B)/ppp && autoreconf --install --symlink >/dev/null 2>&1
	rm -rf $(B)/ppp-build
	mkdir -p $(B)/ppp-build
	cd $(B)/ppp-build && $(B)/ppp/configure --host=riscv64-linux-musl CC="$(UCC)" \
		CFLAGS=-O2 LDFLAGS="-s $(ULDFLAGS)" --prefix=/usr --sysconfdir=/etc \
		--localstatedir=/var --without-openssl --without-pam --without-pcap \
		--disable-microsoft-extensions --disable-eaptls --disable-peap \
		--disable-plugins --disable-ipv6cp --disable-shared >/dev/null
	$(MAKE) -C $(B)/ppp-build/pppd -j$(JOBS) >/dev/null

# pppd, with its licences; pppfresh, for the link to the MiSTer, is
# skinkmax-base's
$(P)/ppp.stamp: $(B)/ppp-build/pppd/pppd
	rm -rf $(P)/ppp
	mkdir -p $(P)/ppp/usr/sbin $(P)/ppp/usr/share/man/man8 $(P)/ppp/usr/share/doc/ppp
	cp $(B)/ppp-build/pppd/pppd $(P)/ppp/usr/sbin/
	cp $(B)/ppp/pppd/pppd.8 $(P)/ppp/usr/share/man/man8/
	cp $(B)/ppp/LICENSE.BSD $(B)/ppp/LICENSE.GPL-2 $(P)/ppp/usr/share/doc/ppp/
	touch $@
$(eval $(call package,ppp,2.5.5,r0,The PPP daemon,BSD-3-Clause AND GPL-2.0-or-later,https://ppp.samba.org))

CLEAN += $(B)/ppp-build
