# musl-dev: musl's headers, the C start-up files, libc.a for static links,
# and the empty libm.a, libpthread.a and the rest, whose functions are in
# libc, so -lm and the like work: for compiling on the board (tcc), as
# Alpine's musl-dev
MUSL_DEV_LIBS := crt1.o crti.o crtn.o Scrt1.o rcrt1.o libc.a \
	libcrypt.a libdl.a libm.a libpthread.a libresolv.a librt.a libutil.a libxnet.a
$(P)/musl-dev.stamp: $(LIBC)
	rm -rf $(P)/musl-dev
	mkdir -p $(P)/musl-dev/usr/lib
	$(MAKE) -C $(MB) install-headers DESTDIR=$(P)/musl-dev >/dev/null
	cp $(addprefix $(MR)/usr/lib/,$(MUSL_DEV_LIBS)) $(P)/musl-dev/usr/lib/
	touch $@
$(eval $(call package,musl-dev,$(MUSL_PKGVER),r2,The C library's headers and start-up files,MIT,https://musl.libc.org,musl))
