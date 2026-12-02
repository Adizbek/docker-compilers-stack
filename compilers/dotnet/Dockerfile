# syntax=docker/dockerfile:1
FROM ubuntu:26.04 AS build
ARG DEBIAN_FRONTEND=noninteractive
ARG SDK_URL=https://builds.dotnet.microsoft.com/dotnet/Sdk/10.0.404/dotnet-sdk-10.0.404-linux-x64.tar.gz
ARG SDK_SHA512=577d0eb17fec33d029104c5c63a1ab0accc3e28776274abef2218dbac5af18d2109b5406d26b31d76f5c245215e3ba0926a94c20246c672c41847c9e1eb1dc50

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl libicu78 libssl3t64 && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL --retry 5 -o /tmp/sdk.tar.gz "$SDK_URL" && \
    echo "$SDK_SHA512  /tmp/sdk.tar.gz" | sha512sum -c - && \
    mkdir /opt/dotnet10 && tar -xzf /tmp/sdk.tar.gz -C /opt/dotnet10 && rm /tmp/sdk.tar.gz

ENV DOTNET_ROOT=/opt/dotnet10 DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 DOTNET_SKIP_FIRST_TIME_EXPERIENCE=1

# The checker builds every C# submission like this, with no network.
RUN --network=none mkdir /tmp/smoke && cd /tmp/smoke && \
    /opt/dotnet10/dotnet new console --framework net10.0 >/dev/null && \
    echo 'var p = Console.ReadLine()!.Split(); Console.WriteLine(int.Parse(p[0]) + int.Parse(p[1]));' > Program.cs && \
    /opt/dotnet10/dotnet build -c release >/dev/null && \
    [ "$(echo '2 3' | ./bin/release/net10.0/smoke)" = 5 ] && \
    cd / && rm -rf /tmp/smoke /root/.nuget /root/.dotnet /root/.local /tmp/NuGetScratch*

FROM scratch
COPY --from=build /opt/dotnet10 /opt/dotnet10
