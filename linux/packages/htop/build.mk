# htop, by its commit; its version its last release's and the commit's
# date
HTOP_URL      := https://github.com/htop-dev/htop.git
HTOP_COMMIT   := 4cc5576f0b1942e2fbded60901457f45242a4b32
HTOP_PKGVER   := 3.5.3_git20261209

$(eval $(call clone,htop,$(HTOP_URL),$(HTOP_COMMIT)))

# htop, built in its clone, cleaned first; on ncurses, with what its
# configure finds in the sysroot; into build/htop-root
$(B)/htop-root/usr/bin/htop: $(B)/htop/.cloned $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/htop-root
	git -C $(B)/htop clean -q -fdx -e .cloned
	cd $(B)/htop && ./autogen.sh >/dev/null 2>&1
	cd $(B)/htop && ./configure --host=riscv64-linux-musl --prefix=/usr CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/htop -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/htop install DESTDIR=$(B)/htop-root >/dev/null

# htop, and its manual page
$(P)/htop.stamp: $(B)/htop-root/usr/bin/htop
	rm -rf $(P)/htop
	mkdir -p $(P)/htop/usr/bin $(P)/htop/usr/share/man/man1
	cp $(B)/htop-root/usr/bin/htop $(P)/htop/usr/bin/
	cp $(B)/htop-root/usr/share/man/man1/htop.1 $(P)/htop/usr/share/man/man1/
	llvm-strip$(LLVM_SUFFIX) $(P)/htop/usr/bin/htop
	touch $@
$(eval $(call package,htop,$(HTOP_PKGVER),r0,The interactive process viewer,GPL-2.0-or-later,https://htop.dev))

CLEAN += $(B)/htop $(B)/htop-root
