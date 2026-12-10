# tcc, by its commit; its version its VERSION's (0.9.28rc as 0.9.28_rc)
# and the commit's date
TINYCC_URL    := https://github.com/TinyCC/tinycc.git
TINYCC_COMMIT := 79ba990875c3c316f8cd06672896063e38f40887
TINYCC_PKGVER := 0.9.28_rc_git20261128

$(eval $(call clone,tinycc-src,$(TINYCC_URL),$(TINYCC_COMMIT)))

# tcc, the Tiny C Compiler, built twice from its clone (build/tinycc-src),
# each in a copy of it. tcc's Makefile compiles its runtime
# library (lib/) with the tcc it has just built, which here runs only on the
# board, so build/tinycc-host makes a RISC-V tcc that runs on this machine
# for that; c2str, which turns tcc's predefined macros into C at build time,
# is built for this machine for the same reason. On the board, tcc looks for
# headers in its own directory and /usr/include (musl-dev's), libraries in
# /usr/lib, and links with musl's dynamic linker
$(B)/tinycc-host/riscv64-tcc: $(B)/tinycc-src/.cloned
	rm -rf $(B)/tinycc-host
	git clone -q -n $(B)/tinycc-src $(B)/tinycc-host
	git -C $(B)/tinycc-host checkout -q $(TINYCC_COMMIT)
	cd $(B)/tinycc-host && ./configure >/dev/null
	$(MAKE) -C $(B)/tinycc-host riscv64-tcc >/dev/null

$(B)/tinycc-root/usr/bin/tcc: $(B)/tinycc-src/.cloned $(B)/tinycc-host/riscv64-tcc $(LIBC)
	rm -rf $(B)/tinycc $(B)/tinycc-root
	git clone -q -n $(B)/tinycc-src $(B)/tinycc
	git -C $(B)/tinycc checkout -q $(TINYCC_COMMIT)
	cd $(B)/tinycc && ./configure --prefix=/usr --cpu=riscv64 --cc="$(UCCL)" \
		--ar=llvm-ar$(LLVM_SUFFIX) --config-musl --sysincludepaths="{B}/include:/usr/include" \
		--libpaths="{B}:/usr/lib" --crtprefix=/usr/lib --elfinterp=/lib/ld-musl-riscv64.so.1 >/dev/null
	$(MAKE) -C $(B)/tinycc c2str.exe CC=cc >/dev/null
	$(MAKE) -C $(B)/tinycc -j$(JOBS) \
		XTCC="$(B)/tinycc-host/riscv64-tcc -nostdinc -I$(B)/tinycc/include -I$(MR)/usr/include" \
		XAR="$(B)/tinycc-host/riscv64-tcc -ar" >/dev/null
	$(MAKE) -C $(B)/tinycc install DESTDIR=$(B)/tinycc-root >/dev/null

# tcc: the compiler, its runtime library and headers, and its manual page
$(P)/tcc.stamp: $(B)/tinycc-root/usr/bin/tcc
	rm -rf $(P)/tcc
	mkdir -p $(P)/tcc/usr/bin $(P)/tcc/usr/lib $(P)/tcc/usr/share/man/man1
	cp $< $(P)/tcc/usr/bin/
	cp -R $(B)/tinycc-root/usr/lib/tcc $(P)/tcc/usr/lib/
	cp $(B)/tinycc-root/usr/share/man/man1/tcc.1 $(P)/tcc/usr/share/man/man1/
	llvm-strip$(LLVM_SUFFIX) $(P)/tcc/usr/bin/tcc
	touch $@
$(eval $(call package,tcc,$(TINYCC_PKGVER),r0,The Tiny C Compiler,LGPL-2.1-or-later,https://repo.or.cz/tinycc.git,musl-dev))

CLEAN += $(B)/tinycc $(B)/tinycc-host $(B)/tinycc-root
