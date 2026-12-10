# Vim, by its commit, v9.2.1501's
VIM_URL      := https://github.com/vim/vim.git
VIM_COMMIT   := afe2b4606d68e508945879e82abc1864c3424cd7

$(eval $(call clone,vim,$(VIM_URL),$(VIM_COMMIT)))

# Vim, with huge features as Debian's vim has it, on ncurses; no GUI, X,
# Wayland, NLS, sound, sodium or mouse daemon, and pkg-config kept to the
# sysroot, so nothing of this machine's is found. Built in its tree, which
# is cleaned first. Its configure can't run its test programs, so the answers it asks
# for are given: musl's toupper, terminfo and getcwd are sound, its
# tgetent returns 0 for an unknown terminal, stat ignores a trailing
# slash's meaning no more than POSIX says, memmove handles overlaps.
VIM_CONFIGURE := --host=riscv64-linux-musl --prefix=/usr --with-features=huge \
	--with-tlib=ncursesw --disable-gui --without-x --without-wayland --disable-nls --disable-gpm \
	--disable-sysmouse --disable-selinux --disable-smack --disable-canberra \
	--disable-libsodium vim_cv_toupper_broken=no vim_cv_terminfo=yes vim_cv_tgetent=zero \
	vim_cv_getcwd_broken=no vim_cv_stat_ignores_slash=no vim_cv_memmove_handles_overlap=yes
$(B)/vim-root/usr/bin/vim: $(B)/vim/.cloned $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/vim-root
	git -C $(B)/vim clean -fdxq -e .cloned
	git -C $(B)/vim checkout -q -- .
	cd $(B)/vim/src && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		./configure $(VIM_CONFIGURE) CC="$(UCCL)" CFLAGS=-O2 >/dev/null
	$(MAKE) -C $(B)/vim/src -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/vim/src install DESTDIR=$(B)/vim-root STRIP=llvm-strip$(LLVM_SUFFIX) >/dev/null

# Vim, and vi its other name, as Debian's alternatives make it
$(P)/vim.stamp: $(B)/vim-root/usr/bin/vim
	rm -rf $(P)/vim
	mkdir -p $(P)/vim/usr/bin $(P)/vim/usr/share/man/man1
	cp -R $(B)/vim-root/usr/bin/. $(P)/vim/usr/bin/
	cp -R $(B)/vim-root/usr/share/vim $(P)/vim/usr/share/
	cp $(B)/vim-root/usr/share/man/man1/*.1 $(P)/vim/usr/share/man/man1/
	ln -sf vim $(P)/vim/usr/bin/vi
	llvm-strip$(LLVM_SUFFIX) $(P)/vim/usr/bin/xxd
	touch $@
$(eval $(call package,vim,9.2.1501,r0,The Vim text editor,Vim,https://www.vim.org))

CLEAN += $(B)/vim-root
