# GNU ed, by the SHA-256 of the release whose signature checked good,
# Antonio Diaz Diaz's key 25B62C9821501AA0 (GNU's keyring). Its releases are
# .tar.lz alone, unpacked by this machine's lzip (host/build.mk)
ED_VER := 1.22.6
ED_URL := https://ftp.gnu.org/gnu/ed/ed-$(ED_VER).tar.lz
ED_SHA := 3f33b22135219c39c3c695f7b7171c2567d3e2a17c798c0a90607320cbb268f2

$(eval $(call tarball,ed,ED,tar.lz))

# GNU ed and red as upstream builds them (its own configure, which takes
# the compiler as it's given), into build/ed-root
$(B)/ed-root/usr/bin/ed: $(B)/dl/ed-$(ED_VER).tar.lz $(HOST_LZIP) $(LIBC)
	rm -rf $(B)/ed-$(ED_VER) $(B)/ed-root
	$(HOST_LZIP) -dc $< | tar -C $(B) -xf -
	cd $(B)/ed-$(ED_VER) && ./configure --prefix=/usr CC="$(UCCL)" CFLAGS=-O2 >/dev/null
	$(MAKE) -C $(B)/ed-$(ED_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/ed-$(ED_VER) install DESTDIR=$(B)/ed-root >/dev/null

# ed as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's ed
$(P)/ed.stamp: $(B)/ed-root/usr/bin/ed
	rm -rf $(P)/ed
	mkdir -p $(P)/ed
	cp -R $(B)/ed-root/. $(P)/ed/
	rm -r $(P)/ed/usr/share/info
	llvm-strip$(LLVM_SUFFIX) $(P)/ed/usr/bin/ed
	touch $@
$(eval $(call package,ed,$(ED_VER),r0,GNU's line editor,GPL-2.0-or-later,https://www.gnu.org/software/ed/,,\
	-I replaces:sbase))

CLEAN += $(B)/ed-$(ED_VER) $(B)/ed-root
