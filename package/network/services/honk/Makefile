include $(TOPDIR)/rules.mk

PKG_NAME:=honk
PKG_VERSION:=0.2.2
PKG_RELEASE:=1
PKG_LICENSE:=GPL-3.0-only
PKG_LICENSE_FILES:=files/LICENSE

include $(INCLUDE_DIR)/package.mk

define Package/honk
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=Routing and Redirection
  TITLE:=Honk eBPF transparent proxy with embedded Doona UI
  DEPENDS:=+libstdcpp +kmod-veth +kmod-sched-core +kmod-sched-bpf \
           +kmod-nft-core +kmod-nft-queue +kmod-nfnetlink-queue \
           +kmod-nf-conntrack +vmlinux-btf +v2ray-geoip +v2ray-geosite +ca-bundle
endef

define Package/honk/description
  Static aarch64-musl Honk engine with eBPF datapath, native API,
  Clash API and the embedded Doona web interface.
endef

define Build/Compile
endef

define Package/honk/install
	$(INSTALL_DIR) $(1)/usr/bin $(1)/etc/honk $(1)/etc/init.d
	$(INSTALL_BIN) ./files/honk-core $(1)/usr/bin/honk-core
	$(INSTALL_CONF) ./files/config.dae $(1)/etc/honk/config.dae
	$(INSTALL_BIN) ./files/honk.init $(1)/etc/init.d/honk
	$(INSTALL_DIR) $(1)/usr/share/licenses/honk $(1)/usr/share/doc/honk
	$(INSTALL_DATA) ./files/LICENSE $(1)/usr/share/licenses/honk/LICENSE
	$(INSTALL_DATA) ./files/README.md $(1)/usr/share/doc/honk/README.md
	$(CP) ./files/licenses/. $(1)/usr/share/licenses/honk/
endef

$(eval $(call BuildPackage,honk))
