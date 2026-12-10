# ncurses, by the SHA-256 of the release whose signature (Thomas Dickey's
# key, the same in GNU's keyring and on invisible-island.net) checked good
NCURSES_VER := 6.6
NCURSES_URL := https://ftp.gnu.org/gnu/ncurses/ncurses-$(NCURSES_VER).tar.gz
NCURSES_SHA := 355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11

$(eval $(call tarball,ncurses,NCURSES,tar.gz))

# ncurses, the curses and terminfo library, into the sysroot for programs
# to build with, and into build/ncurses-root for the card, as Arch Linux
# has it: one wide-character library with terminfo's part in it, its
# headers in /usr/include, and libncurses, libtinfo and libcurses its other
# names, so a program's configure finds it by any of them. No C++ binding,
# as there's no C++ library here. Its tic, for the terminfo database, is
# built for this machine, by BUILD_CC.
NCURSES_CONFIGURE := --host=riscv64-linux-musl --build=$(shell cc -dumpmachine) \
	--prefix=/usr --with-shared --with-normal --without-debug --without-cxx \
	--without-cxx-binding --without-ada --without-tests --enable-widec \
	--enable-overwrite --enable-pc-files --with-pkg-config-libdir=/usr/lib/pkgconfig \
	--with-default-terminfo-dir=/usr/share/terminfo \
	--with-terminfo-dirs=/usr/share/terminfo --with-manpage-format=normal \
	--disable-stripping
$(MR)/usr/lib/libncursesw.so: $(B)/dl/ncurses-$(NCURSES_VER).tar.gz $(LIBC)
	rm -rf $(B)/ncurses-$(NCURSES_VER) $(B)/ncurses-build $(B)/ncurses-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/ncurses-build
	cd $(B)/ncurses-build && $(B)/ncurses-$(NCURSES_VER)/configure $(NCURSES_CONFIGURE) \
		$(UMAKE) CFLAGS=-O2 LDFLAGS="$(ULDFLAGS)" BUILD_CC=cc >/dev/null
	$(MAKE) -C $(B)/ncurses-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/ncurses-build install DESTDIR=$(B)/ncurses-root >/dev/null
	$(MAKE) -C $(B)/ncurses-build install DESTDIR=$(MR) >/dev/null
	cd $(MR)/usr/lib && for n in ncurses tinfo curses; do \
		ln -sf libncursesw.so lib$$n.so && ln -sf libncursesw.a lib$$n.a; done
	touch $@

# ncurses: its libraries, the terminfo database and its programs (clear,
# reset, tput...), but for ncursesw6-config, which is for building
$(P)/ncurses.stamp: $(MR)/usr/lib/libncursesw.so
	rm -rf $(P)/ncurses
	mkdir -p $(P)/ncurses/usr/lib $(P)/ncurses/usr/bin $(P)/ncurses/usr/share
	cd $(B)/ncurses-root/usr && cp -P lib/lib*.so.6* lib/terminfo $(P)/ncurses/usr/lib/ && \
		cp -R share/. $(P)/ncurses/usr/share/ && \
		cp -P $$(ls -d bin/* | grep -v config) $(P)/ncurses/usr/bin/
	cd $(P)/ncurses/usr && llvm-strip$(LLVM_SUFFIX) --strip-unneeded \
		$$(find lib -type f -name 'lib*.so.6.*') && \
		llvm-strip$(LLVM_SUFFIX) $$(find bin -type f)
	touch $@
$(eval $(call package,ncurses,$(NCURSES_VER),r0,The curses and terminfo library,X11,https://invisible-island.net/ncurses/))

CLEAN += $(B)/ncurses-$(NCURSES_VER) $(B)/ncurses-build $(B)/ncurses-root
