#!/bin/sh
# PreToolUse(Bash) hook — 커밋 메시지의 Co-Authored-By 트레일러를 차단한다.
#
# pr-writing 스킬이 이 트레일러를 금지하지만, 하네스 내장 프롬프트에는 정반대 지시가 있다
# ("End git commit messages with: Co-Authored-By: ..."). 스킬이 로드되지 않은 세션에서는
# 내장 지시가 이기고, 결과는 push 후에야 보인다 — 조용한 결함이다. 산문 대신 여기서 잡는다.
#
# 천장: 커맨드 문자열과 -F 파일까지만 본다. 에디터로 여는 커밋이나 commit.template은 못 본다.
# 전부 잡으려면 레포의 commit-msg 훅이어야 하는데 그건 플러그인으로 배포되지 않는다.
#
# exit 2 = 툴 호출 차단 + stderr를 모델에게 전달.
set -eu

payload=$(cat)

# git commit이 아니면 볼 것 없다. `git -c user.email=x commit`처럼 사이에 옵션이 끼는
# 형태까지 걸리게 느슨히 잡는다. 실제 차단은 아래 트레일러 패턴이 정한다.
case "$payload" in
  *git*commit*) ;;
  *) exit 0 ;;
esac

# 진짜 트레일러는 항상 <email> 꼴을 달고 있다. 규칙 자체를 본문에서 언급하는 커밋
# (`docs: Co-Authored-By 금지 추가`)은 여기 안 걸린다.
TRAILER='co-authored-by:[^"]*<[^>]*@'

block() {
  echo "커밋 메시지에 Co-Authored-By 트레일러가 있음 ($1). 이 레포는 금지함(pr-writing 스킬)." >&2
  echo "트레일러를 지우고 다시 실행할 것. 하네스 기본 지시보다 이 규칙이 우선함." >&2
  exit 2
}

# 1. -m이나 히어독으로 준 메시지는 커맨드 문자열 안에 있다.
if printf '%s' "$payload" | grep -qiE "$TRAILER"; then
  block "커맨드"
fi

# 2. -F <path> / --file=<path>는 커맨드에 경로만 남는다. 그 파일도 읽는다.
#    `-F -`는 stdin이라 위 1번에 이미 잡혀 있다.
msgfile=$(printf '%s' "$payload" | grep -oE '(--file=|-F +)[^ "\\]+' | head -1 | sed -E 's/^(--file=|-F +)//')
if [ -n "$msgfile" ] && [ -r "$msgfile" ] && grep -qiE "$TRAILER" "$msgfile"; then
  block "$msgfile"
fi

exit 0
