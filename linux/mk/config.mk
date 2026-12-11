# Settings everything here shares: the tools, the build directory, and
# the compiler for programs on the card.

LLVM_SUFFIX ?= -19
JOBS  ?= $(shell nproc)

B   := $(abspath build)

# compiler-rt's build, and the resource directory Clang gets
RTB := $(B)/builtins
RES := $(B)/clang-rt
# musl's build, and its install: the sysroot for the card's programs
MB  := $(B)/musl-build
MR  := $(B)/musl

TRIPLE := riscv64-unknown-linux-musl
TARGET := --target=$(TRIPLE) -march=rv64imafdc_zicsr_zifencei -mabi=lp64d
BUILTINS := $(RES)/lib/$(TRIPLE)/libclang_rt.builtins.a
LIBC := $(MR)/usr/lib/libc.so
# The compiler for programs on the card, and what it links with. musl's
# stdc-predef.h (__STDC_ISO_10646__ and the others) goes in first, as GCC
# puts it in on Linux; Clang 19 doesn't for this target.
UCC := clang$(LLVM_SUFFIX) $(TARGET) --sysroot=$(MR) -resource-dir=$(RES) -include stdc-predef.h
ULDFLAGS := -rtlib=compiler-rt -unwindlib=none -fuse-ld=lld$(LLVM_SUFFIX)
UMAKE := CC="$(UCC)" AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX)
# For builds whose linking drops LDFLAGS, or flags it doesn't know (libtool)
UCCL := $(UCC) $(ULDFLAGS) -Qunused-arguments
# For programs in C++: LLVM's libc++ (packages/llvm-runtimes), and its
# unwinder, as libc++abi needs it
UCXX := clang++$(LLVM_SUFFIX) $(TARGET) --sysroot=$(MR) -resource-dir=$(RES) -include stdc-predef.h \
	-stdlib=libc++
UCXXL := $(UCXX) -rtlib=compiler-rt -unwindlib=libunwind -fuse-ld=lld$(LLVM_SUFFIX) -Qunused-arguments
