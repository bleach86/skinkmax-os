# fastfetch, by the SHA-256 of the release whose SHA-512 is the one in
# Alpine's APKBUILD for it
FASTFETCH_VER := 2.72.0
FASTFETCH_URL := https://github.com/fastfetch-cli/fastfetch/archive/refs/tags/$(FASTFETCH_VER).tar.gz
FASTFETCH_SHA := 7d5964e7e91a2bc04725cf8fb7f4b0481d528e797dbf2ef60a095cc1b82123e7

$(eval $(call tarball,fastfetch,FASTFETCH,tar.gz))

# fastfetch, by CMake, on its own copy of yyjson, with none of the
# libraries it can use for graphics, desktops, image logos and the like
# (FF_OFF), which the board doesn't have; into build/fastfetch-root
FF_OFF := IMAGE_LOGO LUA LIBZFS ZLIB VULKAN WAYLAND XCB_RANDR XRANDR DRM VADRM VAX11 VDPAU \
	GIO DCONF EET DBUS SQLITE3 RPM EGL GLX OPENCL ELF
FF := $(B)/fastfetch-$(FASTFETCH_VER)
$(B)/fastfetch-root/usr/bin/fastfetch: $(B)/dl/fastfetch-$(FASTFETCH_VER).tar.gz $(LIBC)
	rm -rf $(FF) $(B)/fastfetch-build $(B)/fastfetch-root
	tar -C $(B) -xf $<
	cmake -S $(FF) -B $(B)/fastfetch-build -G Ninja -DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=riscv64 \
		-DCMAKE_C_COMPILER=clang$(LLVM_SUFFIX) -DCMAKE_C_COMPILER_TARGET=$(TRIPLE) \
		-DCMAKE_SYSROOT=$(MR) -DCMAKE_C_FLAGS="$(TARGET) -resource-dir=$(RES) -include stdc-predef.h" \
		-DCMAKE_EXE_LINKER_FLAGS="$(ULDFLAGS)" \
		-DCMAKE_AR=$(shell command -v llvm-ar$(LLVM_SUFFIX)) \
		-DCMAKE_RANLIB=$(shell command -v llvm-ranlib$(LLVM_SUFFIX)) \
		-DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_INSTALL_LIBDIR=lib \
		-DBUILD_FLASHFETCH=OFF -DSET_TWEAK=OFF -DIS_MUSL=ON -DENABLE_LTO=OFF \
		$(addprefix -DENABLE_,$(addsuffix =OFF,$(FF_OFF))) >/dev/null
	ninja -C $(B)/fastfetch-build >/dev/null
	DESTDIR=$(B)/fastfetch-root cmake --install $(B)/fastfetch-build >/dev/null

# fastfetch, stripped, with its manual page, bash completion, presets and
# licence (not fish's or zsh's completions); and Skink Max's settings for
# it, packages/fastfetch/config.jsonc, in /etc/xdg, where it looks after the user's
# own: packages/fastfetch/skinkmax.txt, the skink, for its logo
$(P)/fastfetch.stamp: $(B)/fastfetch-root/usr/bin/fastfetch packages/fastfetch/config.jsonc packages/fastfetch/skinkmax.txt
	rm -rf $(P)/fastfetch
	mkdir -p $(P)/fastfetch/etc/xdg/fastfetch
	cp -R $(B)/fastfetch-root/usr $(P)/fastfetch/
	rm -r $(P)/fastfetch/usr/share/fish $(P)/fastfetch/usr/share/zsh
	llvm-strip$(LLVM_SUFFIX) $(P)/fastfetch/usr/bin/fastfetch
	cp packages/fastfetch/config.jsonc $(P)/fastfetch/etc/xdg/fastfetch/
	mkdir -p $(P)/fastfetch/usr/share/fastfetch/logos
	cp packages/fastfetch/skinkmax.txt $(P)/fastfetch/usr/share/fastfetch/logos/
	touch $@
$(eval $(call package,fastfetch,$(FASTFETCH_VER),r1,A system information tool,MIT,https://github.com/fastfetch-cli/fastfetch))
