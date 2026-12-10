# Lua's version and download are host/build.mk's (LUA_VER)
# Lua for the card: lua and luac, looking for modules under /usr, not
# /usr/local. Its prompt edits lines with libedit, which lua loads itself
# when it starts (its own way: LUA_READLINELIB names the library). Its
# library and headers into the sysroot, for programs that embed it; into
# build/lua-root
$(B)/lua-root/usr/bin/lua: $(B)/dl/lua-$(LUA_VER).tar.gz $(LIBC)
	rm -rf $(B)/lua-$(LUA_VER) $(B)/lua-root
	tar -C $(B) -xf $<
	sed -i 's|^#define LUA_ROOT\t"/usr/local/"$$|#define LUA_ROOT\t"/usr/"|' $(B)/lua-$(LUA_VER)/src/luaconf.h
	grep -q '^#define LUA_ROOT.*"/usr/"$$' $(B)/lua-$(LUA_VER)/src/luaconf.h
	$(MAKE) -C $(B)/lua-$(LUA_VER) linux CC="$(UCCL)" AR="llvm-ar$(LLVM_SUFFIX) rcu" \
		RANLIB=llvm-ranlib$(LLVM_SUFFIX) MYCFLAGS='-DLUA_READLINELIB=\"libedit.so.0\"' >/dev/null
	$(MAKE) -C $(B)/lua-$(LUA_VER) install INSTALL_TOP=$(B)/lua-root/usr >/dev/null
	$(MAKE) -C $(B)/lua-$(LUA_VER) install INSTALL_TOP=$(MR)/usr >/dev/null

# Lua: lua and luac, stripped, their manual pages, and the empty
# directories its modules go in
$(B)/pkg/lua.stamp: $(B)/lua-root/usr/bin/lua
	rm -rf $(B)/pkg/lua
	mkdir -p $(B)/pkg/lua/usr/share/man/man1 $(B)/pkg/lua/usr/share/lua/$(basename $(LUA_VER)) \
		$(B)/pkg/lua/usr/lib/lua/$(basename $(LUA_VER))
	cp -R $(B)/lua-root/usr/bin $(B)/pkg/lua/usr/
	cp $(B)/lua-root/usr/man/man1/lua.1 $(B)/lua-root/usr/man/man1/luac.1 $(B)/pkg/lua/usr/share/man/man1/
	llvm-strip$(LLVM_SUFFIX) $(B)/pkg/lua/usr/bin/lua $(B)/pkg/lua/usr/bin/luac
	touch $@
$(eval $(call package,lua,$(LUA_VER),r1,The Lua programming language,MIT,https://www.lua.org))

CLEAN += $(B)/lua-$(LUA_VER) $(B)/lua-root
