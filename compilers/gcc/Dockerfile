FROM ubuntu:26.04 AS build
ARG DEBIAN_FRONTEND=noninteractive
ARG GCC_VERSION=16.2.0
ARG GCC_SHA512=c51c30ca7422d0cbecf504b2e0f33c3aca31e0f90a76b65217f465163fa6fa17b3f5de39e145c47e5bab90ac0ce7fff3b03c8d553ae36e01faaea5a50f8648d1
ARG JOBS=8

RUN apt-get update && \
    apt-get install -y --no-install-recommends build-essential bzip2 ca-certificates curl file gawk wget xz-utils && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /src

RUN curl -fsSL --retry 5 -o gcc.tar.xz "https://ftp.gnu.org/gnu/gcc/gcc-$GCC_VERSION/gcc-$GCC_VERSION.tar.xz" && \
    echo "$GCC_SHA512  gcc.tar.xz" | sha512sum -c - && \
    tar -xf gcc.tar.xz --strip-components=1 && \
    rm gcc.tar.xz && \
    ./contrib/download_prerequisites

RUN mkdir /build && cd /build && \
    /src/configure \
      --prefix=/opt/gcc16 \
      --build=x86_64-linux-gnu \
      --enable-languages=c,c++ \
      --disable-multilib \
      --disable-libsanitizer \
      --disable-lto \
      --disable-nls && \
    make -j"$JOBS" && \
    make install-strip && \
    rm -rf /build /opt/gcc16/share/info /opt/gcc16/share/man

COPY smoke.cpp /tmp/smoke.cpp

RUN /opt/gcc16/bin/g++ -std=c++23 -static -O2 -o /tmp/smoke /tmp/smoke.cpp && \
    [ "$(/tmp/smoke)" = "202302 1:one 8" ]

FROM scratch
COPY --from=build /opt/gcc16 /opt/gcc16
