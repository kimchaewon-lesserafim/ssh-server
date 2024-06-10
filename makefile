include makefile.inc

NOW = $(shell date +"%Y-%m-%d(%H:%M:%S %z)")

# Extra destination directories
PKGDIR = ./output/$(MACHINE)/pkg/

define create_changelog
	@$(ECHO) "Update changelog"
	mv CHANGELOG.md CHANGELOG.md.bak
	head -n 9 CHANGELOG.md.bak > CHANGELOG.md
	$(ECHO) "" >> CHANGELOG.md
	$(ECHO) "## Release $(VERSION) - $(NOW)" >> CHANGELOG.md
	$(ECHO) "" >> CHANGELOG.md
	$(GIT) log --pretty=format:"- %s" $$($(GIT) describe --tags | grep -v "merge" | cut -d'-' -f1)..HEAD  >> CHANGELOG.md
	$(ECHO) "" >> CHANGELOG.md
	tail -n +10 CHANGELOG.md.bak >> CHANGELOG.md
	rm CHANGELOG.md.bak
endef

# targets
all:
	$(MAKE) -C src all

clean:
	$(MAKE) -C src clean

install: all
	$(INSTALL) -D -p -m 0644 odl/ssh_server.odl $(DEST)/etc/amx/ssh_server/ssh_server.odl
	$(INSTALL) -D -p -m 0644 odl/ssh_server_definition.odl $(DEST)/etc/amx/ssh_server/ssh_server_definition.odl
	$(INSTALL) -D -p -m 0644 odl/ssh_server_extra.odl $(DEST)/etc/amx/ssh_server/ssh_server_extra.odl
	$(INSTALL) -D -p -m 0644 odl/$(COMPONENT)_mapping.odl $(DEST)/etc/amx/tr181-device/extensions/01_device-ssh-server_mapping.odl
ifeq ($(CONFIG_GATEWAY),y)
	$(INSTALL) -D -p -m 0644 odl/defaults.d/ssh_server_defaults-gw.odl $(DEST)/etc/amx/ssh_server/ssh_server_defaults-gw.odl
endif
ifeq ($(CONFIG_ACCESSPOINT),y)
	$(INSTALL) -D -p -m 0644 odl/defaults.d/ssh_server_defaults-ap.odl $(DEST)/etc/amx/ssh_server/ssh_server_defaults-ap.odl
endif
ifeq ($(CONFIG_GATEWAY),y)
	$(INSTALL) -d -m 0755 $(DEST)/etc/amx/ssh_server/defaults.d
	ln -sfr $(DEST)/etc/amx/ssh_server/ssh_server_defaults-gw.odl $(DEST)/etc/amx/ssh_server/defaults.d/01_defaults_main.odl
endif
ifeq ($(CONFIG_ACCESSPOINT),y)
ifneq ($(CONFIG_GATEWAY),y)
	$(INSTALL) -d -m 0755 $(DEST)/etc/amx/ssh_server/defaults.d
	ln -sfr $(DEST)/etc/amx/ssh_server/ssh_server_defaults-ap.odl $(DEST)/etc/amx/ssh_server/defaults.d/01_defaults_main.odl
endif
endif
	$(INSTALL) -D -p -m 0644 output/$(MACHINE)/object/ssh-server.so $(DEST)/usr/lib/amx/ssh_server/ssh_server.so
	$(INSTALL) -d -m 0755 $(DEST)$(BINDIR)
	ln -sfr $(DEST)$(BINDIR)/amxrt $(DEST)$(BINDIR)/ssh_server
	$(INSTALL) -D -p -m 0755 scripts/ssh-server.sh $(DEST)$(INITDIR)/$(COMPONENT)
	$(INSTALL) -D -p -m 0755 scripts/reset_stop_ssh.sh $(DEST)/usr/bin/reset_hard_ssh
	$(INSTALL) -D -p -m 0755 scripts/reset_stop_ssh.sh $(DEST)/usr/bin/reset_soft_ssh

package: all
	$(INSTALL) -D -p -m 0644 odl/ssh_server.odl $(PKGDIR)/etc/amx/ssh_server/ssh_server.odl
	$(INSTALL) -D -p -m 0644 odl/ssh_server_definition.odl $(PKGDIR)/etc/amx/ssh_server/ssh_server_definition.odl
	$(INSTALL) -D -p -m 0644 odl/ssh_server_extra.odl $(PKGDIR)/etc/amx/ssh_server/ssh_server_extra.odl
	$(INSTALL) -D -p -m 0644 odl/$(COMPONENT)_mapping.odl $(PKGDIR)/etc/amx/tr181-device/extensions/01_device-ssh-server_mapping.odl
ifeq ($(CONFIG_GATEWAY),y)
	$(INSTALL) -D -p -m 0644 odl/defaults.d/ssh_server_defaults-gw.odl $(PKGDIR)/etc/amx/ssh_server/ssh_server_defaults-gw.odl
endif
ifeq ($(CONFIG_ACCESSPOINT),y)
	$(INSTALL) -D -p -m 0644 odl/defaults.d/ssh_server_defaults-ap.odl $(PKGDIR)/etc/amx/ssh_server/ssh_server_defaults-ap.odl
endif
ifeq ($(CONFIG_GATEWAY),y)
	$(INSTALL) -d -m 0755 $(PKGDIR)/etc/amx/ssh_server/defaults.d
	rm -f $(PKGDIR)/etc/amx/ssh_server/defaults.d/01_defaults_main.odl
	ln -sfr $(PKGDIR)/etc/amx/ssh_server/ssh_server_defaults-gw.odl $(PKGDIR)/etc/amx/ssh_server/defaults.d/01_defaults_main.odl
endif
ifeq ($(CONFIG_ACCESSPOINT),y)
ifneq ($(CONFIG_GATEWAY),y)
	$(INSTALL) -d -m 0755 $(PKGDIR)/etc/amx/ssh_server/defaults.d
	rm -f $(PKGDIR)/etc/amx/ssh_server/defaults.d/01_defaults_main.odl
	ln -sfr $(PKGDIR)/etc/amx/ssh_server/ssh_server_defaults-ap.odl $(PKGDIR)/etc/amx/ssh_server/defaults.d/01_defaults_main.odl
endif
endif
	$(INSTALL) -D -p -m 0644 output/$(MACHINE)/object/ssh-server.so $(PKGDIR)/usr/lib/amx/ssh_server/ssh_server.so
	$(INSTALL) -d -m 0755 $(PKGDIR)$(BINDIR)
	rm -f $(PKGDIR)$(BINDIR)/ssh_server
	ln -sfr $(PKGDIR)$(BINDIR)/amxrt $(PKGDIR)$(BINDIR)/ssh_server
	$(INSTALL) -D -p -m 0755 scripts/ssh-server.sh $(PKGDIR)$(INITDIR)/$(COMPONENT)
	$(INSTALL) -D -p -m 0755 scripts/reset_stop_ssh.sh $(PKGDIR)/usr/bin/reset_hard_ssh
	$(INSTALL) -D -p -m 0755 scripts/reset_stop_ssh.sh $(PKGDIR)/usr/bin/reset_soft_ssh
	cd $(PKGDIR) && $(TAR) -czvf ../$(COMPONENT)-$(VERSION).tar.gz .
	cp $(PKGDIR)../$(COMPONENT)-$(VERSION).tar.gz .
	make -C packages

changelog:
	$(call create_changelog)

doc:
	$(eval ODLFILES += odl/ssh_server_definition.odl)

	mkdir -p output/xml
	mkdir -p output/html
	mkdir -p output/confluence
	amxo-cg -Gxml,output/xml/$(COMPONENT).xml $(or $(ODLFILES), "")
	amxo-xml-to -x html -o output-dir=output/html -o title="$(COMPONENT)" -o version=$(VERSION) -o sub-title="Datamodel reference" output/xml/*.xml
	amxo-xml-to -x confluence -o output-dir=output/confluence -o title="$(COMPONENT)" -o version=$(VERSION) -o sub-title="Datamodel reference" output/xml/*.xml

test:
	$(MAKE) -C test run
	$(MAKE) -C test coverage

.PHONY: all clean changelog install package doc test