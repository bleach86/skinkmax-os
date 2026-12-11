# Debian's netbase, by the SHA-256 in its source package's .dsc, which is
# in Debian testing's Sources index (main/source/Sources.xz), whose
# InRelease checked good, Debian's archive keys
NETBASE_VER := 6.6
NETBASE_URL := https://deb.debian.org/debian/pool/main/n/netbase/netbase_$(NETBASE_VER).tar.xz
NETBASE_SHA := 31f7e8a37f3f07010e484f74bcbee503923b38d1a36c6a11326b804acc07224e

$(eval $(call tarball,netbase,NETBASE,tar.xz))

# The network's names: /etc/services, protocols, rpc and ethertypes, which
# the C library's getservbyname, getprotobyname and the rest read
$(P)/netbase.stamp: $(B)/dl/netbase-$(NETBASE_VER).tar.xz
	rm -rf $(B)/netbase $(P)/netbase
	mkdir -p $(B)/netbase $(P)/netbase/etc
	tar -C $(B)/netbase -xf $<
	cp $(addprefix $(B)/netbase/work/etc/,services protocols rpc ethertypes) $(P)/netbase/etc/
	touch $@
$(eval $(call package,netbase,$(NETBASE_VER),r0,The network's service and protocol names,GPL-2.0-only,\
	https://salsa.debian.org/md/netbase))

CLEAN += $(B)/netbase
