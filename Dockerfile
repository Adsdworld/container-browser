FROM mcr.microsoft.com/playwright/mcp:latest
USER 0:0
RUN apt-get update \
 && apt-get install -y --no-install-recommends xvfb x11vnc novnc websockify \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix
COPY --chmod=755 start.sh /usr/local/bin/start.sh
ENV DISPLAY=:99
USER 1000:1000
ENTRYPOINT ["/usr/bin/tini", "-s", "--", "/usr/local/bin/start.sh"]
