FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y software-properties-common ca-certificates gnupg curl wget && \
    add-apt-repository -y ppa:ondrej/php && \
    apt-get update && \
    apt-get install -y iptables unzip zip apt-transport-https g++ python3 fp-compiler mono-complete \
    binutils git gnupg2 libc6-dev libcurl4 libedit2 libgcc-13-dev libsqlite3-0 libstdc++-13-dev \
    libicu74 libssl-dev build-essential libffi-dev libgmp-dev \
    libgmp10 libncurses-dev libtinfo6 libxml2 libz3-dev pkg-config tzdata zlib1g-dev \
    time nano htop mc php8.4-cli php8.4-bcmath php8.4-mbstring php8.4-intl \
    ruby-full && \
    curl -sL https://deb.nodesource.com/setup_24.x | bash - && \
    apt-get install -y nodejs && \
    apt-get clean && \
    apt-get autoclean && rm -rf /var/lib/apt/lists/*

# install PascalABC.NET, dist from robocontest.uz site.
RUN (cd /opt && wget https://robocontest.uz/dist/PABCNETC.tar.gz && tar -xzf PABCNETC.tar.gz && rm PABCNETC.tar.gz) && \
     echo "alias pabcnetcclear='mono /opt/PABCNETC/pabcnetcclear.exe'" >> /etc/bash.bashrc

# install rust
ENV CARGO_HOME /opt/rust/cargo
ENV RUSTUP_HOME /opt/rust/rustup
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | bash -s -- -y

# install golang
RUN (cd /opt && wget https://go.dev/dl/go1.26.3.linux-amd64.tar.gz && tar -xvf go1.26.3.linux-amd64.tar.gz && mv go /usr/local && rm /opt/go1.26.3.linux-amd64.tar.gz)

# install dart
RUN install -d /usr/share/keyrings && \
    wget -qO- https://dl-ssl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /usr/share/keyrings/dart.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/dart.gpg arch=amd64] https://storage.googleapis.com/download.dartlang.org/linux/debian stable main" > /etc/apt/sources.list.d/dart_stable.list && \
    apt-get update && \
    apt-get install -y dart && \
    apt-get clean && \
    apt-get autoclean && rm -rf /var/lib/apt/lists/*

SHELL ["/bin/bash", "-c"]

# install swift
RUN (cd /opt && wget https://download.swift.org/swift-6.3.1-release/ubuntu2404/swift-6.3.1-RELEASE/swift-6.3.1-RELEASE-ubuntu24.04.tar.gz && \
     tar -xzf swift-6.3.1-RELEASE-ubuntu24.04.tar.gz && \
     rm swift-6.3.1-RELEASE-ubuntu24.04.tar.gz)

COPY --from=adizbek/compiler-dotnet:10.0 /opt/dotnet10 /opt/dotnet10

# includes java 21 LTS, java-23-graal, java 11, java 8, kotlin 2.3.20
COPY --from=adizbek/compiler-sdkman:2.0 /opt /opt

# includes pypy 3.11, python 3.13, graalpy 24 (python 3.11)
COPY --from=adizbek/compiler-python:2.0 /opt/pyenv/versions /opt/pyenv/versions

ENV DOTNET_ROOT /opt/dotnet10
ENV GOROOT /usr/local/go
ENV PATH $PATH:/opt/swift-6.3.1-RELEASE-ubuntu24.04/usr/bin:/opt/kotlin:$GOROOT/bin:$DOTNET_ROOT
