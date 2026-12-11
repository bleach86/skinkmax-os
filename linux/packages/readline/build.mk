# GNU Readline and its patches, by the SHA-256s of the release and the
# patches whose signatures checked good, Chet Ramey's key
# 7C0135FB088AAF6C66C650B9BB5869F064EA74AB
READLINE_VER := 8.3
READLINE_URL := https://ftp.gnu.org/gnu/readline/readline-$(READLINE_VER).tar.gz
READLINE_SHA := fe5383204467828cd495ee8d1d3c037a7eba1389c22bc6a041f627976f9061cc
READLINE_PATCHES := \
	001:21f0a03106dbe697337cd25c70eb0edbaa2bdb6d595b45f83285cdd35bac84de \
	002:e27364396ba9f6debf7cbaaf1a669e2b2854241ae07f7eca74ca8a8ba0c97472 \
	003:72dee13601ce38f6746eb15239999a7c56f8e1ff5eb1ec8153a1f213e4acdb29 \
	004:1f189c4566aa35950964647b9ec3be1a821e42b86048129c63eb7f9d4d2f5a74 \
	005:5481adbe161c9f6ba972c74db9e18c7aa351d3df3035cc4a673a1aa06247d1c6 \
	006:4ebd261a608287796e171af0ea9af5a1e3122e46672accda2484b6698c47c1a4
READLINE_PDIR := $(B)/dl/readline-$(READLINE_VER)-patches
READLINE_PFILES := $(foreach p,$(READLINE_PATCHES),$(READLINE_PDIR)/readline83-$(word 1,$(subst :, ,$(p))))

$(eval $(call tarball,readline,READLINE,tar.gz))

# A patch, by its SHA-256 in READLINE_PATCHES
$(READLINE_PDIR)/readline83-%:
	@mkdir -p $(@D)
	curl -sSfL -o $@.part https://ftp.gnu.org/gnu/readline/readline-$(READLINE_VER)-patches/$(@F)
	echo "$(word 2,$(subst :, ,$(filter $*:%,$(READLINE_PATCHES))))  $@.part" | sha256sum -c --quiet
	mv $@.part $@

# GNU Readline, the line editor Python's interactive prompt edits with,
# with its official patches; on ncurses, which the shared library names
# itself (--with-shared-termcap-library), so Python links it alone. As
# ncursesw, the name ncurses' pkg-config file has, not the tinfo it
# finds first Into the sysroot, and
# build/readline-root for the card
$(MR)/usr/lib/libreadline.so: $(B)/dl/readline-$(READLINE_VER).tar.gz $(READLINE_PFILES) $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/readline-$(READLINE_VER) $(B)/readline-build $(B)/readline-root
	tar -C $(B) -xf $<
	for p in $(READLINE_PFILES); do patch -s -d $(B)/readline-$(READLINE_VER) -p0 < $$p || exit 1; done
	mkdir -p $(B)/readline-build
	cd $(B)/readline-build && $(B)/readline-$(READLINE_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --with-curses --with-shared-termcap-library \
		bash_cv_termcap_lib=libncursesw CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/readline-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/readline-build install DESTDIR=$(B)/readline-root >/dev/null
	$(MAKE) -C $(B)/readline-build install DESTDIR=$(MR) >/dev/null
	touch $@

$(P)/readline.stamp: $(MR)/usr/lib/libreadline.so
	rm -rf $(P)/readline
	mkdir -p $(P)/readline/usr/lib
	cp -P $(B)/readline-root/usr/lib/libreadline.so.* $(B)/readline-root/usr/lib/libhistory.so.* \
		$(P)/readline/usr/lib/
	chmod u+w $(P)/readline/usr/lib/*
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/readline/usr/lib/lib*.so.$(READLINE_VER)
	touch $@
$(eval $(call package,readline,$(READLINE_VER).6,r0,GNU's line editor library,GPL-3.0-or-later,https://tiswww.case.edu/php/chet/readline/rltop.html))

CLEAN += $(B)/readline-$(READLINE_VER) $(B)/readline-build $(B)/readline-root
