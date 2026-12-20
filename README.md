![Capacitor Docker Image: build Android apps from Capacitor and Ionic projects with one command](docs/images/social-preview.png)

# Docker image for Capacitor

[![Build](https://github.com/MobileDevOps/capacitor-sdk-image/actions/workflows/staging.yaml/badge.svg)](https://github.com/MobileDevOps/capacitor-sdk-image/actions/workflows/staging.yaml)
[![Docker image version](https://img.shields.io/docker/v/mobiledevops/capacitor-sdk-image?sort=semver&label=version)](https://hub.docker.com/r/mobiledevops/capacitor-sdk-image/tags)
[![Docker pulls](https://img.shields.io/docker/pulls/mobiledevops/capacitor-sdk-image)](https://hub.docker.com/r/mobiledevops/capacitor-sdk-image)
[![License: MIT](https://img.shields.io/github/license/MobileDevOps/capacitor-sdk-image)](LICENSE)

Turn your web app into an Android app with one command. The image contains Node.js, the Android SDK, OpenJDK and Gradle, and builds [Capacitor](https://capacitorjs.com) and [Ionic](https://ionicframework.com) projects on your machine or in your CI pipeline. You don't need Android Studio.

It works with every web framework that builds static files, such as Angular, React, Vue and Svelte, and with npm, Yarn and pnpm.

## Quick start

Run this in the root folder of your Capacitor project:

```sh
docker run --rm -v "$PWD:/home/mobiledevops/app" \
  -v /home/mobiledevops/app/node_modules \
  mobiledevops/capacitor-sdk-image:9.2.0 \
  capacitor-build
```

You get an APK that you can install on your phone: `android/app/build/outputs/apk/debug/app-debug.apk`.

The second `-v` keeps the `node_modules` folder of the container in a temporary volume. Your own `node_modules` folder doesn't change, because it can contain programs that only run on your operating system.

### Your web app doesn't use Capacitor yet?

Add it once. `--web-dir` is the folder that your build creates, for example `dist` or `build`:

```sh
npm install @capacitor/core @capacitor/android
npm install --save-dev @capacitor/cli
npx cap init "My App" com.example.myapp --web-dir dist
```

Then run the command from the quick start.

## Build your app with `capacitor-build`

`capacitor-build` runs all steps from the source code to the app:

1. Installs the dependencies from your lock file with npm, Yarn or pnpm
2. Builds the web app with the `build` script of your `package.json`
3. Creates the `android` folder, if your project has none
4. Copies the web app and the plugins into the Android project with `cap sync`
5. Builds the app with Gradle, and signs it if you provide a key

| Command | Result |
|---|---|
| `capacitor-build` | Debug APK to install and test |
| `capacitor-build --release` | Release APK |
| `capacitor-build --aab` | Release app bundle (AAB) for Google Play |

| Option | Description |
|---|---|
| `--script <name>` | Uses another script of your `package.json` to build the web app, for example `generate` for Nuxt |
| `--skip-install` | Doesn't install the dependencies |
| `--skip-web` | Doesn't build the web app |
| `-- <arguments>` | Passes all further arguments to Gradle |

You can also run every step yourself. `node`, `npm`, `yarn`, `pnpm`, `npx cap` and `./gradlew` work as usual in the image.

### Sign your release

Set these environment variables, and `--release` and `--aab` sign the app. You don't have to change your `build.gradle`:

| Variable | Description |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Content of your key store, base64 encoded. Made for CI secrets. |
| `ANDROID_KEYSTORE_FILE` | Path to your key store in the container, instead of `ANDROID_KEYSTORE_BASE64` |
| `ANDROID_KEYSTORE_PASSWORD` | Password of the key store |
| `ANDROID_KEY_ALIAS` | Alias of the key |
| `ANDROID_KEY_PASSWORD` | Password of the key, if it differs from the password of the key store |

`base64 < release.keystore | tr -d '\n'` prints the value for `ANDROID_KEYSTORE_BASE64`. A wrong password or alias stops the command before the build starts.

Signed APKs end with `-signed.apk`. App bundles keep their name.

## What's inside

| Component | Version |
|---|---|
| Node.js | 26.15.1 LTS |
| npm | 11.21.3 |
| Yarn, pnpm | version of your app, via [Corepack](https://github.com/nodejs/corepack) 0.37.0 |
| OpenJDK | 21 (default), 25 |
| Android SDK Build Tools | 37.0.0, 36.1.0, 36.0.0 |
| Base image | [mobiledevops/android-sdk-image:37.0.0](https://github.com/MobileDevOps/android-sdk-image) |

The base image adds Ubuntu 26.04 LTS, Gradle 9.9.4 and the Android SDK platforms 37.2, 37.0, 36.1 and 36. Its [README](https://github.com/MobileDevOps/android-sdk-image#whats-inside) lists all components.

Capacitor itself is not part of the image, because it is an npm dependency of your app. The image contains the SDK packages that a new app of Capacitor 9.2.0 uses, so the build doesn't download them.

### Tags

[Image tags](https://hub.docker.com/r/mobiledevops/capacitor-sdk-image/tags) follow the [Capacitor version](https://github.com/ionic-team/capacitor/releases) that the image is prepared for. `latest` points to the most recent release. Use a fixed version in your CI, so that a new release doesn't change your build.

## Use it in your CI

The examples build a signed app bundle for Google Play. Save the values from [Sign your release](#sign-your-release) as secrets of your CI. Without them, the app bundle is not signed.

### GitHub Actions

```yaml
# .github/workflows/build.yaml
name: Build

on: push

jobs:
  build:
    runs-on: ubuntu-latest
    container: mobiledevops/capacitor-sdk-image:9.2.0
    steps:
      - uses: actions/checkout@v7
      - run: capacitor-build --aab
        env:
          ANDROID_KEYSTORE_BASE64: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
          ANDROID_KEYSTORE_PASSWORD: ${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
          ANDROID_KEY_ALIAS: ${{ secrets.ANDROID_KEY_ALIAS }}
      - uses: actions/upload-artifact@v7
        with:
          name: app
          path: android/app/build/outputs/bundle/release/*.aab
```

[Running jobs in a container](https://docs.github.com/en/actions/how-tos/write-workflows/choose-where-workflows-run/run-jobs-in-a-container)

### GitLab CI/CD

```yaml
# .gitlab-ci.yml
image: mobiledevops/capacitor-sdk-image:9.2.0

stages:
  - build

release_build:
  stage: build
  script:
    - capacitor-build --aab
  artifacts:
    paths:
      - android/app/build/outputs/bundle/release/*.aab
```

GitLab passes [CI/CD variables](https://docs.gitlab.com/ci/variables/) to the job by itself. · [Docker executor](https://docs.gitlab.com/runner/executors/docker/)

### CircleCI

```yaml
# .circleci/config.yml
version: 2.1

jobs:
  build:
    docker:
      - image: mobiledevops/capacitor-sdk-image:9.2.0
    steps:
      - checkout
      - run:
          name: Android build
          command: capacitor-build --aab
      - store_artifacts:
          path: android/app/build/outputs/bundle/release

workflows:
  build:
    jobs:
      - build
```

[Docker execution environment](https://circleci.com/docs/guides/execution-managed/using-docker/)

### Travis CI

Travis CI can't run a job directly in a Docker image, so start the container yourself:

```yaml
# .travis.yml
services:
  - docker

script:
  - docker run --rm -v "$PWD:/home/mobiledevops/app"
    -e ANDROID_KEYSTORE_BASE64 -e ANDROID_KEYSTORE_PASSWORD -e ANDROID_KEY_ALIAS
    mobiledevops/capacitor-sdk-image:9.2.0 capacitor-build --aab
```

[Docker on Travis CI](https://docs.travis-ci.com/user/docker/)

## Make it faster

Every new container downloads Gradle and the Android libraries again. Keep them in a Docker volume on your machine:

```sh
docker run --rm -v "$PWD:/home/mobiledevops/app" \
  -v /home/mobiledevops/app/node_modules \
  -v capacitor-gradle:/home/mobiledevops/.gradle \
  mobiledevops/capacitor-sdk-image:9.2.0 \
  capacitor-build
```

## Choose the Java version

JDK 21 is the default, because Capacitor compiles its Android code for Java 21. For JDK 25, add `-e JAVA_HOME=/usr/lib/jvm/default-jdk` to `docker run`. It needs a Gradle wrapper of version 9.1 or newer.

## Add more SDK packages

The SDK licenses are already accepted, so the Android Gradle Plugin downloads other SDK packages that your app needs during the build.

To avoid the download in every build, create your own image:

```dockerfile
FROM mobiledevops/capacitor-sdk-image:9.2.0

RUN sdkmanager "platforms;android-35"
```

`sdkmanager --list` shows all available packages.

## Solve common problems

| Message | Solution |
|---|---|
| `ERR_PNPM_IGNORED_BUILDS` | pnpm asks you to allow the install scripts of your dependencies. Run `pnpm approve-builds` once and commit the changed file. |
| `npm ci` can only install packages when your `package.json` and `package-lock.json` are in sync | Run `npm install` and commit the changed `package-lock.json` |
| `Could not find the web assets directory` | Set `webDir` in your `capacitor.config` file to the folder that your build creates |

## Run it on arm64

The image is available for `linux/amd64` and `linux/arm64`. Docker selects the right one for your machine.

Google publishes some Android SDK tools only for x86_64, for example `aidl` and `zipalign`. The arm64 image contains the libraries for these tools, but your host has to emulate x86_64:

- **Docker Desktop:** works by default.
- **Linux on arm64:** install the emulation once with

  ```sh
  docker run --privileged --rm tonistiigi/binfmt --install amd64
  ```

## Development

| Command | Description |
|---|---|
| `make build` | Builds the image for your machine |
| `make lint` | Checks the shell scripts with [ShellCheck](https://www.shellcheck.net) |
| `make test` | Builds the image and uses it to create, build and sign a [sample app](test/run.sh) |
| `make run` | Opens a shell in the image |
| `make social-preview` | Renders the [image](docs/images/social-preview.html) at the top of this page with Google Chrome |

Every pull request builds and tests the image on amd64 and arm64. Pushing a Git tag publishes the image to Docker Hub.

Contributions are welcome. Please read the [contributing guide](.github/CONTRIBUTING.md) and the [code of conduct](.github/CODE_OF_CONDUCT.md) first. The [changelog](CHANGELOG.md) lists all changes.

## License

[MIT](LICENSE)
