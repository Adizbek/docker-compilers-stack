#!/usr/bin/env bash
# Every compiler and system file must belong to root, so no user the checker or a submission runs as can replace one.
found=$(find /usr /opt /etc -xdev ! -user root -printf '%u:%g %p\n' 2>/dev/null)

if [ -n "$found" ]; then
  printf '%s\n' "$found" | awk '{print $1, $2}' | sed -E 's#^([^ ]+) (/[^/]+/[^/]+).*#\1 \2#' | sort | uniq -c | sort -rn | head -20
  exit 1
fi

echo "every file under /usr, /opt and /etc belongs to root"
