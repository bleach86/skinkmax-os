# The time zone database, its code and its data, by the SHA-256s of the
# releases whose signatures checked good, Paul Eggert's key
# 7E3792A9D8ACF7D633BC1588ED97E90E62AA7E34 (from keys.openpgp.org and
# GNU's keyring; keyserver.ubuntu.com's copy is from before he extended it)
TZ_VER      := 2026f
TZCODE_VER  := $(TZ_VER)
TZCODE_URL  := https://data.iana.org/time-zones/releases/tzcode$(TZ_VER).tar.gz
TZCODE_SHA  := 5a18da01393679ef2559214dc687563f7f3d05691f6f58b7fbc0166f3e796cd6
TZDATA_VER  := $(TZ_VER)
TZDATA_URL  := https://data.iana.org/time-zones/releases/tzdata$(TZ_VER).tar.gz
TZDATA_SHA  := 01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d

$(eval $(call tarball,tzcode,TZCODE,tar.gz))
$(eval $(call tarball,tzdata,TZDATA,tar.gz))

# The database as upstream installs it, into build/tzdata-root: the zones
# made by zic for this machine (build/tz-host, from the same code), zdump
# and zic built for the card. The zone in use is /etc/localtime, which the
# system's owner links to one of /usr/share/zoneinfo's; the install's own
# (Factory) is left out, as is tzselect, which needs awk, and libtz.a and
# its manual pages, which are for building
TZ_SRC := $(B)/tz-$(TZ_VER)
$(B)/tzdata-root/usr/share/zoneinfo/UTC: $(B)/dl/tzcode-$(TZ_VER).tar.gz $(B)/dl/tzdata-$(TZ_VER).tar.gz $(LIBC)
	rm -rf $(TZ_SRC) $(B)/tz-host $(B)/tzdata-root
	mkdir -p $(TZ_SRC) $(B)/tz-host
	for t in $^; do case $$t in *.tar.gz) tar -C $(TZ_SRC) -xf $$t && \
		tar -C $(B)/tz-host -xf $$t || exit 1;; esac; done
	$(MAKE) -C $(B)/tz-host zic >/dev/null
	$(MAKE) -C $(TZ_SRC) CC="$(UCCL)" AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) \
		zic=$(B)/tz-host/zic install DESTDIR=$(B)/tzdata-root >/dev/null
	cd $(B)/tzdata-root && rm -rf etc usr/bin/tzselect usr/lib usr/share/man/man3 \
		usr/share/man/man8/tzselect.8

$(P)/tzdata.stamp: $(B)/tzdata-root/usr/share/zoneinfo/UTC
	rm -rf $(P)/tzdata
	mkdir -p $(P)/tzdata
	cp -R $(B)/tzdata-root/. $(P)/tzdata/
	llvm-strip$(LLVM_SUFFIX) $(P)/tzdata/usr/bin/zdump $(P)/tzdata/usr/sbin/zic
	touch $@
$(eval $(call package,tzdata,$(TZ_VER),r0,The time zone database,Public domain,https://www.iana.org/time-zones))

CLEAN += $(TZ_SRC) $(B)/tz-host $(B)/tzdata-root
