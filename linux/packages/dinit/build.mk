# dinit, by the SHA-256 Chimera Linux's cports has for GitHub's archive of
# its tag (cports' main/dinit/template.py): its releases have no signature,
# and this archive holds the same files as the release's dinit-0.23.0.tar.xz
DINIT_VER := 0.23.0
DINIT_URL := https://github.com/davmac314/dinit/archive/v$(DINIT_VER).tar.gz
DINIT_SHA := 911ed52b78ce4950824623d58826b88a839748e18ef837a234d50db6d83972e2

$(eval $(call tarball,dinit,DINIT,tar.gz))

# dinit, by its own configure, in C++ with LLVM's libc++, into
# build/dinit-root: dinit, dinitctl, dinit-check and dinit-monitor in
# /usr/bin, shutdown and its halt, poweroff, reboot and soft-reboot in
# /usr/sbin. Without what the kernel or the system hasn't: cgroups,
# capabilities (libcap). Without utmp writes of its own, as utmps' services
# write the boot's records. Not stripped by its install, which would run the
# build machine's strip. With packages/dinit/patches: 01, shutdown (reboot,
# poweroff, halt) shuts the system down itself when there's no dinit to ask,
# as root, so a system that's just been upgraded from another init can be
# restarted into dinit
$(B)/dinit-root/usr/bin/dinit: $(B)/dl/dinit-$(DINIT_VER).tar.gz $(wildcard packages/dinit/patches/*.patch) \
		$(MR)/usr/lib/libc++.so
	rm -rf $(B)/dinit-$(DINIT_VER) $(B)/dinit-root
	tar -C $(B) -xf $<
	for p in $(sort $(wildcard packages/dinit/patches/*.patch)); do \
		patch -s -d $(B)/dinit-$(DINIT_VER) -p1 < $$p || exit 1; done
	cd $(B)/dinit-$(DINIT_VER) && ./configure --platform=Linux --prefix=/usr --sbindir=/usr/sbin \
		--disable-strip --disable-cgroups --disable-capabilities --disable-utmpx \
		CXX="$(UCXXL)" CXX_FOR_BUILD=clang++$(LLVM_SUFFIX) > $(B)/dinit-configure.log
	$(MAKE) -C $(B)/dinit-$(DINIT_VER) -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/dinit-$(DINIT_VER) install DESTDIR=$(B)/dinit-root >/dev/null

# dinit as it installs, stripped, with /usr/sbin/init, which the kernel
# runs, linked to it, as Chimera's; and dinitctl's Bash completion. It takes
# init over from sinit, and halt, poweroff and reboot from ubase and
# skinkmax-base (sinit's)
$(P)/dinit.stamp: $(B)/dinit-root/usr/bin/dinit
	rm -rf $(P)/dinit
	mkdir -p $(P)/dinit
	cp -R $(B)/dinit-root/. $(P)/dinit/
	llvm-strip$(LLVM_SUFFIX) $(P)/dinit/usr/bin/* $(P)/dinit/usr/sbin/shutdown
	ln -s ../bin/dinit $(P)/dinit/usr/sbin/init
	mkdir -p $(P)/dinit/usr/share/bash-completion/completions
	cp $(B)/dinit-$(DINIT_VER)/contrib/shell-completion/bash/dinitctl \
		$(P)/dinit/usr/share/bash-completion/completions/
	touch $@
$(eval $(call package,dinit,$(DINIT_VER),r0,Service manager and init,Apache-2.0,\
	https://davmac.org/projects/dinit/,,-I "replaces:sinit ubase skinkmax-base"))

CLEAN += $(B)/dinit-$(DINIT_VER) $(B)/dinit-root $(B)/dinit-configure.log
