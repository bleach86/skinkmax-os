# sinit, by its commit
SINIT_URL    := https://git.suckless.org/sinit
SINIT_COMMIT := 28c44b6b94a870f2942c37f9cfbae8b770595712

$(eval $(call clone,sinit,$(SINIT_URL),$(SINIT_COMMIT)))

# Built in its own tree as its Makefile has it, stripped (-s). sinit as
# its config.mk has it, static, so init needs nothing else on the card to
# start.
$(B)/sinit/sinit: $(B)/sinit/.cloned $(LIBC)
	$(MAKE) -C $(B)/sinit $(UMAKE) LDFLAGS="-s -static $(ULDFLAGS)" >/dev/null

$(P)/sinit.stamp: $(B)/sinit/sinit
	rm -rf $(P)/sinit
	mkdir -p $(P)/sinit/usr/sbin
	cp $(B)/sinit/sinit $(P)/sinit/usr/sbin/init
	touch $@
$(eval $(call package,sinit,1.1,r0,suckless's init,MIT,https://git.suckless.org/sinit))

CLEAN_MAKE += $(B)/sinit
