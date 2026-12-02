#!/usr/bin/bash
# Pushes the images in compilers/ first, then the base image that copies from them.
set -e

version=6.0.0

docker push adizbek/compiler-gcc:16.2.0
docker push adizbek/compiler-python:3.0
docker push adizbek/compiler-java:1.0
docker push adizbek/compiler-dotnet:10.0.404
docker push adizbek/ubuntu-compilers:$version
docker push adizbek/ubuntu-compilers:latest
