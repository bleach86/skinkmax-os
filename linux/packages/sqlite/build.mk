# SQLite, which has no signature, by the SHA-256 of the release whose
# SHA3-256 is the one on sqlite.org's download page
SQLITE_VER := 3550000
SQLITE_URL := https://sqlite.org/2026/sqlite-autoconf-$(SQLITE_VER).tar.gz
SQLITE_SHA := 1d9c4569215c99f8e8e1c4a8aa405a89105de45bb1ce010a6bfba9dfa74049e8

$(eval $(call tarball,sqlite-autoconf,SQLITE,tar.gz))

# SQLite's library, which Python's sqlite3 uses; into the sysroot, and
# build/sqlite-root for the card. The package is the library, not the
# sqlite3 shell. Named libsqlite3.so.0, its soname of old (--soname=legacy),
# which its build no longer sets unless asked
$(MR)/usr/lib/libsqlite3.so: $(B)/dl/sqlite-autoconf-$(SQLITE_VER).tar.gz $(LIBC)
	rm -rf $(B)/sqlite-autoconf-$(SQLITE_VER) $(B)/sqlite-root
	tar -C $(B) -xf $<
	cd $(B)/sqlite-autoconf-$(SQLITE_VER) && ./configure --host=riscv64-linux-musl \
		--prefix=/usr --soname=legacy CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) >/dev/null
	$(MAKE) -C $(B)/sqlite-autoconf-$(SQLITE_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/sqlite-autoconf-$(SQLITE_VER) install DESTDIR=$(B)/sqlite-root >/dev/null
	$(MAKE) -C $(B)/sqlite-autoconf-$(SQLITE_VER) install DESTDIR=$(MR) >/dev/null
	touch $@

$(P)/sqlite.stamp: $(MR)/usr/lib/libsqlite3.so
	rm -rf $(P)/sqlite
	mkdir -p $(P)/sqlite/usr/lib
	cp -P $(B)/sqlite-root/usr/lib/libsqlite3.so.* $(P)/sqlite/usr/lib/
	llvm-strip$(LLVM_SUFFIX) --strip-unneeded $(P)/sqlite/usr/lib/libsqlite3.so.*.*
	touch $@
$(eval $(call package,sqlite,3.55.0,r0,SQLite's library,blessing,https://sqlite.org))

CLEAN += $(B)/sqlite-autoconf-$(SQLITE_VER) $(B)/sqlite-root
