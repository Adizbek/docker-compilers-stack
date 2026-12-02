#!/usr/bin/env bash
# Compiles and runs test/hello/* with the checker's own commands. Prints one line per language:
# name, PASS or FAIL, and the bytes of the second output line, so two images can be compared.
set -u

HELLO=${HELLO:-/test/hello}
PYTHON3=${PYTHON3:-/opt/python3/bin/python3}
PYPY=${PYPY:-/opt/pypy/bin/pypy}
KOTLIN_HOME=${KOTLIN_HOME:-/opt/kotlin}
GCC16=${GCC16:-/opt/gcc16/bin/g++}
LANGS=${LANGS:-c cpp cpp23 python3 pypy java8 java java21 kotlin js php go rust ruby swift dart pascal pascalabcnet dotnet10}
JAVA_RUN='-Xshare:auto -Xmx768m -Xss64m -Xms4m -XX:TieredStopAtLevel=1 -XX:+UnlockDiagnosticVMOptions Main'
CPP_FLAGS='-static -fno-strict-aliasing -DONLINE_JUDGE -DROBOCONTEST -DROBO -w -O2'
failed=0

build_and_run() {
  case "$1" in
    c) cp "$HELLO/program.c" . && gcc -lm -w -O2 -fno-stack-limit -DONLINE_JUDGE -DROBOCONTEST -DROBO -std=c11 ${C_EXTRA:-} -x c program.c -o program.o && ./program.o ;;
    cpp) cp "$HELLO/program.cpp" . && g++ -std=c++17 $CPP_FLAGS -o program.o program.cpp && ./program.o ;;
    cpp23) cp "$HELLO/program23.cpp" program.cpp && "$GCC16" -std=c++23 $CPP_FLAGS -o program.o program.cpp && ./program.o ;;
    python3) cp "$HELLO/task.py" . && "$PYTHON3" -c "import py_compile; py_compile.compile('task.py','task.pyc')" && "$PYTHON3" task.pyc ;;
    pypy) cp "$HELLO/task.py" . && "$PYPY" -c "import py_compile; py_compile.compile('task.py','task.pyc')" && "$PYPY" task.pyc ;;
    java8 | java | java21)
      local jdk=${1#java}
      jdk=${jdk:-11}
      cp "$HELLO/Main.java" . && "/opt/java$jdk/javac" Main.java && "/opt/java$jdk/java" $JAVA_RUN ;;
    kotlin) cp "$HELLO/Program.kt" . && PATH="/opt/java11:$PATH" kotlinc Program.kt 2>/dev/null && /opt/java11/java -Xmx512M -Xms128M "-Dkotlin.home=$KOTLIN_HOME" -cp "$KOTLIN_HOME/lib/kotlin-runner.jar" org.jetbrains.kotlin.runner.Main ProgramKt ;;
    js) cp "$HELLO/program.js" . && node program.js ;;
    php) cp "$HELLO/program.php" . && php -d short_open_tag=on -l program.php >/dev/null && /usr/bin/php -dshort_open_tag=On program.php ;;
    go) cp "$HELLO/program.go" . && go build -o program.o program.go && ./program.o ;;
    rust) cp "$HELLO/program.rs" . && /opt/rust/cargo/bin/rustc program.rs && ./program ;;
    ruby) cp "$HELLO/program.rb" . && ruby -c program.rb >/dev/null && /usr/bin/ruby program.rb ;;
    swift) cp "$HELLO/program.swift" . && swiftc program.swift -o program.o 2>/dev/null && ./program.o ;;
    dart) cp "$HELLO/program.dart" . && dart compile exe program.dart -o program.o >/dev/null && ./program.o ;;
    pascal) cp "$HELLO/program.pas" . && fpc -O3 -Xs -Sgic -viwn -Mdelphi -oprogram -ve program.pas >/dev/null && ./program ;;
    pascalabcnet) cp "$HELLO/pabc.pas" program.pas && mono /opt/PABCNETC/pabcnetcclear.exe program.pas >/dev/null && /usr/bin/mono program.exe ;;
    dotnet10)
      /opt/dotnet10/dotnet new console --framework net10.0 >/dev/null && cp "$HELLO/Program.cs" . &&
        /opt/dotnet10/dotnet build -c release >/dev/null && "./bin/release/net10.0/$(basename "$PWD")" ;;
  esac
}

for lang in $LANGS; do
  dir=$(mktemp -d "/tmp/hello-$lang-XXXX")
  output=$(cd "$dir" && echo '2 3' | build_and_run "$lang" 2>/tmp/hello-$lang.err)
  sum=$(printf '%s\n' "$output" | sed -n 1p)
  text=$(printf '%s\n' "$output" | sed -n 2p | od -An -tx1 | tr -d ' \n')

  if [ "$sum" = 5 ]; then
    printf '%s\tPASS\t%s\n' "$lang" "$text"
  else
    printf '%s\tFAIL\t%s\n' "$lang" "$(head -c 300 /tmp/hello-$lang.err | tr '\n' ' ')"
    failed=1
  fi

  rm -rf "$dir"
done

exit "$failed"
