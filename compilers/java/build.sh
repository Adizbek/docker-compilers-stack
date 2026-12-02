#!/usr/bin/bash

version=1.0

docker build --platform linux/amd64 -t adizbek/compiler-java:$version .
