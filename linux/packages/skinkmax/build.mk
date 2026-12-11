# skinkmax: the system, as a package that needs all of the above; apk
# upgrade brings all of them up to date
SYSTEM := skinkmax-base skinkmax-kernel musl sinit coreutils ubase dash bash ncurses libedit zlib \
	libssl3 apk-tools iputils iproute2 openssh shadow sudo vim nano less mandoc ppp \
	alsa-lib alsa-tools alsa-utils htop fastfetch tzdata skinkmax-config dosfstools \
	sed grep findutils tar diffutils ed bc which time make hostname getconf util-linux \
	mawk gzip ca-certificates netbase sysklogd procps psmisc cronie patch file cpio bzip2 xz zstd
$(P)/skinkmax.stamp:
	rm -rf $(P)/skinkmax
	mkdir -p $(P)/skinkmax
	touch $@
$(eval $(call package,skinkmax,1,r11,Skink Max's system,GPL-2.0-only,,$(SYSTEM)))
