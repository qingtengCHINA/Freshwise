#!/bin/sh
set -eu
export LC_ALL=C

PROJECT_ROOT="${SRCROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
OUTPUT_FILE="${PROJECT_ROOT}/Freshwise/Resources/GeneratedSecrets.plist"
ENV_FILES="${PROJECT_ROOT}/.env
${PROJECT_ROOT}/Freshwise/Models/.env"

read_env_value() {
  key="$1"
  printf '%s\n' "$ENV_FILES" | while IFS= read -r env_file; do
    [ -n "$env_file" ] || continue
    [ -f "$env_file" ] || continue

    value="$(
      awk -F= -v target="$key" '
        $0 !~ /^[[:space:]]*#/ && $1 == target {
          sub(/^[^=]*=/, "", $0)
          gsub(/^[[:space:]]+|[[:space:]]+$/, "", $0)
          gsub(/^"|"$/, "", $0)
          gsub(/^'\''|'\''$/, "", $0)
          print $0
          exit
        }
      ' "$env_file"
    )"

    if [ -n "$value" ]; then
      printf '%s\n' "$value"
      exit 0
    fi
  done
}

escape_xml() {
  sed \
    -e 's/&/\\&amp;/g' \
    -e 's/</\\&lt;/g' \
    -e 's/>/\\&gt;/g' \
    -e 's/"/\\&quot;/g'
}

API_KEY="$(read_env_value MOONSHOT_API_KEY)"
if [ -z "$API_KEY" ]; then
  API_KEY="$(read_env_value KIMI_API_KEY)"
fi
if [ -z "$API_KEY" ]; then
  API_KEY="$(read_env_value Kimi_API_KEY)"
fi
if [ -z "$API_KEY" ]; then
  API_KEY="$(read_env_value KIMI_CODE_API_KEY)"
fi

BASE_URL="$(read_env_value MOONSHOT_API_BASE_URL)"
if [ -z "$BASE_URL" ]; then
  BASE_URL="$(read_env_value KIMI_API_BASE_URL)"
fi
if [ -z "$BASE_URL" ]; then
  BASE_URL="$(read_env_value KIMI_CODE_BASE_URL)"
fi
if [ -z "$BASE_URL" ]; then
  BASE_URL="$(read_env_value Base_URL)"
fi
if [ -z "$BASE_URL" ]; then
  BASE_URL="https://api.kimi.com/coding/v1/chat/completions"
fi
case "$BASE_URL" in
  */chat/completions) ;;
  */v1) BASE_URL="${BASE_URL%/}/chat/completions" ;;
  *) ;;
esac

MODEL="$(read_env_value KIMI_VISION_MODEL)"
if [ -z "$MODEL" ]; then
  MODEL="$(read_env_value KIMI_MODEL)"
fi
if [ -z "$MODEL" ]; then
  MODEL="kimi-2.5"
fi

mkdir -p "$(dirname "$OUTPUT_FILE")"
cat > "$OUTPUT_FILE" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>MOONSHOT_API_KEY</key>
	<string>$(printf '%s' "$API_KEY" | escape_xml)</string>
	<key>KIMI_API_BASE_URL</key>
	<string>$(printf '%s' "$BASE_URL" | escape_xml)</string>
	<key>KIMI_VISION_MODEL</key>
	<string>$(printf '%s' "$MODEL" | escape_xml)</string>
</dict>
</plist>
EOF
