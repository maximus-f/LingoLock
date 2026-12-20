#!/bin/bash
set -euo pipefail

# Some standalone Command Line Tools releases ship Testing.framework but
# don't pass its macro directory to swiftc on a clean SwiftPM build.
plugins="$(xcode-select -p)/usr/lib/swift/host/plugins/testing"
flags=(--disable-xctest)
if [[ -d "$plugins" ]]; then
    flags+=(-Xswiftc -plugin-path -Xswiftc "$plugins")
fi
swift test "${flags[@]}" "$@"
