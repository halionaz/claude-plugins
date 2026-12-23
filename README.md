# halion's Claude Code plugins

개인 엔지니어링 원칙을 Claude Code 플러그인으로 패키징한 것. 어느 컴퓨터에서든 두 줄로 설치한다.

## 설치

```
/plugin marketplace add halionaz/claude-plugins
/plugin install halion-engineering@halion
```

설치 요약에 `Run /reload-plugins to activate.`가 뜨면 그 명령을 실행한다.

자동 업데이트는 서드파티 마켓플레이스에서 기본으로 꺼져 있다. 컴퓨터마다 한 번 켠다:
`/plugin` → Marketplaces → `halion` → auto-update. 받은 버전은 다음 실행이나 `/reload-plugins`부터
적용된다.

## 구성

`halion-engineering` 플러그인 하나이고, 2단 구조다.

**1단 — 항상 적용 (`PRINCIPLES.md`)**

`SessionStart` hook이 매 세션 시작에 주입한다. 메인 세션에서 CLAUDE.md처럼 작동하지만 레포에
들어있어서 여러 컴퓨터에 배포된다. 매 세션 토큰을 쓰므로 짧게 유지한다.

**2단 — 필요할 때 로드 (`skills/`)**

| 스킬 | 언제 |
|---|---|
| `code-craft` | 코드를 쓰거나 고칠 때 |
| `code-review` | 리뷰할 때, 리뷰 피드백을 반영할 때 |
| `frontend` | 컴포넌트·훅·상태·폼을 다룰 때 (작업·리뷰 공통) |
| `pr-review-loop` | PR을 만들기 전, 서브에이전트 리뷰를 수렴할 때까지 돌릴 때 |
| `pr-writing` | 커밋·PR 메시지를 쓸 때 |

**agents/**

`pr-reviewer` 하나다. `pr-review-loop`가 라운드마다 띄운다. SessionStart 출력은 서브에이전트에
닿지 않으므로 `PRINCIPLES.md`를 직접 읽게 한다.

`PRINCIPLES.md`에는 **모든 코드에 불변하게 적용되는 것**만 둔다. 트랙별 상세는 스킬로 내린다.

**hooks/**

`inject-principles.sh` 하나다. `PRINCIPLES.md`를 주입하고, 없거나 비었거나 못 읽으면 경고를 세션에
남긴다. 고친 뒤에는 `sh -n hooks/*.sh`로 문법을 보고 `CLAUDE_PLUGIN_ROOT`를 빈 디렉토리로
줘서 경고 경로를 부러뜨려 확인한다.

**커밋 규칙은 훅으로 강제하지 않는다.** `Co-Authored-By` 트레일러 차단을 `PreToolUse`로
넣었다가 뺐다 — 플러그인이 user 스코프라 모든 레포에 걸리는데, 트레일러가 규약인 레포
(OSS 기여, 페어 커밋)에서 막히면 모델이 트레일러만 지우고 커밋해 공동저자가 조용히 사라진다.
막으려던 것과 같은 형태의 결함을 반대 방향으로 만드는 셈이라 산문 강제로 되돌렸다.
커맨드 문자열 파싱이 형태를 하나씩 따라잡는 싸움이 된 것도 이유다 — `-c`와 `-F` 네 형태는
세 라운드에 걸쳐 닫았지만 에디터로 여는 커밋, `commit.template`, 따옴표 안 공백 경로는 끝내
못 본다. 전부 보려면 최종 메시지 하나만 읽는 레포별 `commit-msg` 훅이어야 하는데, 그건
플러그인으로 배포되지 않는다.

출처: [ponytail](https://github.com/DietrichGebert/ponytail),
[toss/frontend-fundamentals](https://github.com/toss/frontend-fundamentals/tree/main/fundamentals/code-quality)

스킬은 `/halion-engineering:code-review`처럼 직접 부를 수도 있다.

## 수정

원칙을 고치려면 `PRINCIPLES.md`를, 상세 규율을 고치려면 해당 `SKILL.md`를 편집하고 push한다.
자동 업데이트를 켠 컴퓨터는 알아서 받는다. 바로 받으려면 `claude plugin marketplace update halion` 후
`claude plugin update halion-engineering@halion`.

`plugin.json`에 `version`을 두지 않는다. 없으면 커밋 SHA가 버전이 되어 main에 들어간 커밋이 모두
배포되고, 있으면 값을 올리기 전까지 배포되지 않는다. `claude plugin validate`의 version 경고는
무시한다.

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
