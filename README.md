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

**가드 (`hooks/`)**

산문으로만 두면 스킬이 안 뜬 세션에서 새는 규칙을 기계로 잡는다.

| hook | 무엇 |
|---|---|
| `inject-principles.sh` | `PRINCIPLES.md` 주입. 없거나 못 읽으면 경고를 세션에 남긴다 |
| `block-coauthor-trailer.sh` | `git commit`의 `Co-Authored-By` 트레일러를 차단(exit 2). 하네스 내장 프롬프트가 이 트레일러를 요구하므로 스킬만으로는 못 막는다 |

훅 자신이 죽으면 조용히 통과한다(문법 오류 → exit 2가 아닌 코드 → PreToolUse는 통과시킴).
고친 뒤에는 `sh -n hooks/*.sh`로 문법을 보고, 페이로드 픽스처로 부러뜨려 확인한다.

픽스처는 **파일에 적어서** 넣는다 — 트레일러를 셸 명령줄에 직접 쓰면 그 명령이 훅에 막힌다.

```
sh hooks/block-coauthor-trailer.sh < case.json ; echo $?
```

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

편집 후에는 `/reload-plugins`.

검증은 `claude plugin validate plugins/halion-engineering`.

- 잡는 것: 매니페스트 스키마, `hooks.json` 문법 (깨지면 플러그인 로드 전체가 죽는다고 알려준다)
- **못 잡는 것: 파일 존재.** `PRINCIPLES.md`나 `SKILL.md`를 통째로 지워도 ✔가 뜬다
- 레포 루트에서 `claude plugin validate .`을 실행하면 마켓플레이스 매니페스트만 보고 플러그인은
  쳐다보지도 않는다. 경로를 반드시 지정한다

`PRINCIPLES.md` 주입 실패는 hook이 세션 첫 줄에 경고로 알린다.
