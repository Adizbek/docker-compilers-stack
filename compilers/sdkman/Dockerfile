FROM ubuntu:24.04
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y libicu74 libssl-dev wget curl zip unzip ca-certificates

SHELL ["/bin/bash", "-c"]

# install java 21 LTS, java 23 graal, java 11, java 8, kotlin 2.3.20
ENV SDKMAN_DIR /opt/sdkman
RUN curl -s "https://get.sdkman.io" | bash

RUN source $SDKMAN_DIR/bin/sdkman-init.sh && sdk install java 8.0.452-tem && \
    sdk install java 23.0.2-graal && \
    sdk install java 21.0.7-tem && \
    sdk install java 11.0.27-tem && \
    sdk install kotlin 2.3.20 && \
    sdk flush

RUN ln -s $SDKMAN_DIR/candidates/java/8.0.452-tem/bin/ /opt/java8 && \
    ln -s $SDKMAN_DIR/candidates/java/23.0.2-graal/bin/ /opt/java23-graal && \
    ln -s $SDKMAN_DIR/candidates/java/21.0.7-tem/bin/ /opt/java21 && \
    ln -s $SDKMAN_DIR/candidates/java/11.0.27-tem/bin/ /opt/java11 && \
    ln -s $SDKMAN_DIR/candidates/kotlin/2.3.20/bin/ /opt/kotlin