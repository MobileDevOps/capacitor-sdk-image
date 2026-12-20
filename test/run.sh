#!/bin/bash
# Runs inside the image: checks the tools, creates a new Capacitor sample app and builds it
# with capacitor-build.
set -euo pipefail

uname -m
java -version
java -version 2>&1 | grep 'version "21\.'
node --version
npm --version
yarn --version
pnpm --version
sdkmanager --list_installed

# A new web app with Capacitor, the same way as in the README
cd "$HOME/app"
npm create --yes vite@latest sample -- --template vue-ts --no-interactive
cd sample
npm install "@capacitor/core@$CAPACITOR_VERSION" "@capacitor/android@$CAPACITOR_VERSION"
npm install --save-dev "@capacitor/cli@$CAPACITOR_VERSION"
npx cap init Sample net.mobiledevops.sample --web-dir dist

outputs="android/app/build/outputs"
capacitor-build "$@" 2>&1 | tee /tmp/build.log
test -s "$outputs/apk/debug/app-debug.apk"

# The app has to contain the web app
unzip -l "$outputs/apk/debug/app-debug.apk" > /tmp/files.txt
grep assets/public/index.html /tmp/files.txt

# The image has to contain all SDK packages of a new app
if grep -E "^(Preparing \"Install|Installing) " /tmp/build.log | grep -v "dependencies"; then
  echo "The build downloaded SDK packages that are missing in the image" >&2
  exit 1
fi

# Signed release builds
export ANDROID_KEYSTORE_PASSWORD="sample-password" ANDROID_KEY_ALIAS="sample"
keytool -genkeypair -keystore /tmp/sample.keystore -storepass "$ANDROID_KEYSTORE_PASSWORD" \
  -alias "$ANDROID_KEY_ALIAS" -keyalg RSA -keysize 2048 -validity 1 -dname "CN=Sample"
ANDROID_KEYSTORE_FILE=/tmp/sample.keystore capacitor-build --release --skip-install
"$ANDROID_HOME/build-tools/37.0.0/apksigner" verify --print-certs "$outputs/apk/release/app-release-signed.apk" \
  | grep "CN=Sample"

ANDROID_KEYSTORE_BASE64="$(base64 -w 0 /tmp/sample.keystore)"
export ANDROID_KEYSTORE_BASE64
capacitor-build --aab --skip-install --skip-web
jarsigner -verify "$outputs/bundle/release/app-release.aab" | grep "jar verified"

# A wrong password has to stop before the build
if ANDROID_KEYSTORE_PASSWORD=wrong capacitor-build --aab --skip-install --skip-web > /tmp/wrong.log 2>&1; then
  echo "capacitor-build accepted a wrong password" >&2
  exit 1
fi
grep "Can't open the key" /tmp/wrong.log
echo "Sample app built successfully"
