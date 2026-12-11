# skinkmax-config: the setup tool, raspi-config fitted to Skink Max
# (packages/skinkmax-config/root/usr/sbin/skinkmax-config, MIT, its
# licence in it), with the programs it runs as its dependencies: dialog
# for the menus, tzdata's zones, kbd's loadkeys and keymaps, shadow's
# useradd and usermod, OpenSSH and dinit's dinitctl, util-linux's sfdisk
# to grow the root's partition and e2fsprogs' resize2fs, which dinit's
# early-fs runs, to grow its filesystem
SKINKMAX_CONFIG_FILES := $(shell find packages/skinkmax-config/root -type f)
$(P)/skinkmax-config.stamp: $(SKINKMAX_CONFIG_FILES)
	rm -rf $(P)/skinkmax-config
	mkdir -p $(P)/skinkmax-config
	cp -R packages/skinkmax-config/root/. $(P)/skinkmax-config/
	chmod 755 $(P)/skinkmax-config/usr/sbin/skinkmax-config
	touch $@
$(eval $(call package,skinkmax-config,1,r5,Skink Max's setup tool (raspi-config fitted to it),MIT,,\
	dialog tzdata kbd shadow openssh dinit fdisk e2fsprogs))
