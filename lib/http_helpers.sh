#!/usr/bin/env bash
# Shared helpers for the httpget wrapper.

http_default_timeout=15
http_user_agent="httpget/1.0"

http_die() {
  printf 'httpget: %s\n' "$*" >&2
  return 2
}

http_read_number() {
  local file=$1 key=$2 fallback=$3 value pattern
  pattern='"'$key'"[[:space:]]*:[[:space:]]*[0-9][0-9]*'
  value=$(grep -o "$pattern" "$file" | head -n 1 | grep -o '[0-9][0-9]*$' || true)
  if [[ -z $value ]]; then
    printf '%s\n' "$fallback"
  else
    printf '%s\n' "$value"
  fi
}

http_read_string() {
  local file=$1 key=$2 fallback=$3 line value pattern
  pattern='"'$key'"[[:space:]]*:[[:space:]]*"[^"]*"'
  line=$(grep -o "$pattern" "$file" | head -n 1 || true)
  if [[ -z $line ]]; then
    printf '%s\n' "$fallback"
    return
  fi
  value=$(printf '%s\n' "$line" | cut -d'"' -f4)
  printf '%s\n' "$value"
}

http_validate_url() {
  local url=$1
  [[ $url =~ ^https?://[^[:space:]]+$ ]] || http_die "url must start with http:// or https://"
}

http_format_seconds() {
  local value=$1
  printf '%.3f\n' "$value"
}
