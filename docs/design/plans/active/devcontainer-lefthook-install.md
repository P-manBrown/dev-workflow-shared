---
schema: gc.build.plan.v1
workflow:
  id: dws-5621j
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-writing-plans
producer:
  formula: superpowers-build
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: /Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/devcontainer-lefthook-install/requirements.md
      hash: sha256:2748fe71ecf8687601e0dcac2bba2e55b992e169242a829355a68f717f76e205
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: /Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/devcontainer-lefthook-install/brainstorming/design.md
      hash: sha256:ddabdc90e18f723f2efa95c9d618611e79e1e096d66d95d1dcf281318d4e1e88
    - path: /Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/devcontainer-lefthook-install/brainstorming/design-approval.md
      hash: sha256:d832a3c77d33e1b59ac63f42668dad9984995779e5f36e37e335c2f29e23ae82
  coverage:
    - id: REQ-001
      status: covered
    - id: REQ-002
      status: covered
    - id: REQ-003
      status: covered
    - id: REQ-004
      status: covered
    - id: REQ-005
      status: covered
    - id: REQ-006
      status: covered
    - id: REQ-007
      status: covered
    - id: REQ-008
      status: covered
---

# dws 自身の Dev Container に lefthook の hook を入れる Implementation Plan

Spec: docs/design/specs/devcontainer-lefthook-install/requirements.md

> **For Gas City implementation lanes:** この計画の `### Task 1` が実装 bead 1 つになる（Task は 1 つだけ）。Step は checkbox（`- [ ]`）で書いてあり、上から順に 1 つの実装の worktree の中で行う。push・PR の作成・この build の要件・設計・計画のコミットは Task に含めない。これらは publish の段の仕事で、「publish の段への引き継ぎ」に文章で書いた。Task 1 は、PR の本文の下書きとコミットしない確かめの記録を作って終わる。

**Goal:** 根に `package.json`・`package-lock.json`・`lefthook.yml` を足し、`.gitignore` に `/node_modules/` を足し、`.devcontainer/postCreateCommand.sh` の最後に `Setting up Lefthook...` の節を足す。hook の振る舞いを、City の rig の clone に hook を入れずに、独立した一時の `git clone` で確かめる。

**Architecture:** 変える物は 5 ファイルだけで、3 つのコミットに分ける（道具、hook の定義、postCreate の節）。lefthook の道具は npm の devDependency `@evilmartians/lefthook` で入れ、hook の中身は同期の写し `.lefthook/pre-commit/*.sh` を台本の元の tascon-backend と同じ置き方で呼ぶだけにする。土台（PR #28）は `.lefthook/` を持たないので、hook の確かめは `origin/main` から作った独立した一時の clone にこの 5 ファイルを当てて行い、rig の clone とその作業木では lefthook も npm の install script も走らせない（TS-5）。

**Tech Stack:** bash、git、git-spice、npm 10（node 22）、`@evilmartians/lefthook` 2.x、jq、ShellCheck v0.11.0、markdownlint-cli2 0.24.0（`npx`）、`gc mail`

---

## Summary

- 要件: `docs/design/specs/devcontainer-lefthook-install/requirements.md`（REQ-001〜REQ-008、approved）。設計: 同じディレクトリの `brainstorming/design.md`（方式 T1・H1・B1、autonomous で approved。要約は `brainstorming/design-approval.md`）
- 仕事は 1 つの Task にまとめた。5 ファイルは互いに小さく、確かめ（独立した一時の clone での hook の発火）は 5 ファイルがそろって初めてできるので、分けると試せない Task ができる
- Task 1 の中のコミットは 3 つ。コミット 1 = `package.json`・`package-lock.json`・`.gitignore`（REQ-001・REQ-002）、コミット 2 = `lefthook.yml`（REQ-003）、コミット 3 = `.devcontainer/postCreateCommand.sh`（REQ-004）。git-spice-workflow の「1 コミットに 1 つの決定」による
- 確かめ（REQ-005〜REQ-008）は Task 1 の後半の Step で行い、結果を artifact root の `implementation/` に、コミットしない記録として残す。PR の Testing はその記録から書く

| 段 | 誰が | 何を |
|----|------|------|
| Task 1（実装） | 実装の段 | 5 ファイルと 3 コミット、受け入れの試し、独立した一時の clone での hook の確かめと R1、lint、REQ-007 の mayor へのメール（要る時だけ）、PR の本文の下書き、publish への引き継ぎの記録 |
| publish の段（Task ではない） | publish の段 | この build の要件・設計・計画のコミット、push、draft PR の作成（base `build/devcontainer-git-spice-merge`） |

### 計画を書く時に確かめた事（2026-12-22）

- P1: `git fetch origin` の後で、`origin/main`=`e56673d03f5708c9d2cd033a4c24b4660bc859f5`、`origin/build/devcontainer-git-spice-merge`=`eec8942a59a3e3131eb7cfc8da499849ff8df1cf`。土台は `origin/main` を含まない（`git merge-base --is-ancestor` が偽）。このままなら REQ-007 の「含まない間」の扱いになる。実装の時点で Step 1 が確かめ直す
- P2: 土台の `.devcontainer/postCreateCommand.sh` は `set -eu`、`Setting up Git...`（git-spice の 3 つの `--local` 設定と注記）、`Setting up GitHub CLI...`（`if ! gh auth status …` の案内。字下げはタブ）の 2 節で、各節は空行で区切られ、ファイルは `fi` と改行で終わる。土台の `.gitignore` は `/.claude/settings.local.json` の 1 行だけ（main は `/.claude/hook-state/` も持つ）。土台の根には `package.json`・`lefthook.yml`・`.lefthook/` が無い
- P3: このコンテナの道具: node v22.16.0、npm 10.9.2、jq（`/usr/bin/jq`）、アーキテクチャ `aarch64`。`shellcheck` と `lefthook` は無い。rig の clone の hook の置き場（`git rev-parse --git-path hooks` = `.git/hooks`、`core.hooksPath` は無い）には `*.sample` だけがある
- P4: 使い捨ての、git の外のディレクトリで `npm install --save-dev --ignore-scripts @evilmartians/lefthook` を走らせると、`package.json` は `{"devDependencies": {"@evilmartians/lefthook": "^2.3.3"}}` だけになり（`name`・`version` は足されない）、`package-lock.json` は `lockfileVersion: 3` で、根の `"name"` に **走らせたディレクトリの名前** が入る。`node_modules/` の中の package は `@evilmartians/lefthook` の 1 つだけで、各 OS・CPU の lefthook のバイナリを同じ package の中に持つ（`postinstall` は `node postinstall.js`）
- P5: lefthook 2.3.3 の `lefthook install` が書く hook（`.git/hooks/pre-commit` など）は、`call_lefthook` という関数を持ち、PATH の `lefthook`、次に **install した clone の `node_modules` の中のバイナリの絶対の道**、次に `git rev-parse --show-toplevel` の `node_modules`、と順に探す。どれも無ければ `Can't find lefthook in PATH` と出して終了コード 0 で終わる（コミットを止めない）。そのため R1 は「止める」より「同じ clone の `node_modules` のバイナリで確かめが走る」になると見込む。ただし実装の段が Step 10 で実際に確かめ、見込みでなく結果を記録する
- P6: lefthook 2.3.3 は `lefthook run` の時にも hook を同期（install）する（`LEFTHOOK_NO_AUTO_INSTALL` で止められる）。rig の clone とその作業木で `npx lefthook …` を 1 つでも走らせると、rig の clone の共有の `.git/hooks` に hook が入りうる。TS-5 の「npm に `--ignore-scripts`」に加え、この計画では rig の clone とその作業木で `lefthook` のコマンドを一切走らせない
- P7: 土台の `.github/workflows/ci.yml` は、`bash sync/tests/run.sh`、`files/all/**/tests/run.sh`、`git ls-files '*.sh'` への ShellCheck（`SHELLCHECK_VERSION: v0.11.0`、x86_64 の sha256 で固定）、`**/*.{md,markdown}` への markdownlint を走らせる。`.markdownlint-cli2.jsonc` の `ignores` は `**/node_modules/**` を含む。PR テンプレートの Related Documents の印は `- ✅ Plan: <道>` の形（PR #28 の本文）

## Current System

- 土台 `build/devcontainer-git-spice-merge`（PR #28、OPEN）は PR #26（`chore/disable-git-spice-navigation-comment`、OPEN）の上にあり、PR #26 の base は main。どちらも PR #31（自身を同期の配る先にする）より前で、同期の写し `.lefthook/pre-commit/check-docs.sh`・`check-links.sh`・`check-plan-completion.sh`・`lib/index.sh` と `.claude/skills/plan-completion/scripts/lib/markdown.jq` を持たない。main（`e56673d`）はこれらを持つ
- 土台の `.devcontainer/postCreateCommand.sh`（全文）:

```bash
#!/usr/bin/env bash
set -eu

echo 'Setting up Git...'
# Stop git-spice from adding its stack navigation comment to pull requests.
# Let the merge commands of git-spice merge a stack by squash.
# .git/config is shared by every worktree, so setting it once here is enough.
git config --local spice.submit.navigationComment false
git config --local spice.experiment.merge true
git config --local spice.merge.method squash

echo 'Setting up GitHub CLI...'
if ! gh auth status > /dev/null 2>&1; then
    echo 'GitHub CLI is not logged in. Log in with "gh auth login --with-token < <token file>".'
fi
```

（上の `echo 'GitHub CLI is not logged in. …'` の行の字下げは、実物では空白でなくタブ 1 つ。）

- 土台の `.devcontainer.json`: 像 `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`、`postCreateCommand` は `bash ./.devcontainer/postCreateCommand.sh`、`workspaceFolder` は書いていない（既定の `/workspaces/<clone のディレクトリの名前>`）。lefthook の Feature は無い
- 写しの台本の振る舞い（main）: `check-links.sh` は index にある追加・変更の Markdown のリンクが index のファイル・見出しを指すかと、消したファイルへのリンクを見る。止める時は `<file>: link (<link>) points to <path>, which is not in the commit` を出して終了コード 1。`check-plan-completion.sh` は `docs/design/plans/active/<名前>.md` を `completed/` に移さずに消すと `deleted without adding docs/design/plans/completed/<名前>.md (move the plan instead of deleting it)` で止める。`check-docs.sh` は作業木の `docs/tech-debt`・`docs/decisions`・`docs/design/plans`・`ARCHITECTURE.md` を見る。どれも jq が無いと終了コード 1
- 実装の worktree は、実装の formula の prepare-worktree が rig の clone から `git worktree add` で作る。item branch は `gc.var.base_branch`（`build/devcontainer-git-spice-merge`）の上に、git-spice-workflow の「ブランチ作成ルール」で名前を決めて作られる（type は PR タイトルと同じ `build` になる見込み。例 `build/devcontainer-lefthook-install`）。この worktree の `.git` は rig の clone の共有の物で、hook の置き場も共有（TS-5）
- この build の成果物（要件・設計・この計画）は、rig の clone のメインのチェックアウトの `docs/design/` の下に、追跡されないファイルとしてある。メインのチェックアウトは別のブランチ（`chore/devcontainer-features-upgrade`）にあり、触れない

## Proposed Implementation

### ファイルの構成

実装の worktree（item branch）でコミットする物:

| ファイル | 変更 | コミット | 要件 |
|----------|------|----------|------|
| `package.json` | 新規。`private: true` と devDependency `@evilmartians/lefthook` だけ | 1 | REQ-001 |
| `package-lock.json` | 新規。npm が作った物を手を加えずに | 1 | REQ-001 |
| `.gitignore` | 最後に `/node_modules/` の 1 行を足す | 1 | REQ-002 |
| `lefthook.yml` | 新規。REQ-003 の中身そのまま | 2 | REQ-003 |
| `.devcontainer/postCreateCommand.sh` | 最後に空行と 3 行の節を足す | 3 | REQ-004 |

コミットしない物（`$OUT` = メインのチェックアウトの `docs/design/specs/devcontainer-lefthook-install/implementation/`。どのブランチにも入れない。publish の段もコミットしない）:

- `$OUT/env.sh`（共通の値）
- `$OUT/acceptance.sh`（実装の worktree での受け入れの試し。Task 1 の「失敗する試し」）
- `$OUT/base-contains-main`（REQ-007 の判定。`yes` か `no`）
- `$OUT/mayor-mail`（REQ-007 のメールの結果。`sent`・`not_needed`・`failed: <理由>`）
- `$OUT/logs/`（確かめの出力）
- `$OUT/verification.md`（この計画の Verification の判定）
- `$OUT/pr-body.md`（PR の本文の下書き。英語）
- `$OUT/publish-handoff.md`（publish の段への引き継ぎの値）

一時の物（Step 12 で消す）: `$CLONE_ROOT`（既定 `${TMPDIR:-/tmp}/dws-lefthook-check`）の下の独立した一時の clone `dws` と、その worktree `r1`。

変えない物（REQ-006）: 写し（`.lefthook/`・`.claude/` の共通ファイル）、`files/all/`、同期の manifest、`.github/workflows/`、`.devcontainer.json`・`.devcontainer-lock.json`・`.devcontainer/` のほかのファイル、PR #26・#28 のブランチ、メインのチェックアウトのブランチ。

### rig の clone で守る事（TS-5、P6）

実装の worktree とメインのチェックアウトは、rig の clone の共有の `.git/hooks` を使う。そこで次を守る。

- npm は、Step 3 の `npm install --save-dev --ignore-scripts …` だけを、しかも git の外の一時のディレクトリで走らせる。実装の worktree で `npm ci`・`npm install` を走らせない
- `npx lefthook …`・`lefthook …` を、rig の clone のどの作業木でも走らせない（`lefthook run` も hook を入れる。P6）
- `npm ci`・`npx lefthook validate`・`npx lefthook install`・`lefthook run`・hook の発火・R1 は、`$CLONE`（独立した一時の `git clone`）とその worktree `$R1WT` でだけ行う
- Step 12 で、rig の clone の hook の置き場に lefthook の hook が無いこと、rig の clone のどの作業木にも追跡されない `lefthook.yml` が無いことを確かめる（`$OUT/acceptance.sh`）

### 共通の値

Task 1 の Step 0 で `$OUT/env.sh` を書く。以後の各 Step は、最初の行でこれを読む。

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
```

各 Step のコマンドは **bash で** 走らせる（Claude Code の Bash の道具が zsh の時は `bash <<'STEP'` … `STEP` で包む）。コマンドは実装の worktree の根から始める。

### 止まる時

次のどれかに当たったら、その Step から先を行わない。行ったコマンドと出力、`git rev-parse HEAD`、`git status --porcelain` を実装の bead の notes に書き、`$OUT/publish-handoff.md` の 1 行目を `status: blocked` にし、`gc mail send mayor` で知らせ（件名 `[my-city] 問題: lefthook の hook の実装を止めた (<実装の bead id>)`、本文は日本語で、何が落ちたか・今の状態・次に要る事）、共通の指示の blocked の扱いで止まる。

- S-1: 実装の worktree の item branch が `origin/build/devcontainer-git-spice-merge` を含まない、または item branch に Task 1 の外のコミットがある、または作業木が汚れている（Step 1）
- S-2: rig の clone の hook の置き場に、始める前から `*.sample` の外のファイルがある（Step 1。誰が入れた物か分からないまま進めない）
- S-3: Step 3 の npm が registry に繋がらず落ちる（`net-retry` でも直らない）
- S-4: Step 8〜10 の確かめのどれかが、要件の「規則: hook の発火」の表と違う結果になり、その原因が写しの台本（`.lefthook/`）にある。写しは直さず、`files/all/` を変える別の作業として mayor に返す（要件の Example Mapping、City の決まり 2）。原因がこの PR の 5 ファイルにあれば、止まらずに直して同じ Step をやり直す
- S-5: Step 12 で、rig の clone の hook の置き場に lefthook の hook があるか、rig の clone のどこかの作業木に追跡されない `lefthook.yml` がある（TS-5 が破られた）。消す前に、どの作業木・どのファイルかを bead に書く

道具が無くて走らない確かめ（ShellCheck の取得が落ちた、など）は止まらず、走らなかった事と理由をそのまま `$OUT/verification.md` と PR の Testing に書く。

### Task 1: lefthook の道具・hook の定義・postCreate の節を足し、独立した一時の clone で確かめる

**Files:**

- Create: `package.json`
- Create: `package-lock.json`
- Modify: `.gitignore`（最後に 1 行）
- Create: `lefthook.yml`
- Modify: `.devcontainer/postCreateCommand.sh`（最後の `fi` の後に空行と 3 行）
- Test（コミットしない）: `$OUT/acceptance.sh`
- Create（コミットしない）: `$OUT/env.sh`、`$OUT/base-contains-main`、`$OUT/logs/*`、`$OUT/verification.md`、`$OUT/pr-body.md`、`$OUT/publish-handoff.md`

**Acceptance（この Task の終わりに）:** `$OUT/acceptance.sh` が `not ok` を 1 つも出さずに終了コード 0 で終わる（REQ-001〜REQ-004 のファイルの中身、REQ-006）。`$OUT/logs/cases.txt` の各例が Step 9・10 の期待のとおり（REQ-005）。`bash -n` と ShellCheck が `.devcontainer/postCreateCommand.sh` に通る（ShellCheck が取れない時はそう書く）。`$OUT/base-contains-main` が `no` なら mayor へのメールが送られている（REQ-007）。`$OUT/pr-body.md` の Testing が (a)(b)(c) に分かれている（REQ-008）。`$OUT/publish-handoff.md` の 1 行目が `status: ready`。remote と GitHub には何も書いていない。

- [x] **Step 0: 共通の値を書く**

実装の worktree の根で:

```bash
MAIN_CO=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
OUT="$MAIN_CO/docs/design/specs/devcontainer-lefthook-install/implementation"
mkdir -p "$OUT/logs"
cat > "$OUT/env.sh" <<'EOF'
# Shared values for the lefthook install build dws-5621j (not committed).
WT=$(git rev-parse --show-toplevel)
MAIN_CO=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
ART="$MAIN_CO/docs/design/specs/devcontainer-lefthook-install"
OUT="$ART/implementation"
LOG="$OUT/logs"
PLAN_DOC="$MAIN_CO/docs/design/plans/active/devcontainer-lefthook-install.md"
BASE_BR=build/devcontainer-git-spice-merge
RIG_HOOKS=$(git rev-parse --path-format=absolute --git-path hooks)
CHANGED_FILES=(package.json package-lock.json lefthook.yml .gitignore .devcontainer/postCreateCommand.sh)
CLONE_ROOT="${TMPDIR:-/tmp}/dws-lefthook-check"
CLONE="$CLONE_ROOT/dws"
R1WT="$CLONE_ROOT/r1"
NET=()
[ -n "${GC_CITY:-}" ] && [ -x "$GC_CITY/assets/bin/net-retry" ] && NET=("$GC_CITY/assets/bin/net-retry")
export LANG=C.UTF-8 LC_ALL=C.UTF-8
EOF
. "$OUT/env.sh"
printf 'WT=%s\nOUT=%s\nRIG_HOOKS=%s\nCLONE=%s\n' "$WT" "$OUT" "$RIG_HOOKS" "$CLONE"
```

Expected: `WT` が実装の worktree、`OUT` がメインのチェックアウトの `docs/design/specs/devcontainer-lefthook-install/implementation`、`RIG_HOOKS` が rig の clone の `.git/hooks`（worktree の `.git/worktrees/<名前>/hooks` でない）、`CLONE` が rig の clone の外。`CLONE` が rig の clone の中を指したら（`TMPDIR` が rig の中など）、`env.sh` の `CLONE_ROOT` を `/tmp/dws-lefthook-check` に直す。

- [x] **Step 1: 出発点と REQ-007 の判定（S-1・S-2）**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
"${NET[@]}" git fetch origin
git branch --show-current
git rev-parse origin/main "origin/$BASE_BR" HEAD
git merge-base --is-ancestor "origin/$BASE_BR" HEAD && echo "item branch is on $BASE_BR"
git log --oneline "origin/$BASE_BR..HEAD"
git status --porcelain
ls -A "$RIG_HOOKS" | grep -v '\.sample$' || echo "rig hooks: samples only"
if git merge-base --is-ancestor origin/main HEAD; then echo yes; else echo no; fi | tee "$OUT/base-contains-main"
"${NET[@]}" gh pr view 26 --json state,headRefOid,baseRefName
"${NET[@]}" gh pr view 28 --json state,headRefOid,baseRefName
```

Expected:

- `git branch --show-current`: item branch の名前（`build/…` の見込み）
- `item branch is on build/devcontainer-git-spice-merge` が出る。`git log` は何も出さない（再試行で Step 4〜6 を済ませた時は、その Step のコミットだけ）。`git status` は何も出さない
- `rig hooks: samples only`
- `$OUT/base-contains-main`: 計画の時点では `no`（P1）。`yes` なら、PR #26・#28 は既に main の上に積み直されている
- PR #26・#28 の `state` と `headRefOid` を bead の notes に控える（REQ-007 の「書き換えていない」の確かめに Step 12 で使う）

S-1・S-2 に当たれば止まる。

- [x] **Step 2: 失敗する受け入れの試しを書く**

`$OUT/acceptance.sh` を次の中身で書く。

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
cat > "$OUT/acceptance.sh" <<'ACCEPT'
#!/usr/bin/env bash
# Acceptance checks of the lefthook install change in the implementation worktree (not committed).
set -u
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
cd "$WT" || exit 1
fails=0
ok() { printf 'ok %s\n' "$1"; }
ng() { printf 'not ok %s\n' "$1"; fails=$((fails + 1)); }
check() { local name=$1; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else ng "$name"; fi; }
added_lines() { git diff --unified=0 "$BASE_SHA" -- "$1" | grep -E '^[+-]' | grep -vE '^(\+\+\+|---) '; }

BASE_SHA=$(git merge-base HEAD "origin/$BASE_BR")

# REQ-001: package.json has only "private": true and the lefthook devDependency, and the lockfile matches it.
check "REQ-001 package.json" jq -e '(keys == ["devDependencies", "private"]) and .private == true
  and (.devDependencies | keys == ["@evilmartians/lefthook"])
  and (.devDependencies["@evilmartians/lefthook"] | test("^\\^[0-9]+\\.[0-9]+\\.[0-9]+$"))' package.json
check "REQ-001 package-lock.json" jq -e --slurpfile p package.json '.lockfileVersion == 3
  and .packages[""].devDependencies == $p[0].devDependencies
  and (.packages["node_modules/@evilmartians/lefthook"].version | type == "string")' package-lock.json

# REQ-002: .gitignore only gains /node_modules/.
check "REQ-002 .gitignore" test "$(added_lines .gitignore)" = "+/node_modules/"

# REQ-003: lefthook.yml is exactly the content of the requirements.
check "REQ-003 lefthook.yml" diff lefthook.yml - <<'YAML'
min_version: 2.0.0
pre-commit:
  parallel: true
  jobs:
    - run: bash .lefthook/pre-commit/check-plan-completion.sh
      glob:
        - "docs/design/**"
      fail_text: 'Read the report above.'
    - run: bash .lefthook/pre-commit/check-links.sh
      fail_text: 'Read the report above.'
pre-push:
  jobs:
    - run: bash .lefthook/pre-commit/check-docs.sh
      glob:
        - "ARCHITECTURE.md"
        - "docs/*.md"
        - "docs/**/*.md"
      fail_text: 'Read the report above.'
YAML

# REQ-004: postCreateCommand.sh only gains a blank line and the 3-line section at its end.
check "REQ-004 postCreateCommand.sh diff" test "$(added_lines .devcontainer/postCreateCommand.sh)" = "$(printf '%s\n' '+' "+echo 'Setting up Lefthook...'" '+npm ci' '+npx lefthook install')"
check "REQ-004 postCreateCommand.sh ends with the section" test "$(tail -n 3 .devcontainer/postCreateCommand.sh)" = "$(printf '%s\n' "echo 'Setting up Lefthook...'" 'npm ci' 'npx lefthook install')"
check "REQ-004 bash -n" bash -n .devcontainer/postCreateCommand.sh

# REQ-006: only the 5 files change, everything is committed, and the rig clone has no lefthook hook or stray lefthook.yml.
check "REQ-006 changed files" test "$(git diff --name-only "$BASE_SHA" HEAD | sort | tr '\n' ' ')" = ".devcontainer/postCreateCommand.sh .gitignore lefthook.yml package-lock.json package.json "
check "REQ-006 clean worktree" test -z "$(git status --porcelain)"
check "REQ-006 no lefthook hook in the rig clone" sh -c '! grep -rqs lefthook "$1"' _ "$RIG_HOOKS"
stray=$(git worktree list --porcelain | sed -n 's/^worktree //p' | while IFS= read -r w; do
  if [ -e "$w/lefthook.yml" ] && ! git -C "$w" ls-files --error-unmatch lefthook.yml >/dev/null 2>&1; then printf '%s\n' "$w"; fi
done)
check "REQ-006 no untracked lefthook.yml in the rig worktrees" test -z "$stray"
[ -n "$stray" ] && printf '# untracked lefthook.yml: %s\n' "$stray"

printf 'fails=%s\n' "$fails"
[ "$fails" -eq 0 ]
ACCEPT
bash "$OUT/acceptance.sh" 2>&1 | tee "$LOG/acceptance-first.log"; echo "exit=${PIPESTATUS[0]}"
```

Expected: `exit=1`。`not ok` は REQ-001 の 2 つ、REQ-002、REQ-003、REQ-004 の 2 つ（diff と最後の 3 行）、`REQ-006 changed files`。`ok` は `REQ-004 bash -n`、`REQ-006 clean worktree`、`REQ-006 no lefthook hook in the rig clone`、`REQ-006 no untracked lefthook.yml in the rig worktrees`。再試行で一部のコミットを済ませた時は、その分が `ok` になる。

- [x] **Step 3: `package.json`・`package-lock.json` を作り、`.gitignore` に 1 行を足す（REQ-001・REQ-002、TS-1・TS-5）**

npm は git の外の、`dev-workflow-shared` という名前の一時のディレクトリで走らせる。`--ignore-scripts` で `postinstall`（`lefthook install`）を走らせない。走らせた場所の名前が lockfile の根の `"name"` に入るので（P4）、コンテナの既定の作業場所（`/workspaces/dev-workflow-shared`）と同じ名前にする（Decision Log）。

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
NPM_TMP=$(mktemp -d)/dev-workflow-shared
mkdir -p "$NPM_TMP"
(cd "$NPM_TMP" && git rev-parse --is-inside-work-tree 2>/dev/null; "${NET[@]}" npm install --save-dev --ignore-scripts @evilmartians/lefthook) 2>&1 | tee "$LOG/npm-install.log"
cat "$NPM_TMP/package.json"
jq '{name, lockfileVersion, root: .packages[""], lefthook: .packages["node_modules/@evilmartians/lefthook"].version}' "$NPM_TMP/package-lock.json"
```

Expected: `git rev-parse` は何も出さない（git の外）。npm は `added 1 package` と出して終わる。`package.json` は次のとおり（版は実装の時点の最新。2026-12-22 は `2.3.3`）:

```json
{
  "devDependencies": {
    "@evilmartians/lefthook": "^2.3.3"
  }
}
```

`jq` は `"name": "dev-workflow-shared"`、`"lockfileVersion": 3`、`root.devDependencies` が `package.json` と同じ、`lefthook` が版の文字列。

npm が `package.json` に `devDependencies` の外の鍵を足した時だけ（P4 では足さない）、`package.json` を次の形に直し、`(cd "$NPM_TMP" && rm -rf node_modules package-lock.json && "${NET[@]}" npm install --ignore-scripts)` で lockfile を作り直す（要件の「起こりうる誤り」）。

```bash
jq '{private: true, devDependencies}' "$NPM_TMP/package.json" > "$NPM_TMP/package.json.new" && mv "$NPM_TMP/package.json.new" "$NPM_TMP/package.json"
```

`private: true` を足す。npm の書いた形（2 つの空白の字下げ、最後に改行）に合わせ、`private` を先に置く:

```bash
jq '{private: true, devDependencies}' "$NPM_TMP/package.json" > "$WT/package.json"
cp "$NPM_TMP/package-lock.json" "$WT/package-lock.json"
printf '/node_modules/\n' >> "$WT/.gitignore"
rm -rf "$(dirname "$NPM_TMP")"
cat "$WT/package.json"; tail -n 3 "$WT/.gitignore"
git status --porcelain
```

Expected:

```json
{
  "private": true,
  "devDependencies": {
    "@evilmartians/lefthook": "^2.3.3"
  }
}
```

`.gitignore` の最後の行が `/node_modules/`、その前の行は元のまま（土台では `/.claude/settings.local.json`）。`git status` は `M .gitignore`（左に空白が 1 つ）、`?? package-lock.json`、`?? package.json` だけ。実装の worktree に `node_modules/` は作っていない。

`private: true` を足しても lockfile の中身は変わらない（npm の lockfile は `private` を持たない）。`package.json` と lockfile が合う事は、Step 8 の独立した一時の clone の `npm ci` が確かめる。

- [x] **Step 4: コミット 1**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
bash "$OUT/acceptance.sh" | grep -E '^(ok|not ok) REQ-00[12]'
git add package.json package-lock.json .gitignore
git-spice commit create -m "$(cat <<'MSG'
build: add lefthook as the only dev dependency

Pin lefthook with package.json and package-lock.json so that the dev container installs a locked version with npm ci, as tascon-frontend does. Ignore node_modules, which npm ci creates at the root.
MSG
)"
git log --oneline -1; git status --porcelain
```

Expected: REQ-001 の 2 つと REQ-002 が `ok`。コミットが 1 つでき、`git status` は何も出さない。rig の clone の hook の置き場に hook が無いので、コミットで hook は走らない。

- [x] **Step 5: `lefthook.yml` を足してコミット 2（REQ-003、TS-2）**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
cat > lefthook.yml <<'YAML'
min_version: 2.0.0
pre-commit:
  parallel: true
  jobs:
    - run: bash .lefthook/pre-commit/check-plan-completion.sh
      glob:
        - "docs/design/**"
      fail_text: 'Read the report above.'
    - run: bash .lefthook/pre-commit/check-links.sh
      fail_text: 'Read the report above.'
pre-push:
  jobs:
    - run: bash .lefthook/pre-commit/check-docs.sh
      glob:
        - "ARCHITECTURE.md"
        - "docs/*.md"
        - "docs/**/*.md"
      fail_text: 'Read the report above.'
YAML
bash "$OUT/acceptance.sh" | grep -E '^(ok|not ok) REQ-003'
git add lefthook.yml
git-spice commit create -m "$(cat <<'MSG'
build: run the shared document checks as git hooks with lefthook

Run check-plan-completion.sh for commits that touch docs/design/ and check-links.sh on pre-commit, and check-docs.sh for pushes that touch the documents on pre-push, the same way as tascon-backend, where these scripts come from. The scripts only report, so no job stages fixed files.
MSG
)"
git log --oneline -1; git status --porcelain
```

Expected: `ok REQ-003 lefthook.yml`。コミットが 1 つ増え、`git status` は何も出さない。ここで `npx lefthook validate` などを走らせない（P6。validate は Step 8 の一時の clone で行う）。

- [x] **Step 6: postCreate の節を足し、ShellCheck にかけてコミット 3（REQ-004、TS-3）**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
printf '\n%s\n%s\n%s\n' "echo 'Setting up Lefthook...'" 'npm ci' 'npx lefthook install' >> .devcontainer/postCreateCommand.sh
git diff -- .devcontainer/postCreateCommand.sh
bash -n .devcontainer/postCreateCommand.sh && echo "bash -n ok"
```

Expected: `git diff` は最後の `fi` の後に次の 4 行だけを足す（1 行目は空行）。`bash -n ok`。

```diff
+
+echo 'Setting up Lefthook...'
+npm ci
+npx lefthook install
```

ShellCheck v0.11.0（CI と同じ版）を一時のディレクトリに取って走らせる。このコンテナは `aarch64` で、CI の sha256 は x86_64 の物なので、アーキテクチャに合う公式のリリースを取り、sha256 は確かめずに版を記録する。

```bash
SC_TMP=$(mktemp -d)
case "$(uname -m)" in aarch64 | arm64) sc_arch=aarch64 ;; *) sc_arch=x86_64 ;; esac
"${NET[@]}" curl -fsSL -o "$SC_TMP/sc.tar.xz" "https://github.com/koalaman/shellcheck/releases/download/v0.11.0/shellcheck-v0.11.0.linux.${sc_arch}.tar.xz" \
  && tar -xJf "$SC_TMP/sc.tar.xz" -C "$SC_TMP" \
  && { "$SC_TMP/shellcheck-v0.11.0/shellcheck" --version; "$SC_TMP/shellcheck-v0.11.0/shellcheck" .devcontainer/postCreateCommand.sh; echo "shellcheck exit=$?"; } 2>&1 | tee "$LOG/shellcheck.log"
rm -rf "$SC_TMP"
```

Expected: `version: 0.11.0`、`shellcheck exit=0`（何も報告しない）。取得が落ちたら止まらず、`command -v shellcheck` にある版で走らせ、無ければ「ShellCheck は走らせられなかった」と `$LOG/shellcheck.log` に書く。報告が出たら、この節の 3 行に原因があれば直す（既存の行は直さない。既存の行の報告なら bead に書いて続ける）。

```bash
bash "$OUT/acceptance.sh" | grep -E '^(ok|not ok) REQ-004'
git add .devcontainer/postCreateCommand.sh
git-spice commit create -m "$(cat <<'MSG'
build: install the lefthook git hooks in post-create setup

Run npm ci and lefthook install at the end of the post-create setup, so that a new dev container gets the git hooks defined in lefthook.yml without a manual step. Install the hooks explicitly instead of relying on the postinstall script of the lefthook package, as the repositories that receive the shared files do.
MSG
)"
git log --oneline "origin/$BASE_BR..HEAD"; git status --porcelain
```

Expected: REQ-004 の 3 つが `ok`。`git log` はコミット 1〜3 の 3 行。`git status` は何も出さない。

- [x] **Step 7: 受け入れの試しを通し、独立した一時の clone を作る（REQ-005・REQ-007、TS-5）**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
bash "$OUT/acceptance.sh" 2>&1 | tee "$LOG/acceptance-after-commits.log"; echo "exit=${PIPESTATUS[0]}"
```

Expected: `not ok` が無く、`fails=0`、`exit=0`。

独立した一時の clone を作る。rig の clone の道から `git clone` し（自分の `.git` を持つ。`git worktree add` ではない）、`origin` を外して、この clone から push できないようにする。`origin/main` と item branch は rig の clone から fetch する（ネットワークを使わない）。

```bash
rm -rf "$CLONE_ROOT" && mkdir -p "$CLONE_ROOT"
git clone --quiet --no-checkout --no-hardlinks "$MAIN_CO" "$CLONE"
git -C "$CLONE" remote remove origin
git -C "$CLONE" fetch --quiet "$MAIN_CO" "+refs/remotes/origin/main:refs/remotes/rig/main" "+$(git symbolic-ref HEAD):refs/remotes/rig/item"
git -C "$CLONE" config user.name lefthook-check
git -C "$CLONE" config user.email lefthook-check@example.invalid
if [ "$(cat "$OUT/base-contains-main")" = yes ]; then
  git -C "$CLONE" switch --quiet -c lefthook-check rig/item
else
  git -C "$CLONE" switch --quiet -c lefthook-check rig/main
  for f in "${CHANGED_FILES[@]}"; do mkdir -p "$CLONE/$(dirname "$f")"; cp "$WT/$f" "$CLONE/$f"; done
  git -C "$CLONE" add -- "${CHANGED_FILES[@]}"
  git -C "$CLONE" commit --quiet --no-verify -m "test: apply the lefthook install change"
fi
for f in "${CHANGED_FILES[@]}"; do cmp -s "$WT/$f" "$CLONE/$f" && echo "same $f" || echo "DIFFERENT $f"; done
git -C "$CLONE" rev-parse --git-dir --git-common-dir rig/main
git -C "$CLONE" remote
ls "$CLONE/.lefthook/pre-commit"
ls -A "$CLONE/.git/hooks" | grep -v '\.sample$' || echo "clone hooks: samples only"
git -C "$CLONE" status --porcelain
```

Expected:

- 5 行とも `same <file>`（REQ-005 の「当てた後の 5 ファイルがこの PR の物と同じ」）
- `--git-dir` と `--git-common-dir` がどちらも `.git`（自分の `.git` を持つ）。`rig/main` は Step 1 の `origin/main` と同じ SHA
- `git remote` は何も出さない
- `.lefthook/pre-commit` に `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh`・`lib`
- `clone hooks: samples only`。`git status` は何も出さない

`base-contains-main` が `no` の時、この clone の `.gitignore` は item branch の物（土台の 1 行＋`/node_modules/`）になり、main の `/.claude/hook-state/` の行は無い。この clone では Claude Code の hook を使わないので確かめに響かない（Decision Log）。

- [x] **Step 8: postCreate の節で hook を入れ、validate する（REQ-001〜REQ-004 の一時の clone の部分）**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
cd "$CLONE"
sed -n "/^echo 'Setting up Lefthook...'\$/,\$p" .devcontainer/postCreateCommand.sh > "$LOG/section.sh"
cat "$LOG/section.sh"
bash -eu "$LOG/section.sh" 2>&1 | tee "$LOG/section.log"; echo "section exit=${PIPESTATUS[0]}"
grep -l call_lefthook .git/hooks/pre-commit .git/hooks/pre-push
grep -m1 -o "$CLONE/node_modules/[^ ]*lefthook" .git/hooks/pre-commit
npx lefthook validate 2>&1 | tee "$LOG/validate.log"; echo "validate exit=${PIPESTATUS[0]}"
npx lefthook version
git status --porcelain
git check-ignore -v node_modules/
ls lefthook.yml lefthook.yaml .lefthook.yml 2>&1
```

Expected:

- `section.sh` は `echo 'Setting up Lefthook...'`、`npm ci`、`npx lefthook install` の 3 行
- `section exit=0`。出力に `Setting up Lefthook...`、npm の `added 1 package`、lefthook の hook の同期（`pre-commit`・`pre-push`）がある
- `grep -l` が `.git/hooks/pre-commit` と `.git/hooks/pre-push` の 2 つを出す（lefthook の hook。P5）
- 2 つめの `grep` が、この clone の `node_modules` の中のバイナリの道を出す（R1 の手がかり。出なければ「出なかった」と記録する）
- `validate exit=0`。`npx lefthook version` が 2.x
- `git status` は何も出さない（`node_modules/` が無視され、既定の `lefthook.yml` が作られていない）
- `git check-ignore` が `.gitignore:<行>:/node_modules/`、タブ、`node_modules/`
- `ls` は `lefthook.yml` だけがあり、ほかの 2 つは無い

`npm ci` が落ちたら（lockfile と `package.json` が合わない、など）、原因を `$LOG/section.log` から読み、Step 3 に戻って作り直し、コミット 1 を `git-spice commit amend` ではなく新しいコミットで直す（コミット 1 を書き換えない）。

- [x] **Step 9: hook の発火を確かめる（REQ-005、要件の「規則: hook の発火」）**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
cd "$CLONE"
START=$(git rev-parse HEAD)
: > "$LOG/cases.txt"
run_case() { # run_case <name> <command...>: keeps the output and the exit code
  local name=$1 code; shift
  "$@" </dev/null >"$LOG/case-$name.log" 2>&1; code=$?
  printf '%s exit=%s\n' "$name" "$code" | tee -a "$LOG/cases.txt"
}
reset_clone() { git reset --quiet --hard "$START"; git clean -fdq -- docs hook-check.txt; }

# 1. A link to a missing file in docs/design/ stops the commit.
mkdir -p docs/design/specs/hook-check
printf '# Hook check\n\n[missing](./missing.md)\n' > docs/design/specs/hook-check/broken.md
git add docs/design/specs/hook-check/broken.md
run_case broken-link git commit -m "test: a broken link"
reset_clone

# 2. Deleting an active plan without moving it to completed/ stops the commit.
active_plan=$(git ls-files 'docs/design/plans/active/*.md' | head -n 1)
echo "active_plan=$active_plan"
git rm --quiet -- "$active_plan"
run_case plan-deleted git commit -m "test: delete an active plan"
reset_clone

# 3. A commit outside docs/design/ skips check-plan-completion.sh.
printf 'hook check\n' > hook-check.txt
git add hook-check.txt
run_case not-docs git commit -m "test: a commit outside docs"
reset_clone

# 4. A commit with a good link passes.
mkdir -p docs/design/specs/hook-check
printf '# Hook check\n\n[agents](../../../../AGENTS.md)\n' > docs/design/specs/hook-check/ok.md
git add docs/design/specs/hook-check/ok.md
run_case good-link git commit -m "test: a good link"
reset_clone

# 5. pre-push runs check-docs.sh for documents and skips it for other files.
run_case push-docs npx lefthook run pre-push --file "$active_plan"
run_case push-not-docs npx lefthook run pre-push --file lefthook.yml

git rev-parse HEAD; git status --porcelain
cat "$LOG/cases.txt"
grep -F 'Read the report above.' "$LOG/case-broken-link.log"
grep -F 'missing.md' "$LOG/case-broken-link.log"
grep -F 'deleted without adding docs/design/plans/completed/' "$LOG/case-plan-deleted.log"
grep -iE 'check-plan-completion.*skip|skip.*check-plan-completion' "$LOG/case-not-docs.log"
grep -E 'check-plan-completion|check-links' "$LOG/case-good-link.log"
grep -E 'check-docs' "$LOG/case-push-docs.log"
grep -iE 'check-docs.*skip|skip.*check-docs' "$LOG/case-push-not-docs.log"
```

Expected:

| 例 | `cases.txt` | ログに出る事 |
|----|----|----|
| broken-link | `exit=1` 以上 | `check-links.sh` の `link (./missing.md) points to docs/design/specs/hook-check/missing.md, which is not in the commit` と `Read the report above.` |
| plan-deleted | `exit=1` 以上 | `deleted without adding docs/design/plans/completed/<名前>.md (move the plan instead of deleting it)` |
| not-docs | `exit=0` | `check-plan-completion.sh` の行に `skip` |
| good-link | `exit=0` | `check-plan-completion.sh` と `check-links.sh` が走り、どちらも通る |
| push-docs | `exit=0` | `check-docs.sh` が走る（`skip` でない） |
| push-not-docs | `exit=0` | `check-docs.sh` の行に `skip` |

最後の `git rev-parse HEAD` は `$START` と同じ、`git status` は何も出さない。

lefthook の出力の形が grep と合わない時（`skip` の字が別の行にある、など）は、grep に頼らずログを読んで判定し、判定の根拠にしたログの行を `$OUT/verification.md` に写す。期待と違う結果が出た時は、原因を読む。この PR の `lefthook.yml` が原因なら、Step 5 の中身を要件の REQ-003 と比べ（中身は変えない決まりなので、REQ-003 とずれていれば戻す）、ずれていなければ S-4 として止まる。

- [x] **Step 10: R1 を確かめる（REQ-008 の (b)、要件の R1・OQ-1）**

hook を入れた `$CLONE` の、`node_modules/` の無い別の worktree でコミットする。害の無いコミット（hook の仕組みそのものが止めるか）と、壊れたリンクのコミット（確め台本が走るか）の 2 つを記録する。

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
git -C "$CLONE" worktree add --quiet -b r1-check "$R1WT" HEAD
cd "$R1WT"
test -e node_modules && echo "node_modules exists" || echo "no node_modules"
git rev-parse --git-common-dir
printf 'r1 check\n' > r1-check.txt
git add r1-check.txt
git commit -m "test: R1 a harmless commit" >"$LOG/r1-harmless.log" 2>&1; echo "r1-harmless exit=$?" | tee -a "$LOG/cases.txt"
mkdir -p docs/design/specs/hook-check
printf '# Hook check\n\n[missing](./missing.md)\n' > docs/design/specs/hook-check/broken.md
git add docs/design/specs/hook-check/broken.md
git commit -m "test: R1 a broken link" >"$LOG/r1-broken-link.log" 2>&1; echo "r1-broken-link exit=$?" | tee -a "$LOG/cases.txt"
cat "$LOG/r1-harmless.log" "$LOG/r1-broken-link.log"
```

Expected: `no node_modules`。`git rev-parse --git-common-dir` が `$CLONE/.git`（hook の置き場を共有する）。2 つの終了コードと出力が記録される。P5 から、`r1-harmless exit=0` で lefthook の出力があり、`r1-broken-link` は 1 以上で `Read the report above.` が出ると見込む。結果がどうであっても要件と設計は変えない（OQ-1）。

結果の読み方（`$OUT/verification.md` と PR の Testing・Notes に書く）:

- lefthook が走り、確かめも走った（見込み）: Testing (b) に 2 つの出力の要点と終了コードを書く。Notes には書かない
- `Can't find lefthook in PATH` が出て、壊れたリンクのコミットも通った: 「その worktree では確かめが走らず、コミットは通る」と Testing (b) に書き、Notes に「`node_modules/` の無い worktree では hook の確かめが走らないので、その worktree でも `npm ci` が要る」と書く
- hook の仕組みのせいで害の無いコミットが止まった: Testing (b) に書き、Notes に「`node_modules/` の無い worktree では `npm ci` が要る」と書く（要件の REQ-008）

- [x] **Step 11: 文書の lint と、変えない物の試し（要件の「試しの期待」）**

この build の要件・設計・計画は publish の段がコミットするので、ここで markdownlint と `check-docs.sh` を通しておく。どちらも `$CLONE`（リポジトリの `.markdownlint-cli2.jsonc` と写しの `check-docs.sh` がある）に、追跡されないファイルとして写して走らせる。

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
cd "$CLONE"
mkdir -p docs/design/specs/devcontainer-lefthook-install/brainstorming docs/design/plans/active
cp "$ART/requirements.md" docs/design/specs/devcontainer-lefthook-install/
cp "$ART/brainstorming/design.md" docs/design/specs/devcontainer-lefthook-install/brainstorming/
cp "$PLAN_DOC" docs/design/plans/active/
git status --porcelain
"${NET[@]}" npx --yes markdownlint-cli2@0.24.0 "docs/design/specs/devcontainer-lefthook-install/**/*.md" "docs/design/plans/active/devcontainer-lefthook-install.md" 2>&1 | tee "$LOG/markdownlint.log"; echo "markdownlint exit=${PIPESTATUS[0]}"
bash .lefthook/pre-commit/check-docs.sh 2>&1 | tee "$LOG/check-docs.log"; echo "check-docs exit=${PIPESTATUS[0]}"
rm -rf docs/design/specs/devcontainer-lefthook-install docs/design/plans/active/devcontainer-lefthook-install.md
git status --porcelain
```

Expected: 1 つめの `git status` は `?? docs/design/plans/active/devcontainer-lefthook-install.md` と `?? docs/design/specs/devcontainer-lefthook-install/` だけ。`markdownlint exit=0`（`0 error(s)`）。`check-docs exit=0`。最後の `git status` は何も出さない。markdownlint の報告が出たら、artifact root の当の文書（メインのチェックアウトの物）を直し、走らせ直す。直した文書は計画・要件の中身を変えず、書き方だけを直す。

実装の worktree で、リポジトリの試しを走らせる（変えない物が壊れていない事）:

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
bash sync/tests/run.sh 2>&1 | tee "$LOG/sync-tests.log" | tail -n 5; echo "sync tests exit=${PIPESTATUS[0]}"
git diff --name-only "$(git merge-base HEAD "origin/$BASE_BR")" HEAD | grep -E '^(\.lefthook/|\.claude/|files/all/|sync/|\.github/workflows/)' || echo "no change to shared, distributed, sync or CI files"
```

Expected: `sync tests exit=0`、`no change to shared, distributed, sync or CI files`（REQ-006）。

- [x] **Step 12: 一時の clone を消し、rig の clone に hook が入っていない事を確かめる（REQ-006・REQ-007、S-5）**

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
git -C "$CLONE" worktree remove --force "$R1WT"
rm -rf "$CLONE_ROOT"
test -e "$CLONE_ROOT" && echo "still there" || echo "temp clone removed"
bash "$OUT/acceptance.sh" 2>&1 | tee "$LOG/acceptance-final.log"; echo "exit=${PIPESTATUS[0]}"
ls -A "$RIG_HOOKS" | grep -v '\.sample$' || echo "rig hooks: samples only"
"${NET[@]}" git fetch origin
git rev-parse "origin/chore/disable-git-spice-navigation-comment" "origin/$BASE_BR"
"${NET[@]}" gh pr view 26 --json headRefOid
"${NET[@]}" gh pr view 28 --json headRefOid
```

Expected: `temp clone removed`。受け入れの試しが `fails=0`、`exit=0`。`rig hooks: samples only`。PR #26・#28 の `headRefOid` が Step 1 で控えた物と同じ（この Task が書き換えていない。違っていたら、誰が動かしたかは問わず、違った事を bead と Notes に書く）。

- [x] **Step 13: REQ-007 のメール（`base-contains-main` が `no` の時だけ）**

結果は `$OUT/mayor-mail` に 1 行で残す（`sent`・`not_needed`・`failed: <理由>`。Step 14 が読む）。`$OUT/base-contains-main` が `yes` なら、このメールは送らず `not_needed` と書く。`no` なら、City の決まり 2 の「足りない物がある」依頼として、mayor に 1 通だけ送る。再試行で 2 通にならないよう `--dedup` を付ける。

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
ITEM_BR=$(git branch --show-current)
if [ "$(cat "$OUT/base-contains-main")" = no ]; then
  gc mail send mayor --dedup "dws-5621j-lefthook-base-restack" \
    -s "[my-city] 依頼: PR #26・#28 を main の上に積み直してほしい (dws-5621j)" \
    -m "$(cat <<MAIL
dev-workflow-shared の build dws-5621j（dws 自身の Dev Container に lefthook の hook を入れる。仕事 2 の (4)）からの、足りない物の依頼です（City の決まり 2）。

- 足りない物: PR #26（chore/disable-git-spice-navigation-comment）と PR #28（build/devcontainer-git-spice-merge）のスタックが、main（PR #31 の .lefthook/pre-commit/*.sh と .claude/skills/plan-completion/scripts/lib/markdown.jq）の上に積み直されていません。#28 を積み直すには、#28 の .claude/plans・.claude/specs を docs/design/ に移す作業も要るかもしれません。
- どの rig か: dev-workflow-shared
- なぜ要るか: この PR（ブランチ ${ITEM_BR}、base は #28）の lefthook.yml が指す台本がこのブランチに無く、積み直されるまで、このブランチで入れた hook は台本を見つけられずに落ちます。
- どこまで要るか: マージは要りません。#26・#28 が main の上に積み直されて push されていれば足ります。その後でこの PR も積み直します。
- この PR はそれを待たず、origin/main から作った独立した一時の clone にこの変更を当てた確かめで終えます。PR 本文の Notes にも同じことを書きます。
MAIL
)"
  code=$?
  if [ "$code" -eq 0 ]; then echo sent; else echo "failed: gc mail send exit $code"; fi > "$OUT/mayor-mail"
else
  echo not_needed > "$OUT/mayor-mail"
fi
cat "$OUT/mayor-mail"
```

Expected: `no` の時は `sent`、`yes` の時は `not_needed`。送れなかった時（`failed: …`）は止まらず、publish の段に送り直しを頼む（「publish の段への引き継ぎ」）。

- [x] **Step 14: 判定・PR の本文の下書き・引き継ぎを書く（REQ-008）**

`$OUT/verification.md` に、この計画の「Verification」の 1〜9 を 1 つずつ判定して書く（満たす・満たさない・走らせられなかった、と根拠にした `$LOG` のファイル）。判定したコミット（`git rev-parse HEAD`）を最初に書く。満たさない項目があれば、直せる物は直して判定し直し、直せない物は S-4・S-5 のとおり止まる。

`$OUT/pr-body.md` を、`.github/pull_request_template.md` の節で英語で書く（git-spice-workflow の「コミット・PRの文章の言語」）。次の形にし、`<…>` は `$LOG` と `$OUT/verification.md` の値で置き換える。

```markdown
### Summary

Install the Git hooks of this repository with lefthook when its dev container is created, so that the shared document checks (`.lefthook/pre-commit/*.sh`) run on commit and push here too, as they do in the repositories that receive them.

### Changes

- `package.json` and `package-lock.json`: lefthook (`@evilmartians/lefthook` `<range>`) is the only dev dependency, so the dev container installs a locked version with `npm ci`.
- `.gitignore`: ignores `/node_modules/`.
- `lefthook.yml`: runs `check-plan-completion.sh` (only for commits that touch `docs/design/`) and `check-links.sh` on pre-commit, and `check-docs.sh` (only for pushes that touch the documents) on pre-push, the same way as tascon-backend, where these scripts come from.
- `.devcontainer/postCreateCommand.sh`: a `Setting up Lefthook...` section at the end runs `npm ci` and `npx lefthook install`.

### Testing

Verified at `<HEAD SHA>`.

(a) Checks run for this pull request

- `bash -n` and ShellCheck `<version or "not run: reason">` on `.devcontainer/postCreateCommand.sh`: <result>.
- In an independent temporary `git clone` (its own `.git`, not a worktree of the shared clone) made from `origin/main` `<sha>` with the five files of this branch applied byte for byte (<or: made from this branch>): the `Setting up Lefthook...` section ran `npm ci` and `npx lefthook install` (exit 0), `.git/hooks/pre-commit` and `.git/hooks/pre-push` became lefthook hooks, `npx lefthook validate` passed, and `git status` stayed clean.
- Hook behavior in that clone: <one line per case from cases.txt: broken link → blocked (exit N) with "Read the report above."; plan deleted without moving → blocked; commit outside docs/design → check-plan-completion skipped; good link → passed; pre-push with a docs file → check-docs ran; pre-push with lefthook.yml → skipped>.
- `bash sync/tests/run.sh`: <result>. markdownlint-cli2 0.24.0 and `check-docs.sh` on the requirements, design and plan of this change: <result>.
- No lefthook hook or default `lefthook.yml` was installed in the shared clone used by the agents; npm ran there only with `--ignore-scripts` outside the repository.

(b) R1: a commit in another worktree of that clone without `node_modules/`

- A harmless commit: exit <code>, <output summary>.
- A commit with a broken link: exit <code>, <output summary>.

(c) Left to a person (needs Docker)

- Create a new dev container: the post-create output shows `Setting up Lefthook...`, `.git/hooks/pre-commit` is a lefthook hook, and a commit with a broken link in `docs/design/` is blocked (after this branch is restacked on main, see Notes).

### Related Issues (Optional)

N/A

### Related Documents

- ✅ Plan: docs/design/plans/active/devcontainer-lefthook-install.md
- Spec: docs/design/specs/devcontainer-lefthook-install/requirements.md

### Notes (Optional)

- This branch is stacked on #28, and #26 and #28 are not on top of `main` yet, so the scripts that `lefthook.yml` runs (`.lefthook/pre-commit/*.sh`, added by #31) are not on this branch. Until the stack is restacked on `main`, hooks installed from this branch fail because they cannot find the scripts. Restacking #26 and #28 (and moving the plans and specs of #28 under `docs/design/`) is asked of the mayor as separate work; this pull request will be restacked after it.
- <R1 note only when Step 10 says so>
```

`base-contains-main` が `yes` の時は、Testing (a) の clone を「made from this branch」にし、Notes の 1 つめの項目を消す（Notes が空になれば `No additional information or considerations at this time.`）。

`$OUT/publish-handoff.md` を書く:

```bash
. "$(git rev-parse --path-format=absolute --git-common-dir)/../docs/design/specs/devcontainer-lefthook-install/implementation/env.sh"
cat > "$OUT/publish-handoff.md" <<EOF
status: ready
item_branch: $(git branch --show-current)
head: $(git rev-parse HEAD)
base_branch: $BASE_BR
base_contains_main: $(cat "$OUT/base-contains-main")
mayor_mail: $(cat "$OUT/mayor-mail")
pr_title: build: install the lefthook git hooks in the dev container
pr_body: $OUT/pr-body.md
verification: $OUT/verification.md
commit_docs: $ART/requirements.md $ART/brainstorming/design.md $PLAN_DOC
do_not_commit: $OUT
EOF
cat "$OUT/publish-handoff.md"
git status --porcelain
```

Expected: 1 行目 `status: ready`。`mayor_mail` は Step 13 の結果。`git status` は何も出さない。

実装の bead の notes に、3 つのコミットの SHA と件名、`$OUT/logs/cases.txt` の中身、R1 の結果の要約、`$OUT/verification.md`・`$OUT/pr-body.md`・`$OUT/publish-handoff.md` の道を書く。

### publish の段への引き継ぎ（Task ではない）

publish の段が、`$OUT/publish-handoff.md` の `status: ready` を確かめてから行う。

- この build の要件・設計・計画（`commit_docs` の 3 つ）を、publish の段の指示のとおり item branch にコミットする。置き場は `docs/design/`（要件の A4・mayor の補足）。`$OUT`（`implementation/`）はコミットしない。`brainstorming/` のほかのファイルを入れるかは publish の段の指示に従う
- push と draft PR の作成。base は `build/devcontainer-git-spice-merge`、タイトルは `pr_title`、本文は `$OUT/pr-body.md`。publish の段が文書のコミットを足した後なら、Testing の `Verified at` の SHA が文書のコミットの前の物であることを、そのまま残してよい（文書のコミットは 5 ファイルを変えない）
- `mayor_mail: failed` の時は、Step 13 のメールを送り直す（`--dedup` の鍵は同じ）
- push の前に、PR #26・#28 を積み直さない・書き換えない（REQ-007、B1）。`git-spice upstack restack`・`stack restack`・`repo restack` を走らせない
- push の後、rig の clone で lefthook や npm を走らせない（TS-5）

## Non-Goals

- PR #26・#28 を main の上に積み直すこと、#28 の `.claude/plans`・`.claude/specs` を `docs/design/` に移すこと（mayor に返す。REQ-007）
- 写しの `.lefthook/pre-commit/*.sh`・`.claude/` の共通ファイル・`files/all/`・manifest・`.github/workflows/` を変えること
- `lefthook.yml` を配る物にすること
- CI の確かめ（ShellCheck・markdownlint・同期の試し）や配る先だけの hook（protect-branch・check-git-clean など）や台本の試しの job を `lefthook.yml` に足すこと
- lefthook を Feature や `npm install -g` で入れること
- `--skip-post-create` で作ったコンテナ（City のコンテナを含む）に hook を入れること
- City の rig の clone に hook を入れること
- コンテナの build と postCreate の実際の走りの確かめ（docker がこの環境に無い。人に頼む。REQ-008 の (c)）
- 仕事 2 の (4) の外（(5)(6) は PR #28 で済み）

## Verification

実装の段の終わり（Task 1 Step 14）で `$OUT/verification.md` に判定する物:

1. `$OUT/acceptance.sh` が `fails=0`・終了コード 0（REQ-001〜REQ-004 のファイルの中身、REQ-006 の変えない物・rig の clone の hook と `lefthook.yml`）
2. item branch の `origin/build/devcontainer-git-spice-merge` からのコミットが 3 つで、件名が Step 4〜6 のとおり、変えたファイルが 5 つだけ
3. `bash -n` と ShellCheck v0.11.0（取れなければ手元の版、無ければ「走らせられなかった」）が `.devcontainer/postCreateCommand.sh` に通る（REQ-004）
4. 独立した一時の clone で、5 ファイルが item branch と同じ。postCreate の節が終了コード 0 で走り、`.git/hooks/pre-commit`・`pre-push` が lefthook の物になり、`npx lefthook validate` が通り、`git status` が空（REQ-001〜REQ-004、`npm ci` の後に `node_modules/` が出ない）
5. `$OUT/logs/cases.txt` の 6 つの例が Step 9 の表のとおり（REQ-005）
6. R1 の 2 つの終了コードと出力が記録され、Step 10 の読み方で Testing (b) と Notes が書かれている（REQ-008 の (b)）
7. markdownlint と `check-docs.sh` が、この build の要件・設計・計画に通る。`bash sync/tests/run.sh` が通る
8. `base-contains-main` が `no` なら mayor へのメールが送られ（`mayor_mail: sent`）、`$OUT/pr-body.md` の Notes に同じ事がある。`yes` なら送っていない。PR #26・#28 の head が Step 1 と同じ（REQ-007）
9. `$OUT/pr-body.md` の Testing が (a)(b)(c) に分かれ、`<…>` が残っていない（REQ-008）

publish の段の後に確かめる物: PR が draft で、base が `build/devcontainer-git-spice-merge`、本文が `$OUT/pr-body.md` のとおり。人が確かめる物: REQ-008 の (c)（新しく作ったコンテナでの postCreate と hook）。

### Requirements Coverage

| ID | Task・Step | Status |
|----|------------|--------|
| REQ-001 | Task 1 Step 3・4（`package.json`・lockfile、コミット 1）、Step 8（一時の clone の `npm ci`） | covered |
| REQ-002 | Task 1 Step 3・4（`.gitignore`）、Step 8（`git status`・`git check-ignore`） | covered |
| REQ-003 | Task 1 Step 5（`lefthook.yml`、コミット 2）、Step 8（`validate`、既定の `lefthook.yml` が作られない） | covered |
| REQ-004 | Task 1 Step 6（節、`bash -n`、ShellCheck、コミット 3）、Step 8（節の 3 行で hook が入る） | covered |
| REQ-005 | Task 1 Step 7（独立した一時の clone）、Step 9（発火の 6 つの例） | covered |
| REQ-006 | 「rig の clone で守る事」、Task 1 Step 2 の受け入れの試し、Step 11・12 | covered |
| REQ-007 | Task 1 Step 1（判定）、Step 7（clone の作り方の分かれ道）、Step 12（#26・#28 の head）、Step 13（メール）、Step 14（Notes）、publish の段への引き継ぎ | covered |
| REQ-008 | Task 1 Step 10（R1）、Step 14（PR の本文の Testing (a)(b)(c) と Notes） | covered |

## Decision Log

- Task は 1 つにした。5 ファイルは小さく、hook の確かめは 5 ファイルがそろって初めてできる。Task の中を 3 つのコミット（道具、hook の定義、postCreate の節）に分け、1 コミットに 1 つの決定にした（git-spice-workflow の「コミット内容ルール」）。`lefthook.yml` を道具と別のコミットにしても、コミット 1 だけの時点で hook が入る事は無い（rig の clone では npm の install script を走らせず、コンテナの postCreate はまだ npm を呼ばない）
- `npm install --save-dev --ignore-scripts` は、実装の worktree でなく、git の外の `dev-workflow-shared` という名前の一時のディレクトリで走らせ、できた 2 つのファイルを写す。lockfile の根の `"name"` には走らせたディレクトリの名前が入る（P4）。実装の worktree の名前（`gc-<id>` の形）が入ると、コンテナ（既定の作業場所 `/workspaces/dev-workflow-shared`）で後に `npm install` した時に書き換わる。npm の出力に手を加えない点（TS-1）と `--ignore-scripts`（TS-5）は変わらない。要件の Example Mapping の「rig の clone の作業木で `package-lock.json` を作る」の行は、hook を入れない作り方を述べた物と読み、場所を git の外に移しても、その目的（rig の clone に hook を入れない）はより確かに満たす。plan-review で作業木で作るべきと読まれたら、Step 3 の `NPM_TMP` を `$WT` にし、`node_modules/` を消す行を足す
- `package.json` の `"private": true` は jq で足し、鍵の順を `private`、`devDependencies` にした。npm は `private` を書かないので、REQ-001 の中身にするには足す外ない。lockfile は `private` を持たないので、足しても lockfile は npm の出力のまま合う（Step 8 の `npm ci` で確かめる）
- postCreate の節の前に空行を 1 つ置いた。既存の 2 節が空行で区切られており、既存の形に合わせる（AGENTS.md の外科的変更）。要件の「3 行の節」は節の中身の 3 行で、区切りの空行は含まないと読んだ
- rig の clone とその作業木では、npm だけでなく `lefthook` のコマンドも一切走らせない。lefthook 2.3.3 は `lefthook run` でも hook を同期するので（P6）、TS-5 の `--ignore-scripts` だけでは足りない
- 独立した一時の clone は、rig の clone の道から `git clone --no-checkout --no-hardlinks` で作り、`origin` を外し、`origin/main` と item branch を rig の clone から fetch する。ネットワークを使わず、誤って push できない。rig の clone の `origin/main` を使うので、Step 1 の `git fetch origin` の後の main と同じ物を確かめる
- `base-contains-main` が `no` の時、一時の clone では 5 ファイルを item branch の物で丸ごと置き換える（要件の REQ-005「当てた後の 5 ファイルがこの PR の物と同じ」）。そのため `.gitignore` は main の `/.claude/hook-state/` の行を持たない。積み直しの時の `.gitignore` の合わせは #28 の積み直しの後のこの PR の restack の仕事で、ここでは扱わない
- R1 は、害の無いコミットと壊れたリンクのコミットの 2 つを記録する。前者で「hook の仕組みがコミットを止めるか」、後者で「確かめが走るか」を分けて読める。P5 から、lefthook の hook が install した clone の `node_modules` の絶対の道を持つので、確かめが走ると見込むが、記録は見込みでなく実際の結果で書く
- REQ-007 のメールは実装の段（Task 1 Step 13）が送る。ブランチが `origin/main` を含むかを確かめるのが実装の段（Step 1）で、要件は「実装か PR の lane」と書く。再試行で 2 通にならないよう `gc mail send --dedup` を使う
- PR の本文は実装の段が下書きし、publish の段が使う。Testing の中身（確かめの結果・R1）は実装の段にしか無いため
- PR の Related Documents の Plan 行に ✅ を付ける。この計画は PR 1 本で終わる（City の決まり 1）。置き場は `docs/design/`（土台の PR テンプレートは `.claude/plans/` を指すが、この build の成果物の置き場は `docs/design/`。要件の A4）

## Open Questions

- OQ-1（要件の OQ-1）: R1 の振る舞い。P5 から確かめが走ると見込むが、実装の段が Step 10 で確かめて PR の Testing に書く。どちらでも計画は変えない
- OQ-2（要件の OQ-2）: 実装の時点で PR #26・#28 が main の上に積み直されているか。計画の時点では積み直されていない（P1）。実装の段が Step 1 で確かめ、Step 7・13・14 の分かれ道を決める
- OQ-3（要件の OQ-3）: 新しく作ったコンテナで postCreate が通り hook が入るか。docker のある所で人が確かめる（REQ-008 の (c)）
- OQ-4: lockfile を git の外の `dev-workflow-shared` で作る事（Decision Log の 2 つめ）が、要件の Example Mapping の行の読みとして plan-review に受け入れられるか。受け入れられなければ、Decision Log に書いた直し方で Step 3 を直す
