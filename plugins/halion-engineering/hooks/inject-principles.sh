#!/bin/sh
# additionalContext JSON은 플러그인 hook에서 누락된 사례가 있어 평문 stdout을 쓴다 (anthropics/claude-code#16538).
set -eu

PRINCIPLES="${CLAUDE_PLUGIN_ROOT}/PRINCIPLES.md"

# 원칙이 빠진 세션이 정상처럼 보이지 않도록 stdout으로 모델에도 알린다.
if [ ! -f "$PRINCIPLES" ] || [ ! -r "$PRINCIPLES" ] || [ ! -s "$PRINCIPLES" ]; then
  echo "[halion-engineering] PRINCIPLES.md 없거나 비었거나 읽을 수 없음: $PRINCIPLES" >&2
  echo "**halion-engineering 원칙 주입 실패** — \`$PRINCIPLES\`가 없거나 비었거나 읽기 권한이 없음."
  echo "이번 세션에는 원칙이 적용되지 않았음. 사용자에게 먼저 알릴 것."
  exit 0
fi

cat "$PRINCIPLES"
