# The macros the rest use: clone, tarball and package; the key that signs
# the packages, and where they go.

# The userland's: $(1) the directory in build, $(2) where from, $(3) the
# commit
define clone
$(B)/$(1)/.cloned:
	rm -rf $(B)/$(1)
	git clone -q $(2) $(B)/$(1)
	git -C $(B)/$(1) checkout -q $(3)
	touch $$@
endef

# A release tarball, checked by its SHA-256: $(1) the name, $(2) its
# variables' prefix (_VER, _URL, _SHA), $(3) the file's suffix
define tarball
$(B)/dl/$(1)-$$($(2)_VER).$(3):
	@mkdir -p $$(@D)
	curl -sSfL -o $$@.part $$($(2)_URL)
	echo "$$($(2)_SHA)  $$@.part" | sha256sum -c --quiet
	mv $$@.part $$@
endef

# The key packages and the index are signed with, kept out of the tree
# (make apk-key makes it, once); its public half goes in the card's
# /etc/apk/keys, so the card's apk trusts what it signs
APK_KEY ?= $(HOME)/keys/skinkmax-packages.rsa
APK_PUB := packages/skinkmax-base/root/etc/apk/keys/skinkmax-packages.rsa.pub

apk-key:
	@test ! -e $(APK_KEY) || { echo "$(APK_KEY) is there already" >&2; exit 1; }
	mkdir -p $(dir $(APK_KEY))
	(umask 077 && openssl genrsa -out $(APK_KEY) 4096)
	mkdir -p $(dir $(APK_PUB))
	openssl rsa -in $(APK_KEY) -pubout -out $(APK_PUB)

# The repository: build/repo, its packages and index in riscv64/, as apk
# looks for them
REPO := $(B)/repo/riscv64
PACKAGES :=

# A package from build/pkg/$(1), which build/pkg/$(1).stamp lays out as on
# the card: $(1) its name, $(2) its version, $(3) its release, $(4) what it
# is, $(5) its licence, $(6) where it's from, $(7) the packages it needs
# that its ELF files don't show, $(8) more for mkpkg (its scripts, apk/,
# and their triggers). What it provides and needs besides, its
# shared libraries and theirs, tools/pkgdeps.sh works out from its ELF
# files. Made as root (fakeroot), so its files are root's
PKGDEPS := ../tools/pkgdeps.sh
define package
$(REPO)/$(1)-$(2)-$(3).apk: $(B)/pkg/$(1).stamp $(APK_HOST) $(PKGDEPS)
	@mkdir -p $(REPO)
	READELF=llvm-readelf$(LLVM_SUFFIX) $(PKGDEPS) $(B)/pkg/$(1) $(2) > $(B)/pkg/$(1).deps
	fakeroot $(APK_HOST) mkpkg --files $(B)/pkg/$(1) --output $$@ --sign-key $(APK_KEY) \
		-I name:$(1) -I version:$(2)-$(3) -I arch:riscv64 -I "description:$(4)" \
		-I "license:$(5)" $(if $(6),-I url:$(6)) -I "provides:$$$$(sed -n 1p $(B)/pkg/$(1).deps)" \
		-I "depends:$$$$(sed -n 2p $(B)/pkg/$(1).deps) $(7)" $(8)
PACKAGES += $(REPO)/$(1)-$(2)-$(3).apk
endef

# The system is these packages, and the card's root filesystem is what apk
# installs from them (root.stamp). Each is laid out in build/pkg as it was
# copied onto the card before: programs stripped, manual pages with them.
# A release (-rN) goes up whenever a package's files change, or the board's
# apk upgrade won't see it.
P := $(B)/pkg
