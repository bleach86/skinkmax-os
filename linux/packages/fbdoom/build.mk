# fbDOOM, and Chocolate Doom at its 2.1.0 release's commit, for the files
# fbDOOM lacks
FBDOOM_URL    := https://github.com/maximevince/fbDOOM.git
FBDOOM_COMMIT := e52885ff8a4cba99586c33b09339a9a56a69c041
CHOCO_URL     := https://github.com/chocolate-doom/chocolate-doom.git
CHOCO_COMMIT  := d61a8018fd43137342a587b6e05a487e8c3a566b

$(eval $(call clone,fbdoom,$(FBDOOM_URL),$(FBDOOM_COMMIT)))
$(eval $(call clone,chocolate-doom,$(CHOCO_URL),$(CHOCO_COMMIT)))

# fbDOOM, Doom on the framebuffer, cut down from Chocolate Doom: on a clean
# checkout of its commit, Chocolate Doom 2.1.0's OPL library, midifile.c
# and mus2mid.c, which it lacks, as released; then packages/fbdoom/patches, which
# put its music on the OPL3, its sound effects through ALSA, its picture
# and keyboard on the framebuffer and a virtual terminal, with no SDL
FBDOOM_CHOCO := opl/opl.c opl/opl.h opl/opl_internal.h opl/opl_queue.c opl/opl_queue.h \
	opl/opl_timer.c opl/opl_timer.h src/midifile.c src/midifile.h src/mus2mid.c src/mus2mid.h

$(B)/fbdoom/.patched: $(B)/fbdoom/.cloned $(B)/chocolate-doom/.cloned $(wildcard packages/fbdoom/patches/*.patch)
	git -C $(B)/fbdoom checkout -q -- .
	git -C $(B)/fbdoom clean -fdxq -e .cloned
	cp $(addprefix $(B)/chocolate-doom/,$(FBDOOM_CHOCO)) $(B)/fbdoom/fbdoom/
	for p in $(sort $(wildcard packages/fbdoom/patches/*.patch)); do \
		git -C $(B)/fbdoom apply $(CURDIR)/$$p || exit 1; done
	touch $@

$(B)/fbdoom/fbdoom/fbdoom: $(B)/fbdoom/.patched $(MR)/usr/lib/libasound.so
	$(MAKE) -C $(B)/fbdoom/fbdoom -j$(JOBS) CC="$(UCC) $(ULDFLAGS) -Qunused-arguments" >/dev/null

# fbdoom, stripped. No game data: it looks for an IWAD in ., DOOMWADDIR,
# DOOMWADPATH, /usr/share/games/doom and /usr/local/share/games/doom
$(B)/pkg/fbdoom.stamp: $(B)/fbdoom/fbdoom/fbdoom
	rm -rf $(B)/pkg/fbdoom
	mkdir -p $(B)/pkg/fbdoom/usr/bin
	cp $(B)/fbdoom/fbdoom/fbdoom $(B)/pkg/fbdoom/usr/bin/
	llvm-strip$(LLVM_SUFFIX) $(B)/pkg/fbdoom/usr/bin/fbdoom
	touch $@
$(eval $(call package,fbdoom,0_git20261021,r3,Doom on the framebuffer with its music on the OPL3,GPL-2.0-or-later,https://github.com/maximevince/fbDOOM))

CLEAN += $(B)/fbdoom/.patched
