# Skink Max's card, built on this computer from packages: Chimera Linux's
# and ours (skinkmax-cports), without root or the board.
#
#   make         build/card.img, a whole card to write with any imaging
#                tool: SKINKMAX.BIN and the boot loader's picture,
#                SKINKMAX.PIC, on FAT32 (256 MiB), and the root filesystem
#                on ext4 (1 GiB), installed by apk with every package's
#                scripts run (mkroot.sh)
#   make clean   build/, but for its cache of Chimera's packages
#
# The system set is world, a package a line; keys/ are the repositories'
# keys (Chimera's riscv64 ones, as chimera-repo-main installs them, and
# ours); fstab is the card's.
#
# Needs: qemu-user-static, whose binfmt_misc entry runs the packages'
# riscv64 programs; uidmap (newuidmap), and a subordinate ID range for the
# builder in /etc/subuid and /etc/subgid; mtools, dosfstools, fdisk and
# e2fsprogs for the image; Chimera's apk (APK): by default the cbuild
# root's (CHIMERA_ROOT), or Chimera's static one; and Skink Max's packages
# (SKINKMAX_REPO): by default those skinkmax-cports built here (CPORTS),
# or the published ones, as CI builds it:
#
#   make APK=./apk-x86_64.static \
#        SKINKMAX_REPO=https://bleach86.github.io/skinkmax-packages

B             := $(CURDIR)/build
CHIMERA_ROOT  ?= $(HOME)/chimera-build
APK           ?= $(CHIMERA_ROOT)/usr/lib/ld-musl-x86_64.so.1 --library-path $(CHIMERA_ROOT)/usr/lib $(CHIMERA_ROOT)/usr/bin/apk
CPORTS        ?= $(HOME)/projects/skinkmax-cports
SKINKMAX_REPO ?= $(CPORTS)/packages
MIRROR        ?= https://repo.chimera-linux.org/current

# The packages change outside this folder, so the card is made each time
all: $(B)/card.img

$(B)/card.img: FORCE
	mkdir -p $(B)
	unshare --map-root-user --map-auto --mount --pid --fork \
		sh $(CURDIR)/mkroot.sh $(B) $(CURDIR) "$(APK)" $(SKINKMAX_REPO) $(MIRROR)

# The root's files belong to the builder's subordinate IDs, so only the
# namespace can remove them
clean:
	unshare --map-root-user --map-auto rm -rf $(B)/root $(B)/boot $(B)/card.img $(B)/repositories $(B)/packages.txt

FORCE:

.PHONY: all clean FORCE
