#!/usr/bin/env bash
# Build the native module (if present) and run the new shell from the repo.
set -euo pipefail
LOCATION="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "$LOCATION/plugins/CMakeLists.txt" ]]; then
  cmake -S "$LOCATION/plugins" -B "$LOCATION/plugins/build" -G Ninja -DCMAKE_BUILD_TYPE=Debug
  cmake --build "$LOCATION/plugins/build"
  export QML_IMPORT_PATH="$LOCATION/plugins/build/qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
fi

exec qs -p "$LOCATION/quickshell/shell" "$@"