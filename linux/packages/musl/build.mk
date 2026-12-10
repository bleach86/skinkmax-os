# musl's version and build are toolchain/build.mk's
# musl: the C library and the dynamic linker, a link to it
$(P)/musl.stamp: $(LIBC)
	rm -rf $(P)/musl
	mkdir -p $(P)/musl/usr/lib
	cp $(LIBC) $(P)/musl/usr/lib/
	cp -P $(MR)/lib/ld-musl-riscv64.so.1 $(P)/musl/usr/lib/
	touch $@
$(eval $(call package,musl,$(MUSL_PKGVER),r0,The C library,MIT,https://musl.libc.org))
