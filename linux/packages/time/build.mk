# GNU time, by the SHA-256 of the release whose signature checked
# good, Collin Funk's key 2371185508D1317BD578E5CC8CE6491AE30D7D75 (GNU's keyring)
TIME_VER := 1.10
TIME_URL := https://ftp.gnu.org/gnu/time/time-$(TIME_VER).tar.xz
TIME_SHA := 706bf7b8444ca9eb9037e9eda18e1d0eb7c2327ae7d8c2ce3a4823c5f80c7b11

$(eval $(call tarball,time,TIME,tar.xz))

# GNU time, as upstream builds it, without translations (musl has no
# locales' messages), into build/time-root
$(B)/time-root/usr/bin/time: $(B)/dl/time-$(TIME_VER).tar.xz $(LIBC)
	rm -rf $(B)/time-$(TIME_VER) $(B)/time-build $(B)/time-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/time-build
	cd $(B)/time-build && $(B)/time-$(TIME_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --disable-nls CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/time-configure.log
	$(MAKE) -C $(B)/time-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/time-build install DESTDIR=$(B)/time-root >/dev/null

# time as it installs, but for its info manual, which the system has no
# reader for. It takes over sbase's commands
$(P)/time.stamp: $(B)/time-root/usr/bin/time
	rm -rf $(P)/time
	mkdir -p $(P)/time
	cp -R $(B)/time-root/. $(P)/time/
	rm -r $(P)/time/usr/share/info
	cd $(P)/time/usr && llvm-strip$(LLVM_SUFFIX) $$(find bin $$(test -d libexec && echo libexec) -type f | \
		while read -r f; do head -c 4 $$f | grep -q ELF && echo $$f; done)
	touch $@
$(eval $(call package,time,$(TIME_VER),r0,GNU's timer of programs,GPL-3.0-or-later,https://www.gnu.org/software/time/,,-I replaces:sbase))

CLEAN += $(B)/time-$(TIME_VER) $(B)/time-build $(B)/time-root $(B)/time-configure.log
