# halion's Claude Code plugins

개인 엔지니어링 원칙을 Claude Code 플러그인으로 패키징한 것. 어느 컴퓨터에서든 두 줄로 설치한다.

## 설치

```
/plugin marketplace add halionaz/claude-plugins
/plugin install halion-engineering@halion
```

설치 요약에 `Run /reload-plugins to activate.`가 뜨면 그 명령을 실행한다.

## 구성

`halion-engineering` 플러그인 하나이고, 2단 구조다.

**1단 — 항상 적용 (`PRINCIPLES.md`)**

`SessionStart` hook이 매 세션 시작에 주입한다. CLAUDE.md와 같은 강도로 작동하지만 레포에
들어있어서 여러 컴퓨터에 배포된다. 매 세션 토큰을 쓰므로 짧게 유지한다.

**2단 — 필요할 때 로드 (`skills/`)**

| 스킬 | 언제 |
|---|---|
| `code-craft` | 코드를 쓰거나 고칠 때 |
| `code-review` | 리뷰할 때, 리뷰 피드백을 반영할 때 |
| `frontend` | 컴포넌트·훅·상태·폼을 다룰 때 (작업·리뷰 공통) |
| `pr-writing` | 커밋·PR 메시지를 쓸 때 |

`PRINCIPLES.md`에는 **모든 코드에 불변하게 적용되는 것**만 둔다. 트랙별 상세는 스킬로 내린다.

출처: [ponytail](https://github.com/DietrichGebert/ponytail),
[toss/frontend-fundamentals](https://github.com/toss/frontend-fundamentals/tree/main/fundamentals/code-quality)

스킬은 `/halion-engineering:code-review`처럼 직접 부를 수도 있다.

## 수정

원칙을 고치려면 `PRINCIPLES.md`를, 상세 규율을 고치려면 해당 `SKILL.md`를 편집하고 push한다.
다른 컴퓨터에서는 `/plugin marketplace update halion` 후 `/plugin update halion-engineering`.

버전을 올려야 업데이트가 배포되므로 `plugins/halion-engineering/.claude-plugin/plugin.json`의
`version`을 함께 올린다.

## 로컬 개발

```
claude --plugin-dir ~/Dropbox/DEV/claude-plugins/plugins/halion-engineering
```

편집 후에는 `/reload-plugins`. 검증은 `claude plugin validate`.
