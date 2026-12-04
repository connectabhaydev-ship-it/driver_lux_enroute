#!/usr/bin/env bash
# Builds one flavor for release:
#
#   tool/build_flavor.sh <dev|staging|prod> <apk|appbundle|ipa> [flutter build args...]
#
# Examples:
#   tool/build_flavor.sh staging apk
#   tool/build_flavor.sh prod appbundle --build-number 42 --obfuscate --split-debug-info=build/symbols/production
#   tool/build_flavor.sh staging ipa --export-method ad-hoc
#
# Checks the env file, regenerates env classes, then builds with the three
# flavor flags (--flavor, -t, --dart-define-from-file) so they always match.
# Ported from the Zippiee driver app.
set -euo pipefail
cd "$(dirname "$0")/.."
. tool/flavor_common.sh

usage="usage: tool/build_flavor.sh <dev|staging|prod> <apk|appbundle|ipa> [flutter build args...]"
resolve_flavor "${1:?$usage}"
target="${2:?$usage}"
shift 2

case "$target" in
  apk|appbundle|ipa) ;;
  *) echo "Unsupported target: $target. $usage" >&2; exit 2 ;;
esac

require_env_file
run_codegen

echo "▸ flutter build $target --release ($FLAVOR)…"
flutter build "$target" --release --flavor "$FLAVOR" -t "$ENTRYPOINT" \
  --dart-define-from-file="$ENV_FILE" "$@"

case "$target" in
  apk) echo "✓ build/app/outputs/flutter-apk/ (app-${FLAVOR}-release.apk)" ;;
  appbundle) echo "✓ build/app/outputs/bundle/${FLAVOR}Release/app-${FLAVOR}-release.aab" ;;
  ipa) echo "✓ build/ios/ipa/" ;;
esac
