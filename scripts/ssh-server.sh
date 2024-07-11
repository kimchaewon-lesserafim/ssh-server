#!/bin/sh
source /usr/lib/amx/scripts/amx_init_functions.sh
name="ssh_server"

case $1 in
    start|boot)
        if [ ! -d /etc/config/ssh_server ]; then
            mkdir -p /etc/config/ssh_server/odl
        fi
        $(. /etc/init.d/dropbear 2>/dev/null && hk_generate_as_needed)
        for file in /etc/dropbear/*_key; do
            dest="/etc/config/ssh_server/$(basename $file)"
            if [ ! -f "$dest" ]; then
                mv "$file" "$dest"
            else
                rm "$file"
            fi
        done
        ssh_server -D /etc/amx/ssh_server/ssh_server.odl
        ;;
    stop|shutdown)
        process_stop_shutdown ${name} 5
        ;;
    debuginfo)
        ubus-cli "SSH.?"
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
