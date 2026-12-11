# Python, by the SHA-256 python.org's release list gives for it
PYTHON_VER := 3.15.3
PYTHON_URL := https://www.python.org/ftp/python/$(PYTHON_VER)/Python-$(PYTHON_VER).tar.xz
PYTHON_SHA := 56662f9aa410e0477977b21dcda5f81884e5e0083c915e7259d2f4ccde4fb1a8

$(eval $(call tarball,Python,PYTHON,tar.xz))

# Python for this machine, built and not installed, which the card's
# build runs (it has to be the same version): the build's own scripts,
# compiling the library's .pyc files and installing pip
HOST_PYTHON := $(B)/python-host/python
$(HOST_PYTHON): $(B)/dl/Python-$(PYTHON_VER).tar.xz
	rm -rf $(B)/python-host
	mkdir -p $(B)/python-host
	tar -C $(B)/python-host --strip-components=1 -xf $<
	cd $(B)/python-host && ./configure >/dev/null
	$(MAKE) -C $(B)/python-host -j$(JOBS) >/dev/null

# Python for the card, as upstream builds it by default, with pip (its
# ensurepip) and every module but tkinter, there being no X11; with the
# libraries in the sysroot, which pkg-config is kept to. IPv6 named, as
# configure asks when it can't run its getaddrinfo test, and the answers
# for the two device files it can't look for. The compiler without
# -Qunused-arguments, so that its tests of x86's flags fail as they
# should. Into build/python3-root
PYTHON_LIBS := libffi libbz2 liblzma libzstd libsqlite3 libmpdec libgdbm libreadline libuuid \
	libz libssl libncursesw
$(B)/python3-root/usr/bin/python3: $(B)/dl/Python-$(PYTHON_VER).tar.xz $(HOST_PYTHON) \
		$(foreach l,$(PYTHON_LIBS),$(MR)/usr/lib/$(l).so)
	rm -rf $(B)/Python-$(PYTHON_VER) $(B)/python3-build $(B)/python3-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/python3-build
	cd $(B)/python3-build && PKG_CONFIG_LIBDIR=$(MR)/usr/lib/pkgconfig PKG_CONFIG_SYSROOT_DIR=$(MR) \
		$(B)/Python-$(PYTHON_VER)/configure --build=x86_64-pc-linux-gnu --host=riscv64-linux-musl \
		--prefix=/usr --enable-ipv6 --with-build-python=$(HOST_PYTHON) CC="$(UCC)" LDFLAGS="$(ULDFLAGS)" \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) READELF=llvm-readelf$(LLVM_SUFFIX) \
		ac_cv_file__dev_ptmx=yes ac_cv_file__dev_ptc=no > $(B)/python3-configure.log
	$(MAKE) -C $(B)/python3-build -j$(JOBS) > $(B)/python3-make.log 2>&1
	$(MAKE) -C $(B)/python3-build install DESTDIR=$(B)/python3-root > $(B)/python3-install.log 2>&1

# Python as it installs, its programs and libraries stripped
$(P)/python3.stamp: $(B)/python3-root/usr/bin/python3
	rm -rf $(P)/python3
	mkdir -p $(P)/python3
	cp -R $(B)/python3-root/. $(P)/python3/
	llvm-strip$(LLVM_SUFFIX) $(P)/python3/usr/bin/python$(basename $(PYTHON_VER))
	find $(P)/python3/usr/lib -name '*.so' -exec llvm-strip$(LLVM_SUFFIX) --strip-unneeded {} +
	find $(P)/python3/usr/lib -name '*.a' -exec llvm-strip$(LLVM_SUFFIX) --strip-debug {} +
	touch $@
$(eval $(call package,python3,$(PYTHON_VER),r0,The Python language,PSF-2.0,https://www.python.org))

CLEAN += $(B)/python-host $(B)/Python-$(PYTHON_VER) $(B)/python3-build $(B)/python3-root \
	$(B)/python3-configure.log $(B)/python3-make.log $(B)/python3-install.log
