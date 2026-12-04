#!/bin/sh
# Runner build phase: copies the Firebase config of the current flavor
# (configuration name suffix, e.g. Debug-staging -> staging) from
# ios/config/<flavor>/GoogleService-Info.plist into the app bundle.
# A missing file is a warning, not an error: the app still builds and runs,
# only push notifications stay off (bootstrap logs the Firebase failure).
set -e

FLAVOR="${CONFIGURATION#*-}"
SOURCE="${SRCROOT}/config/${FLAVOR}/GoogleService-Info.plist"
DESTINATION="${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"

if [ ! -f "$SOURCE" ]; then
  echo "warning: ios/config/${FLAVOR}/GoogleService-Info.plist not found; Firebase is disabled for ${FLAVOR}."
  rm -f "$DESTINATION"
  exit 0
fi

cp "$SOURCE" "$DESTINATION"
echo "Copied GoogleService-Info.plist for ${FLAVOR}."
