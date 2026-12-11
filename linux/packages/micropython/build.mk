# MicroPython, which has no signature, by the SHA-256 of the release that
# matches GitHub's digest for the asset and micropython.org's copy
MICROPYTHON_VER := 1.29.0
MICROPYTHON_URL := https://github.com/micropython/micropython/releases/download/v$(MICROPYTHON_VER)/micropython-$(MICROPYTHON_VER).tar.xz
MICROPYTHON_SHA := d925a7c664e79a2bdf3dfcb285ba5e2237041cc35a0bd4ee573b6c5711efeca0

$(eval $(call tarball,micropython,MICROPYTHON,tar.xz))

# MicroPython's Unix port, its standard variant as upstream builds it:
# its own line editor, mbedTLS, btree, threads, sockets, and ffi on the
# sysroot's libffi (found by pkg-config, kept to the sysroot); mip and ssl
# frozen in. mpy-cross, which freezes them, built for this machine first.
# Stripped by the build. With include/sys/cdefs.h, the BSD header btree's
# db.h includes, which musl doesn't have. The GC finds the registers'
# pointers by setjmp (MICROPY_GCREGS_SETJMP, upstream's fallback): its
# RISC-V code reads register variables, which Clang leaves undefined
# (and warns, which -Werror stops). Its version named (MICROPY_GIT_TAG),
# or its script takes git describe's of the repository build/ is in. Into
# build/micropython-root
MPY_SRC := $(B)/micropython-$(MICROPYTHON_VER)
$(B)/micropython-root/usr/bin/micropython: $(B)/dl/micropython-$(MICROPYTHON_VER).tar.xz $(MR)/usr/lib/libffi.so \
		packages/micropython/include/sys/cdefs.h
	rm -rf $(MPY_SRC) $(B)/micropython-root
	tar -C $(B) -xf $<
	MICROPY_GIT_TAG=v$(MICROPYTHON_VER) $(MAKE) -C $(MPY_SRC)/mpy-cross -j$(JOBS) >/dev/null
	MICROPY_GIT_TAG=v$(MICROPYTHON_VER) PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(MAKE) -C $(MPY_SRC)/ports/unix -j$(JOBS) CC="$(UCCL)" LD=ld.lld$(LLVM_SUFFIX) \
		AR=llvm-ar$(LLVM_SUFFIX) SIZE=llvm-size$(LLVM_SUFFIX) STRIP=llvm-strip$(LLVM_SUFFIX) \
		CFLAGS_EXTRA="-I$(abspath packages/micropython/include) -DMICROPY_GCREGS_SETJMP=1" >/dev/null
	install -D -m755 $(MPY_SRC)/ports/unix/build-standard/micropython $@

$(P)/micropython.stamp: $(B)/micropython-root/usr/bin/micropython
	rm -rf $(P)/micropython
	mkdir -p $(P)/micropython
	cp -R $(B)/micropython-root/. $(P)/micropython/
	touch $@
$(eval $(call package,micropython,$(MICROPYTHON_VER),r1,Python for small machines,MIT,https://micropython.org))

CLEAN += $(MPY_SRC) $(B)/micropython-root
