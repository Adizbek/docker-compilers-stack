### Docker image

Base image: Ubuntu 24.04 LTS (noble)

Installed compilers:

- Java 8 Temurin 8.0.452
- Java 11 Temurin 11.0.27
- Java 21 Temurin 21.0.7 (LTS)
- Java 23 GraalVM
- Kotlin 2.3.20
- C++ gcc 13.x
- Python3 3.13
- PyPy 3.11
- GraalPy 24.2.1
- NodeJs v24.x LTS
- PascalABC.NET 3.11.1
- Free Pascal 3.2.2
- PHP 8.4
- Golang 1.26.3
- Swift 6.3.1
- Ruby 3.2.x
- Dotnet 10.0.203
- Dart 3.11.5
- Rust 1.95.0

Separate images in `compilers/`:

- `compiler-gcc`: GCC 16.2.0 for C++23. The checker copies it to `/opt/gcc16`; it is not part of this base image.

Installed 3rd programs:

- [time(1)](http://man7.org/linux/man-pages/man1/time.1.html) for memory utilization info, can be used other see refs
