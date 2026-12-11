# GNU bc, by the SHA-256 of the release whose signature checked good, Ken
# Pizzini's key 325B54E4653F935A25CF32BDA186278D426A38E9 (GNU's keyring)
BC_VER := 1.08.2
BC_URL := https://ftp.gnu.org/gnu/bc/bc-$(BC_VER).tar.gz
BC_SHA := ae470fec429775653e042015edc928d07c8c3b2fc59765172a330d3d87785f86

$(eval $(call tarball,bc,BC,tar.gz))

# GNU bc and dc as upstream builds them, into build/bc-root. The release's
# own libmath.h is used, which the build would otherwise make by running
# the bc it has just built, a program for the board; and its own info
# manuals, which it would make again with makeinfo (the package leaves
# them out)
$(B)/bc-root/usr/bin/bc: $(B)/dl/bc-$(BC_VER).tar.gz $(LIBC)
	rm -rf $(B)/bc-$(BC_VER) $(B)/bc-build $(B)/bc-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/bc-build
	cd $(B)/bc-build && $(B)/bc-$(BC_VER)/configure --host=riscv64-linux-musl --prefix=/usr \
		CC="$(UCCL)" CFLAGS=-O2 AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) \
		> $(B)/bc-configure.log
	$(MAKE) -C $(B)/bc-build -j$(JOBS) MAKEINFO=true >/dev/null
	$(MAKE) -C $(B)/bc-build install DESTDIR=$(B)/bc-root MAKEINFO=true >/dev/null

# bc as it installs, but for its info manuals, which the system has no
# reader for. It takes over sbase's bc and dc
$(P)/bc.stamp: $(B)/bc-root/usr/bin/bc
	rm -rf $(P)/bc
	mkdir -p $(P)/bc
	cp -R $(B)/bc-root/. $(P)/bc/
	rm -r $(P)/bc/usr/share/info
	llvm-strip$(LLVM_SUFFIX) $(P)/bc/usr/bin/bc $(P)/bc/usr/bin/dc
	touch $@
$(eval $(call package,bc,$(BC_VER),r0,GNU's calculators bc and dc,GPL-3.0-or-later,https://www.gnu.org/software/bc/,,\
	-I replaces:sbase))

CLEAN += $(B)/bc-$(BC_VER) $(B)/bc-build $(B)/bc-root $(B)/bc-configure.log
