#!/usr/bin/env bash
set -euo pipefail

root_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/http_helpers.sh
source "$root_dir/lib/http_helpers.sh"

config="$root_dir/config/httpget.json"
value=$(http_read_number "$config" timeout_seconds 99)
if [[ $value != "12" ]]; then
  printf 'expected 12, got %s\n' "$value" >&2
  exit 1
fi

fallback=$(http_read_number "$config" absent 7)
if [[ $fallback != "7" ]]; then
  printf 'expected fallback 7, got %s\n' "$fallback" >&2
  exit 1
fi

printf 'config parse checks passed\n'
