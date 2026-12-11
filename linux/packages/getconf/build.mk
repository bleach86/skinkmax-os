# getconf, the system's configuration values, as Alpine has it for musl
# (its musl-utils): NetBSD's getconf.c, from Alpine's aports at a commit,
# by the SHA-256 of the file whose SHA-512 is the one in that commit's
# main/musl/APKBUILD
GETCONF_COMMIT := c253945633490c1a53c2b923861ee7ed52d19652
GETCONF_VER    := 0_git20261211
GETCONF_URL    := https://gitlab.alpinelinux.org/alpine/aports/-/raw/$(GETCONF_COMMIT)/main/musl/getconf.c
GETCONF_SHA    := d87d0cbb3690ae2c5d8cc218349fd8278b93855dd625deaf7ae50e320aad247c

$(eval $(call tarball,getconf,GETCONF,c))

# It takes over sbase's getconf
$(P)/getconf.stamp: $(B)/dl/getconf-$(GETCONF_VER).c $(LIBC)
	rm -rf $(P)/getconf
	mkdir -p $(P)/getconf/usr/bin
	$(UCC) -O2 -Wall $(ULDFLAGS) -s $< -o $(P)/getconf/usr/bin/getconf
	touch $@
$(eval $(call package,getconf,$(GETCONF_VER),r0,The system's configuration values,BSD-2-Clause,\
	https://gitlab.alpinelinux.org/alpine/aports/-/tree/master/main/musl,,-I replaces:sbase))
