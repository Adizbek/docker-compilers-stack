FROM ubuntu:24.04
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y libicu74 libssl-dev wget ca-certificates

SHELL ["/bin/bash", "-c"]

# install dotnet 10
RUN (mkdir /opt/dotnet10 && cd /opt/dotnet10 && \
  wget https://dotnetcli.azureedge.net/dotnet/Sdk/10.0.203/dotnet-sdk-10.0.203-linux-x64.tar.gz && tar -xvf dotnet-sdk-10.0.203-linux-x64.tar.gz && \
  rm dotnet-sdk-10.0.203-linux-x64.tar.gz)
