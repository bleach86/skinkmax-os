# bzip2, by the SHA-256 of the release whose signature checked good, Mark
# Wielaard's key 12768A96795990107A0D2FDFFC57E3CCACD99A78
BZIP2_VER := 1.0.8
BZIP2_URL := https://sourceware.org/pub/bzip2/bzip2-$(BZIP2_VER).tar.gz
BZIP2_SHA := ab5a03176ee106d3f0fa90e381da478ddae405918153cca248e682cd0c4a2269

$(eval $(call tarball,bzip2,BZIP2,tar.gz))

# bzip2's libbz2, which Python's bz2 uses, by its Makefile-libbz2_so;
# into the sysroot, and build/bzip2-root for the card. It has no install
# for the shared library, so its header and library go in by hand, with
# the links its Makefile makes and libbz2.so for linking
$(MR)/usr/lib/libbz2.so: $(B)/dl/bzip2-$(BZIP2_VER).tar.gz $(LIBC)
	rm -rf $(B)/bzip2-$(BZIP2_VER) $(B)/bzip2-root
	tar -C $(B) -xf $<
	$(MAKE) -C $(B)/bzip2-$(BZIP2_VER) -f Makefile-libbz2_so -j$(JOBS) CC="$(UCCL)" >/dev/null
	for d in $(B)/bzip2-root $(MR); do \
		install -D -m644 $(B)/bzip2-$(BZIP2_VER)/bzlib.h $$d/usr/include/bzlib.h && \
		install -D -m755 $(B)/bzip2-$(BZIP2_VER)/libbz2.so.$(BZIP2_VER) \
			$$d/usr/lib/libbz2.so.$(BZIP2_VER) && \
		ln -sf libbz2.so.$(BZIP2_VER) $$d/usr/lib/libbz2.so.1.0 && \
		ln -sf libbz2.so.$(BZIP2_VER) $$d/usr/lib/libbz2.so || exit 1; done
	touch $@

# The library, as Debian's libbz2 has it. It was the bzip2 package's,
# before the commands were
$(P)/libbz2.stamp: $(MR)/usr/lib/libbz2.so
	rm -rf $(P)/libbz2
	mkdir -p $(P)/libbz2/usr/lib
	cp -P $(B)/bzip2-root/usr/lib/libbz2.so.* $(P)/libbz2/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/libbz2/usr/lib/libbz2.so.$(BZIP2_VER)
	touch $@
$(eval $(call package,libbz2,$(BZIP2_VER),r0,bzip2's compression library,bzip2-1.0.6,https://sourceware.org/bzip2/,,\
	-I replaces:bzip2))

# bzip2's commands, by its Makefile's install, in a tree of their own (the
# library's objects are built for a shared library): bzip2, bunzip2 and
# bzcat, bzip2recover, bzgrep, bzmore and bzdiff and their other names.
# Its install makes the links absolute, to build/; they're made again
# relative. Not its test, which runs bzip2, and can't here
$(B)/bzip2-cmd-root/usr/bin/bzip2: $(B)/dl/bzip2-$(BZIP2_VER).tar.gz $(LIBC)
	rm -rf $(B)/bzip2-cmd $(B)/bzip2-cmd-root
	mkdir -p $(B)/bzip2-cmd
	tar -C $(B)/bzip2-cmd --strip-components=1 -xf $<
	$(MAKE) -C $(B)/bzip2-cmd -j$(JOBS) CC="$(UCCL)" AR=llvm-ar$(LLVM_SUFFIX) \
		RANLIB=llvm-ranlib$(LLVM_SUFFIX) bzip2 bzip2recover >/dev/null
	$(MAKE) -C $(B)/bzip2-cmd install PREFIX=$(B)/bzip2-cmd-root/usr >/dev/null
	cd $(B)/bzip2-cmd-root/usr/bin && ln -sf bzgrep bzegrep && ln -sf bzgrep bzfgrep && \
		ln -sf bzmore bzless && ln -sf bzdiff bzcmp

# The commands, as Debian's bzip2 has them, with their manual pages in
# /usr/share/man; not the static library and header its install adds
$(P)/bzip2.stamp: $(B)/bzip2-cmd-root/usr/bin/bzip2
	rm -rf $(P)/bzip2
	mkdir -p $(P)/bzip2/usr/share
	cp -R $(B)/bzip2-cmd-root/usr/bin $(P)/bzip2/usr/
	cp -R $(B)/bzip2-cmd-root/usr/man $(P)/bzip2/usr/share/
	llvm-strip$(LLVM_SUFFIX) $(addprefix $(P)/bzip2/usr/bin/,bzip2 bunzip2 bzcat bzip2recover)
	touch $@
$(eval $(call package,bzip2,$(BZIP2_VER),r1,bzip2's compressor (bzip2),bzip2-1.0.6,https://sourceware.org/bzip2/))

CLEAN += $(B)/bzip2-$(BZIP2_VER) $(B)/bzip2-root $(B)/bzip2-cmd $(B)/bzip2-cmd-root
