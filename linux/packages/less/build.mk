# less, its recommended release, by the SHA-256 of the release whose
# signature checked good, Mark Nudelman's key the same from
# greenwoodsoftware.com and keyserver.ubuntu.com
LESS_VER     := 710
LESS_URL     := https://www.greenwoodsoftware.com/less/less-$(LESS_VER).tar.gz
LESS_SHA     := d1008fb78dcae1323ddab664bcb352a61f022b1b131bd8018548e021d975ec7a

$(eval $(call tarball,less,LESS,tar.gz))

# less, the pager (man's too), with musl's POSIX regex; into build/less-root
$(B)/less-root/usr/bin/less: $(B)/dl/less-$(LESS_VER).tar.gz $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/less-$(LESS_VER) $(B)/less-build $(B)/less-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/less-build
	cd $(B)/less-build && $(B)/less-$(LESS_VER)/configure --host=riscv64-linux-musl \
		--prefix=/usr --sysconfdir=/etc --with-regex=posix CC="$(UCCL)" CFLAGS=-O2 >/dev/null
	$(MAKE) -C $(B)/less-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/less-build install DESTDIR=$(B)/less-root >/dev/null

$(P)/less.stamp: $(B)/less-root/usr/bin/less
	rm -rf $(P)/less
	mkdir -p $(P)/less/usr
	cp -R $(B)/less-root/usr/bin $(B)/less-root/usr/libexec $(B)/less-root/usr/share $(P)/less/usr/
	llvm-strip$(LLVM_SUFFIX) $(P)/less/usr/bin/less $(P)/less/usr/libexec/lessecho
	touch $@
$(eval $(call package,less,$(LESS_VER),r0,The less pager,GPL-3.0-only OR BSD-2-Clause,https://www.greenwoodsoftware.com/less/))

CLEAN += $(B)/less-$(LESS_VER) $(B)/less-build $(B)/less-root
