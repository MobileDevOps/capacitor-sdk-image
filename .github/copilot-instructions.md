# Copilot Instructions

## Project Overview

Docker image to build Android apps from Capacitor and Ionic web projects, published as `mobiledevops/capacitor-sdk-image` on Docker Hub. It extends `mobiledevops/android-sdk-image`; `react-native-sdk-image` and `flutter-sdk-image` are sibling projects with the same structure.

The image contains the command `capacitor-build` (source: `bin/capacitor-build`). It installs the dependencies, builds the web app, syncs Capacitor, runs Gradle and optionally signs the app.

## Conventions

- Keep the image the same for amd64 and arm64 users.
- Pin every version. Verify downloads with a checksum.
- `capacitor-build` has to work with every web framework and with npm, Yarn and pnpm. Don't add steps that only fit one of them.
- Never print signing passwords in the build output.
- Don't install files that builds need into `$HOME`: GitHub Actions sets another `HOME` in job containers.

## Testing

- `make lint` runs ShellCheck on the shell scripts
- `make test` builds the image, and creates and builds a sample app in it
- The test fails if the build downloads SDK packages. Add them to the Dockerfile.

## Important Context

- The Git tag of a release is the image tag and has to be the Capacitor version.
- The version numbers are repeated in `README.md`.
