# Security policy

## Reporting a vulnerability

Please do not open a public issue for a vulnerability.

Report it privately with GitHub: open the
[Security tab](https://github.com/Adsdworld/container-browser/security) of this
repository and choose **Report a vulnerability**. Say what you found, how to
reproduce it and which version of the image you used.

You get an answer within 14 days. A vulnerability of medium severity or higher
(CVSS 4.0 or more) is fixed within 60 days, and the fix is published in a release
whose notes name it. You are credited unless you prefer not to be.

## What is covered

- the image and its script (`start.sh`, `Dockerfile`);
- the workflows that build and publish the image.

The browser, the Playwright MCP server, noVNC and the other packages come from
their own projects: report their vulnerabilities to them. A vulnerability in how
this image assembles them is covered here.

## What is not a vulnerability

- The browser runs with `--no-sandbox`, because Chromium's sandbox needs
  privileges a container does not have by default. Isolation is the container's:
  run it with no extra capability, and in front of a firewall.
- Anyone who reaches port 8931 drives the browser, with the sessions it is
  signed in to; anyone who reaches port 6080 and knows the password sees and
  controls it. Publish neither to an untrusted network, and set
  `--allowed-hosts` and `--allowed-origins`.
- The password of the noVNC page is 8 random characters, kept in
  `/browser/vnc-password`: it keeps casual access out, not a determined attacker.

## Supported versions

The latest release, and the image built from `main`.
