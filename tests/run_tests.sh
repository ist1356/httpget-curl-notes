#!/usr/bin/env bash
set -euo pipefail

root_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/http_helpers.sh
source "$root_dir/lib/http_helpers.sh"

pass=0
fail=0

check_equal() {
  local label=$1 expected=$2 actual=$3
  if [[ $actual == "$expected" ]]; then
    printf 'ok %s\n' "$label"
    pass=$((pass + 1))
  else
    printf 'not ok %s (expected %s, got %s)\n' "$label" "$expected" "$actual" >&2
    fail=$((fail + 1))
  fi
}

check_contains() {
  local label=$1 needle=$2 haystack=$3
  if [[ $haystack == *"$needle"* ]]; then
    printf 'ok %s\n' "$label"
    pass=$((pass + 1))
  else
    printf 'not ok %s (missing %s)\n' "$label" "$needle" >&2
    fail=$((fail + 1))
  fi
}

config="$root_dir/config/httpget.json"
check_equal "timeout from config" "12" "$(http_read_number "$config" timeout_seconds 15)"
check_equal "retry fallback" "9" "$(http_read_number "$config" missing_key 9)"
check_equal "user agent" "httpget/1.0" "$(http_read_string "$config" user_agent "none")"

if (http_validate_url "ftp://127.0.0.1/file" >/dev/null 2>&1); then
  printf 'not ok url scheme guard\n' >&2
  fail=$((fail + 1))
else
  printf 'ok url scheme guard\n'
  pass=$((pass + 1))
fi

stub_dir=$(mktemp -d)
trap 'rm -rf "$stub_dir"' EXIT
cat >"$stub_dir/curl" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
out=""
while (($# > 0)); do
  case $1 in
    --output)
      out=${2:-}
      shift 2
      ;;
    *)
      shift
      ;;
  esac
done
if [[ -n $out ]]; then
  printf 'healthy\n' >"$out"
fi
printf '200 0.120 0.010 0.080 8\n'
STUB
chmod +x "$stub_dir/curl"

output=$(PATH="$stub_dir:$PATH" "$root_dir/bin/httpget" "http://127.0.0.1/health")
check_contains "status in output" "status=200" "$output"
check_contains "total timing" "total=0.120s" "$output"
check_contains "byte count" "bytes=8" "$output"

if (( fail > 0 )); then
  printf '%d checks failed\n' "$fail" >&2
  exit 1
fi
printf '%d checks passed\n' "$pass"
