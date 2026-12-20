# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/). The versions follow the Capacitor version that the image is prepared for.

## [Unreleased]

## [9.2.0] - 2026-12-20

### Added

- Image for `linux/amd64` and `linux/arm64`, based on `mobiledevops/android-sdk-image:37.0.0`
- Node.js 26.15.1 with npm, and Yarn and pnpm via Corepack 0.37.0
- OpenJDK 21 as default Java version
- `capacitor-build` command that installs the dependencies, builds the web app, syncs Capacitor and runs Gradle. It creates a debug APK, or a release APK or AAB, and optionally signs the app.

[Unreleased]: https://github.com/MobileDevOps/capacitor-sdk-image/compare/9.2.0...HEAD
[9.2.0]: https://github.com/MobileDevOps/capacitor-sdk-image/releases/tag/9.2.0
