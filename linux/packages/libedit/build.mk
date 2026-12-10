# libedit, which has no signature, by the SHA-256 of the release whose
# files are Skink 2's, every one the same
LIBEDIT_VER := 20260512-3.1
LIBEDIT_URL := https://thrysoee.dk/editline/libedit-$(LIBEDIT_VER).tar.gz
LIBEDIT_SHA := 432d5e7ea8b0116dd39f2eca7bc11d0eed77faa6b77ea526ace89907c23ea4a0

$(eval $(call tarball,libedit,LIBEDIT,tar.gz))

# libedit, the line editor dash edits its command lines with, on ncurses;
# into the sysroot, and build/libedit-root for the card
$(MR)/usr/lib/libedit.so: $(B)/dl/libedit-$(LIBEDIT_VER).tar.gz $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/libedit-$(LIBEDIT_VER) $(B)/libedit-build $(B)/libedit-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/libedit-build
	cd $(B)/libedit-build && $(B)/libedit-$(LIBEDIT_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --disable-examples CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/libedit-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/libedit-build install DESTDIR=$(B)/libedit-root >/dev/null
	$(MAKE) -C $(B)/libedit-build install DESTDIR=$(MR) >/dev/null
	rm -f $(MR)/usr/lib/libedit.la
	touch $@

$(P)/libedit.stamp: $(MR)/usr/lib/libedit.so
	rm -rf $(P)/libedit
	mkdir -p $(P)/libedit/usr/lib $(P)/libedit/usr/share
	cd $(B)/libedit-root/usr && cp -P lib/libedit.so.* $(P)/libedit/usr/lib/ && \
		cp -R share/. $(P)/libedit/usr/share/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/libedit/usr/lib/libedit.so.0.*
	touch $@
$(eval $(call package,libedit,$(subst -,.,$(LIBEDIT_VER)),r0,The line editor library,BSD-3-Clause,https://thrysoee.dk/editline/))

CLEAN += $(B)/libedit-$(LIBEDIT_VER) $(B)/libedit-build $(B)/libedit-root
