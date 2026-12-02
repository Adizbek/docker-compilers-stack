#!/bin/sh
# Removes debug symbols from the ELF programs and shared libraries under the given folders.
# Dynamic symbols stay, so programs and libraries still link and load.
find "$@" -type f \( -name '*.so' -o -name '*.so.*' -o -perm -u+x \) -size +16k | while read -r file; do
  if [ "$(head -c 4 "$file" | tail -c 3)" = ELF ]; then
    strip --strip-unneeded "$file" 2>/dev/null || true
  fi
done
