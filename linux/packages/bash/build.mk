# bash (Chet Ramey's; GNU's keyring, keyserver.ubuntu.com), with its 20
# official patches, packages/bash/patches, each signed by the same key
BASH_VER     := 5.3
BASH_URL     := https://ftp.gnu.org/gnu/bash/bash-$(BASH_VER).tar.gz
BASH_SHA     := 0d5cd86965f869a26cf64f4b71be7b96f90a3ba8b3d74e27e8e9d9d5550f31ba

$(eval $(call tarball,bash,BASH,tar.gz))

# bash, the shell people log in to (dash stays /bin/sh, for scripts, as on
# Debian), with GNU's patches, packages/bash/patches; its own readline, on ncurses;
# no NLS; musl's malloc, not bash's. /etc/bash.bashrc read by every
# interactive bash, as Debian's is (SYS_BASHRC). Its configure can't run
# its test programs, so what Buildroot gives for them is given: job
# control, named pipes, sigsetjmp, and printf's %a are all there.
BASH_CONFIGURE := --host=riscv64-linux-musl --build=$(shell cc -dumpmachine) --prefix=/usr \
	--without-bash-malloc --disable-nls --with-curses \
	bash_cv_job_control_missing=present bash_cv_sys_named_pipes=present \
	bash_cv_func_sigsetjmp=present bash_cv_printf_a_format=yes
$(B)/bash-build/bash: $(B)/dl/bash-$(BASH_VER).tar.gz $(wildcard packages/bash/patches/*.patch) $(MR)/usr/lib/libncursesw.so
	rm -rf $(B)/bash-$(BASH_VER) $(B)/bash-build
	tar -C $(B) -xf $<
	for p in $(sort $(wildcard packages/bash/patches/*.patch)); do \
		patch -s -d $(B)/bash-$(BASH_VER) -p0 < $$p || exit 1; done
	mkdir -p $(B)/bash-build
	cd $(B)/bash-build && $(B)/bash-$(BASH_VER)/configure $(BASH_CONFIGURE) CC="$(UCCL)" \
		CFLAGS='-O2 -DSYS_BASHRC=\"/etc/bash.bashrc\"' >/dev/null
	$(MAKE) -C $(B)/bash-build -j$(JOBS) >/dev/null

$(P)/bash.stamp: $(B)/bash-build/bash
	rm -rf $(P)/bash
	mkdir -p $(P)/bash/usr/bin $(P)/bash/usr/share/man/man1
	cp $(B)/bash-build/bash $(P)/bash/usr/bin/
	llvm-strip$(LLVM_SUFFIX) $(P)/bash/usr/bin/bash
	cp $(B)/bash-$(BASH_VER)/doc/bash.1 $(P)/bash/usr/share/man/man1/
	touch $@
$(eval $(call package,bash,$(BASH_VER).$(words $(wildcard packages/bash/patches/*.patch)),r0,The GNU Bourne Again shell,GPL-3.0-or-later,https://www.gnu.org/software/bash/))

CLEAN += $(B)/bash-$(BASH_VER) $(B)/bash-build
