# Skink Max's system on its card.
#
#   make            build/SKINKMAX.BIN: OpenSBI with the device tree and
#                   Linux, which the boot loader (../boot) loads from the
#                   card's FAT32 partition into the bottom of RAM
#   make card       build/card.img, a whole card to write with any imaging
#                   tool: SKINKMAX.BIN and the boot loader's picture,
#                   SKINKMAX.PIC, on FAT32 (256 MiB), and the root
#                   filesystem on ext4 (1 GiB), installed by apk from the
#                   repository's packages
#   make repo       build/repo, the package repository: riscv64/'s packages,
#                   the system's (skinkmax needs them all) and the rest, and
#                   its index, Packages.adb, signed with $(APK_KEY)
#   make apk-key    $(APK_KEY), the key that signs them, once
#   make publish    build/repo onto the repository's server ($(REPO_DEST))
#   make musl       build/musl, the C library for the card's programs, laid
#                   out as on the card (/usr/include, /usr/lib, the dynamic
#                   linker at /lib/ld-musl-riscv64.so.1) with the kernel's
#                   headers; build/clang-rt, compiler-rt's builtins where
#                   Clang looks for them. $(UCC) compiles against both, with
#                   $(ULDFLAGS) to link.
#   make clean      what each build.mk lists (CLEAN), but for the downloads
#                   and clones
#
# The pieces, each in its folder with its build.mk:
#   kernel/: OpenSBI v1.9 with our platform (../opensbi/skinkmax), which
#     starts the kernel 2M up and gives it the device tree (skinkmax.dts);
#     Linux, the long-term 6.18 release: allnoconfig plus kernel.config; its
#     root is the card's ext4 partition, through our driver for the card
#     (skinkmax_sd.c); our drivers for the mouse and pads (skinkmax_input.c),
#     the sound (skinkmax_sound.c), the OPL3 (skinkmax_opl3.c), the random
#     number generator (skinkmax_rng.c) and the framebuffer
#     (skinkmax_fb.c); the kernel's own for the clock and the keyboard, and
#     for the serial port, 8250_dw, with ppp_async over it, both made
#     faster (kernel/patches)
#   packages/: one folder for each package, its build.mk, patches and
#     files. The root filesystem is what apk installs from them: the
#     userland, on musl's /usr/lib/libc.so with the dynamic linker's name
#     for it, everything in /usr, with /bin, /sbin and /lib links to /usr's,
#     as Debian's and Fedora's are. dinit is /sbin/init, the service
#     manager, with its services in /usr/lib/dinit.d, as Chimera's are;
#     dash is /bin/sh, and bash the shell people log in to, as on Debian;
#     GNU's coreutils, sed, grep, findutils, tar, gzip, diffutils and the
#     rest have the commands, with mawk for awk, as on Debian, with
#     util-linux's, procps-ng's and psmisc's for the system (mount, ps,
#     killall...), and their manual pages; util-linux's agetty and
#     shadow's login on the console; utmps keeps who's logged in, and the
#     logins' history; sysklogd's syslogd keeps the system's log in
#     /var/log, and cronie's crond runs crontabs. Our files are
#     skinkmax-base's (packages/skinkmax-base/root): dinit's services for
#     the system as it starts, the console's login and the network, and
#     /etc. /sbin/bootlog puts the kernel's log and the DDR3 port's
#     counters in the bring-up log. pppd makes the network's link to the
#     MiSTer over the serial port, after /sbin/pppfresh has made sure the
#     MiSTer's end is a fresh one; /run is a tmpfs, with /var/run and
#     /var/lock in it. ncurses is the curses and terminfo library, with its
#     database and programs (clear, reset, tput...); dash edits its command
#     lines with libedit, on it. iputils (ping, tracepath, arping) and
#     iproute2 (ip, ss); OpenSSH's sshd. shadow's useradd and the other
#     tools for accounts and groups, and su; sudo, for the wheel group. Vim (vi too) and nano; less;
#     mandoc's man, with zlib, which it links. ALSA's library and
#     utilities, and sbiload. htop. tcc, the Tiny C Compiler, with
#     musl-dev, musl's headers and start-up files. apk-tools' apk, the
#     package manager, on OpenSSL's libraries.
#   toolchain/: musl, built out of its tree; its compiler runtime is LLVM's
#     compiler-rt builtins (no libgcc), built from the release matching
#     Debian 12's clang-19
#   host/: apk for this machine, which makes the packages and the index;
#     Lua, for apk's build; Meson's description of the board's compiler
#   mk/: the settings and macros the rest share
#
# Every download is pinned, by its SHA-256 or its commit, in the build.mk
# that uses it, with where its signature was checked.
#
# Everything builds with Clang and LLVM's tools, version 15 or later
# (LLVM_SUFFIX picks one, -19 by default as Debian 12 names them):
# riscv64-unknown-elf's linker can't link the kernel's vDSO or OpenSBI,
# which are position-independent. Also needs dtc and the usual kernel build
# tools (flex, bison, bc, cpio), CMake for compiler-rt and fastfetch, and
# autoconf and automake for dash, and libtool too for pppd; Meson for
# iputils and apk-tools, Ninja for those and fastfetch, and fakeroot for
# apk's packages and database. Lua, for apk's build, is built here from its
# release.

include mk/config.mk

all: $(B)/SKINKMAX.BIN

# What make clean removes: each build.mk adds its own. CLEAN_MAKE's are
# clones whose own make clean is run instead
CLEAN :=
CLEAN_MAKE :=

include mk/rules.mk host/build.mk kernel/build.mk toolchain/build.mk
include $(sort $(wildcard packages/*/build.mk))

# ---- The repository ----

# The index's list of packages, replaced only when it changes, so that a
# package taken out of packages/ rebuilds the index as well
$(B)/repo.list: FORCE
	@mkdir -p $(B)
	printf '%s\n' $(notdir $(PACKAGES)) > $@.new
	if cmp -s $@.new $@; then rm $@.new; else mv $@.new $@; fi

FORCE:

$(REPO)/Packages.adb: $(PACKAGES) $(APK_HOST) $(B)/repo.list
	$(APK_HOST) mkndx --allow-untrusted --output $@ --sign-key $(APK_KEY) $(PACKAGES)

repo: $(REPO)/Packages.adb

# The repository's home, which make publish copies build/repo to (rsync,
# over REPO_SSH): for now the test server, which serves it over HTTP on
# 8090, as the card's /etc/apk/repositories has it
REPO_DEST ?= claude@192.168.12.215:skinkmax-repo/
REPO_SSH  ?= ssh

publish: $(REPO)/Packages.adb
	rsync -a --delete -e "$(REPO_SSH)" $(B)/repo/ $(REPO_DEST)

# ---- The card ----

# The root filesystem: skinkmax, the system, installed by this machine's
# apk as root (fakeroot) from build/repo, checked against skinkmax-base's
# key, as the card's apk would install it, but for the packages' scripts,
# which are Skink Max's programs (mandoc's trigger makes its database at
# the card's first install); then the card's own files (CARD_FILES): its
# settings for apk and its accounts, /etc/shadow root's alone; and sshd
# enabled, as dinitctl enable sshd does, a link of the card's own, which
# an upgrade leaves as the admin has it.
# /boot's files (SKINKMAX.BIN and .PIC) go to build/boot, for the card's
# FAT32 partition, which is /boot on the card. /dev is devtmpfs, mounted by
# the kernel.
BASE_ROOT := packages/skinkmax-base/root
$(B)/root.stamp: $(REPO)/Packages.adb $(addprefix $(BASE_ROOT)/,$(CARD_FILES))
	rm -rf $(B)/root $(B)/boot
	fakeroot $(APK_HOST) --root $(B)/root --arch riscv64 --initdb \
		--keys-dir $(CURDIR)/$(BASE_ROOT)/etc/apk/keys --repository $(REPO)/Packages.adb --no-scripts \
		add skinkmax >/dev/null
	cd $(BASE_ROOT) && cp --parents $(CARD_FILES) $(B)/root/
	chmod 600 $(B)/root/etc/shadow
	ln -s /usr/lib/dinit.d/sshd $(B)/root/etc/dinit.d/boot.d/sshd
	mkdir -p $(B)/boot
	mv $(B)/root/boot/SKINKMAX.BIN $(B)/root/boot/SKINKMAX.PIC $(B)/boot/
	touch $@

card: $(B)/card.img

$(B)/card.img: $(B)/root.stamp ../tools/mkcard.sh
	../tools/mkcard.sh $@ 256 $(B)/boot 1024 $(B)/root

clean:
	rm -rf $(CLEAN) $(B)/pkg $(B)/repo $(B)/repo.list $(B)/root $(B)/root.stamp $(B)/card.img
	-for d in $(CLEAN_MAKE); do $(MAKE) -C $$d clean >/dev/null; done

.PHONY: all card clean musl repo apk-key publish FORCE
