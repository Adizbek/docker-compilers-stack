#!/usr/bin/bash
# The base image copies from the images in compilers/, so they are built first.
set -e

version=6.0.0

for dir in compilers/gcc compilers/python compilers/java compilers/dotnet; do
  (cd "$dir" && bash build.sh)
done

docker build --platform linux/amd64 -t adizbek/ubuntu-compilers:latest -t adizbek/ubuntu-compilers:$version .
