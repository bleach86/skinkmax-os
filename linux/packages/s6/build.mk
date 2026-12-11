# s6, by the SHA-256 of the release file whose SHA-512 is Alpine's (aports
# main/s6/APKBUILD); it has no signature, and its files are those of Debian
# testing's s6_2.15.1.1.orig.tar.gz (Sources, InRelease checked good with
# Debian's archive keys), but for git's placeholders
S6_VER := 2.15.1.1
S6_URL := https://skarnet.org/software/s6/s6-$(S6_VER).tar.gz
S6_SHA := 62080839eb5b04d51efd4ef6e7b43e29b5d0576efce9eb319ace32ea90c05931

$(eval $(call tarball,s6,S6,tar.gz))

# Of s6, only its Unix socket server, which utmps' daemons run under (one
# for each connection): s6-ipcserver, the s6-ipcserver-socketbinder,
# s6-applyuidgid and s6-ipcserverd it runs, by their full paths, as Alpine's
# s6-ipcserver has them; on the sysroot's libskarnet, without execline
$(B)/s6-$(S6_VER)/s6-ipcserverd: $(B)/dl/s6-$(S6_VER).tar.gz $(MR)/usr/lib/libskarnet.so
	rm -rf $(B)/s6-$(S6_VER)
	tar -C $(B) -xf $<
	cd $(B)/s6-$(S6_VER) && CC="$(UCCL)" CFLAGS=-O2 ./configure --target=$(TRIPLE) --prefix=/usr \
		--disable-allstatic --disable-execline --enable-absolute-paths \
		--with-sysdeps=$(MR)/usr/lib/skalibs/sysdeps --with-include=$(MR)/usr/include \
		--with-lib=$(MR)/usr/lib --with-dynlib=$(MR)/usr/lib > $(B)/s6-configure.log
	$(MAKE) -C $(B)/s6-$(S6_VER) -j$(JOBS) $(SKARNET_MAKE) $(S6_IPCSERVER) >/dev/null

S6_IPCSERVER := s6-ipcserver s6-ipcserver-socketbinder s6-ipcserverd s6-applyuidgid
$(P)/s6-ipcserver.stamp: $(B)/s6-$(S6_VER)/s6-ipcserverd
	rm -rf $(P)/s6-ipcserver
	mkdir -p $(P)/s6-ipcserver/usr/bin
	cd $(B)/s6-$(S6_VER) && cp $(S6_IPCSERVER) $(P)/s6-ipcserver/usr/bin/
	llvm-strip$(LLVM_SUFFIX) $(addprefix $(P)/s6-ipcserver/usr/bin/,$(S6_IPCSERVER))
	touch $@
$(eval $(call package,s6-ipcserver,$(S6_VER),r0,s6's Unix socket server,ISC,https://skarnet.org/software/s6/))

CLEAN += $(B)/s6-$(S6_VER) $(B)/s6-configure.log
