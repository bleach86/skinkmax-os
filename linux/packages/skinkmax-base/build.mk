# skinkmax-base: the directories, with /bin, /sbin and /lib links to /usr's,
# /var/run and /var/lock in /run, and /etc/dinit.d/boot.d, where dinitctl
# enable puts the links of the services the admin enables; our files,
# packages/skinkmax-base/root/: dinit's services for the system as it
# starts, the console's login and the network, in /usr/lib/dinit.d, as
# Chimera's dinit-chimera has them, their scripts in /usr/libexec/skinkmax,
# and /etc; but for those that are the card's own, put there by root.stamp
# and never touched by an upgrade: /etc/apk's repositories and interactive,
# and the accounts, /etc/passwd, shadow and group (CARD_FILES). The groups
# the system's files need (video, audio, input...) go in
# /usr/share/skinkmax/group, and after an upgrade
# packages/skinkmax-base/post-upgrade adds those the card lacks (with
# shadow's groupadd). And bootlog and pppfresh.
CARD_FILES := etc/apk/repositories etc/apk/interactive etc/passwd etc/shadow etc/group
ROOT_FILES := $(shell find packages/skinkmax-base/root -type f -o -type l)
$(P)/skinkmax-base.stamp: $(ROOT_FILES) $(B)/bootlog $(B)/pppfresh packages/skinkmax-base/post-upgrade
	rm -rf $(P)/skinkmax-base
	mkdir -p $(P)/skinkmax-base
	cd $(P)/skinkmax-base && mkdir -p usr/bin usr/sbin usr/lib dev proc sys tmp run var/lib \
			var/log root home boot mnt etc/dinit.d/boot.d && \
		ln -s usr/bin bin && ln -s usr/sbin sbin && ln -s usr/lib lib && \
		ln -s ../run var/run && ln -s ../run/lock var/lock
	cp -R packages/skinkmax-base/root/. $(P)/skinkmax-base/
	mkdir -p $(P)/skinkmax-base/usr/share/skinkmax
	cp packages/skinkmax-base/root/etc/group $(P)/skinkmax-base/usr/share/skinkmax/
	rm $(addprefix $(P)/skinkmax-base/,$(CARD_FILES))
	cp $(B)/bootlog $(B)/pppfresh $(P)/skinkmax-base/usr/sbin/
	chmod 700 $(P)/skinkmax-base/root
	touch $@
$(eval $(call package,skinkmax-base,1,r15,Skink Max's directories and settings,GPL-2.0-only,,shadow dinit util-linux,\
	--script post-upgrade:packages/skinkmax-base/post-upgrade))

# pppd's connect program for the link to the MiSTer (packages/skinkmax-base/pppfresh.c)
$(B)/pppfresh: packages/skinkmax-base/pppfresh.c $(LIBC)
	$(UCC) -O2 -Wall -Wextra $(ULDFLAGS) -s $< -o $@

$(B)/bootlog: packages/skinkmax-base/bootlog.c $(LIBC)
	$(UCC) -O2 -Wall $(ULDFLAGS) -s $< -o $@

CLEAN += $(B)/bootlog $(B)/pppfresh
