# ubase, by its commit
UBASE_URL    := https://git.suckless.org/ubase
UBASE_COMMIT := e8249b49ca3e02032dece5e0cdac3d236667a6d9

$(eval $(call clone,ubase,$(UBASE_URL),$(UBASE_COMMIT)))

# ubase's patches, packages/ubase/patches, on a clean checkout of its commit
$(B)/ubase/.patched: $(B)/ubase/.cloned $(wildcard packages/ubase/patches/*.patch)
	git -C $(B)/ubase checkout -q -- .
	for p in $(sort $(wildcard packages/ubase/patches/*.patch)); do \
		git -C $(B)/ubase apply $(CURDIR)/$$p || exit 1; done
	touch $@

$(B)/ubase/.built: $(B)/ubase/.patched $(LIBC)
	$(MAKE) -C $(B)/ubase -j$(JOBS) $(UMAKE) CFLAGS="-std=c99 -Wall -Wextra -O2" \
		LDFLAGS="-s $(ULDFLAGS)" >/dev/null
	touch $@

# ubase's su and passwd set-user-ID root, as every system has them: su for
# anyone to become another user with that one's password, passwd for anyone
# to change their own in /etc/shadow. Where GNU coreutils or procps has a
# command too (dd, df, id, mknod, stat, truncate, who...; ps, free,
# uptime, watch, pidof, sysctl, pwdx), theirs is the one, and ncurses's
# clear is, over ubase's: the package leaves those out, a program in
# /usr/bin or /usr/sbin either, as ubase puts them all in /usr/bin
$(P)/ubase.stamp: $(B)/ubase/.built $(P)/coreutils.stamp $(P)/procps.stamp
	rm -rf $(P)/ubase
	$(MAKE) -C $(B)/ubase install DESTDIR=$(P)/ubase PREFIX=/usr >/dev/null
	for p in coreutils procps; do (cd $(P)/$$p && find . ! -type d); done | while read -r f; do \
		rm -f $(P)/ubase/$$f; \
		case $$f in ./usr/bin/* | ./usr/sbin/*) rm -f $(P)/ubase/usr/bin/$${f##*/} $(P)/ubase/usr/sbin/$${f##*/} ;; esac; \
	done
	rm $(P)/ubase/usr/bin/clear $(P)/ubase/usr/share/man/man1/clear.1
	chmod 4755 $(P)/ubase/usr/bin/su $(P)/ubase/usr/bin/passwd
	touch $@
$(eval $(call package,ubase,0_git20251230,r3,suckless's Linux tools,MIT,https://git.suckless.org/ubase))

CLEAN += $(B)/ubase/.patched $(B)/ubase/.built
CLEAN_MAKE += $(B)/ubase
