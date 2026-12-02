# syntax=docker/dockerfile:1
ARG GCC_IMAGE=adizbek/compiler-gcc:16.2.0
ARG PYTHON_IMAGE=adizbek/compiler-python:3.0
ARG JAVA_IMAGE=adizbek/compiler-java:1.0
ARG DOTNET_IMAGE=adizbek/compiler-dotnet:10.0.404

FROM ${GCC_IMAGE} AS gcc
FROM ${PYTHON_IMAGE} AS python
FROM ${JAVA_IMAGE} AS java
FROM ${DOTNET_IMAGE} AS dotnet

FROM ubuntu:26.04 AS fetch
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && \
    apt-get install -y --no-install-recommends binutils ca-certificates curl gnupg unzip xz-utils && \
    rm -rf /var/lib/apt/lists/*
RUN printf '#!/bin/sh\nset -e\ncurl -fsSL --retry 5 -o "$3" "$1"\necho "$2  $3" | sha256sum -c -\n' > /usr/local/bin/fetch && \
    chmod +x /usr/local/bin/fetch
COPY --chmod=755 strip-elf.sh /usr/local/bin/strip-elf

FROM fetch AS swift
ARG SWIFT_URL=https://download.swift.org/swift-6.4.3-release/ubuntu2604/swift-6.4.3-RELEASE/swift-6.4.3-RELEASE-ubuntu26.04.tar.gz
ARG SWIFT_KEYS_SHA256=67abcc2cff49a9dd4536b12bc4a7c2b82c434ddaa42b90516c9734f4dd5481af
RUN curl -fsSL --retry 5 -o /tmp/swift.tar.gz "$SWIFT_URL" && \
    curl -fsSL --retry 5 -o /tmp/swift.tar.gz.sig "$SWIFT_URL.sig" && \
    curl -fsSL --retry 5 --compressed -o /tmp/keys.asc https://www.swift.org/keys/all-keys.asc && \
    echo "$SWIFT_KEYS_SHA256  /tmp/keys.asc" | sha256sum -c - && \
    export GNUPGHOME="$(mktemp -d)" && gpg --batch --quiet --import /tmp/keys.asc && \
    gpg --batch --verify /tmp/swift.tar.gz.sig /tmp/swift.tar.gz && \
    mkdir /opt/swift && tar -xzf /tmp/swift.tar.gz -C /opt/swift --strip-components=1 && rm -rf /tmp/swift.tar.gz* /tmp/keys.asc
# Only what swiftc needs to build and link a program: no debugger, language servers, docs, package manager,
# static SDK, Embedded Swift (microcontrollers), WebAssembly runtime or the libclang/LTO libraries the compiler does not load.
RUN cd /opt/swift/usr && \
    rm -rf bin/lldb* bin/sourcekit-lsp bin/docc bin/swift-format bin/swift-build bin/swift-package* bin/swift-run bin/swift-test \
           bin/swift-sdk bin/swift-experimental-sdk bin/swiftly bin/clangd bin/wasmkit bin/swift-build-sdk-interfaces \
           bin/llvm-objdump bin/llvm-nm bin/llvm-profdata bin/llvm-cov bin/swift-help bin/plutil \
           lib/liblldb* lib/libsourcekitd* lib/libSwiftSourceKit*Plugin.so lib/libIndexStore.so* lib/libclang.so* lib/libLTO.so* \
           lib/swift_static lib/swift/pm lib/swift/embedded lib/swift/FrameworkABIBaseline lib/swift/migrator \
           lib/python3* share/doc share/man share/docc share/swift/features.json.bak && \
    strip-elf /opt/swift

FROM fetch AS dart
ARG DART_VERSION=3.14.2
ARG DART_SHA256=0cd47a07ebb8dc45d97ad8451448c08db545441005b4592773441e58640acd61
RUN fetch "https://storage.googleapis.com/dart-archive/channels/stable/release/$DART_VERSION/sdk/dartsdk-linux-x64-release.zip" "$DART_SHA256" /tmp/dart.zip && \
    unzip -q /tmp/dart.zip -d /tmp && mkdir -p /usr/lib && mv /tmp/dart-sdk /usr/lib/dart && rm /tmp/dart.zip
# dart compile exe needs the front end, gen_snapshot and the AOT runtime, not the analysis server, the web and Wasm
# compilers, DevTools, dartdoc or the sanitizer builds of the runtimes.
RUN cd /usr/lib/dart/bin && rm -rf resources/devtools resources/dartdoc snapshots/analysis_server* snapshots/dart2js* \
      snapshots/dartdevc* snapshots/dds* snapshots/dart2wasm* utils/wasm-opt ./*_asan ./*_msan ./*_tsan

FROM fetch AS go
ARG GO_VERSION=1.27.4
ARG GO_SHA256=7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840
RUN fetch "https://go.dev/dl/go$GO_VERSION.linux-amd64.tar.gz" "$GO_SHA256" /tmp/go.tar.gz && \
    tar -xzf /tmp/go.tar.gz -C /usr/local && rm /tmp/go.tar.gz && \
    rm -rf /usr/local/go/test /usr/local/go/doc /usr/local/go/api /usr/local/go/misc

FROM fetch AS rust
ARG RUSTUP_VERSION=1.29.3
ARG RUSTUP_SHA256=b1c8cb14e30889e7e2999e6b69e62d9e9b9ffc0f4df8180564d306d9680e6c55
ARG RUST_VERSION=1.100.1
ENV CARGO_HOME=/opt/rust/cargo RUSTUP_HOME=/opt/rust/rustup
RUN fetch "https://static.rust-lang.org/rustup/archive/$RUSTUP_VERSION/x86_64-unknown-linux-gnu/rustup-init" "$RUSTUP_SHA256" /tmp/rustup-init && \
    chmod +x /tmp/rustup-init && \
    /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain "$RUST_VERSION" && \
    rm -rf /tmp/rustup-init "$RUSTUP_HOME"/downloads "$RUSTUP_HOME"/tmp "$RUSTUP_HOME"/toolchains/*/share/doc "$RUSTUP_HOME"/toolchains/*/share/man && \
    strip-elf /opt/rust

FROM fetch AS node
ARG NODE_VERSION=v26.14.0
ARG NODE_SHA256=9d71dc178e15eb59247e7acfc863b1ad501d0c8feffbec81ff775d43cfb0e8f1
RUN fetch "https://nodejs.org/dist/$NODE_VERSION/node-$NODE_VERSION-linux-x64.tar.xz" "$NODE_SHA256" /tmp/node.tar.xz && \
    mkdir -p /node/usr && \
    tar -xJf /tmp/node.tar.xz -C /node/usr --strip-components=1 --no-same-owner \
      --exclude=CHANGELOG.md --exclude=README.md --exclude=LICENSE --exclude=include --exclude=share && \
    rm /tmp/node.tar.xz

FROM ubuntu:26.04 AS mcs
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends mono-devel && rm -rf /var/lib/apt/lists/*

FROM ubuntu:26.04
ARG DEBIAN_FRONTEND=noninteractive

RUN printf 'path-exclude=/usr/share/doc/*\npath-include=/usr/share/doc/*/copyright\npath-exclude=/usr/share/man/*\npath-exclude=/usr/share/info/*\npath-exclude=/usr/share/locale/*\npath-include=/usr/share/locale/locale.alias\npath-exclude=/usr/share/lintian/*\n' \
      > /etc/dpkg/dpkg.cfg.d/excludes && \
    apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
      ca-certificates tzdata iptables binutils gcc g++ libc6-dev fp-compiler mono-runtime \
      php8.5-cli php8.5-bcmath php8.5-mbstring php8.5-intl ruby \
      libicu78 libssl3t64 zlib1g libzstd1 libffi8 libbz2-1.0 liblzma5 libsqlite3-0 libgdbm6t64 libgdbm-compat4t64 \
      libreadline8t64 libncurses6 libncursesw6 libuuid1 libmpdec4 libexpat1 libcurl4t64 libxml2-16 libedit2 libz3-4 && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/* /var/log/*

RUN --mount=type=bind,source=compilers/PABCNETC.tar.gz,target=/tmp/PABCNETC.tar.gz \
    tar -xzf /tmp/PABCNETC.tar.gz -C /opt --no-same-owner && \
    echo "5664446bef77eb0a40b64a8a88f3298d773d443a8b65bae96f9041386be8a872  /opt/PABCNETC/Compiler.dll" | sha256sum -c -

# Only Mono's C# compiler (1.9 MB, not all of mono-devel's 222 MB), so old "C# Mono" submissions can still be rejudged.
COPY --from=mcs /usr/lib/mono/4.5/mcs.exe /usr/lib/mono/4.5/mcs.exe
RUN printf '#!/bin/sh\nexec /usr/bin/mono $MONO_OPTIONS /usr/lib/mono/4.5/mcs.exe "$@"\n' > /usr/bin/mcs && chmod +x /usr/bin/mcs

COPY --from=swift /opt/swift /opt/swift
COPY --from=java /opt /opt
# COPY between stages turns hard links back into separate files, so .NET is copied and its ~90 MB of
# identical assemblies linked within one step.
RUN --mount=type=bind,from=dotnet,source=/opt/dotnet10,target=/mnt/dotnet10 \
    cp -a /mnt/dotnet10 /opt/dotnet10 && chown -R root:root /opt/dotnet10 && hardlink --quiet /opt/dotnet10
COPY --from=dart /usr/lib/dart /usr/lib/dart
COPY --from=go /usr/local/go /usr/local/go
COPY --from=rust /opt/rust /opt/rust
COPY --from=node /node/usr /usr
COPY --from=python /opt/python3 /opt/python3
COPY --from=python /opt/pypy /opt/pypy
COPY --from=gcc /opt/gcc16 /opt/gcc16

ENV DOTNET_ROOT=/opt/dotnet10 GOROOT=/usr/local/go CARGO_HOME=/opt/rust/cargo RUSTUP_HOME=/opt/rust/rustup
ENV PATH=$PATH:/opt/swift/usr/bin:/opt/kotlin/bin:/usr/local/go/bin:/opt/dotnet10:/usr/lib/dart/bin
