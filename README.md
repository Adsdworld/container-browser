# container-browser

[![Image](https://github.com/Adsdworld/container-browser/actions/workflows/image.yml/badge.svg?branch=main)](https://github.com/Adsdworld/container-browser/actions/workflows/image.yml)
[![License](https://img.shields.io/github/license/Adsdworld/container-browser)](LICENSE)
[![Container image](https://img.shields.io/badge/ghcr.io-container--browser-blue?logo=docker)](https://github.com/Adsdworld/container-browser/pkgs/container/container-browser)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/18355/badge)](https://www.bestpractices.dev/projects/18355)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/Adsdworld/container-browser/badge)](https://scorecard.dev/viewer/?uri=github.com/Adsdworld/container-browser)

**A real Chromium that an AI agent drives over MCP, and that a person signs in to once.**

The agent gets a browser through the [Playwright MCP server](https://github.com/microsoft/playwright-mcp). The sign-in (WhatsApp Web, a mailbox, any site that asks for a person) is done by you, once, in a web page; the profile stays in a volume, so the agent finds itself signed in after every restart.

## Quick start

```yaml
services:
  browser:
    image: ghcr.io/adsdworld/container-browser:latest
    command:
      - --shared-browser-context
      - --host=0.0.0.0
      - --port=8931
      - --allowed-hosts=browser:8931
      - --allowed-origins=https://web.whatsapp.com;https://*.whatsapp.net   # the sites the agent may open
    shm_size: 1gb
    ports:
      - "6080:6080"                 # the sign-in page, for you only
    volumes:
      - ./browser:/browser          # the profile and the password of the page
    restart: unless-stopped
```

The agent (or any MCP client) uses `http://browser:8931/mcp`. To sign in, open `http://localhost:6080/vnc.html` and give the password in `./browser/vnc-password` (8 random characters, created at the first start). The page shows the browser; sign in as you would on your own computer.

`--allowed-origins` limits the sites the browser may reach, and `--allowed-hosts` the clients that may ask for it: set both. Anything after the image name is an option of the Playwright MCP server. Do not publish port 6080 to the internet.

## Ecosystem

Part of a set of containers around [container-agent-claude](https://github.com/Adsdworld/container-agent-claude),
which runs Claude Code as an autonomous agent in a Docker container or on Kubernetes:

- [container-firewall](https://github.com/Adsdworld/container-firewall): limits what the agent reaches, by address or by domain, and cannot be changed by it
- [container-backup](https://github.com/Adsdworld/container-backup): keeps a versioned copy of the agent's folders, out of its reach
- [container-agent-to-agent](https://github.com/Adsdworld/container-agent-to-agent): lets other agents reach it over the A2A protocol

## What is inside

A headed Chromium (not headless, so sites treat it as a normal browser), the Playwright MCP server, a virtual display (Xvfb) and a noVNC page on port 6080. The image is `ghcr.io/adsdworld/container-browser:latest`. `/browser/profile` holds the browser profile and `/browser/vnc-password` the password of the page.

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
