# dash, by its commit, its v0.5.13.6 release's
DASH_URL     := https://git.kernel.org/pub/scm/utils/dash/dash.git
DASH_COMMIT  := 0a896bfccbefdd5e79ae8ef6061f7e17e20c03f4

$(eval $(call clone,dash,$(DASH_URL),$(DASH_COMMIT)))

# dash's patches, packages/dash/patches, on a clean checkout of its commit
$(B)/dash/.patched: $(B)/dash/.cloned $(wildcard packages/dash/patches/*.patch)
	git -C $(B)/dash checkout -q -- .
	for p in $(sort $(wildcard packages/dash/patches/*.patch)); do \
		git -C $(B)/dash apply $(CURDIR)/$$p || exit 1; done
	touch $@

# dash's configure is made by its autogen.sh; its generators (mksyntax and
# the others) are built for this machine, by CC_FOR_BUILD. With libedit:
# command lines edited with emacs's keys or vi's, history, Tab completing
# names of files (packages/dash/patches/01).
$(B)/dash-build/src/dash: $(B)/dash/.patched $(MR)/usr/lib/libedit.so
	cd $(B)/dash && ./autogen.sh >/dev/null 2>&1
	rm -rf $(B)/dash-build
	mkdir -p $(B)/dash-build
	cd $(B)/dash-build && $(B)/dash/configure --host=riscv64-linux-musl CC="$(UCC)" \
		CFLAGS=-O2 LDFLAGS="-s $(ULDFLAGS)" CC_FOR_BUILD=cc --with-libedit >/dev/null
	$(MAKE) -C $(B)/dash-build -j$(JOBS) >/dev/null

# dash, /bin/sh
$(P)/dash.stamp: $(B)/dash-build/src/dash
	rm -rf $(P)/dash
	mkdir -p $(P)/dash/usr/bin
	cp $(B)/dash-build/src/dash $(P)/dash/usr/bin/sh
	touch $@
$(eval $(call package,dash,0.5.13.6,r0,The Debian Almquist shell,BSD-3-Clause AND GPL-2.0-or-later,http://gondor.apana.org.au/~herbert/dash/))

CLEAN += $(B)/dash-build $(B)/dash/.patched
