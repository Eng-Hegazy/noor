#!/bin/sh
# NOOR Fail-Closed Release Licensing Gate for iOS Build Path
#
# This script is invoked during iOS Release builds (Xcode scheme 'Runner', configuration 'Release').
# Note: Automated CI workflows are absent from this repository. This script enforces release
# licensing validation locally during Xcode builds and is ready for future CI pipelines.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo "=== NOOR Pre-Release Licensing Gate ==="
echo "Target Configuration: ${CONFIGURATION:-Release}"

if [ "${CONFIGURATION}" = "Debug" ]; then
    echo "[DEV] Debug build detected. Release clearance requirements waived for local developer testing."
    exit 0
fi

# Locate Dart / Flutter SDK
DART_CMD=""
if command -v dart >/dev/null 2>&1; then
    DART_CMD="dart"
elif [ -n "$FLUTTER_ROOT" ] && [ -x "$FLUTTER_ROOT/bin/dart" ]; then
    DART_CMD="$FLUTTER_ROOT/bin/dart"
elif command -v flutter >/dev/null 2>&1; then
    DART_CMD="flutter pub run"
fi

if [ -z "$DART_CMD" ]; then
    echo "ERROR: Dart executable not found on PATH and FLUTTER_ROOT not set."
    echo "Failing closed to prevent unverified release build."
    exit 1
fi

echo "Executing release licensing validator: $DART_CMD run tool/licensing/validate_release_licensing.dart --mode=release"
cd "$PROJECT_ROOT"
$DART_CMD run tool/licensing/validate_release_licensing.dart --mode=release
VALIDATION_EXIT=$?

if [ $VALIDATION_EXIT -ne 0 ]; then
    echo "================================================================================"
    echo "ERROR: iOS Release build aborted by NOOR Fail-Closed Licensing Gate."
    echo "Bundled religious content (Pickthall translation) is not cleared for distribution."
    echo "================================================================================"
    exit 1
fi

echo "NOOR Pre-Release Licensing Gate: PASSED."
exit 0
