# sysklogd, Joachim Wiberg's continuation of Debian's syslog daemon, by
# the SHA-256 its release publishes (sysklogd-2.8.0.tar.gz.sha256)
SYSKLOGD_VER := 2.8.0
SYSKLOGD_URL := https://github.com/troglobit/sysklogd/releases/download/v$(SYSKLOGD_VER)/sysklogd-$(SYSKLOGD_VER).tar.gz
SYSKLOGD_SHA := 67f49c6b2e9d75ce15202db815112719f4af0db8901032f0c3a0cec1b9f65551

$(eval $(call tarball,sysklogd,SYSKLOGD,tar.gz))

# sysklogd, as upstream builds it, into build/sysklogd-root, without its
# own logger (util-linux's is the system's), its configuration in /etc,
# its process ID and place in the kernel's log in /run
$(B)/sysklogd-root/usr/sbin/syslogd: $(B)/dl/sysklogd-$(SYSKLOGD_VER).tar.gz $(LIBC)
	rm -rf $(B)/sysklogd-$(SYSKLOGD_VER) $(B)/sysklogd-build $(B)/sysklogd-root
	tar -C $(B) -xf $<
	mkdir -p $(B)/sysklogd-build
	cd $(B)/sysklogd-build && $(B)/sysklogd-$(SYSKLOGD_VER)/configure \
		--host=riscv64-linux-musl --prefix=/usr --sysconfdir=/etc --localstatedir=/var \
		--runstatedir=/run --without-logger CC="$(UCCL)" CFLAGS=-O2 \
		AR=llvm-ar$(LLVM_SUFFIX) RANLIB=llvm-ranlib$(LLVM_SUFFIX) > $(B)/sysklogd-configure.log
	$(MAKE) -C $(B)/sysklogd-build -j$(JOBS) >/dev/null
	$(MAKE) -C $(B)/sysklogd-build install DESTDIR=$(B)/sysklogd-root >/dev/null

# syslogd, its manual pages and its stock /etc/syslog.conf, with
# /etc/syslog.d, which that includes. Not libsyslog, which only its own
# logger uses, or its documents. With its dinit service,
# packages/sysklogd/dinit.d, which the package enables
$(P)/sysklogd.stamp: $(B)/sysklogd-root/usr/sbin/syslogd $(wildcard packages/sysklogd/dinit.d/* packages/sysklogd/dinit.d/*/*)
	rm -rf $(P)/sysklogd
	mkdir -p $(P)/sysklogd/usr/sbin $(P)/sysklogd/usr/lib $(P)/sysklogd/usr/share/man/man5 $(P)/sysklogd/usr/share/man/man8 \
		$(P)/sysklogd/etc/syslog.d
	cp $(B)/sysklogd-root/usr/sbin/syslogd $(P)/sysklogd/usr/sbin/
	llvm-strip$(LLVM_SUFFIX) $(P)/sysklogd/usr/sbin/syslogd
	cp $(B)/sysklogd-root/usr/share/man/man5/syslog.conf.5 $(P)/sysklogd/usr/share/man/man5/
	cp $(B)/sysklogd-root/usr/share/man/man8/syslogd.8 $(P)/sysklogd/usr/share/man/man8/
	cp $(B)/sysklogd-$(SYSKLOGD_VER)/syslog.conf $(P)/sysklogd/etc/
	cp -R packages/sysklogd/dinit.d $(P)/sysklogd/usr/lib/
	touch $@
$(eval $(call package,sysklogd,$(SYSKLOGD_VER),r1,The system logging daemon (syslogd),BSD-3-Clause,\
	https://github.com/troglobit/sysklogd))

CLEAN += $(B)/sysklogd-$(SYSKLOGD_VER) $(B)/sysklogd-build $(B)/sysklogd-root $(B)/sysklogd-configure.log
