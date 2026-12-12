#!/bin/sh
# Publishes Skink Max's packages, skinkmax-cports's, in the GitHub Pages
# repository that serves them (base-skinkmax's 21-repo-skinkmax.list has
# its address):
#
#   tools/publish.sh [CPORTS [PAGES]]
#
#   CPORTS  skinkmax-cports (~/projects/skinkmax-cports): its packages'
#           older revisions are pruned and their indexes made again
#           (cbuild prune-obsolete, index), in its cbuild root
#           (CHIMERA_ROOT, ~/chimera-build), signed with its key
#   PAGES   the Pages repository's checkout (~/projects/skinkmax-packages):
#           main/riscv64 and user/riscv64 made the same as CPORTS's
#           packages/main/riscv64 and packages/user/riscv64, the packages
#           and their signed index, Packages.adb, but no debug packages;
#           and committed there, if anything changed
#
# Pushing PAGES puts them on the web.
set -e
CPORTS=${1:-$HOME/projects/skinkmax-cports}
PAGES=${2:-$HOME/projects/skinkmax-packages}
CHIMERA_ROOT=${CHIMERA_ROOT:-$HOME/chimera-build}
KEY=$(sed -n 's/^key *= *//p' "$CPORTS/etc/config.ini")

# cbuild, in its root, as the builder; the signing key's folder read-only
cbuild() {
	bwrap --bind "$CHIMERA_ROOT" / --proc /proc --dev /dev --tmpfs /tmp \
		--bind "$CPORTS" "$CPORTS" --ro-bind "${KEY%/*}" "${KEY%/*}" \
		--setenv HOME "$HOME" --setenv PATH /usr/bin --setenv LANG C.UTF-8 \
		--chdir "$CPORTS" ./cbuild -a riscv64 "$@"
}
cbuild prune-obsolete
cbuild index

for r in main user; do
	mkdir -p "$PAGES/$r/riscv64"
	rsync -a --delete --include='*.apk' --include=Packages.adb \
		--exclude='*' "$CPORTS/packages/$r/riscv64/" "$PAGES/$r/riscv64/"
done

cd "$PAGES"
git add -A main user
if git diff --cached --quiet; then
	echo "publish: nothing changed"
	exit 0
fi
# The packages added, by file name, as the message's body
{
	echo "Packages, $(date +%Y-%m-%d)"
	echo
	git diff --cached --no-renames --name-only --diff-filter=A -- '*.apk' |
		sed 's|.*/||; s|\.apk$||' | sort
} | git commit -q -F -
git log --oneline -1
