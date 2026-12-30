---
schema: gc.build.plan.v1
workflow:
  id: dws-2l7pa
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
    - path: /Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/devcontainer-git-spice-repo-init/requirements.md
      hash: sha256:d4293a42a7601a64fe15e7fd3f0b9b13bcdc395e3889a12ef1420c6cec860c35
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: /Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/devcontainer-git-spice-repo-init/brainstorming/design-candidate.md
      hash: sha256:0066eaa3a46245a0558c302eea7224cb5cfb7ca217a129cf8b003c70f51fe165
    - path: /Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/devcontainer-git-spice-repo-init/brainstorming/design-approval.md
      hash: sha256:522c4cb6b1b75536f6e79d524f8809147970cc0bc4d8b70c6e602d06c802d55d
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
---

# dws の postCreateCommand.sh に clone の git-spice の準備（repo init）を足す Implementation Plan

Spec: docs/design/specs/devcontainer-git-spice-repo-init/requirements.md

> **For Gas City implementation lanes:** この計画の `### Task 1` が実装 bead 1 つになる（Task は 1 つだけ）。Step は checkbox（`- [ ]`）で書いてあり、上から順に 1 つの実装の worktree の中で行う。push・PR の作成・downstack の submit・この build の要件・設計・計画のコミットは Task に含めない。これらは publish の段の仕事で、「publish の段への引き継ぎ」に文章で書いた。Task 1 は、1 行の足しのコミット、一時の clone での確かめの記録、PR の本文の下書き、引き継ぎの記録を作って終わる。

**Goal:** `.devcontainer/postCreateCommand.sh` の `echo 'Setting up Git...'` の次に `git-spice --no-prompt repo init --trunk main --remote origin` の 1 行を足し、その行の振る舞い（未初期化の clone の初期化、初期化済みの clone で追っている枝が残る事）を一時の clone だけで確かめる。

**Architecture:** 変えるのは 1 ファイルの 1 行の足しで、コミットは 1 つ。item branch は #28 の枝 `build/devcontainer-git-spice-merge` の子として git-spice に追わせる（方式 P）。足す行を試しで動かすのは scratchpad などの一時の clone の中だけにし、rig の clone とその作業木では動かさない（TS-5）。PR の作成と downstack の submit は publish の段が、この Task の残す引き継ぎの記録に従って行う。

**Tech Stack:** bash、git、git-spice 0.33.0、ShellCheck v0.11.0（`linux.aarch64` か `linux.x86_64`）、markdownlint-cli2 0.24.0（`npx`）、`gh`、`gc mail`

---

## Summary

- 要件: `docs/design/specs/devcontainer-git-spice-repo-init/requirements.md`（REQ-001〜REQ-007、approved）。設計: 同じディレクトリの `brainstorming/design-candidate.md`（方式 A・P、autonomous で approved。要約は `brainstorming/design-approval.md`、gate dws-fc2tx）
- 仕事は 1 つの Task にまとめた。コードの差分は 1 行で、分けると試せない Task ができる
- Task 1 のコミットは 1 つ（`.devcontainer/postCreateCommand.sh` の 1 行。REQ-001）。git-spice-workflow の「1 コミットに 1 つの決定」による
- 確かめ（REQ-001〜REQ-005）は Task 1 の中で行い、結果を artifact root の `implementation/` にコミットしない記録として残す。REQ-006・REQ-007 のうち、ローカルで済む物（item branch の追い方、PR の本文の下書き、引き継ぎ）は Task 1 が、GitHub に書く物（push・PR の作成・downstack の submit）は publish の段が行う

各段の受け持ち（表の外に Task は無い）:

| 段 | 何を |
|----|------|
| Task 1（実装の段） | 出発点の確かめ、item branch を #28 の子として追わせる、受け入れの試し、1 行の足しとコミット、`bash -n`・ShellCheck、一時の clone での振る舞いの確かめ、lint、PR の本文の下書き、publish への引き継ぎの記録 |
| publish の段（Task ではない） | この build の要件・設計・計画のコミット、dry-run と patch-id の確かめ、新しい枝だけの submit で PR を作る、downstack の `--update-only` の submit、PR の確かめ |

### 計画を書く時に確かめた事（2026-12-26）

- P1: `git fetch origin` の後で、`origin/main`=`0ee4617cea765cee51093bf50fc8bac2d3631870`、`origin/build/devcontainer-git-spice-merge`（#28）=`eec8942a59a3e3131eb7cfc8da499849ff8df1cf`、`origin/chore/disable-git-spice-navigation-comment`（#26）=`33fed3376ca46a814ccecd2659bc74dbaaee62bd`、`origin/build/devcontainer-lefthook-install`（#35、draft）=`0b7f79264fed4f71b2e7c5c5cf53dbce43701274`。rig の clone のローカルの 3 つの枝は origin と同じ SHA。#26 は main を含まない
- P2: rig の clone の `git-spice log short` では、#26 が `(needs restack)`（main が先に進んだため）、#28 と #35 は #26 の上に積まれ、#35 が #28 の子として追われている。`refs/spice/data:branches/<枝>` の `base.name` が base の枝の名前を持つ。`refs/spice/data:repo` は `{"trunk": "main", "remote": "origin"}`
- P3: 土台の `.devcontainer/postCreateCommand.sh` は 15 行で、4 行目が `echo 'Setting up Git...'`、5〜7 行目がコメント、8〜10 行目が設定の行、14 行目の字下げはタブ。足した後の形（REQ-001 の節）を scratchpad の写しで作り、`bash -n` と ShellCheck v0.11.0（`linux.aarch64` を GitHub の release から取った）が警告なしで通った
- P4: scratchpad の一時の clone（`git init --bare` の `origin.git` から作った物。ネットに出ない）で、下の Step 5 の `behavior.sh` と同じ中身を走らせた。未初期化の clone で終了コード 0（`INF Initialized repository  trunk=main`、`refs/spice/data:repo` が `{"trunk":"main","remote":"origin"}`）、`feat` を `branch track --base main` で追った clone で 1 回目・2 回目とも終了コード 0 で `feat` が残った、ローカルに `main` が無い clone で `FTL git-spice: not a branch: main` と終了コード 1
- P5: この環境の道具: git-spice 0.33.0、node v22.16.0、アーキテクチャ `aarch64`。`shellcheck` と `markdownlint-cli2` は PATH に無い（ShellCheck は release から取れる。markdownlint は `npx` で走らせる）。docker は無い
- P6: rig の clone の git の設定に `spice.submit.draft`・`spice.submit.reviewers`・`spice.submit.assignees` は無い。`spice.submit.navigationComment` も無いので、submit には `--nav-comment=false` を付ける。`git-spice branch submit` は `--[no-]draft`・`--title`・`--body` を持ち、更新の時は `--draft` を付けなければ draft の状態を変えない
- P7: 土台の `.github/pull_request_template.md` の Related Documents は `.claude/plans/…` を指すが、この build の成果物の置き場は `docs/design/`（PR #33、#35 も `docs/design/` を書いた）。`.github/workflows/ci.yml` の ShellCheck の job は `SHELLCHECK_VERSION: v0.11.0`
- P8: rig の clone の worktree の中には、枝でなく detached HEAD や `wip/<id>` の枝の物がある。実装の worktree がどの形で渡されても、Step 1 で `build/devcontainer-git-spice-repo-init` を #28 の子にそろえる

## Current System

- 土台 `build/devcontainer-git-spice-merge`（PR #28、OPEN、not draft）は PR #26（`chore/disable-git-spice-navigation-comment`、OPEN）の上にあり、#26 の base は main。#28 の上には draft の PR #35（`build/devcontainer-lefthook-install`）が既に積まれ、同じファイルの最後に `Setting up Lefthook...` の節を足す。この build の行は `Setting up Git...` の節に入るので、#35 の足しと行が重ならない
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

（上の `echo 'GitHub CLI is not logged in. …'` の行の字下げは、実物では空白でなくタブ 1 つ。Task 1 はこの行に触れない。）

- `.devcontainer.json` の `postCreateCommand` は `bash ./.devcontainer/postCreateCommand.sh`。features の `ghcr.io/P-manBrown/devcontainer-features/git-spice:1` が像に `git-spice` を入れる
- git-spice 0.33.0 の `repo init` は、初期化済みの clone で同じ trunk・remote で再び打つと、追っている枝を残して終了コード 0 で終わる。`--reset` の時だけ枝の追いを外す（要件 TS-2、P4）
- 実装の worktree は、実装の formula が rig の clone から `git worktree add` で作る。`.git` は rig の clone と共有で、`refs/spice` も共有。足す行をこの worktree で動かすと、値が同じでも rig の clone の `refs/spice` を書きうる（TS-5）
- この build の成果物（要件・設計・この計画）は、rig の clone のメインのチェックアウト（今は `main`）の `docs/design/` の下に、追跡されないファイルとしてある。メインのチェックアウトの枝は変えない

## Proposed Implementation

### ファイルの構成

実装の worktree（item branch `build/devcontainer-git-spice-repo-init`）でコミットする物:

| ファイル | 変更 | 要件 |
|----------|------|------|
| `.devcontainer/postCreateCommand.sh` | 4 行目 `echo 'Setting up Git...'` の次（新しい 5 行目）に足す行を 1 行足す | REQ-001・REQ-004 |

コミットしない物（`$OUT` = メインのチェックアウトの `docs/design/specs/devcontainer-git-spice-repo-init/implementation/`。どの枝にも入れない。publish の段もコミットしない）:

- `$OUT/env.sh`（共通の値）
- `$OUT/acceptance.sh`（実装の worktree での受け入れの試し。Task 1 の「失敗する試し」）
- `$OUT/behavior.sh`（一時の clone での振る舞いの試し）
- `$OUT/stack-start.txt`（Step 1 の時点の #26・#28・#35 の head）
- `$OUT/logs/`（確かめの出力）
- `$OUT/verification.md`（この計画の Verification の判定）
- `$OUT/pr-body.md`（PR の本文の下書き。英語）
- `$OUT/publish-handoff.md`（publish の段への引き継ぎの値）

一時の物（Step 5 の後で消す）: `$CHECK_ROOT`（既定 `${TMPDIR:-/tmp}/dws-repo-init-check`）の下の一時の clone と、ShellCheck の取り置き。

変えない物（REQ-002）: `.devcontainer/postCreateCommand.sh` のほかの行、`.devcontainer.json`、`.devcontainer/` のほかのファイル、git-spice の Feature、#26・#28 のコミット、#35 の枝、メインのチェックアウトの枝。

### rig の clone で守る事（TS-5）

- 足す行（`git-spice … repo init …`）を、rig の clone のどの作業木でも動かさない。`bash .devcontainer/postCreateCommand.sh` も動かさない（同じ行を含む）
- 足す行は、`$OUT/behavior.sh` が `$CHECK_ROOT` の下に作る一時の clone（自分の `.git` を持つ物）の中でだけ動かす
- rig の clone で打ってよい git-spice のコマンドは、Step 1 の `branch create --no-commit --target`・`branch track`（item branch を #28 の子にする）、`log short`（読むだけ）、Step 4 の `commit create` だけ。`repo init`・`repo restack`・`stack restack`・`upstack restack`・`submit` を打たない（submit は publish の段）
- Step 1 と Step 8 で `git show refs/spice/data:repo` を控え、Task の前後で同じ事を確かめる

### 共通の値

Task 1 の Step 0 で `$OUT/env.sh` を書く。以後の各 Step は、最初の行でこれを読む。

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
```

各 Step のコマンドは **bash で** 走らせる（Bash の道具が zsh の時は `bash <<'STEP'` … `STEP` で包む）。コマンドは実装の worktree の根から始める。

### 止まる時

次のどれかに当たったら、その Step から先を行わない。行ったコマンドと出力、`git rev-parse HEAD`、`git status --porcelain` を実装の bead の notes に書き、`$OUT/publish-handoff.md` を 1 行目 `status: blocked` で書き、`gc mail send mayor` で知らせ（件名 `[my-city] 問題: git-spice repo init の行の実装を止めた (<実装の bead id>)`、本文は日本語で、何が落ちたか・今の状態・次に要る事）、共通の指示の blocked の扱いで止まる。

- S-1: 実装の worktree の HEAD が `origin/build/devcontainer-git-spice-merge` を含まない、HEAD に Task 1 の外のコミットがある、作業木が汚れている、または `origin/build/devcontainer-git-spice-merge` が P1 の `eec8942` から動いていて土台の `postCreateCommand.sh` の 4〜10 行目が P3 と違う（Step 1）
- S-2: `build/devcontainer-git-spice-repo-init` の枝が既にあり、HEAD と違うコミットを指す（Step 1。誰が作った物か分からないまま上書きしない）
- S-3: Step 5 の振る舞いの試しが、要件の「規則: 動く時と結果」の表の 1〜3 行目と違う結果になる（足す行は人が一字一句決めたので、行を変えて合わせない）
- S-4: Step 8 で、rig の clone の `refs/spice/data:repo` が Step 1 と違う（TS-5 が破られた）

道具が無くて走らない確かめ（ShellCheck の取得が落ちた、など）は止まらず、REQ-005 のとおり代わりの手を使い、走らせた物・走らなかった物と理由を `$OUT/verification.md` と PR の Testing に書く。

### Task 1: postCreateCommand.sh に git-spice repo init の 1 行を足し、一時の clone で確かめる

**Files:**

- Modify: `.devcontainer/postCreateCommand.sh`（4 行目の次に 1 行）
- Test（コミットしない）: `$OUT/acceptance.sh`、`$OUT/behavior.sh`
- Create（コミットしない）: `$OUT/env.sh`、`$OUT/stack-start.txt`、`$OUT/logs/*`、`$OUT/verification.md`、`$OUT/pr-body.md`、`$OUT/publish-handoff.md`

**Acceptance（この Task の終わりに）:** `$OUT/acceptance.sh` が `not ok` を 1 つも出さずに終了コード 0 で終わる（REQ-001・REQ-002・REQ-004 と item branch の追い方）。`$OUT/logs/behavior.txt` が Step 5 の期待のとおり（REQ-003）。`bash -n` と ShellCheck が通り、使った版が記録されている（REQ-005）。`$OUT/pr-body.md` の Testing が (a)(b)(c) に分かれ、Notes に #35 の事がある（REQ-007）。`$OUT/publish-handoff.md` の 1 行目が `status: ready`。remote と GitHub には何も書いていない。rig の clone の `refs/spice/data:repo` が Step 1 と同じ。

- [ ] **Step 0: 共通の値を書く**

実装の worktree の根で:

```bash
MAIN_CO=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
OUT="$MAIN_CO/docs/design/specs/devcontainer-git-spice-repo-init/implementation"
mkdir -p "$OUT/logs"
cat > "$OUT/env.sh" <<'EOF'
# Shared values for the git-spice repo init build dws-2l7pa (not committed).
WT=$(git rev-parse --show-toplevel)
MAIN_CO=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
ART="$MAIN_CO/docs/design/specs/devcontainer-git-spice-repo-init"
OUT="$ART/implementation"
LOG="$OUT/logs"
PLAN_DOC="$MAIN_CO/docs/design/plans/active/devcontainer-git-spice-repo-init.md"
BASE_BR=build/devcontainer-git-spice-merge
ITEM_BR=build/devcontainer-git-spice-repo-init
FILE=.devcontainer/postCreateCommand.sh
LINE='git-spice --no-prompt repo init --trunk main --remote origin'
CHECK_ROOT="${TMPDIR:-/tmp}/dws-repo-init-check"
NET=("$GC_CITY/assets/bin/net-retry")
[ -x "${NET[0]}" ] || NET=()
EOF
cat "$OUT/env.sh"
```

Expected: `env.sh` が書かれる。`$GC_CITY` が無い時、`NET` は空になり、コマンドは `net-retry` なしで走る。

- [ ] **Step 1: 出発点を確かめ、item branch を #28 の子にする（S-1・S-2、REQ-006）**

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
"${NET[@]}" git fetch origin
git rev-parse origin/main "origin/$BASE_BR" HEAD
git merge-base --is-ancestor "origin/$BASE_BR" HEAD && echo "HEAD is on $BASE_BR"
git log --oneline "origin/$BASE_BR..HEAD"
git status --porcelain
git show "origin/$BASE_BR:$FILE" | sed -n 4,10p
git show refs/spice/data:repo | tee "$LOG/spice-repo-before.json"
{
  for n in 26 28 35; do
    printf '#%s ' "$n"
    "${NET[@]}" gh pr view "$n" --json headRefName,headRefOid,baseRefName,isDraft,state \
      --jq '[.headRefName, .headRefOid, .baseRefName, (.isDraft|tostring), .state] | join(" ")'
  done
} | tee "$OUT/stack-start.txt"
git branch --show-current
git rev-parse --verify -q "refs/heads/$ITEM_BR" || echo "no $ITEM_BR yet"
```

Expected:

- `HEAD is on build/devcontainer-git-spice-merge` が出る。`git log` は何も出さない（再試行で Step 4 を済ませた時は、Step 4 のコミットだけ）。`git status` は何も出さない
- 4〜10 行目は P3 のとおり（`echo 'Setting up Git...'`、コメント 3 行、設定の行 3 行）
- `spice-repo-before.json` は `{"trunk": "main", "remote": "origin"}`（空白は問わない）
- `stack-start.txt` の #26 は base `main`、#28 は base `chore/disable-git-spice-navigation-comment`、#35 は base `build/devcontainer-git-spice-merge` で `true`（draft）、どれも `OPEN`。head は P1 の SHA と同じ見込み。違っても止まらず、そのまま控える（publish の段の patch-id の確かめで使う）

次に、今の枝の形で item branch を作るか、追わせる（どれか 1 つ）:

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
cur=$(git branch --show-current)
if [ "$cur" = "$ITEM_BR" ]; then
  git show "refs/spice/data:branches/$ITEM_BR" >/dev/null 2>&1 \
    || git-spice branch track --base "$BASE_BR" "$ITEM_BR"
elif [ "$(git rev-parse HEAD)" = "$(git rev-parse "origin/$BASE_BR")" ]; then
  # Detached HEAD or a placeholder branch at the tip of #28: cut the item branch from #28.
  git-spice branch create --no-commit --target "$BASE_BR" "$ITEM_BR"
else
  echo "S-1: HEAD has commits but is not on $ITEM_BR"
fi
git branch --show-current
git show "refs/spice/data:branches/$ITEM_BR"
git-spice log short 2>&1 | grep -E "$BASE_BR|$ITEM_BR|lefthook-install|disable-git-spice"
```

Expected:

- `git branch --show-current` が `build/devcontainer-git-spice-repo-init`
- `refs/spice/data:branches/build/devcontainer-git-spice-repo-init` の `base.name` が `build/devcontainer-git-spice-merge`
- `git-spice log short` で、新しい枝と `build/devcontainer-lefthook-install (#35)` が `build/devcontainer-git-spice-merge (#28)` の子として並ぶ
- `S-1: …` が出たら止まる。`git-spice branch create` が「既にある」で落ちたら S-2 で止まる。`git-spice branch create` が `$BASE_BR` を checkout できない（別の worktree にある）と言って落ちた時は、代わりに `git switch -c "$ITEM_BR" "origin/$BASE_BR"` の後に `git-spice branch track --base "$BASE_BR" "$ITEM_BR"` を打ち、上の Expected を確かめる（どちらでも #28 の子として追われる形は同じ）

- [ ] **Step 2: 失敗する受け入れの試しを書いて走らせる**

`$OUT/acceptance.sh` を書く:

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
cat > "$OUT/acceptance.sh" <<'EOF'
#!/usr/bin/env bash
# Acceptance checks for the git-spice repo init line (build dws-2l7pa, not committed).
# Run from the root of the implementation worktree. It never runs the added line.
set -u
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
fails=0
check() { local name=$1; shift; if "$@" >/dev/null 2>&1; then echo "ok $name"; else echo "not ok $name"; fails=$((fails + 1)); fi; }
line_no() { grep -n -x -F -- "$1" "$FILE" | head -1 | cut -d: -f1; }

added=$(line_no "$LINE")
echo_line=$(line_no "echo 'Setting up Git...'")
comment=$(grep -n '^# Stop git-spice ' "$FILE" | head -1 | cut -d: -f1)
nav=$(line_no 'git config --local spice.submit.navigationComment false')
echo "# lines: echo=$echo_line added=${added:-none} comment=$comment nav=$nav"

check "REQ-001 added line is right after the Git echo" test "${added:-0}" -eq $((echo_line + 1))
check "REQ-001 added line is before the comments and settings" test "${added:-999}" -lt "$comment" -a "${added:-999}" -lt "$nav"
check "REQ-001 added line appears once" test "$(grep -c -x -F -- "$LINE" "$FILE")" -eq 1
check "REQ-001 no comment on the added line" test "$(sed -n "${added:-1}p" "$FILE")" = "$LINE"

diff_body=$(git diff "origin/$BASE_BR"...HEAD -- .devcontainer/ | grep -E '^[+-]' | grep -vE '^(\+\+\+|---) ')
check "REQ-002 diff of .devcontainer is exactly the added line" test "$diff_body" = "+$LINE"
code_files=$(git diff --name-only "origin/$BASE_BR"...HEAD | grep -v '^docs/design/')
check "REQ-002 only postCreateCommand.sh changes outside docs/design" test "$code_files" = "$FILE"
check "REQ-002 base branch is untouched" test "$(git rev-parse "$BASE_BR")" = "$(git rev-parse "origin/$BASE_BR")"

check "REQ-004 set -eu is kept" test "$(sed -n 2p "$FILE")" = "set -eu"
check "REQ-004 no fallback on the added line" bash -c "! grep -nE -- '^git-spice .*(\\|\\||; *true|2>/dev/null)' '$FILE'"
check "REQ-004 no new if around the added line" test "$(git diff "origin/$BASE_BR"...HEAD -- "$FILE" | grep -cE '^\+.*\b(if|then|fi|true)\b')" -eq 0
check "REQ-004 bash -n" bash -n "$FILE"

check "REQ-006 item branch name" test "$(git branch --show-current)" = "$ITEM_BR"
check "REQ-006 item branch is tracked on #28" bash -c "git show 'refs/spice/data:branches/$ITEM_BR' | grep -q '\"name\": \"$BASE_BR\"'"
check "REQ-006 one commit on the item branch" test "$(git rev-list --count "origin/$BASE_BR"..HEAD)" -eq 1
check "TS-5 clean worktree" test -z "$(git status --porcelain)"

echo "fails=$fails"
[ "$fails" -eq 0 ]
EOF
chmod +x "$OUT/acceptance.sh"
"$OUT/acceptance.sh" | tee "$LOG/acceptance-before.txt"; echo "exit=${PIPESTATUS[0]}"
```

Expected: `exit=1`。`not ok` は REQ-001 の 4 つ（`added=none`）、REQ-002 の 2 つ（diff と変えたファイル）、`REQ-006 one commit on the item branch`。`ok` は `REQ-002 base branch is untouched`、REQ-004 の 4 つ、`REQ-006 item branch name`、`REQ-006 item branch is tracked on #28`、`TS-5 clean worktree`。再試行で Step 4 を済ませた時は、全部 `ok` になる。

- [ ] **Step 3: 1 行を足す（REQ-001）**

`.devcontainer/postCreateCommand.sh` の 4 行目 `echo 'Setting up Git...'` の次に、1 行だけ足す。Edit の道具で、次の `old_string` を `new_string` に置き換える（ほかの行・字下げ・最後の改行に触れない）。

`old_string`:

```bash
echo 'Setting up Git...'
# Stop git-spice from adding its stack navigation comment to pull requests.
```

`new_string`:

```bash
echo 'Setting up Git...'
git-spice --no-prompt repo init --trunk main --remote origin
# Stop git-spice from adding its stack navigation comment to pull requests.
```

足した後の 4〜11 行目は次のとおり:

```bash
echo 'Setting up Git...'
git-spice --no-prompt repo init --trunk main --remote origin
# Stop git-spice from adding its stack navigation comment to pull requests.
# Let the merge commands of git-spice merge a stack by squash.
# .git/config is shared by every worktree, so setting it once here is enough.
git config --local spice.submit.navigationComment false
git config --local spice.experiment.merge true
git config --local spice.merge.method squash
```

確かめ（足す行を動かさない）:

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
git diff -- "$FILE"
grep -n -E "Setting up Git|^git-spice |^# Stop git-spice|spice.submit.navigationComment" "$FILE"
bash -n "$FILE" && echo "bash -n ok"
```

Expected: `git diff` は `+git-spice --no-prompt repo init --trunk main --remote origin` の 1 行の足しだけ。`grep -n` は `4:echo 'Setting up Git...'`、`5:git-spice --no-prompt repo init --trunk main --remote origin`、`6:# Stop git-spice …`、`9:git config --local spice.submit.navigationComment false`。`bash -n ok`。

- [ ] **Step 4: コミットし、受け入れの試しを通す（REQ-001・REQ-002・REQ-004）**

コミットメッセージ（英語、git-spice-workflow と `.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md` に従う。日本語訳は bead の notes に書く）:

```text
build: initialize git-spice in the dev container post-create setup

A new dev container left its clone without a git-spice trunk and remote until someone ran git-spice repo init by hand. Run it with trunk main and remote origin at the start of the Git setup, before the git-spice settings. Running it again on an initialized clone with the same trunk and remote keeps the tracked branches, because it does not pass --reset.
```

（日本語訳: 「build: dev container の post-create の準備で git-spice を初期化する」／「新しい dev container では、誰かが手で git-spice repo init を打つまで、clone に git-spice の trunk と remote が無かった。Git の準備の初めに、git-spice の設定より前で、trunk main・remote origin で打つ。初期化済みの clone で同じ trunk・remote で打ち直しても、--reset を渡さないので、追っている枝は残る。」）

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
git add "$FILE"
git diff --cached --stat
git-spice commit create \
  -m "build: initialize git-spice in the dev container post-create setup" \
  -m "A new dev container left its clone without a git-spice trunk and remote until someone ran git-spice repo init by hand. Run it with trunk main and remote origin at the start of the Git setup, before the git-spice settings. Running it again on an initialized clone with the same trunk and remote keeps the tracked branches, because it does not pass --reset."
git log --oneline "origin/$BASE_BR..HEAD"
"$OUT/acceptance.sh" | tee "$LOG/acceptance-after.txt"; echo "exit=${PIPESTATUS[0]}"
```

Expected: `git diff --cached --stat` は `.devcontainer/postCreateCommand.sh | 1 +` だけ。`git log` は今のコミット 1 つ。`acceptance.sh` は全部 `ok`、`fails=0`、`exit=0`。item branch の上に追われた枝は無いので、`commit create` の restack は何もしない（もし restack の出力が出たら、何が積み直されたかを bead の notes に書く）。

- [ ] **Step 5: 一時の clone で足す行の振る舞いを確かめる（REQ-003・REQ-004、TS-5）**

`$OUT/behavior.sh` を書いて走らせる。この台本は、実装の worktree の `$FILE` から足す行をそのまま読み、`$CHECK_ROOT` の下の一時の clone の中でだけ動かす。一時の clone は `git init --bare` の `origin.git` から作るので、ネットに出ず、rig の clone の `refs/spice` に触れない。

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
cat > "$OUT/behavior.sh" <<'EOF'
#!/usr/bin/env bash
# Runs the added line of postCreateCommand.sh in temporary clones only (TS-5, not committed).
# Usage: behavior.sh <postCreateCommand.sh> <empty scratch directory>
set -u
SCRIPT="$1"; ROOT="$2"
LINE=$(grep -x 'git-spice --no-prompt repo init --trunk main --remote origin' "$SCRIPT")
[ -n "$LINE" ] || { echo "not ok: line missing in $SCRIPT"; exit 1; }
case "$ROOT" in /|"$HOME"|"") echo "refusing ROOT=$ROOT"; exit 1;; esac
rm -rf "$ROOT"; mkdir -p "$ROOT"; cd "$ROOT" || exit 1
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
git init -q --bare -b main origin.git
git clone -q origin.git seed 2>/dev/null
git -C seed commit -q --allow-empty -m init
git -C seed push -q origin main
git -C seed switch -q -c other
git -C seed push -q origin other
run() { ( cd "$1" && eval "$LINE" ) >"$ROOT/$2.out" 2>&1; echo "$2 exit=$?"; sed 's/^/  /' "$ROOT/$2.out"; }
# Case 1: a clone with main that git-spice has not initialized
git clone -q origin.git fresh
run fresh case1-fresh
printf 'case1 repo=%s\n' "$(git -C fresh show refs/spice/data:repo | tr -d ' \n')"
# Case 2: an initialized clone with main that tracks feat
git clone -q origin.git tracked
( cd tracked && git-spice --no-prompt repo init --trunk main --remote origin >/dev/null 2>&1 \
  && git switch -q -c feat && git commit -q --allow-empty -m feat \
  && git-spice branch track --base main >/dev/null 2>&1 )
run tracked case2-tracked
printf 'case2 log short feat lines=%s\n' "$(cd tracked && git-spice log short 2>&1 | grep -c feat)"
git -C tracked cat-file -e refs/spice/data:branches/feat && echo "case2 refs/spice/data has branches/feat"
# Case 3: the same line once more (every container creation runs it again)
run tracked case3-again
printf 'case3 log short feat lines=%s\n' "$(cd tracked && git-spice log short 2>&1 | grep -c feat)"
git -C tracked cat-file -e refs/spice/data:branches/feat && echo "case3 refs/spice/data has branches/feat"
# Case 4: a clone without a local main (the constraint for the PR Testing; nothing to fix)
git clone -q --branch other origin.git nomain
git -C nomain rev-parse --verify -q refs/heads/main >/dev/null || echo "case4 clone has no local main"
run nomain case4-nomain
EOF
chmod +x "$OUT/behavior.sh"
git-spice --version | head -1 | tee "$LOG/git-spice-version.txt"
"$OUT/behavior.sh" "$WT/$FILE" "$CHECK_ROOT/clones" | tee "$LOG/behavior.txt"
rm -rf "$CHECK_ROOT/clones"
git show refs/spice/data:repo | diff - "$LOG/spice-repo-before.json" && echo "rig clone refs/spice/data:repo unchanged"
```

Expected（P4 で同じ中身を走らせた結果）:

```text
case1-fresh exit=0
  INF Using remote: origin
  INF Initialized repository  trunk=main
case1 repo={"trunk":"main","remote":"origin"}
case2-tracked exit=0
  INF Using remote: origin
  INF Initialized repository  trunk=main
case2 log short feat lines=1
case2 refs/spice/data has branches/feat
case3-again exit=0
  INF Using remote: origin
  INF Initialized repository  trunk=main
case3 log short feat lines=1
case3 refs/spice/data has branches/feat
case4 clone has no local main
case4-nomain exit=1
  INF Using remote: origin
  ERR Are you sure main is a local branch?
  FTL git-spice: not a branch: main
```

最後に `rig clone refs/spice/data:repo unchanged`。case1〜3 が違えば S-3 で止まる。case4 の文言が違っても終了コードが 1 なら止まらず、出た文言をそのまま PR の Testing (c) に書く。case4 は直す物ではない（REQ-004）。

- [ ] **Step 6: ShellCheck を走らせる（REQ-005）**

CI と同じ v0.11.0 を GitHub の release から取り、`$FILE` にかける。取れない時は REQ-005 の順に代わりの手を使う。

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
sc_dir="$CHECK_ROOT/shellcheck"; rm -rf "$sc_dir"; mkdir -p "$sc_dir"
arch=$(uname -m)
archive="shellcheck-v0.11.0.linux.${arch}.tar.xz"
if "${NET[@]}" curl -fsSL -o "$sc_dir/$archive" "https://github.com/koalaman/shellcheck/releases/download/v0.11.0/$archive" \
   && tar -xJf "$sc_dir/$archive" -C "$sc_dir"; then
  sc="$sc_dir/shellcheck-v0.11.0/shellcheck"
elif command -v shellcheck >/dev/null; then
  sc=$(command -v shellcheck)
else
  sc=""
fi
if [ -n "$sc" ]; then
  { "$sc" --version | sed -n 2p; "$sc" "$FILE"; echo "shellcheck exit=$?"; } | tee "$LOG/shellcheck.txt"
else
  echo "shellcheck: not run locally (download failed and none installed); check the CI ShellCheck job after push" | tee "$LOG/shellcheck.txt"
fi
bash -n "$FILE" && echo "bash -n ok" | tee "$LOG/bash-n.txt"
rm -rf "$sc_dir"
```

Expected（P3）: `version: 0.11.0`、警告の出力なし、`shellcheck exit=0`、`bash -n ok`。手元の版で走った時はその版が 1 行目に出る。どれも走らない時は、publish の段が push の後に CI の ShellCheck の job を確かめる（引き継ぎに `shellcheck_ci_check: required` と書く。Step 8）。

- [ ] **Step 7: 文書の lint を走らせる**

この build の要件・設計・計画（publish の段がコミットする物）に、markdownlint と `check-docs.sh` をかける。メインのチェックアウトの設定と台本を使う（土台の枝は `.lefthook/` を持たない）。

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
(
  cd "$MAIN_CO" || exit 1
  npx --yes markdownlint-cli2@0.24.0 \
    docs/design/specs/devcontainer-git-spice-repo-init/requirements.md \
    docs/design/specs/devcontainer-git-spice-repo-init/brainstorming/design-candidate.md \
    docs/design/specs/devcontainer-git-spice-repo-init/brainstorming/design-approval.md \
    docs/design/plans/active/devcontainer-git-spice-repo-init.md
  echo "markdownlint exit=$?"
  bash .lefthook/pre-commit/check-docs.sh; echo "check-docs exit=$?"
) 2>&1 | tee "$LOG/doc-lint.txt"
```

Expected: `markdownlint exit=0`、`check-docs exit=0`。この build の文書に落ちる所があれば、その文書を直して走らせ直す（要件・設計の中身は変えず、書式だけを直し、直した事を bead の notes に書く）。この build の外の文書で落ちた時は直さず、その出力を記録して進む（City の決まり 2 のとおり、要れば mayor に提案のメールを送る）。

- [ ] **Step 8: 判定・PR の本文の下書き・引き継ぎを書く（REQ-005・REQ-007）**

まず rig の clone の `refs/spice/data:repo` が変わっていない事を確かめる（S-4）:

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
git show refs/spice/data:repo | diff - "$LOG/spice-repo-before.json" && echo "rig clone refs/spice/data:repo unchanged"
"$OUT/acceptance.sh" | tail -1
git rev-parse HEAD
```

`$OUT/verification.md` に、この計画の「Verification」の 1〜7 を 1 つずつ判定して書く（満たす・満たさない・走らせられなかった、と根拠にした `$LOG` のファイル）。判定したコミット（`git rev-parse HEAD`）を最初に書く。publish の段が判定する 8・9 は「publish の段で判定」と書く。満たさない項目があれば、直せる物は直して判定し直し、直せない物は「止まる時」のとおり止まる。

`$OUT/pr-body.md` を、`.github/pull_request_template.md` の節で英語で書く（git-spice-workflow の「コミット・PRの文章の言語」）。次の形にし、`<…>` は `$LOG` と `$OUT/verification.md` の値で置き換える。

```markdown
### Summary

Initialize git-spice in the clone every time the dev container is created, so a new container can use git-spice without running `git-spice repo init` by hand.

### Changes

- `.devcontainer/postCreateCommand.sh`: the Git setup runs `git-spice --no-prompt repo init --trunk main --remote origin` before the git-spice settings. It does not prompt, and it does not pass `--reset`, so running it again on an initialized clone keeps the branches that git-spice tracks.

### Testing

Verified at `<HEAD SHA>` (each item of the plan's Verification is judged in order below).

(a) Checks run for this pull request

- Placement: `grep -n` shows `echo 'Setting up Git...'` on line 4, the new line on line 5, the comments from line 6 and `git config --local spice.submit.navigationComment false` on line 9. The diff from #28 is this one added line only, and `.devcontainer/postCreateCommand.sh` is the only changed file outside `docs/design/`.
- `bash -n` and ShellCheck `<version, or "not run locally: reason; CI ShellCheck job: result">` on `.devcontainer/postCreateCommand.sh`: <result>.
- git-spice `<version>` behavior, run only in temporary clones made from a local bare repository (never in the shared clone used by the agents): in a clone with `main` that git-spice had not initialized, the line exited 0 and stored trunk `main` and remote `origin`; in an initialized clone that tracked a branch `feat`, the line exited 0 twice in a row and `feat` stayed in `git-spice log short` and `refs/spice/data`.
- markdownlint-cli2 0.24.0 and `check-docs.sh` on the requirements, design and plan of this change: <result>.

(b) Not checked here

- Creating a real dev container (no Docker here): the post-create output should show the `repo init` output after `Setting up Git...`, followed by the git-spice settings and the GitHub CLI setup.

(c) Known constraint

- In a clone without a local `main` branch (for example `git clone --branch other`), the line fails with `<case4 message>` (exit 1), and `set -eu` stops the post-create setup. This dev container is used with clones that have `main`, so no fallback is added.

### Related Issues (Optional)

N/A

### Related Documents

- ✅ Plan: docs/design/plans/active/devcontainer-git-spice-repo-init.md
- Spec: docs/design/specs/devcontainer-git-spice-repo-init/requirements.md

### Notes (Optional)

- #35 (draft) is already stacked on #28, so #28 now has two children: #35 and this pull request. This is not the single chain that stacked work usually forms; the base of this pull request was chosen as #28 by name. Both pull requests change `.devcontainer/postCreateCommand.sh` in different places (the Git setup here, the end of the file in #35).
```

`$OUT/publish-handoff.md` を書く:

```bash
. "$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")/docs/design/specs/devcontainer-git-spice-repo-init/implementation/env.sh"
sc_ci=$(grep -q '^shellcheck: not run locally' "$LOG/shellcheck.txt" && echo required || echo not_needed)
cat > "$OUT/publish-handoff.md" <<EOF
status: ready
item_branch: $(git branch --show-current)
head: $(git rev-parse HEAD)
base_branch: $BASE_BR
stack_start: $OUT/stack-start.txt
pr_title: build: initialize git-spice in the dev container post-create setup
pr_body: $OUT/pr-body.md
pr_draft: false
verification: $OUT/verification.md
shellcheck_ci_check: $sc_ci
commit_docs: $ART/requirements.md $ART/brainstorming/design-candidate.md $ART/brainstorming/design-approval.md $PLAN_DOC
do_not_commit: $OUT
EOF
cat "$OUT/publish-handoff.md"
git status --porcelain
grep -n '<' "$OUT/pr-body.md" | grep -v -- '-->' || echo "no placeholders left"
```

Expected: 1 行目 `status: ready`。`git status` は何も出さない。`no placeholders left`。

実装の bead の notes に、コミットの SHA と件名、`$LOG/behavior.txt` の要約、ShellCheck の版、`$OUT/verification.md`・`$OUT/pr-body.md`・`$OUT/publish-handoff.md` の道を書く。

### publish の段への引き継ぎ（Task ではない）

publish の段（build-base の publish。finalize の後）が、`$OUT/publish-handoff.md` の `status: ready` を確かめてから、item branch を checkout した状態で次を行う。git-spice の認証は、打つ命令にだけ `GITHUB_TOKEN="$(gh auth token)"` を前に付けて渡し、ファイルや設定に保存しない（REQ-006）。git・git-spice の push と読むだけの `gh` には `$GC_CITY/assets/bin/net-retry` を前に付ける（City の決まり 4）。

1. この build の要件・設計・計画（`commit_docs` の 4 つ）を、publish の段の指示のとおり item branch にコミットする。`$OUT`（`implementation/`）はコミットしない
2. dry-run（REQ-006）: `GITHUB_TOKEN="$(gh auth token)" git-spice downstack submit --dry-run --nav-comment=false --no-prompt` で、push の対象・各枝の base・新しく作る PR を見る。新しく作る PR は item branch の 1 つだけで、base が `build/devcontainer-git-spice-merge` の事。#35 の枝が出ない事
3. #26・#28 が push の対象に出た時は、枝ごとに `git diff <base>...<枝> | git patch-id --stable` と `git diff origin/<base>...origin/<枝> | git patch-id --stable` を比べる（#26 の base は `main` と `origin/main`、#28 の base は #26 の枝）。同じなら進んでよい。patch-id が違う時、どれかの PR の base が変わる時、reviewers が足される時、積み直しで衝突した時は、push せずに止まり、mayor に返す。`git-spice repo restack`・`stack restack`・`upstack restack` を打たない（#26 の `needs restack` を直すのはこの build の外）
4. 新しい PR を、新しい枝だけの submit で作る（TS-4）: `GITHUB_TOKEN="$(gh auth token)" git-spice branch submit --no-draft --nav-comment=false --no-prompt --title "<pr_title>" --body "$(cat <pr_body>)"`。reviewers・assignees を付けない
5. downstack の submit: `GITHUB_TOKEN="$(gh auth token)" git-spice downstack submit --update-only --nav-comment=false --no-prompt`（#26・#28・新しい PR の更新）
6. 確かめ: `gh pr view <新しい PR> --json baseRefName,isDraft,state,reviewRequests,headRefOid` で base が `build/devcontainer-git-spice-merge`、`isDraft` が false、`OPEN`、reviewRequests が空、head が item branch と同じ。`gh pr view 26`・`gh pr view 28` の head と base が `stack_start` と同じ（push した時は patch-id が同じ事を確かめた後の SHA）。`shellcheck_ci_check: required` の時は CI の ShellCheck の job の結果を PR の Testing に足す
7. マージしない。PR は人のレビューのために開いたまま残す

## Non-Goals

- devcontainer-features の #94 の上の 3 行（別の rig）
- #26・#28・#35 の中身の変更、#26・#28 を main の上に積み直すこと（#26 の `needs restack` を含む）
- 足す行へのコメント、失敗の時の分岐、`main` が無い clone への備え
- `.devcontainer.json` や git-spice の Feature の変更
- #28 から上を 1 本の鎖にするために #35 の上に積むこと（方式 Q）
- 土台の古い置き場（`.claude/specs/`・`.claude/plans/`）を `docs/design/` に移すこと、土台の PR テンプレートの Related Documents の道を直すこと
- 本当のコンテナの作り直しでの postCreate の確かめ（docker がこの環境に無い。人に頼む。REQ-007 の (b)）

## Verification

実装の段の終わり（Task 1 Step 8）で `$OUT/verification.md` に判定する物:

1. `$OUT/acceptance.sh` が `fails=0`・終了コード 0（REQ-001 の置き場とコメントが無い事、REQ-002 の差分が 1 行でコードは 1 ファイル、REQ-004 の `set -eu` と分岐の無い事、item branch の名前と #28 の上の追い方、コミットが 1 つ）
2. item branch の `origin/build/devcontainer-git-spice-merge` からのコミットが 1 つで、件名が `build: initialize git-spice in the dev container post-create setup`、本文がある
3. `$LOG/behavior.txt` の case1〜3 が Step 5 の期待のとおりで（終了コード 0、trunk `main`・remote `origin`、`feat` が `git-spice log short` と `refs/spice/data` に残る）、case4 が終了コード 1（REQ-003・REQ-004）
4. `bash -n` が通り、ShellCheck v0.11.0（取れなければ手元の版、無ければ CI の job に回す）が警告なしで通る（REQ-005）
5. rig の clone の `refs/spice/data:repo` が Task の前後で同じ。足す行を rig の clone のどの作業木でも動かしていない（TS-5）
6. markdownlint と `check-docs.sh` が、この build の要件・設計・計画に通る
7. `$OUT/pr-body.md` の Testing が (a) 確かめた事・(b) 確かめられなかった事・(c) `main` の無い clone の制約に分かれ、Notes に #35 と #28 の子が 2 つになる事があり、`<…>` が残っていない（REQ-007）

publish の段で判定する物:

1. 8: push の前に dry-run が打たれ、#26・#28 が push の対象なら patch-id が同じだった。新しい PR が新しい枝だけの submit で作られ、その後で downstack の submit が `--update-only --nav-comment=false --no-prompt` で打たれた（REQ-006）
2. 9: 新しい PR の base が `build/devcontainer-git-spice-merge`、draft でなく、開いたまま、reviewers が無い。#26・#28・新しい PR が 1 つの native stack に入り、#26・#28 の base が変わっていない（REQ-006・REQ-007）

人が確かめる物: 新しく作ったコンテナでの postCreate（REQ-007 の (b)）。

### Requirements Coverage

| ID | Task・Step・段 | Status |
|----|----------------|--------|
| REQ-001 | Task 1 Step 2（失敗する試し）、Step 3（1 行の足し）、Step 4（コミットと試しの合格） | covered |
| REQ-002 | Task 1 Step 2・4 の受け入れの試し（差分とファイルの一覧、#28 の枝が動いていない事） | covered |
| REQ-003 | Task 1 Step 5（一時の clone の case1〜3） | covered |
| REQ-004 | Task 1 Step 2・4 の受け入れの試し（`set -eu`、分岐が無い事）、Step 5 の case4、Step 8 の PR の Testing (c) | covered |
| REQ-005 | Task 1 Step 3（`bash -n`）、Step 6（ShellCheck と代わりの手）、Step 8（Testing への記録と CI の確かめの引き継ぎ） | covered |
| REQ-006 | Task 1 Step 1（#28 の子として追わせる）、Step 2・4（試し）、publish の段への引き継ぎの 1〜7 | covered |
| REQ-007 | Task 1 Step 8（PR の本文の Testing (a)(b)(c) と Notes）、publish の段への引き継ぎの 6・7 | covered |

## Decision Log

- Task は 1 つ、コミットも 1 つにした。コードの差分は 1 行で、1 つの決定（postCreate で git-spice の clone を準備する）だけを持つ
- 足す行を試しで動かすのは、`git init --bare` から作る一時の clone の中だけにした。rig の clone の worktree は `.git` を共有し、`refs/spice` を書きうる（TS-5）。`bash .devcontainer/postCreateCommand.sh` も同じ行を含むので、rig の clone では走らせない
- 振る舞いの試しは、実装の worktree のファイルから足す行を `grep -x` で読んで動かす。計画に写した文字列でなく、コミットした行そのものを試すため
- item branch の名前は `build/devcontainer-git-spice-repo-init` にした（git-spice-workflow のブランチ作成ルール。PR タイトルの type は、dev container の準備の台本の変更なので `build`。#28 の同じ節を足したコミット `982671e` も `build:`）
- item branch は Step 1 で #28 の子として git-spice に追わせる（REQ-006 の「git-spice で切る」「#28 の子として追われる」）。実装の worktree が detached HEAD・仮の枝で渡されても同じ形になるよう、`git-spice branch create --no-commit --target` を使い、それが別の worktree の枝のために使えない時だけ `git switch -c` と `git-spice branch track --base` にした。どちらもローカルの `refs/spice` を書くだけで、GitHub には書かない
- PR の作成・push・downstack の submit は publish の段に残した（formula の scoping）。順（新しい枝だけの submit の後に downstack の `--update-only`）と止まる条件は、要件の REQ-006・TS-4 のとおりに引き継ぎに書いた
- 新しい PR は `--no-draft` で作る（要件の REQ-006）。rig の clone に `spice.submit.draft` は無いが（P6）、既定に頼らず明示する
- PR の本文は実装の段が下書きし、publish の段が使う。Testing の中身（確かめの結果）は実装の段にしか無いため
- PR の Related Documents の Plan 行に ✅ を付ける。この計画は PR 1 本で終わる（City の決まり 1）。置き場は `docs/design/`（土台の PR テンプレートは `.claude/plans/` を指すが、この build の成果物の置き場は `docs/design/`。P7）
- 文書の lint は、メインのチェックアウト（`main`）の `.markdownlint-cli2.jsonc` と `.lefthook/pre-commit/check-docs.sh` で走らせる。土台の枝は `.lefthook/` を持たないため

## Open Questions

- OQ-1（要件の OQ-1）: 新しく作ったコンテナで postCreate が通り、足す行が clone を準備するか。docker のある所で人が確かめる（REQ-007 の (b)）
- OQ-2（要件の OQ-2）: publish の時点で、#26・#28 が downstack の submit の push の対象になるか。計画の時点では、ローカルと origin の SHA が同じなので、push の対象にならない見込み（P1）。publish の段が dry-run で確かめ、対象なら patch-id で判断する
- OQ-3（要件の OQ-3）: #28 の子が 2 つ（#35 と新しい PR）になる形を、人が後で 1 本の鎖に直したいか。この build では直さず、PR の Notes で伝える
- OQ-4: 実装の worktree がどの形（`build/devcontainer-git-spice-repo-init` の枝、detached HEAD、仮の枝）で渡されるか。Step 1 が 3 つの形のどれでも #28 の子にそろえる
