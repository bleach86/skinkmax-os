# mawk, Thomas Dickey's, by the SHA-256 of the release whose signature
# checked good, his key 19882D92DDA4C400C22C0D56CC2AF4472167BE03
MAWK_VER := 1.3.4-20260302
MAWK_URL := https://invisible-island.net/archives/mawk/mawk-$(MAWK_VER).tgz
MAWK_SHA := e2c08a77d0a84a01f9be454d1ca3872d4f103f9ada683d075198b0c6e965633d

$(eval $(call tarball,mawk,MAWK,tgz))

# mawk, as upstream builds it, in its own tree, into build/mawk-root. Its
# makebits and makescan, which write two of its sources, are built for
# this machine (BUILD_CC), its own default, cc
$(B)/mawk-root/usr/bin/mawk: $(B)/dl/mawk-$(MAWK_VER).tgz $(LIBC)
	rm -rf $(B)/mawk-$(MAWK_VER) $(B)/mawk-root
	tar -C $(B) -xf $<
	cd $(B)/mawk-$(MAWK_VER) && ./configure --host=riscv64-linux-musl --prefix=/usr \
		CC="$(UCCL)" CFLAGS=-O2 > $(B)/mawk-configure.log
	$(MAKE) -C $(B)/mawk-$(MAWK_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/mawk-$(MAWK_VER) install DESTDIR=$(B)/mawk-root >/dev/null

# mawk as it installs, with awk, the name POSIX gives it, a link to it, as
# Debian's alternatives make it, and its manual page awk's as well
$(P)/mawk.stamp: $(B)/mawk-root/usr/bin/mawk
	rm -rf $(P)/mawk
	mkdir -p $(P)/mawk
	cp -R $(B)/mawk-root/. $(P)/mawk/
	llvm-strip$(LLVM_SUFFIX) $(P)/mawk/usr/bin/mawk
	ln -s mawk $(P)/mawk/usr/bin/awk
	ln -s mawk.1 $(P)/mawk/usr/share/man/man1/awk.1
	touch $@
$(eval $(call package,mawk,$(subst -,.,$(MAWK_VER)),r0,An AWK interpreter (awk),GPL-2.0-only,\
	https://invisible-island.net/mawk/))

CLEAN += $(B)/mawk-$(MAWK_VER) $(B)/mawk-root $(B)/mawk-configure.log
