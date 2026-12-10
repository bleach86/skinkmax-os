# mandoc, which has no signature, by the SHA-256 in Debian's
# mdocml_1.14.6-4.dsc, its SHA-512 Alpine's APKBUILD's too
MANDOC_VER   := 1.14.6
MANDOC_URL   := https://mandoc.bsd.lv/snapshots/mandoc-$(MANDOC_VER).tar.gz
MANDOC_SHA   := 8bf0d570f01e70a6e124884088870cbed7537f36328d512909eb10cd53179d9c

$(eval $(call tarball,mandoc,MANDOC,tar.gz))

# mandoc: man, apropos, whatis, makewhatis, soelim and mandoc, which format
# manual pages themselves (no groff, which is C++); into
# build/mandoc-root. Its configure runs its test programs, so packages/mandoc/mandoc.local
# answers them all, from running them on Skink Max. Its install strips the
# program (by LLVM's strip) before linking its other names to it.
$(B)/mandoc-root/usr/bin/man: $(B)/dl/mandoc-$(MANDOC_VER).tar.gz packages/mandoc/mandoc.local $(MR)/usr/lib/libz.so
	rm -rf $(B)/mandoc-$(MANDOC_VER) $(B)/mandoc-root
	tar -C $(B) -xf $<
	{ cat packages/mandoc/mandoc.local; echo 'CC="$(UCCL)"'; echo 'AR=llvm-ar$(LLVM_SUFFIX)'; \
		echo 'INSTALL_PROGRAM="install -m 0555 -s --strip-program=llvm-strip$(LLVM_SUFFIX)"'; } \
		> $(B)/mandoc-$(MANDOC_VER)/configure.local
	cd $(B)/mandoc-$(MANDOC_VER) && ./configure >/dev/null 2>&1
	$(MAKE) -C $(B)/mandoc-$(MANDOC_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/mandoc-$(MANDOC_VER) install DESTDIR=$(B)/mandoc-root >/dev/null

# mandoc, with packages/mandoc/trigger, which makes apropos and whatis's
# database again whenever any package's manual pages come or go
$(P)/mandoc.stamp: $(B)/mandoc-root/usr/bin/man packages/mandoc/trigger
	rm -rf $(P)/mandoc
	mkdir -p $(P)/mandoc
	cp -a $(B)/mandoc-root/usr $(P)/mandoc/
	touch $@
$(eval $(call package,mandoc,$(MANDOC_VER),r1,man and the manual page formatter,ISC,https://mandoc.bsd.lv,,\
	--trigger '/usr/share/man/man*' --script trigger:packages/mandoc/trigger))

CLEAN += $(B)/mandoc-$(MANDOC_VER) $(B)/mandoc-root
