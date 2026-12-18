#!/bin/sh
set -e
# dash, the sh of this image, has ulimit -n
# shellcheck disable=SC3045
ulimit -n 4096
rm -f /tmp/.X99-lock /tmp/.X11-unix/X99 /browser/profile/Singleton*
if [ ! -s /browser/vnc-password ]; then
    (umask 077 && tr -dc A-Za-z0-9 < /dev/urandom | head -c 8 > /browser/vnc-password)
fi
Xvfb :99 -screen 0 1280x900x24 -nolisten tcp &
until [ -e /tmp/.X11-unix/X99 ]; do sleep 0.2; done
x11vnc -display :99 -localhost -forever -shared -quiet -passwdfile /browser/vnc-password &
websockify --web /usr/share/novnc 6080 localhost:5900 &
exec node /app/cli.js --browser chromium --no-sandbox --user-data-dir /browser/profile "$@"
