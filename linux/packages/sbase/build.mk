# sbase, by its commit
SBASE_URL    := https://git.suckless.org/sbase
SBASE_COMMIT := c546c3a5724c81cee9a11d816a38ccdf17472129

$(eval $(call clone,sbase,$(SBASE_URL),$(SBASE_COMMIT)))

# sbase's patches, packages/sbase/patches, on a clean checkout of its commit
$(B)/sbase/.patched: $(B)/sbase/.cloned $(wildcard packages/sbase/patches/*.patch)
	git -C $(B)/sbase checkout -q -- .
	for p in $(sort $(wildcard packages/sbase/patches/*.patch)); do \
		git -C $(B)/sbase apply $(CURDIR)/$$p || exit 1; done
	touch $@

# sbase's scripts/make (its make, for OpenBSD's sake) is linked without
# LDFLAGS, so the linker's flags go in CC
$(B)/sbase/.built: $(B)/sbase/.patched $(LIBC)
	$(MAKE) -C $(B)/sbase -j$(JOBS) $(UMAKE) CC="$(UCC) $(ULDFLAGS) -Qunused-arguments" \
		CFLAGS=-O2 LDFLAGS=-s PREFIX=/usr >/dev/null
	touch $@

# sbase and ubase, with their manual pages. Where both have a command (dd,
# mknod...), sbase's is the one, and ncurses's clear is, over ubase's: the
# ubase package leaves those out, as the card had them before. sbase's
# install copies by its list, proto, made once with the paths of the time,
# so it's made again
$(P)/sbase.stamp: $(B)/sbase/.built
	rm -rf $(P)/sbase $(B)/sbase/proto
	$(MAKE) -C $(B)/sbase install DESTDIR=$(P)/sbase PREFIX=/usr >/dev/null
	touch $@
$(eval $(call package,sbase,0_git20260525,r0,suckless's Unix tools,MIT,https://git.suckless.org/sbase))

CLEAN += $(B)/sbase/.patched $(B)/sbase/.built
CLEAN_MAKE += $(B)/sbase
