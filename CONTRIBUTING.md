# Contributing

Thank you for helping. This page tells you how to get the software, how to give
feedback and how to propose a change.

## Get it

The image is `ghcr.io/adsdworld/container-browser`, and the source is this
repository. The [README](README.md) shows a Compose file and how to sign in.

## Give feedback

- **A bug:** open an [issue](https://github.com/Adsdworld/container-browser/issues/new/choose)
  with the bug report form: the version of the image, your options, what you did,
  what you expected and what happened. Reports and answers stay public.
- **An idea or a question:** open an issue too. Existing ideas are listed there.
- **A vulnerability:** do not open an issue, see [SECURITY.md](SECURITY.md).

You can write in English or in French; the documentation and the code are in English.

## Propose a change

1. Fork the repository and make a branch from `main`.
2. Make the change, small and with a clear purpose.
3. Open a pull request that says what changes and why. A maintainer reviews it,
   and it is merged when the checks pass.

### What a change must have

- **The script** (`start.sh`) passes `bash -n` and
  [ShellCheck](https://www.shellcheck.net) without warning, and the `Dockerfile`
  passes [hadolint](https://github.com/hadolint/hadolint).
- **A test for any new behaviour**, in `tests/smoke.sh`: a new option, a new
  file or a new port comes with a check that starts the container and sees it
  work. A fixed bug comes with a test that fails without the fix.
- **Documentation:** the README says what changed, in the same pull request.
- **Plain, simple code.** Prefer removing a feature to keeping a compatibility
  layer nobody asked for.

### Build and test

```bash
docker build -t container-browser:test .
tests/smoke.sh container-browser:test     # starts a container, needs Docker and curl
shellcheck start.sh tests/smoke.sh
```

The same checks run on every pull request, and the image is published only when
they pass.
