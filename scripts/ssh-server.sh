#!/bin/sh
name="ssh_server"

case $1 in
    start|boot)
        #########################################################################
        # Temporary to mitigate migration issues due to changes in DM.          #
        # This should be removed once BaRT or another mechanism is implemented. #
        #########################################################################
        configuration_odl="/etc/config/ssh_server/odl/ssh_server.odl";
        if [ -f $configuration_odl ]; then
            logger -t "sshserver" "WARNING: Configuration migration workaround"
            sed -i 's/Ipv6AllowedSourcePrefix/IPv6AllowedSourcePrefix/g' $configuration_odl
            sed -i 's/ActivationDuration/AutoDisableDuration/g' $configuration_odl
            sed -i 's/IPv4AllowEmptySourcePrefix/AllowAllIPv4/g' $configuration_odl
            sed -i 's/IPv6AllowEmptySourcePrefix/AllowAllIPv6/g' $configuration_odl
        fi
        #########################################################################

        if [ ! -d /etc/config/ssh_server ]; then
            mkdir -p /etc/config/ssh_server/odl
        fi
        $(. /etc/init.d/dropbear 2>/dev/null && hk_generate_as_needed)
        ssh_server -D /etc/amx/ssh_server/ssh_server.odl
        ;;
    stop|shutdown)
        if [ -f /var/run/${name}.pid ]; then
            kill `cat /var/run/${name}.pid`
        else
            killall ${name}
        fi
        ;;
    debuginfo)
        echo "debuginfo for SSH server"
        ;;
    restart)
        $0 stop
        $0 start
        ;;
    log)
        echo "TODO log ssh_server plugin"
        ;;
    *)
        echo "Usage : $0 [start|boot|stop|debuginfo|log]"
        ;;
esac
