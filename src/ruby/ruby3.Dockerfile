########################################################################

FROM alpine:3.25.1 AS release

LABEL \
  org.opencontainers.image.authors="Fabien Schurter" \
  org.opencontainers.image.licenses="MIT" \
  org.opencontainers.image.source="https://github.com/H0RIZ0NS/docker"

RUN \
  apk add --no-cache \
    ca-certificates \
    curl \
    git \
    gzip \
    openssl \
    tar \
    unzip \
    ruby \
    ruby-irb \
    ruby-doc \
    ruby-rdoc \
    ruby-rake \
    ruby-bundler

ONBUILD ARG RUNTIME_USER_ID=1000
ONBUILD ARG RUNTIME_USER_NAME="ruby"
ONBUILD ARG RUNTIME_DIR="/opt/app"

ONBUILD ENV BUNDLE_PATH="${RUNTIME_DIR}/vendor/bundle"

ONBUILD RUN \
  adduser -u "$RUNTIME_USER_ID" -D -s /sbin/nologin "$RUNTIME_USER_NAME" && \
  mkdir "$RUNTIME_DIR" && \
  chown -R "${RUNTIME_USER_NAME}:${RUNTIME_USER_NAME}" "$RUNTIME_DIR"

ONBUILD WORKDIR "$RUNTIME_DIR"
ONBUILD USER "$RUNTIME_USER_NAME"

########################################################################

FROM release AS test

CMD \
  set -x && \
  [ "$(whoami)" = 'ruby' ] && \
  [ -d '/opt/app' ] && [ -r '/opt/app' ] && [ -w '/opt/app' ] && \
  [ "$(pwd)" = '/opt/app' ] && \
  ruby --version && \
  irb --version && \
  rake --version && \
  gem --version && \
  bundler --version

########################################################################
