# container-browser

A headed Chromium driven by the Playwright MCP server, with a virtual display (Xvfb) and a noVNC page on port 6080, so a person can sign in once and the profile stays in `/browser/profile`.

The image is published as `ghcr.io/adsdworld/container-browser:latest`.

Usage: mount `/browser` for the profile and the VNC password file `/browser/vnc-password` (created with 8 random characters when it is missing), then pass the Playwright MCP options as the command, for example `--host 0.0.0.0 --port 8931`.

## Ecosystem

Part of a set of containers around [container-agent-claude](https://github.com/Adsdworld/container-agent-claude),
which runs Claude Code as an autonomous agent in a Docker container or on Kubernetes:

- [container-firewall](https://github.com/Adsdworld/container-firewall): restricts the network of the agent's container
- [container-backup](https://github.com/Adsdworld/container-backup): keeps a versioned copy of the agent's folders, out of its reach
- [container-agent-to-agent](https://github.com/Adsdworld/container-agent-to-agent): lets other agents reach it over the A2A protocol
