FROM mobiledevops/android-sdk-image:37.0.0

LABEL maintainer="messeb"

# The image is prepared for new apps of this Capacitor version. Capacitor itself is an
# npm dependency of the app, so the image does not contain it.
ENV CAPACITOR_VERSION="9.2.0"

# https://nodejs.org/dist/
ENV NODE_VERSION="26.15.1"
ENV NODE_CHECKSUM_AMD64="1866b4e5a0116e006cdffd40c32980429760613406df18fa5e8900efd0a662cd"
ENV NODE_CHECKSUM_ARM64="445cbe20f8dd106dabd470c81bcb0f7758684dac81dc2b68dffcb8af6de927b5"

# Corepack provides Yarn and pnpm in the version of the "packageManager" field of the app.
# It must not ask before a download and not add the field to the package.json of the app.
ENV COREPACK_VERSION="0.37.0"
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT="0"
ENV COREPACK_ENABLE_AUTO_PIN="0"

# The Angular CLI must not ask for analytics
ENV NG_CLI_ANALYTICS="false"

# Capacitor compiles its Android code for Java 21
RUN update-alternatives --set java "$(readlink -f /usr/lib/jvm/jdk-21/bin/java)" \
    && update-alternatives --set javac "$(readlink -f /usr/lib/jvm/jdk-21/bin/javac)"
ENV JAVA_HOME="/usr/lib/jvm/jdk-21"

# Install Node.js with npm
RUN case "$(dpkg --print-architecture)" in \
    amd64) NODE_ARCH="x64"; NODE_CHECKSUM="$NODE_CHECKSUM_AMD64" ;; \
    arm64) NODE_ARCH="arm64"; NODE_CHECKSUM="$NODE_CHECKSUM_ARM64" ;; \
    *) echo "Unsupported architecture"; exit 1 ;; \
    esac \
    && curl -fsSL "https://nodejs.org/dist/v$NODE_VERSION/node-v$NODE_VERSION-linux-$NODE_ARCH.tar.gz" > /tmp/node.tar.gz \
    && echo "$NODE_CHECKSUM /tmp/node.tar.gz" | sha256sum -c \
    && tar -xzf /tmp/node.tar.gz -C /usr/local --strip-components=1 --no-same-owner \
       --exclude="*/CHANGELOG.md" --exclude="*/LICENSE" --exclude="*/README.md" \
    && rm /tmp/node.tar.gz \
    && npm install --global "corepack@$COREPACK_VERSION" \
    && corepack enable \
    && npm cache clean --force \
    && node --version

# Install the default Build Tools of the Android Gradle Plugin, so that builds of new
# Capacitor apps don't download them
RUN sdkmanager "build-tools;36.0.0" > /dev/null

# Builds the app in the current folder, see capacitor-build --help
COPY bin/capacitor-build /usr/local/bin/capacitor-build
