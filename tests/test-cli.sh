#!/usr/bin/env bash

set -euo pipefail

REPOSITORY_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CLI="$REPOSITORY_ROOT/create-project-system"
TEST_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/create-project-system-test.XXXXXX")"

cleanup() {
  rm -rf "$TEST_ROOT"
}
trap cleanup EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

assert_contains() {
  local file="$1"
  local expected="$2"
  grep -F "$expected" "$file" >/dev/null ||
    fail "$file does not contain: $expected"
}

assert_absent() {
  local path="$1"
  [[ ! -e "$path" ]] || fail "$path should not exist"
}

bash -n "$CLI"

fullstack="$TEST_ROOT/fullstack"
"$CLI" \
  --preset fullstack-go \
  --project-name acme-ops \
  --product-name "Acme & Ops" \
  --target "$fullstack" \
  --yes \
  --non-interactive
(
  cd "$fullstack"
  ./scripts/check-project-docs.sh
)
assert_contains "$fullstack/AGENTS.md" "React + TypeScript + Vite"
assert_contains "$fullstack/AGENTS.md" "Node tooling: nub"
assert_contains "$fullstack/README.md" "Acme & Ops"

override="$TEST_ROOT/override"
"$CLI" \
  --preset fullstack-go \
  --frontend sveltekit \
  --backend python-fastapi \
  --database mysql \
  --package-manager yarn \
  --project-name override-app \
  --target "$override" \
  --yes \
  --non-interactive
assert_contains "$override/AGENTS.md" "SvelteKit + TypeScript"
assert_contains "$override/AGENTS.md" "Python + FastAPI"
assert_contains "$override/AGENTS.md" "Database: mysql"
assert_contains "$override/AGENTS.md" "Node tooling: yarn"

custom="$TEST_ROOT/custom"
printf '5\ncustom-app\nCustom App\n3\n3\n2\n2\n%s\ny\n' "$custom" |
  "$CLI"
assert_contains "$custom/AGENTS.md" "Vue + TypeScript + Vite"
assert_contains "$custom/AGENTS.md" "Python + FastAPI"
assert_contains "$custom/AGENTS.md" "Database: postgres"

dry_run="$TEST_ROOT/dry-run"
"$CLI" \
  --preset api-rust \
  --project-name dry-run \
  --target "$dry_run" \
  --dry-run \
  --non-interactive
assert_absent "$dry_run"

cancelled="$TEST_ROOT/cancelled"
printf '\ncancelled\nCancelled\n%s\nn\n' "$cancelled" | "$CLI"
assert_absent "$cancelled"

if "$CLI" \
  --preset fullstack-go \
  --project-name acme-ops \
  --target "$fullstack" \
  --yes \
  --non-interactive >"$TEST_ROOT/overwrite.log" 2>&1; then
  fail "existing output should require --force"
fi
assert_contains "$TEST_ROOT/overwrite.log" "refusing to overwrite"

printf 'PASS: create-project-system CLI acceptance suite\n'

