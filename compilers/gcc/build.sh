#!/usr/bin/bash

version=$(sed -n 's/^ARG GCC_VERSION=//p' Dockerfile)

docker build --platform linux/amd64 -t adizbek/compiler-gcc:$version .
