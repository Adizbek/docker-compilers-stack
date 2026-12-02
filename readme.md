### Docker image

`adizbek/ubuntu-compilers:6.0.0`, on Ubuntu 26.04 LTS (resolute). It holds only what the robocontest checker runs, so it is
4.45 GB instead of the 11 GB of 5.0.0.

Compilers and paths:

- C and C++17: GCC 15.2 (`gcc`, `g++`)
- C++23: GCC 16.2.0 at `/opt/gcc16`
- Python 3.14.10 at `/opt/python3`, PyPy 3.12 (8.0.1) at `/opt/pypy`
- Java: Temurin 8u514, 11.0.33.1 and 21.0.13.1 in `/opt/jdk8`, `/opt/jdk11` and `/opt/jdk21`; `/opt/java8`, `/opt/java11` and `/opt/java21` point to their `bin`
- Kotlin 2.4.21 at `/opt/kotlin`
- Node.js 26 LTS (`node`, `npm`)
- PHP 8.5 and Ruby 3.3 from Ubuntu
- Go 1.27.4 at `/usr/local/go`
- Rust 1.100.1 at `/opt/rust` (minimal profile)
- Swift 6.4.3 at `/opt/swift`
- Dart 3.14.2 at `/usr/lib/dart`
- .NET SDK 10.0.404 at `/opt/dotnet10`
- Free Pascal 3.2.2
- Mono 6.14.1 from Ubuntu, plus Mono's C# compiler (`mcs`) alone
- PascalABC.NET at `/opt/PABCNETC`, from `compilers/PABCNETC.tar.gz` (the download on robocontest.uz is gone)

Images in `compilers/`, built before the base image (`build.sh` does this):

- `compiler-gcc:16.2.0`: GCC 16.2.0, built from source with a pinned checksum
- `compiler-python:3.0`: CPython and PyPy, built with pyenv's python-build
- `compiler-java:1.0`: the three JDKs and Kotlin, downloaded with SHA-256 checks
- `compiler-dotnet:10.0.404`: the .NET SDK, with a SHA-512 check

Every download is pinned and checked. `test/run.sh` compiles and runs a small program in every language with the
checker's own commands:

```
docker run --rm --network none -v "$PWD/test:/test:ro" --entrypoint bash adizbek/ubuntu-compilers:6.0.0 /test/run.sh
```
