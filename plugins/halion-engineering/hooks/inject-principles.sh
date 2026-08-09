#!/bin/sh
# SessionStart hook — PRINCIPLES.md를 매 세션 컨텍스트에 주입한다.
#
# SessionStart는 stdout이 그대로 모델 컨텍스트로 들어가는 몇 안 되는 이벤트다
# (UserPromptSubmit, UserPromptExpansion과 함께). 플러그인 hook에서
# hookSpecificOutput.additionalContext JSON은 모델까지 전달되지 않은 사례가
# 보고돼 있어(anthropics/claude-code#16538, closed as not planned) 평문 stdout을 쓴다.
set -eu

PRINCIPLES="${CLAUDE_PLUGIN_ROOT}/PRINCIPLES.md"

# 파일이 없으면 조용히 통과한다. 세션 시작을 막는 것보다 원칙이 빠지는 게 낫다.
[ -f "$PRINCIPLES" ] || exit 0

cat "$PRINCIPLES"
