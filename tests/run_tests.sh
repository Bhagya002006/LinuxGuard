#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0

assert_eq() {
  local name="$1" expected="$2" actual="$3"
  if [[ "$expected" == "$actual" ]]; then
    echo "[PASS] $name"
    ((PASS+=1))
  else
    echo "[FAIL] $name (expected=$expected actual=$actual)"
    ((FAIL+=1))
  fi
}

tmp="$ROOT_DIR/logs/test_sample.log"
mkdir -p "$ROOT_DIR/logs"
cat > "$tmp" <<'EOF'
INFO service started
ERROR database connection failed
WARNING disk getting full
CRITICAL service unavailable
INFO request completed
EOF

lines="$(wc -l < "$tmp" | tr -d ' ')"
errors="$(grep -Eic 'error|failed|failure' "$tmp" || true)"
warnings="$(grep -Eic 'warn|warning' "$tmp" || true)"
critical="$(grep -Eic 'critical|emergency|fatal|panic' "$tmp" || true)"

assert_eq "Sample log line count" "5" "$lines"
assert_eq "Error counter" "1" "$errors"
assert_eq "Warning counter" "1" "$warnings"
assert_eq "Critical counter" "1" "$critical"

if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck "$ROOT_DIR/main.sh" "$ROOT_DIR"/lib/*.sh "$ROOT_DIR"/modules/*.sh "$ROOT_DIR"/scheduler/*.sh; then
    echo "[PASS] ShellCheck"
    ((PASS+=1))
  else
    echo "[FAIL] ShellCheck"
    ((FAIL+=1))
  fi
else
  echo "[INFO] ShellCheck not installed; skipped static analysis."
fi

rm -f "$tmp"
echo
echo "Test summary: $PASS passed, $FAIL failed"
(( FAIL == 0 ))
