include makefile.inc

NOW = $(shell date +"%Y-%m-%d(%H:%M:%S %z)")

# Extra destination directories
PKGDIR = ./output/$(MACHINE)/pkg/

# helper functions - used in multiple targets
define install_to
	$(INSTALL) -D -p -m 0644 odl/ssh_server.odl $(1)/etc/amx/ssh_server/ssh_server.odl
	$(INSTALL) -D -p -m 0644 odl/ssh_server_definition.odl $(1)/etc/amx/ssh_server/ssh_server_definition.odl
	$(INSTALL) -D -p -m 0644 odl/ssh_server_defaults.odl $(1)/etc/amx/ssh_server/ssh_server_defaults.odl
	$(INSTALL) -D -p -m 0644 odl/ssh_server_uci.odl $(1)/etc/amx/ssh_server/ssh_server_uci.odl
	$(INSTALL) -D -p -m 0644 output/$(MACHINE)/object/amx-ssh-server.so.$(VERSION) $(1)/usr/lib/amx/ssh_server/ssh_server.so.$(VERSION)
	$(INSTALL) -d -m 0755 $(1)$(BINDIR)
endef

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
	$(call install_to,$(DEST))
	ln -sfr $(DEST)/usr/lib/amx/ssh_server/ssh_server.so.$(VERSION) $(DEST)/usr/lib/amx/ssh_server/ssh_server.so.$(VMAJOR)
	ln -sfr $(DEST)/usr/lib/amx/ssh_server/ssh_server.so.$(VERSION) $(DEST)/usr/lib/amx/ssh_server/ssh_server.so
	ln -sfr $(DEST)$(BINDIR)/amxrt $(DEST)$(BINDIR)/ssh_server

package: all
	$(call install_to,$(PKGDIR))
	cd $(PKGDIR) && $(TAR) -czvf ../$(COMPONENT)-$(VERSION).tar.gz .
	cp $(PKGDIR)../$(COMPONENT)-$(VERSION).tar.gz .
	make -C packages

changelog:
	$(call create_changelog)

test:
	$(MAKE) -C test run
	$(MAKE) -C test coverage

.PHONY: all clean changelog install package test
