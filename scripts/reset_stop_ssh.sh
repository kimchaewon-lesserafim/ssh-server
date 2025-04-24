#!/bin/sh

echo "Stopping ssh-server due to reset"

# Stop SSH server
# Note:  the 'sleep' permit to execute the end of the reset script before closing the connection
(sleep 1 && /etc/init.d/ssh-server stop )&
