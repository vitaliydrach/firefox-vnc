#!/bin/bash
# Start LXDE with a transient DBus session and Firefox

export DISPLAY=:0
export XAUTHORITY=/home/user/.Xauthority
export XDG_RUNTIME_DIR=/run/user/1000

# Start LXDE inside a transient DBus session
/usr/bin/dbus-launch --exit-with-session /usr/bin/startlxde &

# Give LXDE a moment to initialize
sleep 2

# Start Firefox (non-Snap, from tar.xz)
firefox &

# Wait for background processes
wait
