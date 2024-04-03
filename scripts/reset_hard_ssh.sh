#!/bin/sh

echo "Stopping ssh-server due to reset_hard..."

# Stop SSH server
/etc/init.d/ssh-server stop
