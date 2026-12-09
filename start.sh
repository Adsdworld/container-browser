#!/bin/sh
set -e
rm -f /tmp/.X99-lock /browser/profile/Singleton*
Xvfb :99 -screen 0 1280x900x24 -nolisten tcp &
until [ -e /tmp/.X11-unix/X99 ]; do sleep 0.2; done
x11vnc -display :99 -localhost -forever -shared -quiet -passwdfile /browser/vnc-password &
websockify --web /usr/share/novnc 6080 localhost:5900 &
exec node /app/cli.js --browser chromium --no-sandbox --user-data-dir /browser/profile "$@"
