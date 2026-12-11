#!/usr/bin/env bash
# Runs the same checks as CI. Usage: bash scripts/verify.sh [--build]
set -euo pipefail
cd "$(dirname "$0")/.."

echo "=== flutter pub get";  flutter pub get
echo "=== gen-l10n";         flutter gen-l10n
echo "=== dart format"
FORMAT_DIRS=(lib test)
if [[ -d integration_test ]]; then
  FORMAT_DIRS+=(integration_test)
fi
dart format --output=none --set-exit-if-changed "${FORMAT_DIRS[@]}"
echo "=== flutter analyze";  flutter analyze --fatal-infos
echo "=== flutter test";     flutter test
if [[ "${1:-}" == "--build" ]]; then
  echo "=== flutter build apk --debug"; flutter build apk --debug
fi
echo "=== All checks passed"
