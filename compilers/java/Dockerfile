FROM ubuntu:26.04 AS build
ARG DEBIAN_FRONTEND=noninteractive

ARG JDK8_URL=https://github.com/adoptium/temurin8-binaries/releases/download/jdk8u514-b01/OpenJDK8U-jdk_x64_linux_hotspot_8u514b01.tar.gz
ARG JDK8_SHA256=27eda854481d20806d918b30cdd417c6bed4fd15882e24f3595dc8ae7fb5d095
ARG JDK11_URL=https://github.com/adoptium/temurin11-binaries/releases/download/jdk-11.0.33.1%2B1/OpenJDK11U-jdk_x64_linux_hotspot_11.0.33.1_1.tar.gz
ARG JDK11_SHA256=3119b6dd17543e8e61fd0186f9325414bf2601270bf1edf8a314b9a51c5fb89d
ARG JDK21_URL=https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jdk_x64_linux_hotspot_21.0.13.1_2.tar.gz
ARG JDK21_SHA256=bb8a93f9ae6e7a693b2b721e85dbeff26ae1a77447985a8d7afcdd9c7cf6222e
ARG KOTLIN_URL=https://github.com/JetBrains/kotlin/releases/download/v2.4.21/kotlin-compiler-2.4.21.zip
ARG KOTLIN_SHA256=7cc140e76daf416a0424a5557f99afd7ca89ebd463ea1101261e3e01c33e75cd

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl unzip && \
    rm -rf /var/lib/apt/lists/*

RUN fetch() { curl -fsSL --retry 5 -o "$3" "$1" && echo "$2  $3" | sha256sum -c -; } && \
    for jdk in 8 11 21; do \
      eval url=\$JDK${jdk}_URL sha=\$JDK${jdk}_SHA256; \
      fetch "$url" "$sha" /tmp/jdk.tar.gz && \
      mkdir /opt/jdk$jdk && tar -xzf /tmp/jdk.tar.gz -C /opt/jdk$jdk --strip-components=1 && rm /tmp/jdk.tar.gz && \
      ln -s /opt/jdk$jdk/bin /opt/java$jdk; \
    done && \
    fetch "$KOTLIN_URL" "$KOTLIN_SHA256" /tmp/kotlin.zip && \
    unzip -q /tmp/kotlin.zip -d /tmp && mv /tmp/kotlinc /opt/kotlin && rm /tmp/kotlin.zip

# Sources, jmods (only jlink reads them), man pages and demos are never used to compile or run a program.
RUN rm -rf /opt/jdk*/src.zip /opt/jdk*/lib/src.zip /opt/jdk*/jmods /opt/jdk*/man /opt/jdk*/demo /opt/jdk*/sample

COPY Smoke.java smoke.kt /tmp/smoke/

RUN cd /tmp/smoke && \
    for jdk in 8 11 21; do \
      /opt/java$jdk/javac -d out$jdk Smoke.java && [ "$(echo '2 3' | /opt/java$jdk/java -cp out$jdk Smoke)" = 5 ]; \
    done && \
    PATH=/opt/java11:$PATH /opt/kotlin/bin/kotlinc smoke.kt -include-runtime -d smoke.jar 2>/dev/null && \
    [ "$(echo '2 3' | /opt/java11/java -jar smoke.jar)" = 5 ] && \
    rm -rf /tmp/smoke

FROM scratch
COPY --from=build /opt /opt
