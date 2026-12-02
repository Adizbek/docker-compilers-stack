FROM ubuntu:26.04 AS build
ARG DEBIAN_FRONTEND=noninteractive
ARG PYENV_TAG=v2.8.15
ARG PYENV_COMMIT=03ffc48ef3cd33808899773df586f3cc7f74470a
ARG PYTHON_VERSION=3.14.10
ARG PYPY_VERSION=pypy3.12-8.0.1

RUN apt-get update && \
    apt-get install -y --no-install-recommends build-essential ca-certificates curl git libbz2-dev libffi-dev \
      libgdbm-compat-dev libgdbm-dev liblzma-dev libmpdec-dev libncurses-dev libreadline-dev libsqlite3-dev \
      libssl-dev libzstd-dev uuid-dev xz-utils zlib1g-dev && \
    rm -rf /var/lib/apt/lists/*

# python-build checks each download against the checksum in its definition.
RUN git clone --branch "$PYENV_TAG" --depth 1 https://github.com/pyenv/pyenv.git /opt/pyenv && \
    [ "$(git -C /opt/pyenv rev-parse HEAD)" = "$PYENV_COMMIT" ]

ENV PATH=/opt/pyenv/plugins/python-build/bin:$PATH

RUN python-build "$PYTHON_VERSION" /opt/python3 && \
    python-build "$PYPY_VERSION" /opt/pypy

# Leave out what cannot run in the judge (Tk and IDLE need a screen), the test suites, pip and the static library.
RUN for lib in /opt/python3/lib/python3.* /opt/pypy/lib/pypy3.*; do \
      rm -rf "$lib"/test "$lib"/idlelib "$lib"/tkinter "$lib"/turtledemo "$lib"/turtle.py \
             "$lib"/ensurepip/_bundled "$lib"/site-packages/pip "$lib"/site-packages/pip-* "$lib"/config-*/*.a; \
    done && \
    rm -rf /opt/python3/share /opt/pypy/share /opt/python3/bin/idle3* /opt/python3/bin/pip* /opt/pypy/bin/pip* /opt/python3/lib/libpython3*.a

# Debug symbols go; dynamic symbols stay, so extension modules still load.
RUN find /opt/python3 /opt/pypy -type f \( -name '*.so' -o -name '*.so.*' -o -perm -u+x \) -size +16k | \
    while read -r file; do \
      if [ "$(head -c 4 "$file" | tail -c 3)" = ELF ]; then strip --strip-unneeded "$file" 2>/dev/null || true; fi; \
    done

COPY import_all.py /tmp/import_all.py

RUN /opt/python3/bin/python3 /tmp/import_all.py /dev/null /tmp/names.json && \
    /opt/pypy/bin/pypy /tmp/import_all.py /tmp/names.json

FROM scratch
COPY --from=build /opt/python3 /opt/python3
COPY --from=build /opt/pypy /opt/pypy
