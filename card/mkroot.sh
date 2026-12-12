#!/bin/sh
# The card's root filesystem and image, run by the Makefile in a user
# namespace of its own (unshare --map-root-user --map-auto): root in it,
# with the builder's subordinate IDs, so files take their real owners and
# chroot works, and with its own mounts, gone when it ends.
#
#   mkroot.sh BUILD CARD APK SKINKMAX_REPO MIRROR
#
# APK, Chimera's apk (the command, split at spaces), installs the system
# set (world) for riscv64 from Chimera's repositories (MIRROR) and ours
# (SKINKMAX_REPO, a folder or URL holding main and user; main as
# @skinkmax), every package's scripts and triggers run: the riscv64
# programs through qemu-user, which binfmt_misc hands them to. Then the
# card's own files, as Chimera's installer or the admin would write them;
# the list of what's installed (BUILD/packages.txt); /boot's files out to
# BUILD/boot, for the FAT partition, which is /boot on the card; and the
# image, by tools/mkcard.sh.
set -eu
# chroot, mke2fs, sfdisk and mkfs.fat are in sbin on Debian
PATH=$PATH:/usr/sbin:/sbin
B=$1 CARD=$2 APK=$3 REPO=$4 MIRROR=$5
R=$B/root

# The last build's root, whose files only this namespace can remove
rm -rf -- "${B:?}/root" "${B:?}/boot" "${B:?}/card.img" "${B:?}/packages.txt"
mkdir -p "$B/cache" "$R/usr/lib" "$R/usr/bin" "$R/dev" "$R/proc"
# /usr merged, as base-files has it, before it's installed
ln -s usr/lib "$R/lib"
ln -s usr/bin "$R/bin"
ln -s usr/bin "$R/sbin"
ln -s bin "$R/usr/sbin"

# The scripts' /dev (the host's few character devices they use) and /proc
mount -t tmpfs -o mode=755 dev "$R/dev"
for d in null zero full random urandom tty; do
	: > "$R/dev/$d"
	mount --bind "/dev/$d" "$R/dev/$d"
done
mount -t proc proc "$R/proc"

cat > "$B/repositories" <<EOF
$MIRROR/main
$MIRROR/user
@skinkmax $REPO/main
$REPO/user
EOF
A="$APK --root $R --arch riscv64 --keys-dir $CARD/keys --repositories-file $B/repositories --cache-dir $B/cache"
# musl-mallocng, the system's allocator, needs musl-safety-override, our
# own empty package of that name, listed in world
# shellcheck disable=SC2046
$A --initdb add $(cat "$CARD/world")

# The card's own files
cp "$CARD/fstab" "$R/etc/fstab"
echo skinkmax > "$R/etc/hostname"
# root without a password, as on Raspberry Pi OS: no login by one, at the
# console or over SSH ("*" matches none, and isn't a locked account, so a
# key of root's own still works); the first user, made by the first
# boot's setup (skinkmax-config --first-boot), is the administrator
chroot "$R" usermod -p '*' -s /bin/bash root
touch "$R/etc/skinkmax-first-boot"
# sshd on at boot: the link dinitctl enable makes
ln -s /usr/lib/dinit.d/sshd "$R/etc/dinit.d/boot.d/sshd"

$A info -v | sort > "$B/packages.txt"

umount "$R/proc"
umount -R "$R/dev"

mkdir "$B/boot"
mv "$R"/boot/* "$B/boot/"
"$CARD/../tools/mkcard.sh" "$B/card.img" 256 "$B/boot" 1024 "$R"
