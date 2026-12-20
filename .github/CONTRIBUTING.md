# Contributing

Thank you for your interest in contributing! Please follow the [code of conduct](CODE_OF_CONDUCT.md).

## Development setup

You need Docker, `make` and [ShellCheck](https://www.shellcheck.net).

1. Fork and clone the repository
2. Create a branch from `master`
3. Check the shell scripts: `make lint`
4. Build the image and the sample app: `make test`

## Update the versions

1. Set `CAPACITOR_VERSION` in the [Dockerfile](../Dockerfile) to the new [Capacitor version](https://www.npmjs.com/package/@capacitor/core).
2. Set `NODE_VERSION` to the newest LTS version that Capacitor supports, and both checksums to the `linux-x64.tar.gz` and `linux-arm64.tar.gz` values of `https://nodejs.org/dist/v<version>/SHASUMS256.txt`.
3. Run `make test`. It fails if the build of the sample app downloads SDK packages that are missing in the image.
4. Update the versions in `README.md` and `CHANGELOG.md`.

## Pull requests

- Discuss larger changes in an issue first
- Add your change to `CHANGELOG.md` under `[Unreleased]`
- The shell scripts have to pass `make lint`
- The image has to build and pass the test on amd64 and arm64

## Release

Maintainers push a Git tag with the Capacitor version, for example `9.2.0`. The release workflow publishes the image with this tag and as `latest` to Docker Hub.
