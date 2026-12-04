#!/bin/sh
# Scheme pre-action: writes the native env values for the current flavor
# (taken from the configuration name suffix, e.g. Debug-staging -> staging)
# into Flutter/DartDefines.xcconfig. List every native key in NATIVE_KEYS.
set -e

OUTPUT_FILE="${SRCROOT}/Flutter/DartDefines.xcconfig"
NATIVE_KEYS="APP_NAME GOOGLE_MAPS_API_KEY_IOS"
FLAVOR="${CONFIGURATION#*-}"
ENV_FILE="${SRCROOT}/../env/.env.${FLAVOR}"

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT
VALUES_FILE="$WORK_DIR/values"
DEFINES_FILE="$WORK_DIR/defines"
: > "$VALUES_FILE"
: > "$DEFINES_FILE"

if [ -f "$ENV_FILE" ]; then
  tr -d '\r' < "$ENV_FILE" >> "$VALUES_FILE"
else
  echo "warning: env/.env.${FLAVOR} not found; native values come from dart-defines only."
fi

if [ -n "$DART_DEFINES" ]; then
  for entry in $(printf '%s' "$DART_DEFINES" | tr ',' ' '); do
    printf '%s\n' "$(printf '%s' "$entry" | base64 --decode)" >> "$DEFINES_FILE"
  done
  if grep -qx "FLAVOR=${FLAVOR}" "$DEFINES_FILE"; then
    tr -d '\r' < "$DEFINES_FILE" >> "$VALUES_FILE"
  fi
fi

: > "$OUTPUT_FILE"
for key in $NATIVE_KEYS; do
  value="$(grep "^${key}=" "$VALUES_FILE" | tail -n 1 | cut -d= -f2- | sed -e 's/^"//' -e 's/"$//' -e "s/^'//" -e "s/'$//")"
  if [ -n "$value" ]; then printf '%s=%s\n' "$key" "$value" >> "$OUTPUT_FILE"; fi
done

echo "Wrote native values for flavor ${FLAVOR} to Flutter/DartDefines.xcconfig"
