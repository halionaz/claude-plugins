#!/bin/sh
# SessionStart hook — PRINCIPLES.md를 매 세션 컨텍스트에 주입한다.
#
# SessionStart는 stdout이 그대로 모델 컨텍스트로 들어가는 몇 안 되는 이벤트다
# (UserPromptSubmit, UserPromptExpansion과 함께). 플러그인 hook에서
# hookSpecificOutput.additionalContext JSON은 모델까지 전달되지 않은 사례가
# 보고돼 있어(anthropics/claude-code#16538, closed as not planned) 평문 stdout을 쓴다.
set -eu

PRINCIPLES="${CLAUDE_PLUGIN_ROOT}/PRINCIPLES.md"

# 파일이 없어도 세션은 열어준다. 다만 조용히 넘어가지는 않는다 — 원칙이 빠진 세션과 적용된
# 세션이 겉으로 같으면 빠진 걸 아무도 모른 채로 계속 쓴다. 경고를 stdout으로도 내보내는
# 이유는 그게 모델까지 확실히 닿는 유일한 경로이기 때문이다(위 주석).
if [ ! -r "$PRINCIPLES" ]; then
  echo "[halion-engineering] PRINCIPLES.md 없거나 읽을 수 없음: $PRINCIPLES" >&2
  echo "**halion-engineering 원칙 주입 실패** — \`$PRINCIPLES\`가 없거나 읽기 권한이 없음."
  echo "이번 세션에는 원칙이 적용되지 않았음. 사용자에게 먼저 알릴 것."
  exit 0
fi

cat "$PRINCIPLES"
