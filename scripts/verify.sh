#!/usr/bin/env bash
# Runs the same checks as CI. Usage: bash scripts/verify.sh [--build]
set -euo pipefail
cd "$(dirname "$0")/.."

echo "=== flutter pub get";  flutter pub get
echo "=== gen-l10n";         flutter gen-l10n
echo "=== dart format";      dart format --output=none --set-exit-if-changed lib test integration_test
echo "=== flutter analyze";  flutter analyze --fatal-infos
echo "=== flutter test";     flutter test
if [[ "${1:-}" == "--build" ]]; then
  echo "=== flutter build apk --debug"; flutter build apk --debug
fi
echo "=== All checks passed"
