# Programs for this machine, for the build: apk, which makes the packages
# and the repository's index, Lua for apk's build, lzip for GNU ed's
# release, and Meson's description of the board's compiler.

# apk-tools, Alpine's package manager, its SHA-512 the one in Alpine's
# APKBUILD for it; also the card's apk (packages/apk-tools)
APK_VER     := 3.0.11
APK_URL     := https://gitlab.alpinelinux.org/alpine/apk-tools/-/archive/v$(APK_VER)/apk-tools-v$(APK_VER).tar.gz
APK_SHA     := 6098fed5888a392bf5337a728a78ce1707a28cf9ec2650f078e29f21e9bc926f

# Lua, by the SHA-256 on lua.org's download page; also the card's Lua
# (packages/lua)
LUA_VER     := 5.5.1
LUA_URL     := https://www.lua.org/ftp/lua-$(LUA_VER).tar.gz
LUA_SHA     := 1c4b4068d67061f2a2231ad2b5422e77acea1487ea9890f6320af614f4373dce

# lzip, by the SHA-256 of the release whose signature checked good, Antonio
# Diaz Diaz's key 25B62C9821501AA0 (GNU's keyring)
LZIP_VER    := 1.26
LZIP_URL    := https://download.savannah.gnu.org/releases/lzip/lzip-$(LZIP_VER).tar.gz
LZIP_SHA    := 641cf30961525cbe3b340cc883436c8854e9f5032f459f444de4782b621e6572

$(eval $(call tarball,apk-tools,APK,tar.gz))
$(eval $(call tarball,lua,LUA,tar.gz))
$(eval $(call tarball,lzip,LZIP,tar.gz))

# Meson's description of the board's compiler, for iputils and apk-tools;
# pkg-config kept to the sysroot. Replaced only when it changes, so that
# an edit elsewhere in this Makefile doesn't rebuild both packages under
# the versions they already have
$(B)/meson-cross.ini: host/build.mk
	@mkdir -p $(B)
	printf '%s\n' "[binaries]" \
		"c = ['clang$(LLVM_SUFFIX)', '--target=$(TRIPLE)', '-march=rv64imafdc_zicsr_zifencei', '-mabi=lp64d', '--sysroot=$(MR)', '-resource-dir=$(RES)', '-include', 'stdc-predef.h']" \
		"ar = 'llvm-ar$(LLVM_SUFFIX)'" "strip = 'llvm-strip$(LLVM_SUFFIX)'" \
		"pkg-config = 'pkg-config'" "" \
		"[properties]" "sys_root = '$(MR)'" "pkg_config_libdir = '$(MR)/usr/lib/pkgconfig'" "" \
		"[built-in options]" "c_args = ['-O2']" \
		"c_link_args = ['-rtlib=compiler-rt', '-unwindlib=none', '-fuse-ld=lld$(LLVM_SUFFIX)']" "" \
		"[host_machine]" "system = 'linux'" "cpu_family = 'riscv64'" "cpu = 'riscv64'" \
		"endian = 'little'" > $@.new
	if cmp -s $@.new $@; then rm $@.new; else mv $@.new $@; fi

# apk-tools, Alpine's package manager, built twice from the one tree: apk
# for the card, into build/apk-root, and apk for this machine, which makes
# the packages and the repository's index (build/apk-host/src/apk). Its
# library linked in; its help built in, made from its manual pages by its
# Lua script, run by this machine's Lua (below); no zstd, manual pages
# (they need scdoc), Lua or Python bindings, or tests
APK_SRC  := $(B)/apk-tools-v$(APK_VER)
HOST_LUA := $(B)/lua-host/src/lua
APK_OPTS := --buildtype=plain -Ddefault_library=static -Dzstd=disabled -Ddocs=disabled \
	-Dhelp=enabled -Dlua_bin=$(HOST_LUA) -Dlua=disabled -Dpython=disabled -Dtests=disabled
APK_HOST := $(B)/apk-host/src/apk

# Lua for this machine, just the interpreter, for apk's build
$(HOST_LUA): $(B)/dl/lua-$(LUA_VER).tar.gz
	rm -rf $(B)/lua-host
	mkdir -p $(B)/lua-host
	tar -C $(B)/lua-host --strip-components=1 -xf $<
	$(MAKE) -C $(B)/lua-host posix >/dev/null

# lzip for this machine, for GNU ed, whose releases are .tar.lz alone
HOST_LZIP := $(B)/lzip-host/lzip
$(HOST_LZIP): $(B)/dl/lzip-$(LZIP_VER).tar.gz
	rm -rf $(B)/lzip-host
	mkdir -p $(B)/lzip-host
	tar -C $(B)/lzip-host --strip-components=1 -xf $<
	cd $(B)/lzip-host && ./configure >/dev/null
	$(MAKE) -C $(B)/lzip-host >/dev/null

$(APK_SRC)/meson.build: $(B)/dl/apk-tools-$(APK_VER).tar.gz
	rm -rf $(APK_SRC)
	tar -C $(B) -xf $<
	touch $@

$(APK_HOST): $(APK_SRC)/meson.build $(HOST_LUA)
	rm -rf $(B)/apk-host
	meson setup $(B)/apk-host $(APK_SRC) $(APK_OPTS) >/dev/null
	ninja -C $(B)/apk-host src/apk >/dev/null

CLEAN += $(B)/meson-cross.ini $(APK_SRC) $(B)/apk-host $(B)/lua-host $(B)/lzip-host
