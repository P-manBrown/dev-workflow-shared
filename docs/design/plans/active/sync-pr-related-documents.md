---
schema: gc.build.plan.v1
workflow:
  id: dws-wfqlx
  formula: build-basic
methodology:
  pack: gascity
  name: build-basic
producer:
  formula: build-basic
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/sync-pr-related-documents/requirements.md
      hash: sha256:272a69ece23a5901c8d4e4311bcf79ddd0eb70694cdf47204c22ebd7c23079c9
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/dws-ur7tt
      hash: bead:dws-ur7tt
    - path: .github/workflows/sync.yml
      hash: git:2fbf37afa1c083dc4f5161cee6e930f6b55fa792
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

# sync の PR の本文に Related Documents の節を入れる 実装計画

Spec: docs/design/specs/sync-pr-related-documents/requirements.md

> **実装の lane へ:** 下の `### Task 1` は decompose で 1 つの実装の bead になる。Task は formula の prepare-worktree の手順が用意した item の worktree（`origin/main` の先端で detached）で行い、ブランチは作らない・push しない。ブランチの作成・文書のコミット・push・PR の作成は publish の段の仕事で、Task には無い（下の「publish の段へ」）。各 Step は checkbox（`- [ ]`）で追う。

**Goal:** `sync.yml` が作る sync の PR の本文の末尾に、`### Related Documents` と `- Plan: N/A`・`- Spec: N/A` を足し、配り先の `Check Related Documents`（`check-pr-body.sh`）を error も warning も無く通す。

**Architecture:** 変えるのは `.github/workflows/sync.yml` の「Commit, push, and open or update the sync PR」の段の、`pr-body.md` を書く `{ ... } >pr-body.md` の塊への 5 行の追加だけ。`gh pr create` と `gh pr edit` は同じ `pr-body.md` を使い続ける。確かめは、rig の外の一時の置き場で、その塊を取り出して 2 つの `sync-output.txt` で走らせ、tascon-backend の `main` の `check-pr-body.sh` と dev-workflow-shared の `lib/markdown.jq` で本文を確かめる。

**Tech Stack:** GitHub Actions の `run:`（bash）、`gh`、`jq`、git-spice、markdownlint-cli2

---

## Summary

dev-workflow-shared（dws）の `.github/workflows/sync.yml` が作る sync の PR の本文に `### Related Documents` の節が無く、tascon-backend の sync の PR #861 の `Check Related Documents` が `error: no "### Related Documents" section; ...` で落ちている。依頼は dws-ur7tt の (1)、workflow root は dws-wfqlx（build-basic）。要件は Spec の行の `requirements.md`（REQ-001〜REQ-008）。依頼の (2)（#861 の `checks` の plan-completion の試し）は dws-c0d5w の範囲で、この計画は扱わない。

- 直し方: 本文の末尾（`## Hook registrations in .claude/settings.json` の節の後）に、空行・`### Related Documents`・空行・`- Plan: N/A`・`- Spec: N/A` を書く `echo` の 5 行を足す。既存の行は変えない
- 実装の Task は 1 つ（Task 1: 直す前の再現 → 5 行の追加 → 直した後の確かめ → `fix` のコミット）。数行の変更で、再現と確かめとコミットを 1 つの lane で続けて行う方が、証拠（REQ-005）を 1 か所に残せるため
- ブランチ `fix/sync-pr-related-documents`・`docs` のコミット・PR は publish の段が行う（「publish の段へ」）。PR に入るのは `sync.yml` と 2 つの文書（要件・この計画）だけ
- 計画を書くとき（2027-01-02）に、`origin/main`（`2fbf37a`）の塊では 2 つの本文とも rc=1 と `error: no "### Related Documents" section` の行が出て、5 行を足した塊では 2 つとも rc=0・出力 0 行になることを確かめた（Decision Log）
- マージ後に、`Sync shared files` の走りで #861 の本文が書き換わり、`edited` の出来事で `Check Related Documents` が走り直して success になることを確かめる（Verification の「マージ後に判定」）

今の状態（2027-01-02）: 計画を書いた。Task 1 から始める。

再開する人へ: 上の「今の状態」から再開する。決めたことは「Decision Log」にある。

## Current System

`origin/main`（2027-01-02 の時点で `2fbf37afa1c083dc4f5161cee6e930f6b55fa792`）の状態。計画を書くときに fetch して確かめた。

- `.github/workflows/sync.yml` は `main` への push と毎日の schedule で動く。`targets` のジョブが `sync/targets.txt` の配り先と dws 自身を行列にし、`sync` のジョブが配り先ごとに `sync/sync.sh` を走らせて `sync-output.txt`（`copied:`・`deleted:`・`hook:` の行と、最後に `result: changed` か `result: no-changes`）を書く
- 「Commit, push, and open or update the sync PR」の段（`steps.sync.outputs.changed == 'true'` のとき）は、sync のブランチの base と tree が同じなら push を省く。その後で、136〜153 行目の `{ ... } >pr-body.md` の塊が本文を書き、開いている PR が無ければ `gh pr create ... --body-file pr-body.md`（156 行目）、あれば `gh pr edit "$pr_number" ... --body-file pr-body.md`（158 行目）に渡す。push を省いたときも本文は書き直す
- 今の本文は、1 行目の説明、`Source commit: P-manBrown/dev-workflow-shared@<sha>`、`## Copied`・`## Deleted`（無ければ `- None`）・`## Hook registrations in .claude/settings.json` の節だけで、`### Related Documents` が無い。塊の最後の行は 152 行目の ``sed -n 's/^hook: \(.*\)$/- `\1`/p' sync-output.txt``
- tascon-backend の `main` の `.github/workflows/related-documents.yml`（ジョブ名 `Check Related Documents`）は、`pull_request` の `opened`・`edited`・`synchronize`・`reopened` で、本文を `$RUNNER_TEMP/body.md` に書き、`bash .claude/skills/plan-completion/scripts/check-pr-body.sh --body-file` で確かめる
- その `check-pr-body.sh` の blob は `07a4e91c0c8a149c6b38cfb9813cf48ce274351e`（2027-01-02）。同じフォルダの `lib/markdown.jq` を読む。sync が写すのは `lib/markdown.jq`（dws の `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`）だけで、`check-pr-body.sh` は dws の `files/all/` に無い。このため #861 の中の確かめは、tascon-backend の `main` の台本と dws の `lib/markdown.jq` の組み合わせで動く
- #861 は OPEN、head `sync/dev-workflow-shared`、本文の `Source commit:` は `2fbf37a`。`Check Related Documents` が fail、`checks` が fail（(2) の範囲）
- plan-completion の決まり（tascon-backend の `.claude/skills/plan-completion/SKILL.md`）: 計画・設計が無い PR はパスに `N/A` と書き、行は省かない。✅ は計画を終える PR の Plan 行だけに付ける
- CI（`.github/workflows/ci.yml`）は `pull_request` で `test`（`bash sync/tests/run.sh` と `files/all/**/tests/run.sh`）・`shellcheck`（`git ls-files '*.sh'`）・`markdownlint`（`**/*.{md,markdown}`）を走らせ、`checks` が全部の成功を求める。`sync.yml` の `run:` は shellcheck の対象ではない
- `.lefthook/pre-commit/` に `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` がある（index を読む）。`lefthook.yml` は無いので `git commit` では自動で走らない。このため各コミットの前に、中身を stage した状態で根から直接走らせる
- `fix/sync-pr-related-documents` のブランチは手元にも `origin` にも無い

## Proposed Implementation

### 変えるファイルと役目

| ファイル | 変え方 | 役目 | 誰が |
|---|---|---|---|
| `.github/workflows/sync.yml` | `pr-body.md` を書く塊の最後（`hook:` の `sed` の行の後、`} >pr-body.md` の前）に `echo` の 5 行を足す | sync の PR の本文に `### Related Documents` の節を入れる | Task 1 |
| `docs/design/specs/sync-pr-related-documents/requirements.md` | 足す | PR の Spec | publish の段 |
| `docs/design/plans/active/sync-pr-related-documents.md` | 足す（この計画） | PR の Plan | publish の段 |

ほかのファイル（配り先のリポジトリ、`files/all/`、`sync/sync.sh`、`sync/tests/`、PR のタイトル、`sync.yml` のほかの段と行）は変えない（REQ-004）。factory の報告（`implementation-summary.md`・`review-report.md`・`factory-run.md` 等）と、確かめの一時の台本は PR に入れない。

足す 5 行（字下げは塊のほかの `echo` と同じ空白 12 個）:

```yaml
            echo
            echo "### Related Documents"
            echo
            echo "- Plan: N/A"
            echo "- Spec: N/A"
```

### 段の順と依存

- Task 1 だけ。再現（Step 1〜3）→ 変更（Step 4）→ 確かめ（Step 5・6）→ コミット（Step 7）。Step 3 の再現が期待と違えば変更を残さず止まる（Step 3 の「違ったら」）
- Task 1 は item の worktree の detached HEAD に `git-spice commit create` でコミットする。ブランチを作らない・push しない
- publish の段が、`main` から `fix/sync-pr-related-documents` を切り、2 つの文書を `docs` のコミット 1 つで入れ、その上に Task 1 の `fix` のコミットを載せ、PR を 1 本作る
- コミットメッセージは英語で body 付き（`git-spice-workflow` skill）。コミットの前に、日本語訳を bead の notes に書く。hook を飛ばさない（`--no-verify` 等を付けない）
- 各コミットの前に、中身を stage した状態で根から `bash .lefthook/pre-commit/check-docs.sh`・`bash .lefthook/pre-commit/check-links.sh`・`bash .lefthook/pre-commit/check-plan-completion.sh` を走らせ、どれも rc=0 であることを確かめる（Task 1 の Step 7、publish の段の `docs` のコミット）

### 確かめに使う一時の置き場と台本（リポジトリに入れない）

rig の外の決まった所 `/tmp/dws-sync-pr-related-documents/`（以下 `X`）を使う。Step を別の session が走らせても同じ道で使えるよう、`mktemp` で場所を決めない。

| 道 | 中身 |
|---|---|
| `$X/bin/gen-body.sh` | `sync.yml` から本文の塊を取り出して走らせる台本（Step 1 で置く。正本は下） |
| `$X/chk/check-pr-body.sh` | tascon-backend の `main` の台本（Step 2 で取る） |
| `$X/chk/lib/markdown.jq` | item の worktree の `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq` の写し（Step 2） |
| `$X/in/with-deleted.txt`・`$X/in/no-deleted.txt` | 2 つの `sync-output.txt`（Step 1） |
| `$X/out/` | 本文と確かめの出力（Step 3・5） |

`$X/bin/gen-body.sh` の正本:

```bash
#!/usr/bin/env bash
# Usage: gen-body.sh <sync.yml> <sync-output.txt> <out-body.md>
# Takes the pr-body.md block of the sync PR step out of <sync.yml> (from the
# first echo of the body to "} >pr-body.md"), runs it with bash in an empty
# folder that holds <sync-output.txt> as sync-output.txt, and copies the
# pr-body.md it writes to <out-body.md>. source_sha is a fixed dummy.
# Exit: 0 body written / non-zero the block could not be found or run
set -eu
yml=$1 in=$2 out=$3
block=$(awk '/echo "Sync the shared development workflow files/{p=1} p{print} /} >pr-body.md/{exit}' "$yml")
[ -n "$block" ] || { echo "no body block in $yml" >&2; exit 1; }
work=$(mktemp -d)
cp "$in" "$work/sync-output.txt"
(cd "$work" && source_sha=0123456789abcdef0123456789abcdef01234567 bash -euc "{
$block")
cp "$work/pr-body.md" "$out"
rm -rf "$work"
```

### Task 1: `sync.yml` の本文に Related Documents の節を足して確かめる

作業の場所: item の worktree（以下 `W`。`origin/main` の先端で detached）。`X=/tmp/dws-sync-pr-related-documents`。`N="$GC_CITY/assets/bin/net-retry"`。

- [ ] **Step 1: 置き場を作り、台本と入力を置く**

    ```bash
    rm -rf "$X" && mkdir -p "$X/bin" "$X/chk/lib" "$X/in" "$X/out"
    # 上の「gen-body.sh の正本」を "$X/bin/gen-body.sh" に書く
    printf '%s\n' \
        'copied: .claude/rules/shared/plans-maintenance.md' \
        'copied: .github/pull_request_template.md' \
        'deleted: .claude/hooks/old-hook.sh' \
        'hook: PreToolUse Edit|Write|NotebookEdit bash "${CLAUDE_PROJECT_DIR}/.claude/hooks/protect-shared-files.sh"' \
        'result: changed' >"$X/in/with-deleted.txt"
    grep -v '^deleted: ' "$X/in/with-deleted.txt" >"$X/in/no-deleted.txt"
    ```

    Expected: `with-deleted.txt` は 5 行、`no-deleted.txt` は 4 行（`deleted:` の行が無い）

- [ ] **Step 2: 確かめの台本を取る**

    ```bash
    "$N" gh api 'repos/P-manBrown/tascon-backend/contents/.claude/skills/plan-completion/scripts/check-pr-body.sh?ref=main' --jq .content | base64 -d >"$X/chk/check-pr-body.sh"
    git hash-object "$X/chk/check-pr-body.sh"
    cp "$W/files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq" "$X/chk/lib/markdown.jq"
    git -C "$W" rev-parse HEAD
    ```

    Expected: blob が `07a4e91c0c8a149c6b38cfb9813cf48ce274351e`。違えば、取った台本をそのまま使い、新しい blob を notes と Testing に書く（Decision Log）。`HEAD` の SHA を notes に書く

- [ ] **Step 3: 直す前の本文で再現する（REQ-005 の再現）**

    ```bash
    cd "$X"
    for k in with-deleted no-deleted; do
        bash bin/gen-body.sh "$W/.github/workflows/sync.yml" "in/$k.txt" "out/before-$k.md"
        GITHUB_ACTIONS= bash chk/check-pr-body.sh --body-file "out/before-$k.md" >"out/before-$k.log" 2>&1
        echo "before $k rc=$?"; cat "out/before-$k.log"
    done
    ```

    Expected: 2 つとも `rc=1` で、出力が `error: no "### Related Documents" section` で始まる 1 行。違ったら（rc=0、または別の error）前提が崩れているので、変更を残さず、結果を notes に書き、mayor に wake mail で知らせて Task を fail で閉じる

- [ ] **Step 4: `sync.yml` に 5 行を足す**

    `W/.github/workflows/sync.yml` の ``sed -n 's/^hook: \(.*\)$/- `\1`/p' sync-output.txt`` の行（152 行目）の直後（`} >pr-body.md` の行の直前）に、「変えるファイルと役目」の 5 行を Edit で足す。ほかの行は変えない

- [ ] **Step 5: 直した後の本文を確かめる（REQ-001・REQ-002・REQ-005）**

    ```bash
    cd "$X"
    for k in with-deleted no-deleted; do
        bash bin/gen-body.sh "$W/.github/workflows/sync.yml" "in/$k.txt" "out/after-$k.md"
        GITHUB_ACTIONS= bash chk/check-pr-body.sh --body-file "out/after-$k.md" >"out/after-$k.log" 2>&1
        echo "after $k rc=$? lines=$(wc -l <"out/after-$k.log")"
        diff "out/before-$k.md" <(head -n -5 "out/after-$k.md") && echo "prefix same"
        tail -n 5 "out/after-$k.md"
        grep -c '^### Related Documents$' "out/after-$k.md"
    done
    ```

    Expected: 2 つとも `rc=0 lines=0`、`prefix same`（直す前の本文の後ろに 5 行が付いただけ）、末尾の 5 行が空行・`### Related Documents`・空行・`- Plan: N/A`・`- Spec: N/A`、見出しの数が `1`。`no-deleted` の本文の `## Deleted` の下が `- None`

- [ ] **Step 6: 差と CI の中身を確かめる（REQ-003・REQ-004・REQ-006）**

    ```bash
    cd "$W"
    git status --short
    git diff -U0 -- .github/workflows/sync.yml
    grep -c -- '--body-file pr-body.md' .github/workflows/sync.yml
    bash sync/tests/run.sh; echo "sync tests rc=$?"
    ```

    Expected: `git status` は `M .github/workflows/sync.yml` だけ。`git diff -U0` は hunk が 1 つ（`@@ -152,0 +153,5 @@`）で、5 つの `+` の行だけ。`--body-file pr-body.md` が `2`（`gh pr create` と `gh pr edit`）。sync の試しが rc=0。`.sh` と `.md` は変えていないので shellcheck と markdownlint の対象は変わらない

- [ ] **Step 7: 日本語訳を notes に書いてコミットする**

    コミットメッセージ（英語）:

    ```text
    fix: add the Related Documents section to the sync PR body

    The Check Related Documents job in the target repositories fails on
    the sync PR because its body has no "### Related Documents" section.
    Append the section with "- Plan: N/A" and "- Spec: N/A" to the body
    that both gh pr create and gh pr edit use, since a sync PR implements
    no plan or spec.
    ```

    日本語訳（bead の notes に書く）: 「fix: sync の PR の本文に Related Documents の節を足す／配り先の Check Related Documents のジョブは、sync の PR の本文に "### Related Documents" の節が無いので落ちる。sync の PR はどの計画も設計も実装しないので、gh pr create と gh pr edit の両方が使う本文に、"- Plan: N/A" と "- Spec: N/A" を持つ節を足す。」

    ```bash
    cd "$W"
    git add .github/workflows/sync.yml
    for c in check-docs check-links check-plan-completion; do bash ".lefthook/pre-commit/$c.sh"; echo "$c rc=$?"; done
    git-spice commit create -m "$(cat <<'EOF'
    fix: add the Related Documents section to the sync PR body
    ...（上のメッセージの全文）
    EOF
    )"
    git log -1 --format='%h %s'
    git show --stat --format= HEAD
    ```

    Expected: 3 つの lefthook の台本が rc=0。`HEAD` が `fix: add the Related Documents section to the sync PR body` で、中身は `.github/workflows/sync.yml` の 5 行の追加だけ。Step 2・3・5・6 の結果（blob、`HEAD` の SHA、4 つの rc と出力）を notes に書く。`$X` は publish の段が使うので消さない

### publish の段へ（PR に書くこと）

- ブランチ: `main`（`origin/main` の先端）から `fix/sync-pr-related-documents` を切る。コミットは下から `docs: add the requirements and plan for the sync PR Related Documents section`（要件とこの計画の 2 つのファイルだけ）→ Task 1 の `fix` のコミット。PR は `main` 向けの 1 本（REQ-008）
- `main` が Task 1 の後に動いて `sync.yml` の塊が変わっていたら、Task 1 の Step 3〜6 をブランチの先端でやり直してから PR を作る
- PR を作る前に、ブランチの先端で Verification の「ブランチの全体の確かめ」と AC-1〜AC-3 を判定し、判定した SHA と結果を Testing に書く。AC-4・AC-6 は PR を作った後に判定する
- タイトル: `fix: add the Related Documents section to the sync PR body`
- 本文の下書き（英語。`<...>` は判定の結果で埋める）:

    ```markdown
    ### Summary

    The sync PR body that `.github/workflows/sync.yml` writes has no `### Related Documents` section, so the `Check Related Documents` job of the target repositories fails on it (P-manBrown/tascon-backend#861). This adds the section with `- Plan: N/A` and `- Spec: N/A`, because a sync PR implements no plan or spec.

    ### Changes

    - `.github/workflows/sync.yml`: append a blank line, `### Related Documents`, a blank line, `- Plan: N/A` and `- Spec: N/A` to the end of `pr-body.md`. The existing lines and sections stay as they are, and both `gh pr create` and `gh pr edit` still use `--body-file pr-body.md`
    - `docs/design/`: the requirements and the plan of this change

    ### Testing

    Checked at `<branch tip SHA>`, with `check-pr-body.sh` from P-manBrown/tascon-backend `main` (blob `<blob>`) and `lib/markdown.jq` from this branch, run with `GITHUB_ACTIONS` empty:

    - Before the fix (`main` at `<SHA>`): the body block run with a `sync-output.txt` that has `deleted:` lines and with one that has none gives exit 1 and `error: no "### Related Documents" section; ...` for both
    - After the fix: both bodies give exit 0 with no output. Each body is the old body with the five lines appended
    - `git diff -U0 origin/main...HEAD -- .github/workflows/sync.yml` shows one hunk of five added lines
    - `bash sync/tests/run.sh`: exit 0
    - Validation and Acceptance of the plan: <result per item>
    - CI `checks`: <result>

    ### Related Issues (Optional)

    - P-manBrown/tascon-backend#861

    ### Related Documents

    - ✅ Plan: docs/design/plans/active/sync-pr-related-documents.md
    - Spec: docs/design/specs/sync-pr-related-documents/requirements.md

    ### Notes (Optional)

    - After the merge, the `Sync shared files` run updates the body of #861, and the `edited` event reruns its `Check Related Documents`. The `checks` failure of #861 (the plan-completion tests) is a separate fix
    - tascon-frontend, devcontainer-features and this repository have no `Check Related Documents` yet; the `N/A` lines do no harm there
    ```

## Non-Goals

- 依頼の (2)（#861 の `checks` の plan-completion の試しの `FAIL post-merge item without 根拠: exit / reason`）。dws-c0d5w で扱う
- 配り先（tascon-backend など）の `related-documents.yml`・`check-pr-body.sh`・設定を変えること、sync の PR を確かめの対象から外すこと
- sync の PR の本文全体を `.github/pull_request_template.md` の節に作り直すこと、PR のタイトルを変えること
- 本文の生成を別の台本に切り出すこと、`sync/tests/` に本文の試しを足すこと（要件の OQ-1 の既定のとおり）
- `check-pr-body.sh` を dws に移して配ること（`docs/decisions/shared-checks-distribution.md` の揃える作業）
- 開いているほかの PR（#25 など）の中身、スタックの並べ替え
- 確かめの一時の台本（`gen-body.sh` 等）と factory の報告をリポジトリに入れること
- PR のマージ、マージ後の計画の移動（plan-completion の処理）

## Verification

### Validation and Acceptance

`git-spice-workflow` skill の「プルリクエスト作成ルール」が判定する項目。publish の段が、PR を作る前に `fix/sync-pr-related-documents` を checkout した状態で 1 件ずつ判定し、判定したコミット（ブランチの先端の SHA）と結果を PR の Testing に書く。満たさない項目があれば PR を作らない。「PR を作った後に判定」と書いた項目は PR を作った後に、「マージ後に判定」と書いた項目はマージの後に判定する。

ブランチの全体の確かめ（ブランチの先端で。`$X` の台本と入力は Task 1 の物。無ければ Task 1 の Step 1・2 で置き直す）:

```bash
"$GC_CITY/assets/bin/net-retry" git fetch origin main
git branch --show-current
git merge-base HEAD origin/main; git rev-parse origin/main
git log --format='%h %s' origin/main..HEAD
git diff --name-only origin/main...HEAD
git diff -U0 origin/main...HEAD -- .github/workflows/sync.yml
grep -c -- '--body-file pr-body.md' .github/workflows/sync.yml
X=/tmp/dws-sync-pr-related-documents
git show origin/main:.github/workflows/sync.yml >"$X/out/main-sync.yml"
for k in with-deleted no-deleted; do
    (cd "$X" && bash bin/gen-body.sh out/main-sync.yml "in/$k.txt" "out/v-before-$k.md" &&
        { GITHUB_ACTIONS= bash chk/check-pr-body.sh --body-file "out/v-before-$k.md"; echo "before $k rc=$?"; })
    bash "$X/bin/gen-body.sh" .github/workflows/sync.yml "$X/in/$k.txt" "$X/out/v-after-$k.md"
    (cd "$X" && { GITHUB_ACTIONS= bash chk/check-pr-body.sh --body-file "out/v-after-$k.md" >"out/v-after-$k.log" 2>&1; echo "after $k rc=$? lines=$(wc -l <"out/v-after-$k.log")"; })
    diff "$X/out/v-before-$k.md" <(head -n -5 "$X/out/v-after-$k.md") && echo "prefix same"
done
git hash-object "$X/chk/check-pr-body.sh"
bash sync/tests/run.sh; echo "sync tests rc=$?"
"$GC_CITY/assets/bin/net-retry" npx --yes markdownlint-cli2 docs/design/specs/sync-pr-related-documents/requirements.md docs/design/plans/active/sync-pr-related-documents.md
```

Expected: `fix/sync-pr-related-documents`。`merge-base` と `origin/main` が同じ SHA。`git log` が 2 行（上が `fix: add the Related Documents section to the sync PR body`、下が `docs:` のコミット）。`git diff --name-only` が `.github/workflows/sync.yml` と 2 つの文書の 3 行だけ。`git diff -U0` が 5 つの `+` の行の hunk 1 つ。`--body-file pr-body.md` が `2`。`before ... rc=1`（`error: no "### Related Documents" section` の行が付く）が 2 つ、`after ... rc=0 lines=0` と `prefix same` が 2 つずつ。sync の試しが rc=0。markdownlint の指摘が 0 件。

- [ ] AC-1（REQ-001・REQ-002・REQ-003）: `sync.yml` の `pr-body.md` を書く塊が、既存の行を変えずに、本文の末尾へ空行・`### Related Documents`・空行・`- Plan: N/A`・`- Spec: N/A` を書く。`gh pr create` と `gh pr edit` はどちらも `--body-file pr-body.md` のまま。判定: 上の `git diff -U0`、`grep -c`、`prefix same` と生成した本文の末尾
- [ ] AC-2（REQ-004・REQ-008）: `git diff --name-only origin/main...HEAD` が `.github/workflows/sync.yml`・`docs/design/specs/sync-pr-related-documents/requirements.md`・`docs/design/plans/active/sync-pr-related-documents.md` だけ。ブランチの merge base が `origin/main`、コミットは `docs` と `fix` の 2 つでこの順、英語の件名と body を持ち、各コミットの前に日本語訳が bead の notes にあり、3 つの lefthook の台本を stage した状態で走らせて rc=0 だった。判定: 上の `git diff --name-only`・`merge-base`・`git log`、Task 1 と publish の段の bead の notes
- [ ] AC-3（REQ-005）: 2 つの本文（`deleted:` の行あり・なし）のどちらでも、直した後の `check-pr-body.sh --body-file` が終了コード 0 で、出力が 0 行。直す前の `main` の塊では終了コード 1 で、`error: no "### Related Documents" section` で始まる行が出る。使った `check-pr-body.sh` の blob と、`main` とブランチの先端の SHA を Testing に書く。判定: 上の確かめの `before`・`after` の行と `git hash-object`
- [ ] AC-4（REQ-006）: PR の先端で dws の CI の `checks`（`test`・`shellcheck`・`markdownlint`）が success。PR を作った後に判定: `"$GC_CITY/assets/bin/net-retry" gh pr checks <PR> --repo P-manBrown/dev-workflow-shared`
- [ ] AC-5（REQ-007）: マージのコミットでの `Sync shared files` の走りの tascon-backend の行列のジョブが success。`gh pr view 861 --repo P-manBrown/tascon-backend --json body` の本文の末尾が REQ-001 の節で、`Source commit:` がマージ後の `main` のコミット。#861 の最新の `Check Related Documents` の結論が success（#861 の `checks` は含めない）。マージ後に判定
- [ ] AC-6（REQ-008）: PR は `main` 向けの 1 本で、タイトルが `fix: add the Related Documents section to the sync PR body`。本文は英語で template の 6 つの節（Summary・Changes・Testing・Related Issues・Related Documents・Notes）を持ち、Related Documents が `- ✅ Plan: docs/design/plans/active/sync-pr-related-documents.md` と `- Spec: docs/design/specs/sync-pr-related-documents/requirements.md`。Testing に AC-3 と AC-4 の結果がある。PR の本文が tascon-backend の `check-pr-body.sh` を error 無しで通る。PR を作った後に判定: `gh pr view <PR> --json title,baseRefName,body` と、その本文を `$X/chk/check-pr-body.sh --body-file` に渡す

### 要件との対応

| ID | Status | 満たす所 |
|---|---|---|
| REQ-001 | covered | 「変えるファイルと役目」の 5 行、Task 1（Step 4・5）、AC-1 |
| REQ-002 | covered | Task 1（Step 4 の置き場、Step 5 の `prefix same`）、AC-1 |
| REQ-003 | covered | Task 1（Step 6 の `--body-file pr-body.md` が 2）、AC-1 |
| REQ-004 | covered | 「変えるファイルと役目」、Non-Goals、Task 1（Step 6 の `git status`）、AC-2 |
| REQ-005 | covered | 「確かめに使う一時の置き場と台本」、Task 1（Step 1〜3・5）、ブランチの全体の確かめ、AC-3 |
| REQ-006 | covered | Task 1（Step 6）、ブランチの全体の確かめ、AC-4 |
| REQ-007 | covered | AC-5（マージ後に判定）、「publish の段へ」の Notes |
| REQ-008 | covered | 「publish の段へ」のブランチ・タイトル・本文、AC-2・AC-6 |

## Decision Log

- 2027-01-02（計画）: 節は本文の末尾（`## Hook registrations in .claude/settings.json` の節の後）に置いた。要件の REQ-002 と反例 A のとおり、既存の節と順を変えないため。`###` の見出しは前の `##` の節の中に入る形になるが、`check-pr-body.sh` は `### Related Documents` から次の見出しまでを節として読むので、末尾に置けば節は 2 行だけになる
- 2027-01-02（計画）: Plan 行・Spec 行に ✅ を付けず、節の中に説明の文を書かない。sync の PR はどの計画も終えず（反例 B）、節の中の Plan・Spec 以外の行は error になる（反例 C）ため
- 2027-01-02（計画）: 本文の生成の自動の試しは足さない（要件の OQ-1 の既定）。変更は `echo` の 5 行で、`sync.yml` の塊をそのまま取り出して走らせる手での確かめ（REQ-005）で足りるため。確かめの台本 `gen-body.sh` はリポジトリに入れず、正本をこの計画に載せた
- 2027-01-02（計画）: 実装の Task は 1 つにし、ブランチ・`docs` のコミット・push・PR は publish の段に任せた。City の決まり（publish の段がある flow では、実装はコミットだけ）と、build の文書は publish の段が PR に入れる決まりのため。要件の AC-2 のとおり、PR に入る文書は要件とこの計画の 2 つ（この build には設計の文書が無い）
- 2027-01-02（計画）: 確かめの置き場を rig の外の `/tmp/dws-sync-pr-related-documents/` に決めた。Task 1 と publish の段が別の session で同じ台本と入力を使えるようにするため
- 2027-01-02（計画）: 確かめに使う `check-pr-body.sh` は、その時点の tascon-backend の `main` から取る。計画を書いた時の blob は `07a4e91c…`。実装や publish の時に blob が変わっていたら、新しい台本で確かめて blob を記録する。#861 の中の `Check Related Documents` が使うのは、その時点の `main` の台本のため
- 2027-01-02（計画）: 計画を書くときに、session の scratchpad で、`origin/main`（`2fbf37a`）の `sync.yml` の塊を `gen-body.sh` と同じ方法で走らせ、`deleted:` の行あり・なしの 2 つの `sync-output.txt` で本文を作り、tascon-backend の `main` の `check-pr-body.sh`（blob `07a4e91c0c8a149c6b38cfb9813cf48ce274351e`）と dws の `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq` で確かめた。直す前は 2 つとも rc=1 と `error: no "### Related Documents" section; add it with a "- Plan: <path>" line and a "- Spec: <path>" line`、5 行を足した写しでは 2 つとも rc=0・出力 0 行だった。リポジトリのファイルは変えていない
- 2027-01-02（計画）: マージ後に #861 の確かめが走り直す筋を次のように読んだ。sync は `files/all/` だけを写すので、`sync.yml` の変更では tascon-backend の sync のブランチの tree は変わらず push は省かれうるが、本文は毎回書き直され、`Source commit:` が新しい SHA になるので `gh pr edit` が本文を変え、GitHub App のトークンでの編集は `edited` の出来事で `Check Related Documents` を走らせる。走り直さなかったときは AC-5 を満たさないとして記録し、原因を調べる
- 2027-01-02（計画）: この計画の code block の中の字下げは空白で書いた。計画は PR に入り、CI の markdownlint の MD010（hard tabs）が code block の中のタブも落とすため
- 2027-01-02（計画）: 計画を書くときに、`origin/main`（`2fbf37a`）を detach した一時の worktree に要件とこの計画を stage し、`check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` がどれも rc=0、markdownlint-cli2 が指摘 0 件であることを確かめた。この計画の `gen-body.sh` の正本を取り出して走らせ、Step 5 の `prefix same`、Step 6 の hunk（`@@ -152,0 +153,5 @@`）と `--body-file pr-body.md` の数 `2`、`bash sync/tests/run.sh` の rc=0 を確かめた。確かめの worktree は消した
