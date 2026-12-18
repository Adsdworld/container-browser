#!/bin/bash
# Starts the image and checks what it promises: the noVNC page, the password
# file, the MCP server, and a browser that opens a page.
# Usage: tests/smoke.sh <image>
set -euo pipefail

image=${1:?usage: tests/smoke.sh <image>}
name=browser-smoke
port=18931
dir=$(mktemp -d)
chmod 777 "$dir"
# The profile belongs to the browser user, so it is emptied from a container.
cleanup() {
    docker rm -f "$name" > /dev/null 2>&1 || true
    docker run --rm --user 0:0 -v "$dir:/browser" --entrypoint sh "$image" -c 'rm -rf /browser/* /browser/.[!.]*' > /dev/null 2>&1 || true
    rm -rf "$dir"
}
trap cleanup EXIT

docker run -d --name "$name" --shm-size 1g -p "127.0.0.1:$port:8931" -p 127.0.0.1:16080:6080 \
    -v "$dir:/browser" "$image" --host 0.0.0.0 --port 8931 --allowed-hosts "127.0.0.1:$port" > /dev/null

for _ in $(seq 60); do
    curl -fsS -o /dev/null "http://127.0.0.1:$port/mcp" 2> /dev/null && break
    if [ "$(docker inspect -f '{{.State.Running}}' "$name")" != true ]; then docker logs "$name"; exit 1; fi
    sleep 1
done

# The noVNC page answers, and the password file has 8 characters.
curl -fsS http://127.0.0.1:16080/vnc.html | grep -qi novnc
test "$(docker exec "$name" sh -c 'wc -c < /browser/vnc-password')" -eq 8
test "$(docker exec "$name" stat -c %a /browser/vnc-password)" = 600

# The MCP server answers, and drives a browser that opens a page.
url="http://127.0.0.1:$port/mcp"
header=(-H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream')
session=$(curl -fsS -D - -o /dev/null "${header[@]}" -X POST "$url" \
    -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"smoke","version":"1"}}}' \
    | tr -d '\r' | awk -F': ' 'tolower($1)=="mcp-session-id"{print $2}')
test -n "$session"
curl -fsS -o /dev/null "${header[@]}" -H "mcp-session-id: $session" -X POST "$url" \
    -d '{"jsonrpc":"2.0","method":"notifications/initialized"}'
reply=$(curl -fsS -m 90 "${header[@]}" -H "mcp-session-id: $session" -X POST "$url" \
    -d '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"browser_navigate","arguments":{"url":"about:blank"}}}')
echo "$reply" | grep -q '"result"'
if echo "$reply" | grep -q '"isError":true'; then echo "$reply"; exit 1; fi

# A restart on the same volume starts again (stale locks are removed).
docker restart "$name" > /dev/null
for _ in $(seq 60); do
    curl -fsS -o /dev/null "http://127.0.0.1:$port/mcp" 2> /dev/null && break
    sleep 1
done
curl -fsS http://127.0.0.1:16080/vnc.html | grep -qi novnc
echo "smoke test passed"
