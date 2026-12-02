#!/usr/bin/bash

version=10.0.404

docker build --platform linux/amd64 -t adizbek/compiler-dotnet:$version .
