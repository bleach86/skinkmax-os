# Debian's hostname, by the SHA-256 in its source package's .dsc, whose
# signature checked good, Michael Meskes's key
# 67FD91595188EAC46C10E8ED35D857C0BBCB3B25 (a subkey of
# BBBC58B45994CF9CCC56BCDADF23DA3396978EB3, from keyserver.ubuntu.com)
HOSTNAME_VER := 3.25
HOSTNAME_URL := https://deb.debian.org/debian/pool/main/h/hostname/hostname_$(HOSTNAME_VER).tar.xz
HOSTNAME_SHA := 5bb5d1be011158090157c9e7587ae5606c262a5020ecdc5caac6686b9910592e

$(eval $(call tarball,hostname,HOSTNAME,tar.xz))

# hostname, and dnsdomainname, domainname, nisdomainname and ypdomainname
# (links to it), as its Makefile builds them, into build/hostname-root.
# dinit's early-hostname and skinkmax-config set the system's name with it
$(B)/hostname-root/usr/bin/hostname: $(B)/dl/hostname-$(HOSTNAME_VER).tar.xz $(LIBC)
	rm -rf $(B)/hostname $(B)/hostname-root
	tar -C $(B) -xf $<
	$(MAKE) -C $(B)/hostname CC="$(UCCL)" CFLAGS="-O2 -Wall -D_GNU_SOURCE" >/dev/null
	$(MAKE) -C $(B)/hostname install DESTDIR=$(B)/hostname-root >/dev/null

# It takes over sbase's hostname
$(P)/hostname.stamp: $(B)/hostname-root/usr/bin/hostname
	rm -rf $(P)/hostname
	mkdir -p $(P)/hostname
	cp -R $(B)/hostname-root/. $(P)/hostname/
	llvm-strip$(LLVM_SUFFIX) $(P)/hostname/usr/bin/hostname
	touch $@
$(eval $(call package,hostname,$(HOSTNAME_VER),r0,The system's host name,GPL-2.0-or-later,\
	https://salsa.debian.org/meskes/hostname,,-I replaces:sbase))

CLEAN += $(B)/hostname $(B)/hostname-root
