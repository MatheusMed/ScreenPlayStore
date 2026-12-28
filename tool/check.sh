#!/bin/sh
# Análise e testes em partes simultâneas. Uso: tool/check.sh [pasta de testes...]
# Sem --no-test-assets os processos disputariam build/unit_test_assets.
cd "$(dirname "$0")/.." || exit 1
out=$(mktemp -d)
dart analyze > "$out/analyze" 2>&1 & pids="$!"
if [ $# -eq 0 ]; then
  set -- "test/domain test/imaging test/editor test/settings" \
    "test/analysis test/composer test/render" \
    "test/projects test/export" "test/widgets"
fi
n=0
for group in "$@"; do
  n=$((n + 1))
  # shellcheck disable=SC2086
  flutter test --no-pub --no-test-assets --concurrency=4 -r failures-only \
    $group > "$out/test$n" 2>&1 & pids="$pids $!"
done
status=0
for p in $pids; do wait "$p" || status=1; done
for f in "$out"/*; do echo "== $(basename "$f")"; grep -vE '^#[0-9]+ |^ *(package:|dart:)' "$f" | tail -${LINES_MAX:-60}; done
rm -r "$out"
exit $status
