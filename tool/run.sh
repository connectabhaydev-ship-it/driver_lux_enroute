#!/usr/bin/env bash
# Runs one flavor on a device:
#
#   tool/run.sh <dev|staging|prod> [debug|profile|release] [flutter run args...]
#
# Mode defaults to debug. Anything after it goes to `flutter run` as is
# (e.g. `-d <device-id>`). Checks the env file and regenerates env classes first.
# Ported from the Zippiee driver app.
set -euo pipefail
cd "$(dirname "$0")/.."
. tool/flavor_common.sh

usage="usage: tool/run.sh <dev|staging|prod> [debug|profile|release] [flutter run args...]"
resolve_flavor "${1:?$usage}"
shift

mode="debug"
case "${1:-}" in
  debug|profile|release) mode="$1"; shift ;;
esac

require_env_file
run_codegen

flutter run "--$mode" --flavor "$FLAVOR" -t "$ENTRYPOINT" --dart-define-from-file="$ENV_FILE" "$@"
