# JFDuke3D, whose submodules (jfbuild, jfmact, jfaudiolib) it pins itself
DUKE3D_URL    := https://github.com/jonof/jfduke3d.git
DUKE3D_COMMIT := 55c5f9592d2a78e427a2bbdb13ce3c4c9ccf6f04

# Duke Nukem 3D: JFDuke3D, its software renderer, with packages/duke3d/patches's
# Skink Max layer (from czduke's) in place of SDL: the picture on the
# framebuffer, the keyboard from the virtual terminal, the mouse from its
# event device, the sound effects through ALSA, the music on the OPL3 by
# Apogee's own AL_MIDI (from Rise of the Triad's source release) with the
# game's own instruments; the original 1.5 demos, its own attract mode's,
# played (02-demos-v15.patch); the renderer's line loops rewritten for
# RV64 (jfbuild/01-line-loops.patch) and built -O3 with LTO: 22.3 fps
# in a demo against 15.6 before. No game data: the player's own goes in
# ~/duke3d, with the game's configuration, saves and log
$(B)/duke3d/.cloned:
	rm -rf $(B)/duke3d
	git clone -q $(DUKE3D_URL) $(B)/duke3d
	git -C $(B)/duke3d checkout -q $(DUKE3D_COMMIT)
	git -C $(B)/duke3d submodule -q update --init
	touch $@

# packages/duke3d/patches's for JFDuke3D itself, packages/duke3d/patches/<submodule>'s for
# its submodules
DUKE3D_SUBS := jfbuild jfmact jfaudiolib
$(B)/duke3d/.patched: $(B)/duke3d/.cloned $(wildcard packages/duke3d/patches/*.patch packages/duke3d/patches/*/*.patch)
	git -C $(B)/duke3d submodule -q foreach 'git checkout -q -- . && git clean -fdxq'
	git -C $(B)/duke3d checkout -q -- .
	git -C $(B)/duke3d clean -fdxq -e .cloned
	for p in $(sort $(wildcard packages/duke3d/patches/*.patch)); do \
		git -C $(B)/duke3d apply $(CURDIR)/$$p || exit 1; done
	$(foreach d,$(DUKE3D_SUBS),for p in $(sort $(wildcard packages/duke3d/patches/$(d)/*.patch)); do \
		git -C $(B)/duke3d/$(d) apply $(CURDIR)/$$p || exit 1; done;)
	touch $@

$(B)/duke3d/build-skinkmax/duke3d: $(B)/duke3d/.patched $(MR)/usr/lib/libasound.so
	$(MAKE) -C $(B)/duke3d -f skinkmax/Makefile -j$(JOBS) CC="$(UCC)" LDFLAGS="$(ULDFLAGS)" >/dev/null

$(B)/pkg/duke3d.stamp: $(B)/duke3d/build-skinkmax/duke3d
	rm -rf $(B)/pkg/duke3d
	mkdir -p $(B)/pkg/duke3d/usr/bin
	cp $< $(B)/pkg/duke3d/usr/bin/
	llvm-strip$(LLVM_SUFFIX) $(B)/pkg/duke3d/usr/bin/duke3d
	touch $@
$(eval $(call package,duke3d,0_git20260102,r4,Duke Nukem 3D (JFDuke3D) on the framebuffer,GPL-2.0-or-later AND LicenseRef-BUILDLIC,https://github.com/jonof/jfduke3d))

CLEAN += $(B)/duke3d/.patched
