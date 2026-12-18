# container-browser

A headed Chromium driven by the Playwright MCP server, with a virtual display (Xvfb) and a noVNC page on port 6080, so a person can sign in once and the profile stays in `/browser/profile`.

The image is published as `ghcr.io/adsdworld/container-browser:latest`.

Usage: mount `/browser` for the profile and the VNC password file `/browser/vnc-password` (created with 8 random characters when it is missing), then pass the Playwright MCP options as the command, for example `--host 0.0.0.0 --port 8931`.

## Memory and CPU

Measured on one agent (a Claude Code agent driving WhatsApp Web through this image), on a 4-core host:

| Container | Memory |
|---|---|
| the agent, idle | 36 MB |
| the firewall in front of it | 9 MB |
| this browser | 700 MB to 1 GB |

The browser is 90 % of the stack. Without a page it takes about 200 MB (Chromium, Xvfb, the MCP server, noVNC); the sign-in page of WhatsApp Web brings it to about 470 MB, and the signed-in page to 700 MB or more. CPU is a peak while a page loads (6 CPU-seconds in the first 20 seconds), then about 5 % of one core when the page is idle.

The MCP server (`node`) grows with use: 73 MB at start, about 270 MB after an hour of agent use. `NODE_OPTIONS=--max-old-space-size=128` caps its heap.

### Limit it

Nothing is limited by default. Give the browser a ceiling, so a runaway page restarts the container instead of exhausting the host:

```yaml
  browser:
    image: ghcr.io/adsdworld/container-browser:latest
    shm_size: 1gb          # Chromium needs it, or pages crash
    mem_limit: 1500m       # above the 1 GB seen with a signed-in page
    cpus: 1.0              # the load peak takes a little longer
    restart: unless-stopped
    environment:
      NODE_OPTIONS: --max-old-space-size=128
```

Keep `mem_limit` above what your page needs: under it, the page crashes. Check with `docker stats`.

### Other browsers

Tested on the same page, three runs or more each, in this image's conditions:

| Browser | Memory after load | Image |
|---|---|---|
| Chromium (this image) | 465 to 475 MB | as is |
| Brave 159 | about 460 to 490 MB | +650 MB |
| Firefox (Playwright build) | 613 to 634 MB | +174 MB |

Brave shares Chromium's engine and process model, and gains nothing here. Firefox uses 150 MB more. Chromium flags that looked useful (no GPU, no audio service, no extensions) made no measurable difference. What costs is the page itself.

A browser per agent is the safe choice: `--shared-browser-context` shares one signed-in context between the clients of a server, so do not share a server between agents that must not see each other's sessions. Agents that do not browse need no browser: leaving it out saves 700 MB or more.
