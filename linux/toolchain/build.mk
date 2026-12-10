# The toolchain for the card's programs: compiler-rt's builtins and musl,
# the C library, in build/musl, the sysroot everything is built on.

# compiler-rt and LLVM's CMake modules, by the SHA-256 of the release files
# whose signatures (LLVM's release-keys.asc, Tobias Hieta's key) checked
# good
LLVM_VER := 19.1.7
LLVM_URL := https://github.com/llvm/llvm-project/releases/download/llvmorg-$(LLVM_VER)
SHA_compiler-rt := c12b6e764202c615c1a3af9a13d477846878757ae0e29e5f8979215a6958fffc
SHA_cmake       := 11c5a28f90053b0c43d0dec3d0ad579347fc277199c005206b963c19aae514e3
# compiler-rt's sources
LL := $(B)/llvm-$(LLVM_VER)

# musl, by its commit; its version its release's and the commit's date
MUSL_URL      := https://git.musl-libc.org/git/musl
MUSL_COMMIT   := 7813e9119eb5fe681b6750b8a033a0490bca0941
MUSL_PKGVER   := 1.2.6_git20261014
$(eval $(call clone,musl-src,$(MUSL_URL),$(MUSL_COMMIT)))
MUSL := $(B)/musl-src

# compiler-rt, and the CMake modules it shares with the rest of LLVM
$(B)/%-$(LLVM_VER).src.tar.xz:
	@mkdir -p $(B)
	curl -sSfL -o $@.part $(LLVM_URL)/$(@F)
	echo "$(SHA_$*)  $@.part" | sha256sum -c --quiet
	mv $@.part $@

$(LL)/compiler-rt/CMakeLists.txt: $(B)/compiler-rt-$(LLVM_VER).src.tar.xz $(B)/cmake-$(LLVM_VER).src.tar.xz
	rm -rf $(LL)
	mkdir -p $(LL)
	tar -C $(LL) -xf $(word 1,$^)
	tar -C $(LL) -xf $(word 2,$^)
	mv $(LL)/compiler-rt-$(LLVM_VER).src $(LL)/compiler-rt
	mv $(LL)/cmake-$(LLVM_VER).src $(LL)/cmake
	touch $@

# musl's configure tries the linker with CC alone, so lld goes in CC: without
# it every linker test fails, and libc.so is linked without --no-undefined
# and --dynamic-list
$(MB)/config.mak: $(MUSL)/.cloned
	rm -rf $(MB)
	mkdir -p $(MB)
	cd $(MB) && CC="clang$(LLVM_SUFFIX) $(TARGET) -fuse-ld=lld$(LLVM_SUFFIX)" \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) \
		LIBCC=$(RTB)/lib/linux/libclang_rt.builtins-riscv64.a \
		$(MUSL)/configure --target=riscv64 --prefix=/usr --syslibdir=/lib >/dev/null

# The headers first: compiler-rt's builtins need the C library's and the
# kernel's. The kernel's come from its source, whatever its .config says,
# so a change of kernel option doesn't make them again, and with them
# everything built on the C library; .config only comes first, as both
# use the kernel's build tree
$(MR)/usr/include/stdio.h: $(MB)/config.mak $(K)/Makefile | $(KO)/.config
	$(MAKE) -C $(MB) install-headers DESTDIR=$(MR) >/dev/null
	$(KMAKE) headers_install INSTALL_HDR_PATH=$(MR)/usr >/dev/null
	@# musl's install copies only headers newer than the sysroot's, which
	@# can leave stdio.h older than .config, and this made again every time
	touch $@

# Clang finds the builtins, crtbegin and crtend in its resource directory,
# whose headers stay its own
$(BUILTINS): $(LL)/compiler-rt/CMakeLists.txt $(MR)/usr/include/stdio.h
	cmake -S $(LL)/compiler-rt/lib/builtins -B $(RTB) -DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_SYSTEM_NAME=Linux -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY \
		-DCMAKE_C_COMPILER=clang$(LLVM_SUFFIX) -DCMAKE_ASM_COMPILER=clang$(LLVM_SUFFIX) \
		-DCMAKE_C_COMPILER_TARGET=$(TRIPLE) -DCMAKE_ASM_COMPILER_TARGET=$(TRIPLE) \
		-DCMAKE_C_FLAGS="$(TARGET) --sysroot=$(MR)" -DCMAKE_ASM_FLAGS="$(TARGET) --sysroot=$(MR)" \
		-DCMAKE_AR=$(shell command -v llvm-ar$(LLVM_SUFFIX)) \
		-DCMAKE_NM=$(shell command -v llvm-nm$(LLVM_SUFFIX)) \
		-DCMAKE_RANLIB=$(shell command -v llvm-ranlib$(LLVM_SUFFIX)) \
		-DCOMPILER_RT_DEFAULT_TARGET_ONLY=ON >/dev/null
	cmake --build $(RTB) -j$(JOBS) >/dev/null
	mkdir -p $(@D)
	ln -sfn $(shell clang$(LLVM_SUFFIX) -print-resource-dir)/include $(RES)/include
	cp $(RTB)/lib/linux/clang_rt.crtbegin-riscv64.o $(@D)/clang_rt.crtbegin.o
	cp $(RTB)/lib/linux/clang_rt.crtend-riscv64.o $(@D)/clang_rt.crtend.o
	cp $(RTB)/lib/linux/libclang_rt.builtins-riscv64.a $@

# Rebuilt when anything in musl's clone changes; musl's own make then
# redoes only what that touches
MUSL_SRC := $(shell find $(MUSL)/arch $(MUSL)/crt $(MUSL)/include $(MUSL)/ldso $(MUSL)/src \
	$(MUSL)/Makefile $(MUSL)/dynamic.list -type f 2>/dev/null)

$(LIBC): $(BUILTINS) $(MUSL_SRC)
	$(MAKE) -C $(MB) -j$(JOBS) >/dev/null
	$(MAKE) -C $(MB) install-headers install-libs DESTDIR=$(MR) >/dev/null
	touch $@

musl: $(LIBC)

CLEAN += $(RTB) $(RES) $(MB) $(MR)
