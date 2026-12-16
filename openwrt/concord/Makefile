include $(TOPDIR)/rules.mk

PKG_NAME:=concord
PKG_VERSION:=0.1.0
PKG_RELEASE:=1

PKG_MAINTAINER:=Custom Build
PKG_LICENSE:=MIT

include $(INCLUDE_DIR)/package.mk

define Package/concord
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Concord proxy core with automatic nikki init adapter
  DEPENDS:=+ca-bundle
endef

define Package/concord/description
  Static Concord binary packaged for OpenWrt 25.12 apk, with postinst hook
  to adapt /etc/init.d/nikki startup arguments automatically.
endef

define Build/Compile
	# Binary is pre-built statically via Cargo musl target in CI
	true
endef

define Package/concord/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) ./src/concord $(1)/usr/bin/concord
endef

define Package/concord/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] && exit 0

INIT_SCRIPT="/etc/init.d/nikki"
BACKUP_SCRIPT="/etc/init.d/nikki.concord.bak"

if [ -f "$$INIT_SCRIPT" ]; then
	if [ ! -f "$$BACKUP_SCRIPT" ]; then
		cp "$$INIT_SCRIPT" "$$BACKUP_SCRIPT"
	fi

	# Replace binary path and adjust mihomo (-d ... -f ...) args to concord (run -d ... -c ...)
	sed -i 's|/usr/bin/mihomo|/usr/bin/concord|g' "$$INIT_SCRIPT"
	sed -i -E 's/([[:space:]])-f([[:space:]])/\1-c\2/g' "$$INIT_SCRIPT"

	if ! grep -q "concord run" "$$INIT_SCRIPT"; then
		sed -i 's|/usr/bin/concord|/usr/bin/concord run|g' "$$INIT_SCRIPT"
	fi

	if pidof nikki >/dev/null 2>&1 || /etc/init.d/nikki running >/dev/null 2>&1; then
		/etc/init.d/nikki restart || true
	fi
fi

exit 0
endef

$(eval $(call BuildPackage,concord))
