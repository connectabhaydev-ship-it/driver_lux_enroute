# Shared helpers for tool/*.sh. Source it; don't run it.
# Ported from the Zippiee driver app, adapted to this project's flavors.
#
# After `resolve_flavor <dev|development|staging|prod|production>`:
#   FLAVOR      development | staging | production  (Gradle flavor / Xcode scheme)
#   ENTRYPOINT  lib/main_<FLAVOR>.dart
#   ENV_FILE    env/.env.<FLAVOR>

FLAVORS="development (dev) | staging | production (prod)"

resolve_flavor() {
  case "${1:-}" in
    dev|development) FLAVOR="development" ;;
    staging) FLAVOR="staging" ;;
    prod|production) FLAVOR="production" ;;
    *) echo "Unknown flavor '${1:-}'. Use one of: $FLAVORS" >&2; return 2 ;;
  esac
  ENTRYPOINT="lib/main_${FLAVOR}.dart"
  ENV_FILE="env/.env.${FLAVOR}"
}

# Value of KEY in FILE, or empty. Handles `KEY=value`, `KEY = value` and quotes.
env_value() {
  local key="$1" file="$2"
  [ -f "$file" ] || return 0
  sed -n "s/^[[:space:]]*${key}[[:space:]]*=[[:space:]]*//p" "$file" \
    | tail -n 1 | sed -e 's/[[:space:]]*$//' -e 's/^"\(.*\)"$/\1/' -e "s/^'\(.*\)'$/\1/"
}

# Fails unless ENV_FILE exists, its FLAVOR matches, and API_BASE_URL is real
# (not the env/.env.example placeholder). Never prints values.
require_env_file() {
  if [ ! -f "$ENV_FILE" ]; then
    echo "Missing $ENV_FILE. Copy env/.env.example and fill it in (see README §2)." >&2
    return 1
  fi
  if [ "$(env_value FLAVOR "$ENV_FILE")" != "$FLAVOR" ]; then
    echo "$ENV_FILE: FLAVOR must be '$FLAVOR'." >&2
    return 1
  fi
  local url
  url="$(env_value API_BASE_URL "$ENV_FILE")"
  if [ -z "$url" ] || [ "$url" = "https://api.example.com" ]; then
    echo "$ENV_FILE: API_BASE_URL is missing or still the placeholder." >&2
    return 1
  fi
}

# Regenerates env classes (envied bakes values in at codegen time) and assets.
run_codegen() {
  echo "▸ Code generation (env, assets)…"
  # build_runner doesn't track env/.env.* as inputs, so an edited env file
  # alone never regenerates. Drop the stale generated class and its cached
  # builder part (else the class is rebuilt from the old part) to force it.
  local generated="lib/config/env/env_${FLAVOR}.g.dart"
  local part=".dart_tool/build/generated/$(grep -m1 '^name:' pubspec.yaml | awk '{print $2}')/lib/config/env/env_${FLAVOR}.envied.g.part"
  if [ -f "$generated" ] && [ "$ENV_FILE" -nt "$generated" ]; then
    rm -f "$generated" "$part"
  fi
  dart run build_runner build --delete-conflicting-outputs >/dev/null
}
