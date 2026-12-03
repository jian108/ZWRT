include $(TOPDIR)/rules.mk

PKG_NAME:=kdae
PKG_VERSION:=20261202
PKG_RELEASE:=1
PKG_LICENSE:=AGPL-3.0-only
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)

include $(INCLUDE_DIR)/package.mk

define Package/kdae
  SECTION:=net
  CATEGORY:=Network
  TITLE:=KDAE eBPF transparent proxy core
  URL:=https://github.com/itoywh/kdae
  DEPENDS:=+ca-bundle +ip-full +kmod-sched-core +kmod-sched-bpf +kmod-veth
endef

define Package/kdae/description
  KDAE is the itoywh/kdae fork of dae. It uses eBPF and requires a
  matching kernel with BPF, BTF, cgroups, kprobes and traffic-control support.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	test -s $(TOPDIR)/dl/kdae
	$(CP) $(TOPDIR)/dl/kdae $(PKG_BUILD_DIR)/kdae
	$(CP) ./files/config.dae $(PKG_BUILD_DIR)/config.dae
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/kdae/conffiles
/etc/config/dae
/etc/dae/config.dae
endef

define Package/kdae/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/kdae $(1)/usr/bin/kdae

	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_CONF) ./files/dae.config $(1)/etc/config/dae

	$(INSTALL_DIR) $(1)/etc/dae
	$(INSTALL_CONF) $(PKG_BUILD_DIR)/config.dae $(1)/etc/dae/config.dae

	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/dae.init $(1)/etc/init.d/dae
endef

$(eval $(call BuildPackage,kdae))
