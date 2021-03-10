#!/bin/sh

case $1 in
    start|boot)
        mkdir -p /etc/config/ssh-server/
	ssh_server -D
        ;;
    stop)
        if [ -f /var/run/ssh-server.pid ]; then
            kill `cat /var/run/ssh-server.pid`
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
