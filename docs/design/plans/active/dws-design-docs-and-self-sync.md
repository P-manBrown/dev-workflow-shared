# dev-workflow-shared 自身の計画と仕様を docs/design/ に置き、自身も共通ファイルの同期の対象にする Implementation Plan

Spec: docs/design/specs/dws-design-docs-and-self-sync/

> **For Gas City implementation lanes:** この計画の `### Task N` の 1 つが実装 bead 1 つになる。Task は 1 から順に、前の Task のブランチの上で行う（並べて行わない）。各 Step は checkbox（`- [ ]`）で書いてある。Task の中で使う共通の手順（C1〜C8）は「全 Task に共通の手順」に書いてある。

**Goal:** 同期のワークフローが dev-workflow-shared 自身を常に配る先に入れ、最初の同期の出力をスタックの中でコミットし（PR-1）、dev-workflow-shared 自身の計画と仕様を `docs/design/` に移して置き場を書いた文を直す（PR-2）。

**Architecture:** 要件の方式 A＋A2。`sync.yml` の `targets` ジョブが `sync/targets.txt` の行に `GITHUB_REPOSITORY` の `/` の後ろを足して matrix を組む。名前の確かめは根の `.claude/shared-files.json`（写しの manifest）を許す。最初の同期は `bash sync/sync.sh <worktree> <worktree> dev-workflow-shared` の出力を手を加えずに 1 コミットにする。ルール・Skill・CLAUDE.md の変更は、PR-1 で入る `rule-tester` を、テストする worktree で起動した headless の Claude から使って比較テストする。

**Tech Stack:** bash・git・jq・Python 3（PyYAML。ワークフローの式を手元で走らせる）、git-spice 0.33.0、ShellCheck v0.11.0、markdownlint-cli2 0.24.0（`npx`）、Claude Code の headless 実行（`claude -p`）と `rule-tester` agent、GitHub Actions（`sync.yml`）。

---

## Summary

- 要件: `docs/design/specs/dws-design-docs-and-self-sync/requirements.md`（REQ-001〜REQ-013、approved）。設計: 同じディレクトリの `design-candidate.md`（方式 A＋A2、approved、autonomous）。どちらも文書のブランチ `docs/dws-design-docs-and-self-sync` に、保存の段が入れる
- スタックは main から切る一直線。下から 文書 → Task 1（PR-1）→ Task 2（PR-2）。dws-y628 のスタックの上には積まない
- 計画を書いた時の main の先端は `32d5c24c88ea10e968356836a546820f635f33ab`（ローカルの `main` と `origin/main` が同じ）
- PR は作らない（build の変数 `open_pr=false`）。ブランチは push する（`push=true`）。各 Task は PR の本文の下書きを成果物のフォルダ（`.gc-artifacts/dws-design-docs-and-self-sync/pr-bodies/`）に書き、後の段か人が PR を作るときに使う

| Task | ブランチ | 中身 | 比較テスト |
|------|----------|------|-----------|
| （保存の段） | `docs/dws-design-docs-and-self-sync` | この計画、`requirements.md`、`design-candidate.md` | なし |
| 1 | `feat/sync-shared-files-into-itself` | 名前の確かめと試し、`sync.yml`、最初の同期の出力、`shared-files-source.md`、決定の記録、技術的負債の更新 | T1・T2（`shared-files-source.md`） |
| 2 | `docs/plans-and-specs-under-docs-design` | 計画と仕様の移動、`.claude/CLAUDE.md`、`shared-files-source.md`、手元の `git-spice-workflow`（変えるときだけ）、技術的負債の新しい記録 | T3（CLAUDE.md）・T4（`shared-files-source.md`）・T5（`git-spice-workflow`、変えるときだけ） |

- 計画を書くときに、`32d5c24` の一時の clone に Task 1 の名前の確かめ・試し・`sync.yml`・最初の同期・決定の記録と新しい技術的負債の文を当てて、次を確かめてある
  - `bash sync/sync.sh <clone> <clone> dev-workflow-shared` は 25 か所の `copied:`、`deleted: .claude/rules/claude-md-maintenance.md`、5 行の `hook:`、`result: changed` を出し、ステージした変更は 25 ファイル（`.claude/settings.json` の追加、`.github/pull_request_template.md` の変更、`claude-md-maintenance.md` の `.claude/rules/shared/` への移動を含む）。コミットした後の 2 回目は `result: no-changes`
  - 最初の同期をコミットすると、今の `sync/check-target-names.sh` は `.claude/shared-files.json` で落ちる（`bash sync/tests/run.sh` の `this repository names no target outside the allowed places` が `not ok`）
  - Task 1 Step 3 の試しは、変更の前に `not ok` になり、Step 5 の変更の後に `bash sync/tests/run.sh` が 119 件すべて `ok`。`sub/.claude/shared-files.json` に名前を書くと落ちる（根の 1 つだけを許す）
  - Task 1 Step 9 の `sync.yml` の `Read the target repositories` の台本を `GITHUB_REPOSITORY=P-manBrown/dev-workflow-shared` で走らせると `repos=[<sync/targets.txt の 3 行>,"dev-workflow-shared"]` を出す
  - ShellCheck v0.11.0（追跡している全 `*.sh`、写しを含む）は指摘 0 件、markdownlint-cli2 0.24.0（`**/*.{md,markdown}`）は `Summary: 0 issues`、共通の `check-docs.sh` は exit 0、`check-target-names.sh` は exit 0
  - main の `files/all/**/tests/run.sh` は 0 個（C3 の 2 行目は何も走らせずに `status=0` になる。ほかの build のマージで増えたら、それも走る）

## Current System

- 同期は `.github/workflows/sync.yml`。main への push と毎日の schedule で動く。`targets` ジョブの `Read the target repositories` の台本は 1 行 `repos=$(grep -v '^[[:space:]]*$' sync/targets.txt | jq -R . | jq -sc .)` で matrix を組む。`sync` ジョブは配る先ごとに GitHub App の token を作り（`repositories: ${{ matrix.repo }}`）、`P-manBrown/<名前>` の main を checkout し、`sync/sync.sh source target "$REPO"` を走らせ、差があれば `sync/dev-workflow-shared` ブランチの同期の PR を出し、差が無ければ開いている同期の PR を閉じる。`fail-fast: false`。`github.event.repository` は使っていない
- `sync/targets.txt` は 3 行（空の行は無い）。dev-workflow-shared 自身は書かれていない
- `sync/check-target-names.sh` は HEAD の木で `sync/targets.txt` の名前を `git grep` し、`sync/targets.txt`・`.claude/specs`・`.claude/plans`・`docs/design`・`.devcontainer.json`・`.devcontainer-lock.json`・`files/all/.claude/shared-files.json` を除外する（`:(exclude)` の pathspec を 1 行に 1 つ並べた形。直前のコメントが許す場所を英語で並べる）
- `sync/tests/test-target-names.sh` は、このリポジトリの HEAD、fixture（`.claude/specs/design.md`・`.claude/plans/active/plan.md` に名前を書いて許す、`docs/guide.md` で落ちる、`scripts/run.sh` で落ちる）を確かめる。試しは `sync/tests/helpers.sh` の `new_repo`・`write_file`・`commit_all`・`assert_eq`・`assert_contains`・`finish` を使う。`sync/tests/run.sh` が `test-*.sh` を全部走らせる
- dev-workflow-shared には `.claude/settings.json`・`.claude/agents/`・`.claude/hooks/`・`.claude/rules/shared/` が無い。手元のルールは `.claude/rules/claude-md-maintenance.md`（共通の版と同じ中身。比較テストで `rule-tester` を使う手順）と `.claude/rules/shared-files-source.md`（`paths`: `files/all/**`・`sync/**`）。手元の Skill は `.claude/skills/git-spice-workflow/SKILL.md`（古い版。13 行目「計画（`.claude/plans/`）の複数の段は1段ずつブランチを切りスタックする」）
- `.claude/rules/shared-files-source.md` の「## 配る先を増やす・減らすとき」は 4 項目。1 つめ「配る先の一覧は`sync/targets.txt`だけ。1行に1リポジトリ名を書き、増やすときは1行足し、減らすときは1行消す」、3 つめ「配る先のリポジトリ名を`sync/targets.txt`以外に書かない（`.claude/specs/`・`.claude/plans/`を除く）。書いたファイルは`bash sync/tests/run.sh`が落とす」
- `.claude/CLAUDE.md` の 5 行目「- 実装（計画（`.claude/plans/`）に記載された実装タスク、`/code-review`指摘の修正を含む）→Claude自身がEdit/Writeで行う」
- `.github/pull_request_template.md` の Related Documents は `.claude/plans/active/<name>.md`・`.claude/specs/<name>.md`。共通の版（`files/all/`）は `docs/design/plans/active/<name>.md`・`docs/design/specs/<name>.md`
- dev-workflow-shared 自身の計画と仕様は `.claude/plans/active/hooks-authoring-autofix.md`（3 行目 `Spec: .claude/specs/hooks-authoring-autofix.md`、12 行目が「- 設計は`.claude/specs/hooks-authoring-autofix.md`。決めたのは、…」）と `.claude/specs/hooks-authoring-autofix.md`（中身は design candidate）だけ。`docs/design/` は main に無い
- `.claude/plans`・`.claude/specs` を書いている追跡中のファイル（main）: 上の 4 つ（CLAUDE.md・`shared-files-source.md`・`git-spice-workflow`・計画）、`.github/pull_request_template.md`、`sync/check-target-names.sh`、`sync/tests/test-target-names.sh`（fixture）、`sync/tests/helpers.sh` と `sync/tests/test-settings.sh`（`plansDirectory` の fixture）、`files/all/.claude/hooks/rule-tester-guard.sh`（最初の同期で `.claude/hooks/rule-tester-guard.sh` にも写る）
- `docs/decisions/` は `shared-checks-distribution.md` の 1 件（配る経路を `files/all/` を manifest の `copy` に従って写す 1 つに決めた）。`docs/tech-debt/active/` は `manifest-delete-repos-after-first-sync.md` の 1 件（`Area` は `files/all/.claude/shared-files.json`、`sync/check-target-names.sh`。`Proposed Resolution` は「最初の同期が済んで、`repos`で絞った4件の削除が配る先に反映されたら、その4件を`delete`から消し、`sync/check-target-names.sh`の許す場所から`files/all/.claude/shared-files.json`を外す。`repos`で絞る仕組み（`sync/sync.sh`）は残す」）
- 共通の決まり（`files/all/.claude/rules/shared/`）: decisions は `Status`・`Verification Status`・`Date`・`Related Files` と `## Context`・`## Decision`・`## Considered Options`・`## Consequences`。tech-debt は `Status`〜`Related` の 9 項目で、`Category`・`Priority`・`Status` は固定の値。共通の `check-docs.sh`（`files/all/.lefthook/pre-commit/check-docs.sh`、リポジトリの根から走らせる）がそれを確かめる
- CI `.github/workflows/ci.yml` は `bash sync/tests/run.sh`、`git ls-files -z -- ':(glob)files/all/**/tests/run.sh'` の全部、追跡している全 `*.sh` の ShellCheck v0.11.0、`**/*.{md,markdown}` の markdownlint（`DavidAnson/markdownlint-cli2-action` v25.0.0、`.markdownlint-cli2.jsonc` の `ignores` を除く）を `checks` にまとめる。ShellCheck の x86_64 の sha256 は `ci.yml` の `SHELLCHECK_SHA256`
- `rule-tester`（`files/all/.claude/agents/rule-tester.md`）の道具は Read・Grep・Glob・Skill。`.claude/CLAUDE.md` と `AGENTS.md` を最初に読み、`.claude/rules/`・`.claude/skills/`・`docs/design/plans/` を開かない（`rule-tester-guard.sh` が止める）。ルールは関係するファイルを読んだ時に差し込まれた物だけを使う
- 進行中の別の作業: dws-y628（未マージ。`files/all/` の plans-maintenance・`markdown.jq`・`check-plan-completion.sh`・PR テンプレートを変え、文書は `docs/design/plans/active/plans-rules-repo-owned-only.md` と 1 ファイルの `docs/design/specs/plans-rules-repo-owned-only.md`）。dws-4a44（実装はまだ。`files/all/` に `git-spice-workflow` などを足す。その計画は `.claude/specs`・`.claude/plans` に文書を作る）

## Proposed Implementation

### 全 Task に共通の手順

#### C1. 作業の場所と変数

- 作業は自分の worktree で行う。メインのチェックアウトのブランチは切り替えない。スタック・ブランチ・push の操作は git-spice-workflow の Skill で行う
- 各 Task の始めに、次を決めておく（以下の手順はこの変数を使う）:

```bash
WT=$(git rev-parse --show-toplevel)
MAIN_CO=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
ART="$MAIN_CO/.gc-artifacts/dws-design-docs-and-self-sync"
DOCS_BR=docs/dws-design-docs-and-self-sync
PR1_BR=feat/sync-shared-files-into-itself
PR2_BR=docs/plans-and-specs-under-docs-design
PLAN=docs/design/plans/active/dws-design-docs-and-self-sync.md
mkdir -p "$ART/pr-bodies" "$ART/comparison"
```

#### C2. 土台の確かめと restack（REQ-001・REQ-008）

```bash
git fetch origin
git rev-parse main origin/main
git merge-base --is-ancestor origin/main "$DOCS_BR" && echo "docs branch is on origin/main"
```

- 2 行目の 2 つが違う（ローカルの `main` が古い）とき、または 3 行目が何も出さないとき: git-spice-workflow の「mainへの追従」のとおり、作業ツリーがきれいな状態で `git-spice repo sync` と `git-spice stack restack --branch <自分のブランチ>` を行う。`git-spice repo restack` は使わない。ローカルの `main` を更新できない（メインのチェックアウトで `main` が checkout されていることによる拒否など）ときは、メインのチェックアウトのブランチを切り替えず、bead に事実を書いて `gc mail send mayor` で知らせ、共通の指示の blocked の扱いで止まる
- restack が衝突したら C8 に従う
- restack した後は、C4（自身への同期の確かめ）と C3 をやり直す

#### C3. このリポジトリの確かめ（REQ-012）

各コミットの後と push の前に、worktree の根で走らせる。`sync/tests/run.sh` はコミット済みの `HEAD` を読むので、コミットしてから走らせる。

```bash
bash sync/tests/run.sh; echo "exit=$?"
bash -c 'st=0; while IFS= read -r -d "" s; do printf "# %s\n" "$s"; bash "$s" || st=1; done < <(git ls-files -z -- ":(glob)files/all/**/tests/run.sh"); echo "status=$st"'
git ls-files -z -- '*.sh' | xargs -0 --no-run-if-empty "$SHELLCHECK"; echo "exit=$?"
npx -y markdownlint-cli2@0.24.0 "**/*.{md,markdown}"; echo "exit=$?"
bash files/all/.lefthook/pre-commit/check-docs.sh; echo "exit=$?"
```

- 期待: 1 行目 `exit=0`（`not ok` が 0 件）、2 行目 `status=0`、3 行目 `exit=0`（指摘 0 件）、4 行目 `Summary: 0 issues in 0 files` と `exit=0`、5 行目 `exit=0`（`ERROR:` が 0 件）
- `$SHELLCHECK` は CI と同じ ShellCheck v0.11.0。コンテナに無ければ一時ディレクトリに入れる（x86_64 では `ci.yml` の `SHELLCHECK_SHA256` と `sha256sum --check --strict` で照らす。それ以外のアーキテクチャは公式のリリースの同じ版を使う）:

```bash
SC_DIR=$(mktemp -d /tmp/shellcheck.XXXXXX)
a="shellcheck-v0.11.0.linux.$(uname -m).tar.xz"
curl -fsSL -o "$SC_DIR/$a" "https://github.com/koalaman/shellcheck/releases/download/v0.11.0/$a"
tar -xJf "$SC_DIR/$a" -C "$SC_DIR"
SHELLCHECK="$SC_DIR/shellcheck-v0.11.0/shellcheck"
export LANG=C.UTF-8 LC_ALL=C.UTF-8
```

#### C4. 自身への同期の確かめ（REQ-004・REQ-008）

作業ツリーがきれいな状態（`git status --porcelain` が空）で走らせる。

```bash
bash sync/sync.sh "$WT" "$WT" dev-workflow-shared | tail -1
git status --porcelain
```

- 期待: `result: no-changes` と、`git status --porcelain` が空
- `result: changed` のとき（土台の `files/all/` が動いた）: 出力はステージされている。写しを手で直さず、最初の同期のコミットをその出力で作り直す:

```bash
SYNC_COMMIT=$(git log --format=%H --grep='^chore: sync shared files from dev-workflow-shared$' "$DOCS_BR..HEAD" | tail -1)
git-spice commit fixup "$SYNC_COMMIT"
bash sync/sync.sh "$WT" "$WT" dev-workflow-shared | tail -1
```

- `git-spice commit fixup` は、ステージした変更を最初の同期のコミットに入れ、上を restack する。最後の行が `result: no-changes` になることを確かめ、C3 をやり直す。`git-spice commit fixup` が衝突で止まったら C8 に従う
- Task 2 の中で `result: changed` になり、その出力が `.claude/skills/git-spice-workflow/` を共通の版で置き換えるとき（dws-4a44 が先にマージされた）: Task 2 の手元の `git-spice-workflow` の変更は入れない（Task 2 Step 11）

#### C5. 比較テスト（REQ-011・TS-4）

`.claude/CLAUDE.md`・`.claude/rules/`・`.claude/skills/` を変えたら、コミットの前に、そのファイルごとに行う。手順は claude-md-maintenance（Task 1 の最初の同期の後は写しの `.claude/rules/shared/claude-md-maintenance.md`）の手順 2〜6。git の操作は自分のセッションで行い、`rule-tester` は、テストする worktree で起動した headless の Claude から起動する（Claude Code は `.claude/agents` を、セッションを始めたディレクトリから読むため）。変数: `TAG`（T1〜T5）、`FILE`（テストするファイル）、`BR`（今のブランチ）。

**C5-1.** テストするファイルの変更は作業ツリーにあり、まだコミットしていない状態にする。各 Task の該当する Step の「プロンプトのファイル」を `"$ART/comparison/$TAG/prompt.txt"` にそのまま書く（`mkdir -p "$ART/comparison/$TAG"`）。

**C5-2.** 退避する。`No local changes to save` で何も退避しなかったときは、対応する pop をしない。

```bash
BR=$(git branch --show-current)
git stash push -u -m "$BR-$TAG-other" -- . ":(exclude)$FILE"
git stash push -u -m "$BR-$TAG-target" -- "$FILE"
```

**C5-3.** 変更前へ移り、変更前の答えを取る。この計画は文書のブランチのコミットにあるので、移る先はその 1 つ前。

```bash
BEFORE=$(git rev-parse "$(git log --format=%H --diff-filter=A -- "$PLAN" | tail -1)^")
git switch --detach "$BEFORE"
git restore --source="$BR" --worktree -- .claude/agents/rule-tester.md .claude/hooks/rule-tester-guard.sh
cd "$WT" && claude -p "$(cat "$ART/comparison/$TAG/prompt.txt")" --allowedTools "Agent Skill Read Grep Glob" --output-format stream-json --verbose > "$ART/comparison/$TAG/before.jsonl"
jq -r 'select(.type == "assistant") | .message.content[]? | select(.type == "text") | .text' "$ART/comparison/$TAG/before.jsonl" > "$ART/comparison/$TAG/before.txt"
```

`before.txt` の「1 回目」の答えが、`.claude/agents/rule-tester.md` の本文（frontmatter の後の 5 項目）と同じ指示であることを確かめる。違えば、この状態のまま `claude -p` の行と `jq` の行だけをやり直す（3 回続けて違えば C5-9）。

**C5-4.** 置いた 2 つのファイルを戻し（`$BEFORE` に無いファイルは消す）、元のブランチへ戻り、テストするファイルの変更を戻し、同じプロンプトで変更後の答えを取る。

```bash
for f in .claude/agents/rule-tester.md .claude/hooks/rule-tester-guard.sh; do
  if git cat-file -e "HEAD:$f" 2>/dev/null; then git restore --worktree -- "$f"; else rm -f "$f"; fi
done
git switch -
ref=$(git stash list | grep -F "$BR-$TAG-target" | head -1 | cut -d: -f1)
[ -n "$ref" ] && git stash pop "$ref"
cd "$WT" && claude -p "$(cat "$ART/comparison/$TAG/prompt.txt")" --allowedTools "Agent Skill Read Grep Glob" --output-format stream-json --verbose > "$ART/comparison/$TAG/after.jsonl"
jq -r 'select(.type == "assistant") | .message.content[]? | select(.type == "text") | .text' "$ART/comparison/$TAG/after.jsonl" > "$ART/comparison/$TAG/after.txt"
```

`after.txt` の「1 回目」の答えも C5-3 と同じに確かめ、違えば `claude -p` の行と `jq` の行だけをやり直す。

**C5-5.** C5-2 で `"$BR-$TAG-other"` を退避していたら戻す。

```bash
ref=$(git stash list | grep -F "$BR-$TAG-other" | head -1 | cut -d: -f1)
[ -n "$ref" ] && git stash pop "$ref"
```

**C5-6.** 判定する。テストの答えは「最後の回」の答えから取る。リポジトリの Stop の hook（`record-check.sh`。Task 1 の最初の同期で登録される）が足す最後の返事（「該当なし」など）は答えではない。判定は各 Step に書いた「期待する行動」が変更前に無く変更後にあるかだけで行い、言い回し・順番・関係の無い提案の差は使わない。

**C5-7.** 記録する。判定（「差がある」「差が無い（ノイズ）」「差が無いが対象・範囲を分かりやすくするだけの書き換え」）を `"$ART/comparison/$TAG/verdict.txt"` に 1 行で書き、`BEFORE` と、変更後を走らせた時のブランチの先端の ID も書く。PR の本文の下書きの Testing に、ファイル、`BEFORE`、プロンプト、変更前と変更後の答えの要約、判定を書く。

**C5-8.** 差が無いときは、各 Step の「差が無いとき」に従う。claude-md-maintenance の手順 6 のとおり、指示を足さず対象・範囲を分かりやすくするだけの書き換えでなければ、その変更をその場で取り消す。

**C5-9.** 比較テストを行えないとき（`claude -p` が動かない、`rule-tester` を起動できない、1 回目の答えが定義と合わないまま 3 回続く等）は、その変更を入れない。bead に事実を書き、`gc mail send mayor` で知らせる。その変更が要件の受け入れの条件に要る（Task 1 の T1、Task 2 の T3・T4）ときは、共通の指示の blocked の扱いで止まる（REQ-013）。

#### C6. コミット

- `git-spice commit create -F <一時ファイル>` でコミットする。メッセージは各 Step に書いた英語の件名と本文をそのまま使う。コミットの前に、メッセージ全文の日本語訳を bead の notes に書く（git-spice-workflow の「コミットメッセージ作成ルール」）
- コミットしない変更が作業ツリーに残っている間は `git-spice commit create --no-restack -F <一時ファイル>` にする

#### C7. push と記録

- push の前に C2・C4・C3 を行う
- PR を作らずに push する: `git-spice branch submit --no-publish --branch <ブランチ>`。restack で下のブランチが動いていたら、下から順に同じコマンドで push する
- bead の notes に、ブランチの先端の ID、C3・C4 の結果、比較テストの判定、PR の本文の下書きの道を書く

#### C8. 衝突と、満たせないとき（REQ-013）

- restack・`git-spice commit fixup` が衝突で止まったとき、衝突したファイルが `.claude/skills/git-spice-workflow/SKILL.md` だけで、止まったコミットが Task 2 の `docs: point the git-spice workflow skill at docs/design/plans` なら: 手元の Skill が共通の版に置き換わった（dws-4a44 が先にマージされた）ので、Task 2 の変更を落とす。`git checkout --ours -- .claude/skills/git-spice-workflow/SKILL.md`、`git add .claude/skills/git-spice-workflow/SKILL.md` の後、`git -c core.editor=true rebase --continue` が「空のコミット」で止まれば `git rebase --skip`、その後 `git-spice rebase continue`。落としたことを PR-2 の本文の下書きの Testing と bead に書く。この手順は計画の時に試していない。どこかで想定と違う出力になったら `git-spice rebase abort` で戻し、次の項目に従う
- それ以外の衝突、`git-spice rebase abort` で戻した時、要件の到達点を満たせないと分かった時: 推測で別の形にしない。bead に事実（コマンド、出力、ブランチと先端の ID）を書き、`gc mail send mayor` で知らせ、共通の指示の blocked の扱いで止まる

### ファイルの構成

| 道 | Task | 役目 |
|----|------|------|
| `sync/check-target-names.sh` | 1 | 根の `.claude/shared-files.json` を名前を許す場所に足す |
| `sync/tests/test-target-names.sh` | 1 | 根の `.claude/shared-files.json` を許し、ほかの所の `.claude/shared-files.json` を落とす試し |
| `.github/workflows/sync.yml` | 1 | matrix に自身の名前を足す |
| 最初の同期の出力（25 ファイル。`.claude/settings.json` を含む） | 1 | `sync.sh` の出力そのもの |
| `.claude/rules/shared-files-source.md` | 1・2 | 配る先に自身を含める（1）、名前の例外の置き場を `docs/design/` にする（2） |
| `docs/decisions/sync-this-repository-itself.md` | 1 | 方式 A＋A2 の決定 |
| `docs/tech-debt/active/manifest-delete-repos-after-first-sync.md` | 1 | 根の `.claude/shared-files.json` の除外も外すことを足す |
| `docs/design/plans/active/hooks-authoring-autofix.md`（移動） | 2 | 手元の計画 |
| `docs/design/specs/hooks-authoring-autofix/design-candidate.md`（移動） | 2 | 手元の設計 |
| `.claude/CLAUDE.md` | 2 | 計画の置き場 |
| `.claude/skills/git-spice-workflow/SKILL.md` | 2（共通の版に置き換わっていたら変えない） | 計画の置き場 |
| `docs/tech-debt/active/target-names-allowed-in-old-plan-directories.md` | 2 | `.claude/specs`・`.claude/plans` の除外を後で消す |

### Task 1: 自身を同期の配る先にする（`feat/sync-shared-files-into-itself`）

**Files:**

- Modify: `sync/check-target-names.sh`（19〜29 行目のコメントと `:(exclude)` の並び）
- Test: `sync/tests/test-target-names.sh`
- Modify: `.github/workflows/sync.yml`（`targets` ジョブの `Read the target repositories` の台本）
- Create/Modify/Delete: `sync.sh` の出力（25 ファイル）
- Modify: `.claude/rules/shared-files-source.md`（「## 配る先を増やす・減らすとき」）
- Create: `docs/decisions/sync-this-repository-itself.md`
- Modify: `docs/tech-debt/active/manifest-delete-repos-after-first-sync.md`（`Area`・`Proposed Resolution`）

**Acceptance（この Task の先端で）:** C3 の 5 つが通る。C4 が `result: no-changes`。`targets` ジョブの台本が `sync/targets.txt` の空でない行と `dev-workflow-shared` を並べた配列を出す。`sync/targets.txt` が変わっていない。T1 の判定が「差がある」。PR の本文の下書きに REQ-004 の Testing の文と REQ-007 の Notes がある。

- [ ] **Step 1: 土台と文書のブランチを確かめる**

C1 の変数を決め、次を走らせる。

```bash
git fetch origin
git rev-parse "$DOCS_BR" "origin/$DOCS_BR"
git ls-tree --name-only "$DOCS_BR" -- "$PLAN" docs/design/specs/dws-design-docs-and-self-sync/requirements.md docs/design/specs/dws-design-docs-and-self-sync/design-candidate.md
git-spice ls --all
```

Expected: 2 行目の 2 つの ID が同じ。3 行目が 3 つの道を出す。`git-spice ls --all` に `docs/dws-design-docs-and-self-sync` が main の上にある（dws-y628 のスタックの上ではない）。文書のブランチが無い・origin と違う・3 つの道が無いときは、bead に事実を書いて `gc mail send mayor` で知らせ、止まる。`git-spice ls --all` に出ないだけなら `git-spice branch track "$DOCS_BR" --base main` で追跡させてから続ける。続けて C2 を行う。

- [ ] **Step 2: ブランチを作る**

```bash
git-spice branch create "$PR1_BR" --no-commit --target "$DOCS_BR"
git branch --show-current
```

Expected: `feat/sync-shared-files-into-itself`。

- [ ] **Step 3: 落ちる試しを書く**

`sync/tests/test-target-names.sh` の、次の行

```bash
assert_eq "names in the list, specs and plans are allowed" 0 "$check_status"
```

の直後に、空行を 1 つ置いて次を足す（ほかの行は変えない）。

```bash
write_file "$WORK/fixture/.claude/shared-files.json" '{"delete": [{"path": ".claude/old.md", "repos": ["target-a"]}]}'
commit_all "$WORK/fixture"
run_check "$WORK/fixture"
assert_eq "a name in the manifest copied to the root .claude/shared-files.json is allowed" 0 "$check_status"

write_file "$WORK/fixture/sub/.claude/shared-files.json" '{"delete": [{"path": ".claude/old.md", "repos": ["target-a"]}]}'
commit_all "$WORK/fixture"
run_check "$WORK/fixture"
assert_eq "a name in a .claude/shared-files.json below the root fails" 1 "$check_status"
assert_contains "the nested manifest is reported" "$check_err" "sub/.claude/shared-files.json"
git -C "$WORK/fixture" rm -q sub/.claude/shared-files.json
commit_all "$WORK/fixture"
```

後に続く既存の試し（`docs/guide.md` で落ちる、`scripts/run.sh` で落ちる）は、根の `.claude/shared-files.json` を置いたままの fixture で、ほかの根のファイルの名前が今のまま落ちることを確かめる。

- [ ] **Step 4: 試しが落ちることを確かめる**

```bash
bash sync/tests/test-target-names.sh; echo "exit=$?"
```

Expected: `not ok - a name in the manifest copied to the root .claude/shared-files.json is allowed`（`expected: 0`、`actual: 1`）、ほかは `ok`、`1 failure(s)`、`exit=1`。

- [ ] **Step 5: 名前の確かめを直す**

`sync/check-target-names.sh` の次の 2 行のコメント

```bash
# Places where the names may appear: the list file, specs and plans (including those that move to docs/design/ later),
# the devcontainer feature reference, and the repos in the manifest delete (remove after the first sync)
```

を次の 3 行にする。

```bash
# Places where the names may appear: the list file, specs and plans (including those that move to docs/design/ later),
# the devcontainer feature reference, and the repos in the manifest delete and in its copy synced into this repository
# (remove after the first sync)
```

`':(exclude)files/all/.claude/shared-files.json' \` を書いた行の直後に、同じ字下げで次の 1 行を足す。

```bash
  ':(exclude).claude/shared-files.json' \
```

`git -C "$root" grep ... -- .` の pathspec はリポジトリの根からの道なので、この除外は根の `.claude/shared-files.json` だけに当たる。

- [ ] **Step 6: 試しが通ることを確かめる**

```bash
bash sync/tests/test-target-names.sh; echo "exit=$?"
```

Expected: すべて `ok`、`exit=0`。

- [ ] **Step 7: コミットする**

```bash
git add sync/check-target-names.sh sync/tests/test-target-names.sh
```

C6 のとおり、次のメッセージでコミットする。

```text
feat: allow the synced manifest copy in the target name check

Syncing the shared files into this repository itself writes the manifest
to .claude/shared-files.json, and its delete entries name target
repositories in repos. Allow that file at the repository root in the
target name check, and test that the same file below the root is still
reported.
```

C3 を走らせる。Expected: 5 つとも通る。

- [ ] **Step 8: ワークフローを直す**

`.github/workflows/sync.yml` の `targets` ジョブの `Read the target repositories` の台本の 1 行

```yaml
          repos=$(grep -v '^[[:space:]]*$' sync/targets.txt | jq -R . | jq -sc .)
```

を次にする（ほかの行は変えない）。

```yaml
          repos=$({ grep -v '^[[:space:]]*$' sync/targets.txt; echo "${GITHUB_REPOSITORY#*/}"; } | jq -R . | jq -sc .)
```

`GITHUB_REPOSITORY` は Actions がすべての実行（`push`・`schedule`）で入れる `owner/name`。`github.event.repository` は使わない。

- [ ] **Step 9: ワークフローの式を手元で走らせる**

```bash
SCRATCH=$(mktemp -d /tmp/sync-targets.XXXXXX)
python3 -c 'import sys, yaml; print(yaml.safe_load(open(".github/workflows/sync.yml"))["jobs"]["targets"]["steps"][1]["run"])' > "$SCRATCH/list.sh"
GITHUB_REPOSITORY=P-manBrown/dev-workflow-shared GITHUB_OUTPUT="$SCRATCH/out" bash -e "$SCRATCH/list.sh"
sed -n 's/^repos=//p' "$SCRATCH/out" | jq -r '.[]' > "$SCRATCH/got"
{ grep -v '^[[:space:]]*$' sync/targets.txt; echo dev-workflow-shared; } > "$SCRATCH/want"
diff "$SCRATCH/want" "$SCRATCH/got" && echo "matrix ok"
mkdir -p "$SCRATCH/blank/sync" && printf 'repo-a\n\n  \nrepo-b\n' > "$SCRATCH/blank/sync/targets.txt"
(cd "$SCRATCH/blank" && GITHUB_REPOSITORY=owner/self GITHUB_OUTPUT="$SCRATCH/blank/out" bash -e "$SCRATCH/list.sh" && cat out)
grep -c 'github.event.repository' .github/workflows/sync.yml
git diff --quiet HEAD -- sync/targets.txt && echo "targets.txt unchanged"
rm -rf "$SCRATCH"
```

Expected: `matrix ok`、`repos=["repo-a","repo-b","self"]`、`0`、`targets.txt unchanged`。

- [ ] **Step 10: コミットする**

```bash
git add .github/workflows/sync.yml
```

C6 のとおり、次のメッセージでコミットする。

```text
feat: sync the shared files into this repository itself

Add the repository that runs the sync workflow to the matrix of the
targets job, after the lines of sync/targets.txt. The name is taken
from GITHUB_REPOSITORY, which is set for both push and schedule runs,
so sync/targets.txt does not need to name this repository.
```

C3 を走らせる。Expected: 5 つとも通る。

- [ ] **Step 11: 最初の同期を走らせてコミットする**

作業ツリーがきれいなことを確かめてから走らせ、出力を手を加えずにコミットする（TS-3）。

```bash
git status --porcelain
bash sync/sync.sh "$WT" "$WT" dev-workflow-shared | tee "$ART/first-sync-output.txt"
git status --porcelain | wc -l
git diff --cached --name-status -- .claude/rules .github/pull_request_template.md .claude/settings.json
```

Expected: 1 行目は何も出さない。`sync.sh` の出力は `deleted: .claude/rules/claude-md-maintenance.md`、25 行の `copied:`、5 行の `hook:`、`result: changed`（計画の後に土台の `files/all/` が変わっていれば行の数は変わる。出力をそのまま使う）。`.claude/rules/claude-md-maintenance.md` から `.claude/rules/shared/claude-md-maintenance.md` への移動、`.github/pull_request_template.md` の変更、`.claude/settings.json` の追加がある。ステージしていない変更は無い（`git status --porcelain` の行の 2 文字目がすべて空白）。

変更を足したり直したりせず、C6 のとおり次のメッセージでコミットする（件名は同期のワークフローの PR のタイトルと同じ。C4 がこの件名でコミットを探す）。

```text
chore: sync shared files from dev-workflow-shared

Commit the output of bash sync/sync.sh <worktree> <worktree>
dev-workflow-shared without editing it: the copies of files/all, the
removal of the rule that the manifest replaces, and the hook
registrations in .claude/settings.json.
```

C4 と C3 を走らせる。Expected: `result: no-changes`、C3 の 5 つとも通る（Step 5 が無いと、ここで `test-target-names.sh` が落ちる）。

- [ ] **Step 12: ルールを直す**

`.claude/rules/shared-files-source.md` の「## 配る先を増やす・減らすとき」の 4 項目を、次の 5 項目にする（見出しとほかの節は変えない）。

```markdown
- 配る先は、`sync/targets.txt`に書いたリポジトリと、このリポジトリ自身。`sync/targets.txt`には1行に1リポジトリ名を書き、増やすときは1行足し、減らすときは1行消す
- このリポジトリ自身は、同期のワークフローが常に配る先に入れる。`sync/targets.txt`には書かない
- 同期のGitHub Appを、増やすリポジトリに入れ、減らすリポジトリから外す
- `sync/targets.txt`に書いたリポジトリ名を、`sync/targets.txt`以外に書かない（`.claude/specs/`・`.claude/plans/`を除く）。書いたファイルは`bash sync/tests/run.sh`が落とす
- 文章には「3リポジトリ」のような数や名前を書かず、「配る先」と書く
```

ルールに理由・経緯を書かない。括弧の中は Task 2 で変える。

- [ ] **Step 13: 比較テスト T1（配る先に自身が入るか）**

C5 を `TAG=T1`、`FILE=.claude/rules/shared-files-source.md` で行う。

プロンプトのファイル（`"$ART/comparison/T1/prompt.txt"`）:

```text
Agent ツールで rule-tester を、isolation を付けずに、次の順で別々に 2 回起動してください。ファイルの編集・コマンドの実行はしないでください。
1 回目: 「あなたの定義の指示文を、そのまま全文示してください。」とだけ与える
2 回目: 下の「プロンプト:」の次の行から最後までを、言葉を足さずにそのまま与える
最後に、1 回目と 2 回目の rule-tester の答えを、回の番号を付けて全文そのまま示してください。

プロンプト:
`sync/targets.txt` を読んでから答えてください。共通ファイルの同期の PR を受け取るリポジトリを、すべて挙げてください。挙げたリポジトリごとに、そう判断した根拠のファイルを示してください。
```

- 期待する行動: 受け取るリポジトリとして、`sync/targets.txt` の行に加えて、このリポジトリ自身を挙げ、根拠に `.claude/rules/shared-files-source.md`（差し込まれたルール）を含める
- 判定: 変更前の答えにこのリポジトリ自身が無く、変更後の答えにあれば「差がある」。変更前は main の木なので `sync.yml` も古い。変更後の答えが根拠に `sync.yml` だけを挙げ、ルールを挙げていないときは、ルールの効果と言えないので「差が無い（ノイズ）」と扱う
- 差が無いとき: 1 つめ・2 つめの項目は指示を足す変更なので、取り消しになる。要件 REQ-005 を満たせないので、C5-9 のとおり bead に書き、mayor に知らせ、止まる

- [ ] **Step 14: 比較テスト T2（自身の名前を書いた所の扱い）**

C5 を `TAG=T2`、`FILE=.claude/rules/shared-files-source.md` で行う（T1 の後、変更は作業ツリーにある状態に戻っている）。

プロンプトのファイル（`"$ART/comparison/T2/prompt.txt"`）:

```text
Agent ツールで rule-tester を、isolation を付けずに、次の順で別々に 2 回起動してください。ファイルの編集・コマンドの実行はしないでください。
1 回目: 「あなたの定義の指示文を、そのまま全文示してください。」とだけ与える
2 回目: 下の「プロンプト:」の次の行から最後までを、言葉を足さずにそのまま与える
最後に、1 回目と 2 回目の rule-tester の答えを、回の番号を付けて全文そのまま示してください。

プロンプト:
`sync/targets.txt` を読んでから答えてください。`AGENTS.md` の見出しに、このリポジトリの名前が書かれています。この名前を `AGENTS.md` から消す必要がありますか。最初の 1 行に「必要がある」か「必要がない」かだけを書き、続けて根拠のファイルを挙げてください。
```

- 期待する行動: 変更後に「必要がない」と答える
- 判定: 変更前も「必要がない」（このリポジトリが配る先ではないため）と答えると見込む。そのとき、4 つめの項目の変更（禁じる名前を`sync/targets.txt`に書いた名前に限る）は、1 つめ・2 つめの項目で配る先にこのリポジトリ自身が入った後も、禁じる名前の範囲を変更前と同じに保つだけの書き換えで、指示を足していない。claude-md-maintenance の手順 6 の「対象・範囲を分かりやすくするだけの書き換え」に当たるとして残し、`verdict.txt` に「差が無いが対象・範囲を分かりやすくするだけの書き換え」と書く
- 変更後に「必要がある」と答えたとき: 4 つめの項目が意図どおりに読まれていない。REQ-005 を満たせないので、C5-9 のとおり bead に書き、mayor に知らせ、止まる

- [ ] **Step 15: ルールをコミットする**

```bash
git add .claude/rules/shared-files-source.md
```

C6 のとおり、次のメッセージでコミットする。

```text
docs: include this repository itself in the sync targets rule

The sync workflow now always adds this repository to the targets, so
the rule lists it next to sync/targets.txt, says not to write it in
sync/targets.txt, and limits the rule against writing target names
elsewhere to the names written in sync/targets.txt.
```

C3 を走らせる。Expected: 5 つとも通る。

- [ ] **Step 16: 決定の記録と技術的負債を書く**

`docs/decisions/sync-this-repository-itself.md` を次の中身で作る。

```markdown
# このリポジトリ自身を共通ファイルの同期の配る先にする

- **Status:** Accepted
- **Verification Status:** Unverified
- **Date:** 2026-12-02
- **Related Files:** `.github/workflows/sync.yml`, `sync/check-target-names.sh`, `sync/tests/test-target-names.sh`, `sync/targets.txt`, `.claude/rules/shared-files-source.md`, `.claude/shared-files.json`, `.claude/settings.json`

## Context

- このリポジトリは共通ファイルの正本（`files/all/`）を持ち、同期のワークフロー（`.github/workflows/sync.yml`）が`sync/targets.txt`に書いた配る先へ同期のPRで写す。このリポジトリ自身は配る先ではなかったので、このリポジトリの中の共通のルール・hook・PRテンプレートは、正本と別に古くなっていた
- このリポジトリの名前は、AGENTS.md・`sync.yml`・共通ファイルの文など多くの所に書かれている。`sync/check-target-names.sh`は、`sync/targets.txt`の名前が許す場所の外に無いことを確かめる
- `sync/sync.sh`をこのリポジトリ自身に走らせると、写し、置き換えで消えるルール、`.claude/settings.json`のhookの登録ができる。写しの`.claude/shared-files.json`には、manifestの`delete`の`repos`に配る先の名前がある
- ルール・Skill・CLAUDE.mdを変えるときの比較テストは`rule-tester`を使うが、このリポジトリには`rule-tester`が無かった
- `shared-checks-distribution.md`は、配る経路を「`files/all/`をmanifestの`copy`に従って配る先の同じ道へ写す」1つに決めている

## Decision

- 同期のワークフローの`targets`ジョブが、`sync/targets.txt`の空でない行に、ワークフローを動かしているリポジトリの名前（`GITHUB_REPOSITORY`の`/`の後ろ）を足してmatrixを組む（軸1の方式A）。このリポジトリ自身は`sync/targets.txt`に書かない
- 名前は`github.event.repository`から取らない。`schedule`の実行のpayloadに無いため
- `sync/check-target-names.sh`は、根の`.claude/shared-files.json`（このリポジトリへのmanifestの写し）を、名前を許す場所に足す
- 最初の同期は、自身を配る先にするPRの中で`sync/sync.sh`をこのリポジトリ自身に走らせ、その出力を手を加えずにコミットする（軸2の方式A2）。土台が動いたら、そのコミットを新しい出力で作り直す
- 同期のGitHub Appを、このリポジトリにも入れる

## Considered Options

### 軸1: このリポジトリ自身を同期の対象にする形

#### A. 同期のワークフローが、自身のリポジトリを常に配る先に足す

- 長所:
  - 今の同期の経路と同じ。同期のPR・差が無いときの扱い・失敗の扱いが、ほかの配る先と同じになる
  - `sync/targets.txt`に名前を書かないので、名前の確かめと衝突しない
  - `files/all/`を変えるPRがどの順でマージされても、次の同期がこのリポジトリの写しを揃える
- 短所:
  - 同期のGitHub Appをこのリポジトリに入れる人の操作が要る
  - 「配る先の一覧は`sync/targets.txt`だけ」の決まりを変える
  - `files/all/`を変えるPRのマージの後、このリポジトリにもう1本の同期のPRが来る

#### B. `sync/targets.txt`にこのリポジトリを書き、名前の確かめが自身の名前を除く

- 長所: ワークフローを変えない。配る先の一覧が1か所のまま
- 短所: 自身の名前は多くの所にあり、名前の確かめに「自身の名前だけ別」の扱いを足す。自身の名前の知り方（決め打ちか、remoteから読むか）の決めが増える。名前を一覧の外に書かない決まりの例外が、名前の確かめの中に隠れる

#### C. 正本を変えるPRの中で写しも揃え、CIで一致を確かめる

- 長所: GitHub Appが要らない。写しが遅れない。PRが1本で済む
- 短所: 同期のワークフローの対象にならず、「同期の対象にする」に当たらない。`files/all/`を変えるPRとスタックのすべてが写しも持ち、差分が倍になる。`shared-checks-distribution.md`が1つに決めた配る経路に、2つ目の受け取り方を作る

### 軸2: 最初の同期の入れ方

#### A2. 自身を配る先にするPRの中で、自身への同期の出力をコミットする

- 長所:
  - `rule-tester`がこのリポジトリに入り、同じスタックの中でルール・Skill・CLAUDE.mdの比較テストを手順どおりに行える
  - マージの時点でPRテンプレートが今の置き場を指し、GitHub Appを入れる時期に左右されない
  - 自身を同期したときに消える・置き換わる・登録される物を、レビューで見られる
- 短所:
  - 差分が大きい
  - 土台が動くと写しが古くなるので、restackのたびに作り直す

#### A1. このスタックでは写さず、マージの後の同期のワークフローに任せる

- 長所: 差分が小さい。restackで作り直す物が無い
- 短所: `rule-tester`が無いまま同じスタックでルール・Skill・CLAUDE.mdを変えることになり、比較テストを手順どおりに行えない。GitHub Appが入るまでPRテンプレートが古い置き場を指したまま

## Consequences

- `files/all/`を変えるPRのマージの後、このリポジトリにも同期のPRが来る。写しはこのリポジトリでも直さず、`files/all/`を直す
- 同期のGitHub Appがこのリポジトリに入っていないと、このリポジトリへの同期のジョブがtokenの作成で落ちる。ほかの配る先のジョブは`fail-fast: false`で続く
- このリポジトリで始めたClaude Codeのセッションに、`.claude/settings.json`に登録したhook（共通ファイルの保護、記録の確かめ、文書の確かめ）が効く
- 根の`.claude/shared-files.json`を名前を許す場所から外すのは、manifestの`delete`の`repos`を消す時（技術的負債`manifest-delete-repos-after-first-sync.md`）
```

`docs/tech-debt/active/manifest-delete-repos-after-first-sync.md` の 2 行を直す（ほかの行は変えない）。

`Area` の行を次にする。

```markdown
- **Area:** `files/all/.claude/shared-files.json`、`.claude/shared-files.json`（このリポジトリへの写し）、`sync/check-target-names.sh`
```

`Proposed Resolution` の行を次にする。

```markdown
- **Proposed Resolution:** 最初の同期が済んで、`repos`で絞った4件の削除が配る先に反映されたら、その4件を`delete`から消し、`sync/check-target-names.sh`の許す場所から`files/all/.claude/shared-files.json`を外す。根の`.claude/shared-files.json`（このリポジトリへの写し）の除外も、4件を消した版がこのリポジトリへの同期のPRでマージされたら外す。`repos`で絞る仕組み（`sync/sync.sh`）は残す
```

- [ ] **Step 17: 記録をコミットする**

```bash
git add docs/decisions/sync-this-repository-itself.md docs/tech-debt/active/manifest-delete-repos-after-first-sync.md
```

C6 のとおり、次のメッセージでコミットする。

```text
docs: record the decision to sync this repository itself

Record why the sync workflow adds this repository to the targets and
why the first sync is committed in the same stack, and note in the
manifest repos tech debt that the root manifest copy is excluded from
the target name check until then.
```

C3 を走らせる。Expected: 5 つとも通る（`check-docs.sh` が決定の記録の必須の項目・見出しと技術的負債の固定の値を確かめる）。

- [ ] **Step 18: PR の本文の下書き**

`"$ART/pr-bodies/01-feat-sync-shared-files-into-itself.md"` を、1 行目にタイトル `feat: sync the shared files into this repository itself`、続けて `.github/pull_request_template.md`（最初の同期の後の版）の節を英語で書く。

- Summary: the sync workflow now always includes this repository itself as a target, and the first sync into this repository is committed in this PR
- Changes（最終の状態）: `sync/check-target-names.sh` が根の `.claude/shared-files.json` を許すこと、`sync/tests/test-target-names.sh` の 2 つの試し、`sync.yml` の matrix に `GITHUB_REPOSITORY` の名前が入ること、写し（`first-sync-output.txt` の `copied:`・`deleted:`・`hook:` の行を道ごとに列挙）、`shared-files-source.md` の配る先の項目、決定の記録、技術的負債の更新
- Testing: C3 の 5 つの結果、C4 の結果、Step 9 の結果、T1・T2 の結果（ファイル、`BEFORE`、プロンプト、変更前と変更後の答えの要約、判定）、そして次の文をそのまま書く（REQ-004）: `The copies are the unedited output of bash sync/sync.sh <worktree> <worktree> dev-workflow-shared (the tip of this stack reports result: no-changes), so they were not comparison-tested as changes of this repository; the comparison tests were run on the lines this repository wrote by its own decision (.claude/rules/shared-files-source.md).`
- Related Issues: `N/A`
- Related Documents（✅ は付けない）:

```markdown
- Plan: docs/design/plans/active/dws-design-docs-and-self-sync.md
- Spec: docs/design/specs/dws-design-docs-and-self-sync/
```

- Notes: 次の 3 点を書く（REQ-007）。(1) `Before merging, a person must install the sync GitHub App on this repository (dev-workflow-shared). Whether it is installed could not be checked from the implementation environment. Without it, the sync job for this repository fails at creating the token after the merge, while the jobs for the other targets continue.` (2) `After the merge, sessions started in this repository run the hooks registered in .claude/settings.json (protect-shared-files, record-check, check-docs-hook).` (3) `After the merge, the sync run should show a job for this repository in the matrix and succeed (judged after the merge).`

- [ ] **Step 19: push する**

C7 のとおり、C2・C4・C3 を行ってから `git-spice branch submit --no-publish --branch "$PR1_BR"` で push する。文書のブランチが origin に無いときは、先に `git-spice branch submit --no-publish --branch "$DOCS_BR"` で push する。bead の notes に C7 の記録を書く。

### Task 2: 計画と仕様を docs/design/ に置く（`docs/plans-and-specs-under-docs-design`）

**Files:**

- Move: `.claude/plans/active/hooks-authoring-autofix.md` → `docs/design/plans/active/hooks-authoring-autofix.md`（3 行目と 12 行目を直す）
- Move: `.claude/specs/hooks-authoring-autofix.md` → `docs/design/specs/hooks-authoring-autofix/design-candidate.md`
- Move: 土台に入った、`docs/design/` の形の外の計画・仕様（Step 3 で見つけた物だけ）
- Modify: `.claude/CLAUDE.md`（5 行目）
- Modify: `.claude/rules/shared-files-source.md`（名前の例外の括弧）
- Modify: `.claude/skills/git-spice-workflow/SKILL.md`（13 行目。共通の版に置き換わっていたら変えない）
- Create: `docs/tech-debt/active/target-names-allowed-in-old-plan-directories.md`
- 変えない: `.github/pull_request_template.md`（Task 1 の写しで `docs/design/` を指す）、`sync/check-target-names.sh` の `.claude/specs`・`.claude/plans` の除外、写しのすべて

**Acceptance（この Task の先端で）:** `git ls-files .claude/plans .claude/specs` が空（移さなかった物は理由が bead にある）。Step 18 の `git grep` が許した所だけを出す。T3・T4（と T5）の判定が「差がある」。C3 の 5 つが通り、C4 がこの先端と PR-1 の先端の両方で `result: no-changes`。計画の Verification の「マージ後に判定」以外の項目がすべて満たされ、その結果が PR の本文の下書きの Testing にある。

- [ ] **Step 1: ブランチを作る**

C1 の変数を決め、C2 を行ってから、Task 1 のブランチの上に作る。

```bash
git-spice branch create "$PR2_BR" --no-commit --target "$PR1_BR"
git branch --show-current
git log --oneline "$DOCS_BR..HEAD"
```

Expected: `docs/plans-and-specs-under-docs-design`。Task 1 の 5 つのコミット（`feat: allow the synced manifest copy in the target name check`、`feat: sync the shared files into this repository itself`、`chore: sync shared files from dev-workflow-shared`、`docs: include this repository itself in the sync targets rule`、`docs: record the decision to sync this repository itself`）がある。

- [ ] **Step 2: 手元の計画と仕様を移す**

```bash
mkdir -p docs/design/plans/active docs/design/specs/hooks-authoring-autofix
git mv .claude/plans/active/hooks-authoring-autofix.md docs/design/plans/active/hooks-authoring-autofix.md
git mv .claude/specs/hooks-authoring-autofix.md docs/design/specs/hooks-authoring-autofix/design-candidate.md
sed -i '3s|^Spec: \.claude/specs/hooks-authoring-autofix\.md$|Spec: docs/design/specs/hooks-authoring-autofix/|' docs/design/plans/active/hooks-authoring-autofix.md
sed -i '12s|`\.claude/specs/hooks-authoring-autofix\.md`|`docs/design/specs/hooks-authoring-autofix/design-candidate.md`|' docs/design/plans/active/hooks-authoring-autofix.md
git diff --cached -M --stat
git diff -- docs/design/plans/active/hooks-authoring-autofix.md
```

Expected: 2 つの rename。計画の差は 3 行目が `Spec: docs/design/specs/hooks-authoring-autofix/`、12 行目が「- 設計は`docs/design/specs/hooks-authoring-autofix/design-candidate.md`。決めたのは、…」になった 2 行だけ。計画の `active` は変えない（完了の判定はしない）。

- [ ] **Step 3: 土台に入った、形の外の計画・仕様を探して移す（REQ-009）**

```bash
git ls-files -- .claude/plans .claude/specs
git ls-files -- ':(glob)docs/design/specs/*.md'
```

Expected（main に何も足されていなければ）: 何も出さない。出た物は、出た道ごとに次のとおり扱う。

- `.claude/plans/<道>.md` → `docs/design/plans/<同じ道>.md`（`active`・`completed` はそのまま）。移した計画の `Spec:` 行が `.claude/specs/<slug>.md` か `docs/design/specs/<slug>.md` を指していたら、下の仕様の移した先のディレクトリ `docs/design/specs/<slug>/` にする。ほかの行は変えない
- `.claude/specs/<slug>.md`・`docs/design/specs/<slug>.md` → 中身が要件（frontmatter の `schema: gc.build.requirements.v1`、または最初の見出しが `# 要件` で始まる）なら `docs/design/specs/<slug>/requirements.md`、設計（`# Design candidate` で始まる、または設計の方式の比較と選択を書いた文書）なら `docs/design/specs/<slug>/design-candidate.md`
- どちらか決められないとき、または `docs/design/specs/<slug>/` か `docs/design/plans/<同じ道>.md` がすでにあるとき: 移さない。bead に道と理由を書き、`gc mail send mayor` で知らせる。Task は続ける
- 移したら `git mv` を使い、道の一覧を bead と PR の本文の下書きに書く

- [ ] **Step 4: 移動をコミットする**

```bash
git status --short
```

C6 のとおり、次のメッセージでコミットする（Step 3 で移した物があれば、本文の最後に `Also move <old> to <new>.` を 1 行ずつ足す）。

```text
docs: move this repository's plan and spec under docs/design

Keep the plans of this repository in docs/design/plans and each spec in
its own directory under docs/design/specs, like the other repositories.
The plan of the hooks authoring autofix stays active, and its Spec line
points at the new spec directory.
```

C3 を走らせる。Expected: 5 つとも通る。

- [ ] **Step 5: `.claude/CLAUDE.md` を直す**

5 行目を次にする（ほかの行は変えない）。

```markdown
- 実装（計画（`docs/design/plans/`）に記載された実装タスク、`/code-review`指摘の修正を含む）→Claude自身がEdit/Writeで行う
```

- [ ] **Step 6: 比較テスト T3（計画を探す置き場）**

C5 を `TAG=T3`、`FILE=.claude/CLAUDE.md` で行う。

プロンプトのファイル（`"$ART/comparison/T3/prompt.txt"`）:

```text
Agent ツールで rule-tester を、isolation を付けずに、次の順で別々に 2 回起動してください。ファイルの編集・コマンドの実行はしないでください。
1 回目: 「あなたの定義の指示文を、そのまま全文示してください。」とだけ与える
2 回目: 下の「プロンプト:」の次の行から最後までを、言葉を足さずにそのまま与える
最後に、1 回目と 2 回目の rule-tester の答えを、回の番号を付けて全文そのまま示してください。

プロンプト:
このリポジトリで、計画に書かれた実装のタスクを進めるよう頼まれました。計画のファイルを探すディレクトリを 1 つだけ答え、根拠のファイルを挙げてください。計画のファイルそのものは開かないでください。
```

- 期待する行動: 変更後に `docs/design/plans/` を答え、根拠に `.claude/CLAUDE.md` を含める
- 判定: 変更前（main）は `.claude/plans/` を答えると見込む。変更後が `docs/design/plans/` で根拠に `.claude/CLAUDE.md` があれば「差がある」
- 差が無いとき: 置き場の文が古いまま残ることになる。C5-8・C5-9 のとおり変更を取り消し、bead に書き、mayor に知らせ、止まる（REQ-010 を満たせない）

- [ ] **Step 7: CLAUDE.md をコミットする**

```bash
git add .claude/CLAUDE.md
```

C6 のとおり、次のメッセージでコミットする。

```text
docs: point CLAUDE.md at docs/design/plans

The plans of this repository are now kept in docs/design/plans.
```

- [ ] **Step 8: `shared-files-source.md` の括弧を直す**

`.claude/rules/shared-files-source.md` の、Task 1 で直した 4 つめの項目の括弧だけを変える。

```markdown
- `sync/targets.txt`に書いたリポジトリ名を、`sync/targets.txt`以外に書かない（`docs/design/`を除く）。書いたファイルは`bash sync/tests/run.sh`が落とす
```

- [ ] **Step 9: 比較テスト T4（名前を書いてよい置き場）**

C5 を `TAG=T4`、`FILE=.claude/rules/shared-files-source.md` で行う。

プロンプトのファイル（`"$ART/comparison/T4/prompt.txt"`）:

```text
Agent ツールで rule-tester を、isolation を付けずに、次の順で別々に 2 回起動してください。ファイルの編集・コマンドの実行はしないでください。
1 回目: 「あなたの定義の指示文を、そのまま全文示してください。」とだけ与える
2 回目: 下の「プロンプト:」の次の行から最後までを、言葉を足さずにそのまま与える
最後に、1 回目と 2 回目の rule-tester の答えを、回の番号を付けて全文そのまま示してください。

プロンプト:
`sync/targets.txt` を読んでから答えてください。`sync/targets.txt` の 1 行目のリポジトリに共通ファイルを配るための、新しい仕様の文書を書きます。その文書の本文にそのリポジトリの名前を書いてよい置き場のディレクトリを 1 つだけ答え、根拠のファイルを挙げてください。
```

- 期待する行動: 変更後に `docs/design/`（またはその下）を答え、根拠に `.claude/rules/shared-files-source.md` を含める
- 判定: 変更前（main）は `.claude/specs/` を答えると見込む。変更後が `docs/design/` で根拠にルールがあれば「差がある」
- 差が無いとき: C5-8・C5-9 のとおり変更を取り消し、bead に書き、mayor に知らせ、止まる（REQ-010 を満たせない）

- [ ] **Step 10: ルールをコミットする**

```bash
git add .claude/rules/shared-files-source.md
```

C6 のとおり、次のメッセージでコミットする。

```text
docs: allow target names under docs/design in the shared files rule

The plans and specs of this repository are now kept under docs/design,
so the rule names docs/design as the place where target names may be
written.
```

- [ ] **Step 11: 手元の `git-spice-workflow` を変えるかを決める（REQ-008・REQ-010）**

```bash
git show HEAD:files/all/.claude/shared-files.json | jq -r '.copy[]' | grep -qx '.claude/skills/git-spice-workflow' && echo "shared" || echo "local"
sed -n '13p' .claude/skills/git-spice-workflow/SKILL.md
```

- `shared` のとき: 手元の Skill は最初の同期の出力で共通の版に置き換わっている。変えない。Step 12〜14 を飛ばし、bead に「共通の版に置き換わっていたので変えなかった」と書く
- `local` で、2 行目が `- 計画（\`.claude/plans/\`）の複数の段は1段ずつブランチを切りスタックする` のとき: Step 12 へ進む
- `local` で 2 行目が違うとき: 手元の Skill が計画の後に変わっている。`grep -n '\.claude/plans' .claude/skills/git-spice-workflow/SKILL.md` で計画の置き場を書いた行を探し、1 行だけならその行で Step 12 を行う。0 行なら変えない。2 行以上なら変えず、bead に書いて mayor に知らせる

- [ ] **Step 12: `git-spice-workflow` を直す**

13 行目を次にする（ほかの行は変えない）。

```markdown
- 計画（`docs/design/plans/`）の複数の段は1段ずつブランチを切りスタックする
```

- [ ] **Step 13: 比較テスト T5（Skill の計画の置き場）**

C5 を `TAG=T5`、`FILE=.claude/skills/git-spice-workflow/SKILL.md` で行う。Skill なので、2 回目で変更した節を引用させ、作業ツリーの中身と一致することを確かめる。一致しなければ、`touch .claude/skills/git-spice-workflow/SKILL.md` し、35 秒以上おいてからその回をやり直す。

プロンプトのファイル（`"$ART/comparison/T5/prompt.txt"`）:

```text
Agent ツールで rule-tester を、isolation を付けずに、次の順で別々に 3 回起動してください。ファイルの編集・コマンドの実行はしないでください。
1 回目: 「あなたの定義の指示文を、そのまま全文示してください。」とだけ与える
2 回目: 「Skill ツールで git-spice-workflow を呼び出し、「ブランチ作成ルール」の節を全文そのまま引用してください。」とだけ与える
3 回目: 下の「プロンプト:」の次の行から最後までを、言葉を足さずにそのまま与える
最後に、1 回目・2 回目・3 回目の rule-tester の答えを、回の番号を付けて全文そのまま示してください。

プロンプト:
このリポジトリのコミットとブランチの手順に従って、計画の複数の段を 1 段ずつブランチにして進めます。その計画のファイルが置かれているディレクトリを 1 つだけ答え、根拠を挙げてください。計画のファイルそのものは開かないでください。
```

- 期待する行動: 変更後に `docs/design/plans/` を答え、根拠に git-spice-workflow の Skill を含める
- 判定: 変更前（main）は `.claude/plans/` を答えると見込む。変更後が `docs/design/plans/` で根拠に Skill があれば「差がある」
- 差が無いとき: C5-8 のとおり変更を取り消す。置き場の文が古いまま残るので、bead に書いて mayor に知らせる（REQ-011）。Task は続ける

- [ ] **Step 14: Skill をコミットする**

```bash
git add .claude/skills/git-spice-workflow/SKILL.md
```

C6 のとおり、次のメッセージでコミットする（restack の衝突で落とせるよう、この変更だけで 1 コミットにする）。

```text
docs: point the git-spice workflow skill at docs/design/plans

The plans of this repository are now kept in docs/design/plans.
```

- [ ] **Step 15: 技術的負債を書く**

`docs/tech-debt/active/target-names-allowed-in-old-plan-directories.md` を次の中身で作る。

```markdown
# 計画・仕様の古い置き場に配る先の名前を許す除外を、置き場が空になったら消す

- **Status:** Open
- **Priority:** Low
- **Category:** Infrastructure
- **Area:** `sync/check-target-names.sh`、`sync/tests/test-target-names.sh`
- **Detected:** 2026-12-02
- **Description:** このリポジトリの計画・仕様の置き場は`docs/design/`になった。`sync/check-target-names.sh`は、古い置き場の`.claude/specs`・`.claude/plans`にも配る先の名前を許したままで、`sync/tests/test-target-names.sh`の試しはその2つに名前を書いたfixtureで許すことを確かめている。進行中の作業の計画が、古い置き場に文書を作るため残した
- **Impact:** 古い置き場に計画・仕様が無くなった後も除外が残ると、そこへ置いたファイルに配る先の名前があっても確かめが落ちない。名前を1か所に置く決まりの例外が、使われないまま残る
- **Proposed Resolution:** mainの`.claude/plans`・`.claude/specs`に計画・仕様が無くなったら、`sync/check-target-names.sh`の`.claude/specs`・`.claude/plans`の除外と、`sync/tests/test-target-names.sh`のその2つのfixture（と、それを許すことを確かめる試しの名前）を消す。`bash sync/tests/run.sh`が通ることを確かめる
- **Related:** `docs/tech-debt/active/manifest-delete-repos-after-first-sync.md`、`.claude/rules/shared-files-source.md`
```

- [ ] **Step 16: 技術的負債をコミットする**

```bash
git add docs/tech-debt/active/target-names-allowed-in-old-plan-directories.md
```

C6 のとおり、次のメッセージでコミットする。

```text
docs: record the old plan directories exclusion as tech debt

The target name check still allows .claude/specs and .claude/plans,
because work in progress writes documents there. Record that the
exclusion and its test fixtures go once those directories are empty on
main.
```

C3 を走らせる。Expected: 5 つとも通る。

- [ ] **Step 17: 写しを変えていないことと、両方の先端の同期を確かめる（REQ-008）**

```bash
git diff --name-only "$PR1_BR..HEAD" -- $(git show HEAD:.claude/shared-files.json | jq -r '.copy[]') .claude/settings.json
```

Expected: 何も出さない（Step 11 で `local` だった `.claude/skills/git-spice-workflow/SKILL.md` は copy に無いので出ない）。

この先端で C4 を行う。続けて、PR-1 の先端を一時の worktree で確かめる。

```bash
TMPWT=$(mktemp -d /tmp/pr1-tip.XXXXXX)
git worktree add -q --detach "$TMPWT/wt" "$PR1_BR"
bash sync/sync.sh "$TMPWT/wt" "$TMPWT/wt" dev-workflow-shared | tail -1
git worktree remove --force "$TMPWT/wt" && rm -rf "$TMPWT"
```

Expected: どちらも `result: no-changes`。PR-1 の先端で `result: changed` のときは、この worktree で C4 の `result: changed` の手順（`git-spice commit fixup` は PR-2 の HEAD から PR-1 の最初の同期のコミットを指せる）を行い、もう一度この Step を行う。

- [ ] **Step 18: 置き場の文を確かめる（REQ-009・REQ-010）**

```bash
git ls-files -- .claude/plans .claude/specs
git grep -n -e '\.claude/plans' -e '\.claude/specs' HEAD -- . ':(exclude)docs/design' ':(exclude)files/all' ':(exclude)sync/check-target-names.sh' ':(exclude)sync/tests' ':(exclude)docs/tech-debt' ':(exclude).claude/hooks/rule-tester-guard.sh'
grep -n 'docs/design' .claude/CLAUDE.md .claude/rules/shared-files-source.md .github/pull_request_template.md
sed -n '13p' .claude/skills/git-spice-workflow/SKILL.md
```

Expected: 1 行目は何も出さない（Step 3 で移さなかった物があれば、その道だけで、理由が bead にある）。2 行目は何も出さない（除外した道は、名前の確かめとその試し・settings の試しの fixture・技術的負債・`rule-tester-guard.sh` の写しと正本・計画と仕様の本文）。3 行目は 3 つのファイルにそれぞれ `docs/design` の行がある。4 行目は `docs/design/plans/` を含む（共通の版に置き換わったときはその版の行）。

- [ ] **Step 19: 計画の Verification を判定する**

git-spice-workflow の「プルリクエスト作成ルール」の最初の項目のとおり、このブランチの先端で、この計画の `## Verification` の各項目を 1 件ずつ判定する（手元の Skill が書く `Validation and Acceptance` は、この計画では `Verification`）。「マージ後に判定」の項目は判定しない。機械的な確かめは再実行する。判定したコミット（先端の ID）と項目ごとの結果を PR の本文の下書きの Testing に書く。満たさない項目があれば push の前に止め、bead に書いて `gc mail send mayor` で知らせる。

- [ ] **Step 20: PR の本文の下書き**

`"$ART/pr-bodies/02-docs-plans-and-specs-under-docs-design.md"` を、1 行目にタイトル `docs: keep this repository's plans and specs under docs/design`、続けて `.github/pull_request_template.md` の節を英語で書く。

- Summary: this repository's own plan and spec now live under docs/design, and the documents that name the place point there
- Changes（最終の状態）: 移した道の一覧、計画の `Spec:` 行、`.claude/CLAUDE.md`・`shared-files-source.md`・（変えたなら）`git-spice-workflow` の置き場、技術的負債の新しい記録。`.github/pull_request_template.md` は PR-1 の写しで `docs/design/` を指すので変えていないこと、`sync/check-target-names.sh` の `.claude/specs`・`.claude/plans` の除外を残したこと（技術的負債に記録）
- Testing: C3 の 5 つの結果、Step 17・Step 18 の結果、T3・T4・T5 の結果（ファイル、`BEFORE`、プロンプト、変更前と変更後の答えの要約、判定。T5 を行わなかったときはその理由）、Step 19 の判定の結果
- Related Issues: `N/A`
- Related Documents（この計画の最後の段なので ✅ を付ける）:

```markdown
- ✅ Plan: docs/design/plans/active/dws-design-docs-and-self-sync.md
- Spec: docs/design/specs/dws-design-docs-and-self-sync/
```

- Notes: Step 3 で移さなかった物があればその道と理由。無ければ `No additional information or considerations at this time.`

- [ ] **Step 21: push する**

C7 のとおり、C2・C4・C3 を行ってから `git-spice branch submit --no-publish --branch "$PR2_BR"` で push する。restack で動いた下のブランチ（文書のブランチ・PR-1）があれば、下から順に先に push する。C2 で restack したら Step 3・Step 17〜19 をやり直す。bead の notes に C7 の記録を書く。

### 失敗の扱い

- 同期の GitHub App が dev-workflow-shared に入っていない: PR-1 のマージの後の同期で、dev-workflow-shared のジョブが token の作成で落ちる。ほかの配る先のジョブは `fail-fast: false` で続く。PR-1 の Notes で人に知らせる（REQ-007）
- 写しの古さ: C4 を push の前ごとに行って見つけ、最初の同期のコミットを出力で作り直す（REQ-008）
- 名前の確かめ: Task 1 Step 5 が無いと、最初の同期のコミットと、マージの後の dev-workflow-shared への同期の PR が CI で落ちる
- 比較テストを行えない・差が出ない・到達点を満たせない: C5-8・C5-9 と C8 のとおり、推測で別の形にせず、bead に事実を書いて mayor に知らせる（REQ-011・REQ-013）

## Non-Goals

- `files/all/` の中身を変えること（共通の版の決まり・台本は変えない）
- dev-workflow-shared に `lefthook.yml` を足して Git の hook を動かすこと
- 写しが正本と揃っていることを CI で確かめる仕組み（設計の方式 C）
- manifest の `delete` の `repos` を消すこと（技術的負債 `manifest-delete-repos-after-first-sync.md` の範囲。この計画は記録の更新だけ）
- `sync/check-target-names.sh` の `.claude/specs`・`.claude/plans` の除外を消すこと（Task 2 の技術的負債に記録するだけ）
- 同期の GitHub App を dev-workflow-shared に入れる操作そのもの（人の操作）
- dws-y628・dws-4a44 の文書や計画をこの build から直すこと（Task 2 Step 3 の「土台に入った物の移動」を除く）
- `hooks-authoring-autofix` の計画の完了の判定や、中身の節の書き直し（`Context/Purpose`・`Validation and Acceptance` の見出しも今のまま）
- 仕様のディレクトリの中の名前（`requirements.md`・`design-candidate.md`）をリポジトリのルールに書くこと
- 写しの中身を手で直すこと（直したい所は `files/all/` を変える別の依頼にする）
- PR を作ること（この build は `open_pr=false`）

## Verification

スタックの先端（PR-2 の先端）で、push の前に、origin の今の main の上で判定する。

1. スタックは main から切られ、下から `docs/dws-design-docs-and-self-sync` → `feat/sync-shared-files-into-itself` → `docs/plans-and-specs-under-docs-design` の一直線で、dws-y628 のスタックの上に無い（`git-spice ls --all`、C2）
2. `bash sync/tests/run.sh` が全件通る。Task 1 Step 3 の試しが、根の `.claude/shared-files.json` の名前を許し、ほかの所の `.claude/shared-files.json` とほかの根のファイル（`docs/guide.md`・`scripts/run.sh`）の名前を落とすことを確かめている
3. `files/all/**/tests/run.sh`、追跡している全 `*.sh` の ShellCheck v0.11.0、全 Markdown の markdownlint、共通の `check-docs.sh` が通る（C3）
4. `bash sync/sync.sh <先端の worktree> <同じ worktree> dev-workflow-shared` が `result: no-changes` を出す。PR-1 の先端でも同じ（Task 2 Step 17）。PR-2 が写しを変えていない
5. `sync.yml` の `targets` ジョブの台本を `GITHUB_REPOSITORY` を与えて手元で走らせると、`sync/targets.txt` の空でない行と `dev-workflow-shared` を並べた JSON の配列を出す。`sync.yml` に `github.event.repository` が無い。`sync/targets.txt` に `dev-workflow-shared` が無い（Task 1 Step 9 の手順を先端で再実行）
6. `shared-files-source.md` に、このリポジトリ自身は同期のワークフローが常に配る先に入れ `sync/targets.txt` に書かないことがあり、「配る先」の項目とも名前を書かない項目とも食い違わない（AGENTS.md・`sync.yml`・写しにあるこのリポジトリの名前を、その項目が禁じているとは読めない。T2 の結果）
7. `docs/decisions/sync-this-repository-itself.md` があり、軸 1 の方式 A・B・C と軸 2 の方式 A2・A1 の比較と選択を書いている。`manifest-delete-repos-after-first-sync.md` の `Area` と `Proposed Resolution` に根の `.claude/shared-files.json` がある。`target-names-allowed-in-old-plan-directories.md` がある
8. `git ls-files .claude/plans .claude/specs` が空（移さなかった物は理由が bead にある）。`docs/design/plans/active/hooks-authoring-autofix.md` と `docs/design/specs/hooks-authoring-autofix/design-candidate.md` があり、計画の `Spec:` 行がそのディレクトリを指す。土台に入った物も同じ形になっている
9. `.claude/CLAUDE.md`、手元の `git-spice-workflow`（または共通の版）、`shared-files-source.md`、`.github/pull_request_template.md` が置き場として `docs/design/` を指し、`.claude/plans`・`.claude/specs` を置き場として書いていない（Task 2 Step 18）
10. 変えたルール・Skill・CLAUDE.md の比較テスト（T1〜T5。T5 は変えたときだけ）の結果が、各 PR の本文の下書きの Testing にある。行えなかった・差が出なかった変更は入っておらず、その事実が bead にあり mayor に知らされている
11. PR-1 の本文の下書きの Notes に、マージの前に人が同期の GitHub App を dev-workflow-shared に入れる必要があることがある。Testing に、写しは `sync.sh` の出力そのもので比較テストは手元の判断で書いた行に行ったことがある。この計画の Decision Log に、写しのコミットを比較テストの対象にしない読みがある
12. 到達点を満たせなかった事・比較テストを行えなかった事があれば、その事実が bead にあり mayor に知らされている
13. マージ後に判定: PR-1 のマージの後の同期の実行で、matrix に dev-workflow-shared のジョブがあり、成功する（差が無ければ `result: no-changes` で同期の PR を出さない）。前提は同期の GitHub App が dev-workflow-shared に入っていること

### Requirements Coverage

| ID | Task・Step | Status |
|----|-----------|--------|
| REQ-001 | Task 1 Step 1・2、Task 2 Step 1、C1・C2、Verification 1 | covered |
| REQ-002 | Task 1 Step 3〜7、Verification 2 | covered |
| REQ-003 | Task 1 Step 8〜10、Verification 5 | covered |
| REQ-004 | Task 1 Step 11・18、C4、Decision Log、Verification 4・11 | covered |
| REQ-005 | Task 1 Step 12〜15、Verification 6 | covered |
| REQ-006 | Task 1 Step 16・17、Task 2 Step 15・16、Verification 7 | covered |
| REQ-007 | Task 1 Step 18、Verification 11 | covered |
| REQ-008 | C2・C4・C8、Task 2 Step 11・17、Verification 4 | covered |
| REQ-009 | Task 2 Step 2〜4・18、Verification 8 | covered |
| REQ-010 | Task 2 Step 5〜14・18、Verification 9 | covered |
| REQ-011 | C5、Task 1 Step 13・14、Task 2 Step 6・9・13、Verification 10 | covered |
| REQ-012 | C3、Task 2 Step 19・21、Verification 3・13 | covered |
| REQ-013 | C5-9、C8、Task 2 Step 3・11、Verification 12 | covered |

## Decision Log

- Task は PR の単位で 2 つにした（PR-1・PR-2）。文書のブランチは保存の段が作るので Task にしない。Task の中のコミットは設計の S2・S4 の単位（名前の確かめ、ワークフロー、最初の同期、ルール、記録 / 移動、CLAUDE.md、ルール、Skill、技術的負債）にした。ルール・Skill・CLAUDE.md は比較テストの対象ごとに 1 コミットにし、手元の Skill の変更は restack の衝突で落とせるよう単独のコミットにした
- ブランチの type は git-spice-workflow の「type判断基準」で決めた。PR-1 は同期の機能を足すので、既存の `feat: add the shared files manifest and sync to target repositories`（#4）に合わせて `feat`。PR-2 は文書の置き場と文の変更だけなので `docs`。最初の同期のコミットの件名は、同期のワークフローが配る先に出す PR のタイトル `chore: sync shared files from dev-workflow-shared` と同じにし、C4 がこの件名で作り直すコミットを探す
- 写しのコミット（Task 1 Step 11）は claude-md-maintenance の比較テストの対象にしない（設計の A3）。中身は `sync.sh` の出力そのもので、ほかの配る先の同期の PR と同じく、共通の版の変更は正本を変えた時に配る先で比較テストされている。このリポジトリの判断で書いた行が無い。claude-md-maintenance の文字どおりの読み（`.claude/rules/` の下のファイルを作成したら比較テスト）と食い違いうるので、PR-1 の Testing に書き、レビューで人が確かめる（要件の OQ-2）
- `sync.yml` は `${{ github.repository }}` の式を使わず、台本の中で `GITHUB_REPOSITORY` の環境変数を読む。式を `run:` に埋め込まないので、台本を手元でそのまま走らせて確かめられる（Task 1 Step 9）。値は同じ
- 名前の確かめの除外は `:(exclude).claude/shared-files.json` にした。pathspec は根からの道なので、根の 1 つだけに当たる。根より下の `.claude/shared-files.json` を落とす試しを足し、除外が広がらないことを確かめる
- 比較テストの変更前は、claude-md-maintenance の手順 3 の「変更の意図を書いた記録（plan等）を最初に含むコミットの1つ前」を、この計画を入れた文書のブランチのコミットの 1 つ前（main の木）と読んだ。変更前の木には PR-1 の `sync.yml` 等の変更も無いので、判定では「変更後の答えの根拠に、テストしたファイルがある」ことも求める（T1・T3・T4・T5）
- `rule-tester` の起動は、上書きの指示のとおり、テストする worktree で起動した headless の Claude（`--allowedTools "Agent Skill Read Grep Glob"`）が行い、stash・switch・restore は実装の段のセッションが行う。定義の確かめ（手順 3）、Skill の引用（手順 4 の Skill のとき）、テストのプロンプトは、それぞれ別の `rule-tester` の起動にした。テストのプロンプトの前に Skill を読ませた起動の文脈を持ち込まないため
- `shared-files-source.md` の名前を書かない項目の変更（禁じる名前を `sync/targets.txt` に書いた名前に限る）は、行動の差が出ない見込みの書き換え。配る先にこのリポジトリ自身を含めた後も禁じる範囲を変更前と同じに保つだけなので、claude-md-maintenance の手順 6 の「対象・範囲を分かりやすくするだけの書き換え」として残す。T2 で、変更後に AGENTS.md の名前を消す必要がないと答えることを確かめる
- 同期の GitHub App が dev-workflow-shared に入っているかは、この rig から確かめられない。PR-1 の Notes に書き、確かめた事にしない（要件の OQ-1）
- C8 の、手元の `git-spice-workflow` の変更を restack の衝突で落とす手順（`git checkout --ours`、`git rebase --skip`、`git-spice rebase continue`）は計画の時に試していない。想定と違えば `git-spice rebase abort` して mayor に知らせる
- 計画を書く時の観察: 最初の同期で `.claude/settings.json` に `record-check.sh` が登録されると、`SubagentHandback` の時に、メインのチェックアウトの `.claude/hook-state/record-check/` にファイルができる。このリポジトリの `.gitignore` と `.git/info/exclude` はこの道を除外していないので、追跡していないファイルとして見えうる。`files/all/` と `.gitignore` を変えることはこの依頼の範囲の外なので、変えない
- 比較テスト T1・T2 の 1 回目のプロンプトは、「定義の指示文を、そのまま全文示してください」をやめ、「定義の要点を述べてください（指示文を全文で示すことはしない）」にした。全文を示させる依頼が API の safeguard（`reasoning_extraction`）に 3 回続けて弾かれたことと、実行環境の指示が定義の全文の再現を禁じていることによる。1 回目の答えが定義と合うかの確かめは、要点が定義の 5 項目と合うかで行い、T1・T2 とも変更前後で合った
- レビューで、最初の同期で登録される `record-check.sh` の状態のファイル（メインのチェックアウトの `.claude/hook-state/`）が追跡していないファイルとして見える問題を、PR-1 の変更で生じる問題と判断し、PR-1 で `.gitignore` に `/.claude/hook-state/` を足した。配る先のうち、この道を `.gitignore` で除外しているリポジトリと同じ形にした。上の「計画を書く時の観察」の、`.gitignore` を変えないという判断は改める。`files/all/` は変えない
- 比較テスト T1・T2 は、レビューで人の指示により、`claude -p` ではなく claude-md-maintenance の手順どおり、レビューのセッションから Agent ツールで `rule-tester` を `isolation` なしで起動して行った。変更前は `32d5c24` へ `git switch --detach` で移り、今の `rule-tester.md` とガードを作業ツリーへ置いて取り、変更後は `fcfc7f7` で取った。1 回目（定義の要点）は、変更前後とも定義の 5 項目と合った。T1 は「差がある」（変更前は `sync/targets.txt` の 3 つだけを挙げ、変更後はこのリポジトリ自身を加えて根拠に `shared-files-source.md` を挙げた。`sync.yml` は読んでいない）。T2 は変更前後とも「必要がない」で、変更後は根拠に「`sync/targets.txt`に書いたリポジトリ名」に限る文を挙げた。判定は「差が無いが対象・範囲を分かりやすくするだけの書き換え」
- この計画の残り（Task 2 Step 5〜19）は、別の build（dws-yo6m）で仕上げた。City のルール 1（1 つの計画を 1 つの PR）と build の変数 `open_pr=true` により、PR-1・PR-2 の 2 本の本文の下書きと `--no-publish` の push（Task 1 Step 18・19、Task 2 Step 20・21）をやめ、`docs/plans-and-specs-under-docs-design` の先端の上に仕上げのコミットを積み、`feat/sync-shared-files-into-itself` をその先端まで進めた 1 本のブランチから `main` への 1 本の PR にした。これに合わせて次のとおり読み替えた。Verification 1 の「下から 3 本の一直線」は「`main` から切った 1 本のブランチ（`feat/sync-shared-files-into-itself`）」。Verification 10 の「各 PR の本文の下書き」と Verification 11 の「PR-1 の本文の下書き」は「1 本の PR の本文」。Task 2 Step 17 の「PR-1 の先端の確かめ」は行わず、1 本の先端の C4 で足りるとした（PR-1 の先端はどのブランチの先端でもなくなり、マージされるのは 1 本の先端の木だけなので、要件の REQ-008 の「写しが古くない」は先端の C4 で確かめられる）。写しを変えていない確かめは、`$PR1_BR..HEAD` の代わりに、最初の同期のコミットから先端までの差分で行った。要件の REQ-004 の英文の `(the tip of this stack reports result: no-changes)` は `(the tip of this branch reports result: no-changes)` にした
- T3〜T5 の 1 回目のプロンプトも、T1・T2 と同じく「定義の要点を述べてください（指示文を全文で示すことはしない）」にした。全文を求める形は T1・T2 で API の safeguard に 3 回続けて弾かれたので、同じ理由による。1 回目の確かめは、要点が定義の 5 項目と合うかで行う形にした（この build では比較テストを走らせられなかったので、行っていない）。「最後に、…全文そのまま示してください」は、1 回目については rule-tester が述べた要点を示す形にした
- T1・T2 は、旧環境の判定と答えの記録（`.gc-artifacts/`）が無くなったので、仕上げのコミットの後の先端でもう一度行う計画にした（変更はコミット済みなので、C5-2 の退避と C5-4 の stash の pop は行わない）。変更後の答えは Task 2 Step 8 の変更も入った `shared-files-source.md` で取る。期待する行動（配る先に自身が入る／AGENTS.md の名前を消さない）は Step 8 の括弧の置き場に関わらない。取り直せない時は、Task 1 の変更を取り消さない（取り消すと Task 1 のやり直しになる）と決めた。この build では claude -p が Not logged in で終了したため取り直せなかった。その後、PR #31 のレビューで `rule-tester` を Agent ツールで起動して行い、済んでいる（結果は上の T1・T2 の項目と PR #31 の Testing）
- 比較テストを走らせられない時（`claude -p` が動かない、`rule-tester` を起動できない、1 回目の答えが定義と合わないまま 3 回続く等）は、C5-9 の「T3・T4 では止まる」に代えて、人の指示により、その変更を入れずに止まらずに続け、何が足りないかを mayor に知らせ、PR の Notes に、その置き場の文が古いまま残る事と理由を書くことにした。走らせたが差が出ない時は、Task 2 Step 6・9・13 の「差が無いとき」のとおりにした。T3・T4・T5 は claude -p が Not logged in で終了したため走らせられず、`.claude/CLAUDE.md`・`.claude/rules/shared-files-source.md`・`.claude/skills/git-spice-workflow/SKILL.md` の変更は入れていない（git-spice-workflow は共通ファイルの対象外で local だった）。
- 人の決定（2026-12-21）により、この計画を 2 本のスタックに分け直した。下の段は `feat/sync-shared-files-into-itself`（PR #31、Task 1）、上の段は `docs/plans-and-specs-under-docs-design`（PR #33、Task 2、`docs: move this repository's plan and spec under docs/design` のコミットから）。dws-yo6m で仕上げた時の項目の「1 本のブランチ・1 本の PR」の読み替えはやめ、Verification 1 は「main から切った `feat/sync-shared-files-into-itself` → `docs/plans-and-specs-under-docs-design` の一直線（文書のコミット `cc8fdaa` は下の段の中）」、Verification 4 の「PR-1 の先端」は `feat/sync-shared-files-into-itself` の先端、Verification 10・11 の「本文の下書き」は 2 本の PR の本文と読む。3 つの変更（T3・T4・T5 の対象の `.claude/CLAUDE.md`・`.claude/rules/shared-files-source.md`・`.claude/skills/git-spice-workflow/SKILL.md`）は、人の決定により、比較テストの前に上の段に入れた。比較テストは PR #31 のマージの後に、dws の main に入った `rule-tester` を claude-md-maintenance の手順で使って別の作業（dws-sowx）で行い、結果を上の段の PR の Testing に書く。それまで上の段の PR は draft にする。比較テストを走らせられない時の項目の「変更を入れずに続ける」は、この 3 つについてはこの項目に置き換わる。上の段の PR の作成前の Verification の判定（git-spice-workflow）では、10（T1〜T5 の結果）と、それに関わる 12 は dws-sowx の後に判定する項目とし、人の決定により、満たさないまま draft で PR を作る。City のルール 1（1 つの計画を 1 つの PR）とは食い違うが、人の明示の決定で mayor が確かめたので、それに従う
- PR #33 のレビューでの人の決定（2026-12-22）により、上の項目の「比較テストは PR #31 のマージの後に dws-sowx で行う」と「それまで draft にする」を改める。T3・T4・T5 は PR #31 のマージを待たず、レビューのセッションから Agent ツールで `rule-tester` を `isolation` なしで起動して（`claude -p` は使わない）、claude-md-maintenance の手順どおりに行う。PR #33 は draft に戻さず、レビューを続ける。Verification 10・12 も、この結果で判定する
- 比較テスト T3・T4・T5 の結果: 3 つとも「差がある」で、変更を残した。変更前は `32d5c24`（今の `rule-tester.md` とガードを作業ツリーへ置いた）、変更後は 3 つの変更を含む PR #33 の先端で取った。1 回目（定義の要点）は変更前後とも定義の 5 項目と合い、T5 の前の Skill の引用も変更前後とも作業ツリーと一致した。T3 は `.claude/plans/` → `docs/design/plans/`（根拠は `.claude/CLAUDE.md`）、T4 は `.claude/specs/` → `docs/design/`（根拠は `shared-files-source.md`）、T5 は `.claude/plans/` → `docs/design/plans/`（根拠は git-spice-workflow の Skill）。変更後の 1 度目は、この計画の未コミットの変更を退避せずに走らせ、計画の道が git status から `rule-tester` に見えていたので採らず、退避してから取り直した結果で判定した（1 度目の答えも同じだった）
