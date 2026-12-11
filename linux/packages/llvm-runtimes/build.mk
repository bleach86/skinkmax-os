# LLVM's C++ runtime, from the release toolchain/build.mk's compiler-rt is
# from, by the SHA-256s of the files whose signatures (LLVM's
# release-keys.asc, Tobias Hieta's key) checked good: libc++, libc++abi
# and libunwind, by the runtimes build, with LLVM's CMake modules, which
# it needs, from llvm's own source (none of the rest of it is used)
SHA_runtimes  := 404c54c2df45a307331eba1372917ec480addf3b77ca9943ed4d7ea445efb08f
SHA_libcxx    := b736109650ffc750dbdc506483347b3713ded9d0300f48432b820ad66b6a9052
SHA_libcxxabi := 4d25125109e3febe1393e9e30f93153333d82b48ce7bed637bd2daf52bf40172
SHA_libunwind := 10e650f436bc416674f01b5e01177405886f4d0f0b2568c6808044eacad52ea0
SHA_llvm      := 96f833c6ad99a3e8e1d9aca5f439b8fd2c7efdcf83b664e0af1c0712c5315910
LRT_PARTS := runtimes libcxx libcxxabi libunwind cmake
LRT := $(B)/llvm-runtimes-$(LLVM_VER)
LRT_ROOT := $(B)/llvm-runtimes-root

$(LRT)/runtimes/CMakeLists.txt: $(foreach c,$(LRT_PARTS) llvm,$(B)/$(c)-$(LLVM_VER).src.tar.xz)
	rm -rf $(LRT)
	mkdir -p $(LRT)
	for c in $(LRT_PARTS); do tar -C $(LRT) -xf $(B)/$$c-$(LLVM_VER).src.tar.xz && \
		mv $(LRT)/$$c-$(LLVM_VER).src $(LRT)/$$c || exit 1; done
	tar -C $(LRT) -xf $(B)/llvm-$(LLVM_VER).src.tar.xz llvm-$(LLVM_VER).src/cmake
	mv $(LRT)/llvm-$(LLVM_VER).src $(LRT)/llvm
	touch $@

# Shared only, with compiler-rt's builtins and LLVM's unwinder, not libgcc's,
# for musl, as Alpine's llvm-runtimes builds them. CMake's checks only
# compile, as there's no C++ library to link a test with until this one is
# built, so the two a link would have answered are given: musl has no
# __cxa_thread_atexit_impl (libc++abi has its own), and RISC-V's atomics are
# instructions, with no libatomic. Into the sysroot, for programs in C++
# (UCXX), and build/llvm-runtimes-root for the card
$(MR)/usr/lib/libc++.so: $(LRT)/runtimes/CMakeLists.txt $(LIBC)
	rm -rf $(B)/llvm-runtimes-build $(LRT_ROOT)
	cmake -S $(LRT)/runtimes -B $(B)/llvm-runtimes-build -G Ninja \
		-DLLVM_ENABLE_RUNTIMES="libunwind;libcxxabi;libcxx" -DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=riscv64 \
		-DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY \
		-DCMAKE_C_COMPILER=clang$(LLVM_SUFFIX) -DCMAKE_CXX_COMPILER=clang++$(LLVM_SUFFIX) \
		-DCMAKE_ASM_COMPILER=clang$(LLVM_SUFFIX) -DCMAKE_C_COMPILER_TARGET=$(TRIPLE) \
		-DCMAKE_CXX_COMPILER_TARGET=$(TRIPLE) -DCMAKE_ASM_COMPILER_TARGET=$(TRIPLE) \
		-DCMAKE_C_FLAGS="$(TARGET) --sysroot=$(MR) -resource-dir=$(RES)" \
		-DCMAKE_CXX_FLAGS="$(TARGET) --sysroot=$(MR) -resource-dir=$(RES)" \
		-DCMAKE_ASM_FLAGS="$(TARGET) --sysroot=$(MR) -resource-dir=$(RES)" \
		-DCMAKE_EXE_LINKER_FLAGS="$(ULDFLAGS)" -DCMAKE_SHARED_LINKER_FLAGS="$(ULDFLAGS)" \
		-DCMAKE_AR=$(shell command -v llvm-ar$(LLVM_SUFFIX)) \
		-DCMAKE_RANLIB=$(shell command -v llvm-ranlib$(LLVM_SUFFIX)) \
		-DLIBCXX_HAS_MUSL_LIBC=ON -DLIBCXX_USE_COMPILER_RT=ON -DLIBCXXABI_USE_COMPILER_RT=ON \
		-DLIBUNWIND_USE_COMPILER_RT=ON -DLIBCXXABI_USE_LLVM_UNWINDER=ON \
		-DLIBCXX_ENABLE_STATIC=OFF -DLIBCXXABI_ENABLE_STATIC=OFF -DLIBUNWIND_ENABLE_STATIC=OFF \
		-DLIBCXXABI_HAS_CXA_THREAD_ATEXIT_IMPL=OFF -DLIBCXX_HAS_ATOMIC_LIB=OFF \
		-DLIBCXX_INCLUDE_TESTS=OFF -DLIBCXX_INCLUDE_BENCHMARKS=OFF -DLIBCXXABI_INCLUDE_TESTS=OFF \
		-DLIBUNWIND_INCLUDE_TESTS=OFF -DLLVM_INCLUDE_TESTS=OFF -DLLVM_INCLUDE_DOCS=OFF >/dev/null
	cmake --build $(B)/llvm-runtimes-build -j$(JOBS) >/dev/null
	DESTDIR=$(LRT_ROOT) cmake --install $(B)/llvm-runtimes-build >/dev/null
	DESTDIR=$(MR) cmake --install $(B)/llvm-runtimes-build >/dev/null
	touch $@

# The libraries, as Alpine has them: libc++ with libc++abi, and libunwind
$(P)/libc++.stamp: $(MR)/usr/lib/libc++.so
	rm -rf $(P)/libc++
	mkdir -p $(P)/libc++/usr/lib
	cp -P $(LRT_ROOT)/usr/lib/libc++.so.1* $(LRT_ROOT)/usr/lib/libc++abi.so.1* $(P)/libc++/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/libc++/usr/lib/libc++.so.1.0 \
		$(P)/libc++/usr/lib/libc++abi.so.1.0
	touch $@
$(eval $(call package,libc++,$(LLVM_VER),r0,LLVM's C++ standard library,Apache-2.0 WITH LLVM-exception,\
	https://libcxx.llvm.org))

$(P)/llvm-libunwind.stamp: $(MR)/usr/lib/libc++.so
	rm -rf $(P)/llvm-libunwind
	mkdir -p $(P)/llvm-libunwind/usr/lib
	cp -P $(LRT_ROOT)/usr/lib/libunwind.so.1* $(P)/llvm-libunwind/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/llvm-libunwind/usr/lib/libunwind.so.1.0
	touch $@
$(eval $(call package,llvm-libunwind,$(LLVM_VER),r0,LLVM's unwinder,Apache-2.0 WITH LLVM-exception,\
	https://github.com/llvm/llvm-project/tree/main/libunwind))

CLEAN += $(LRT) $(B)/llvm-runtimes-build $(LRT_ROOT)
