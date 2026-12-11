# dialog, by the SHA-256 of the release whose signature checked good,
# Thomas Dickey's key 19882D92DDA4C400C22C0D56CC2AF4472167BE03 (his site's
# current copy; keyservers' have expired)
DIALOG_VER := 1.3-20260721
DIALOG_URL := https://invisible-island.net/archives/dialog/dialog-$(DIALOG_VER).tgz
DIALOG_SHA := 62bdf59057d4f760a1cc2217827f07887b4a3eebf694c25eacd4803d2171cdc6

$(eval $(call tarball,dialog,DIALOG,tgz))

# dialog, the menus and boxes skinkmax-config draws with, on ncursesw, as
# upstream builds it; into build/dialog-root. The package is the program
# and its manual, not libdialog.a, which is for building
$(B)/dialog-root/usr/bin/dialog: $(B)/dl/dialog-$(DIALOG_VER).tgz $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/dialog-$(DIALOG_VER) $(B)/dialog-root
	tar -C $(B) -xf $<
	cd $(B)/dialog-$(DIALOG_VER) && ./configure --host=riscv64-linux-musl --prefix=/usr \
		--with-ncursesw CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/dialog-$(DIALOG_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/dialog-$(DIALOG_VER) install DESTDIR=$(B)/dialog-root >/dev/null

$(P)/dialog.stamp: $(B)/dialog-root/usr/bin/dialog
	rm -rf $(P)/dialog
	mkdir -p $(P)/dialog/usr/bin $(P)/dialog/usr/share/man/man1
	cp $(B)/dialog-root/usr/bin/dialog $(P)/dialog/usr/bin/
	cp $(B)/dialog-root/usr/share/man/man1/dialog.1 $(P)/dialog/usr/share/man/man1/
	llvm-strip$(LLVM_SUFFIX) $(P)/dialog/usr/bin/dialog
	touch $@
$(eval $(call package,dialog,$(subst -,.,$(DIALOG_VER)),r0,Dialog boxes from shell scripts,LGPL-2.1-only,https://invisible-island.net/dialog/))

CLEAN += $(B)/dialog-$(DIALOG_VER) $(B)/dialog-root
