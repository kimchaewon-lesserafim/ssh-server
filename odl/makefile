all: ssh_server.odl

ssh_server.odl:  %: %.m4
	m4 -P -DSSH_SERVER_SOP=$(CONFIG_SAH_AMX_SSH_SERVER_SOP) -DSTAGINGDIR=$(STAGINGDIR) $(<) > $(@)

clean:
	rm -f ssh_server.odl 

.PHONY: all clean
 
