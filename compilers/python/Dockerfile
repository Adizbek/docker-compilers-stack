FROM ubuntu:24.04
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y libicu74 libssl-dev wget curl git zip unzip build-essential libffi-dev libbz2-dev \
    liblzma-dev libsqlite3-dev libncurses-dev libgdbm-dev zlib1g-dev libreadline-dev ca-certificates

#SHELL ["/bin/bash", "-c"]

ENV PYENV_ROOT /opt/pyenv

RUN curl -o pyenv-installer.sh https://pyenv.run && \
    chmod +x pyenv-installer.sh && \
    ./pyenv-installer.sh

ENV PATH "$PYENV_ROOT/bin:$PATH"

# includes pypy 3.11, python 3.13, graalpy 24 (python 3.11)

RUN pyenv install pypy3.11
RUN pyenv install 3.13
RUN pyenv install graalpy-24.2.1

# All python version will be installed in $PYENV_ROOT/versions, copy them to /opt/python in your image
# PYENV_ROOT is /opt/pyenv