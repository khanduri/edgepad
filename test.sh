#!/bin/sh
# Runs the tests with only the Command Line Tools installed, where Swift does not find Testing itself.
set -eu
cd "$(dirname "$0")"
dev=/Library/Developer/CommandLineTools/Library/Developer
exec swift test \
  -Xswiftc -F -Xswiftc "$dev/Frameworks" \
  -Xlinker -F -Xlinker "$dev/Frameworks" \
  -Xlinker -rpath -Xlinker "$dev/Frameworks" \
  -Xlinker -rpath -Xlinker "$dev/usr/lib" "$@"
