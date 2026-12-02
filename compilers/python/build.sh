#!/usr/bin/bash

version=3.0

docker build --platform linux/amd64 -t adizbek/compiler-python:$version .
