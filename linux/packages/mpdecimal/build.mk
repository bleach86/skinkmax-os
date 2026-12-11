# mpdecimal, which has no signature, by the SHA-256 on bytereef.org's
# download page
MPDECIMAL_VER := 4.0.1
MPDECIMAL_URL := https://www.bytereef.org/software/mpdecimal/releases/mpdecimal-$(MPDECIMAL_VER).tar.gz
MPDECIMAL_SHA := 96d33abb4bb0070c7be0fed4246cd38416188325f820468214471938545b1ac8

$(eval $(call tarball,mpdecimal,MPDECIMAL,tar.gz))

# mpdecimal's libmpdec, which Python's decimal uses; into the sysroot, and
# build/mpdecimal-root for the card. Not its C++ libmpdec++, as the
# sysroot has no C++ library
$(MR)/usr/lib/libmpdec.so: $(B)/dl/mpdecimal-$(MPDECIMAL_VER).tar.gz $(LIBC)
	rm -rf $(B)/mpdecimal-$(MPDECIMAL_VER) $(B)/mpdecimal-root
	tar -C $(B) -xf $<
	cd $(B)/mpdecimal-$(MPDECIMAL_VER) && ./configure --host=riscv64-linux-musl \
		--prefix=/usr --disable-cxx CC="$(UCCL)" \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/mpdecimal-$(MPDECIMAL_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/mpdecimal-$(MPDECIMAL_VER) install DESTDIR=$(B)/mpdecimal-root >/dev/null
	$(MAKE) -C $(B)/mpdecimal-$(MPDECIMAL_VER) install DESTDIR=$(MR) >/dev/null
	touch $@

$(P)/mpdecimal.stamp: $(MR)/usr/lib/libmpdec.so
	rm -rf $(P)/mpdecimal
	mkdir -p $(P)/mpdecimal/usr/lib
	cp -P $(B)/mpdecimal-root/usr/lib/libmpdec.so.* $(P)/mpdecimal/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/mpdecimal/usr/lib/libmpdec.so.$(MPDECIMAL_VER)
	touch $@
$(eval $(call package,mpdecimal,$(MPDECIMAL_VER),r0,The decimal arithmetic library,BSD-2-Clause,https://www.bytereef.org/mpdecimal/))

CLEAN += $(B)/mpdecimal-$(MPDECIMAL_VER) $(B)/mpdecimal-root
