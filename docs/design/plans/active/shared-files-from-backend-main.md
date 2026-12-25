# 配る物を tascon-backend の main を正として揃える Implementation Plan

> **For Gas City implementation lanes:** この計画の `### Task N` の 1 つが実装 bead 1 つになる。Task は 1 から順に、前の Task のブランチの上で行う（並べて行わない）。各 Step は checkbox（`- [ ]`）で書いてある。Task の中で使う共通の手順（C1〜C7）は「全 Task に共通の決まり」に書いてある。

**Goal:** tascon-backend の main（90cd2fc）にある、どのリポジトリでも使える Skill・ルール・hook・試し・GitHub のワークフローとテンプレート（原文の 1 の (a)〜(i)）を、共通の決まりに合わせて `files/all/` から配るようにし、その上に gc-i3ql の 1〜4・(エ) の直しを積む。土台 `docs/shared-checks-distribution` の上の、関心事ごとの 14 本の一直線のスタックにする。

**Architecture:** backend の版をそのまま `files/all/<同じ道>`（ルールは `.claude/rules/shared/`）に置き、同じ PR の中で、要件 REQ-002 の直しと、このリポジトリの CI（shellcheck・markdownlint）を通すための注記だけを入れる（設計の軸 1 の方式 A）。manifest の `copy`・`delete`、`shared-files.md` の `paths`、`sync/settings-hooks.json` は移す物と同じ PR で直す。Skill・ルールの変更は、配る先を一時ディレクトリに clone し、`sync/sync.sh` で変更前・変更後を同期した中で起動した headless の Claude が、配る先の claude-md-maintenance の手順で比較テストする（軸 3 の方式 A）。

**Tech Stack:** bash・git・jq・gh、git-spice 0.33.0（スタックの操作）、ShellCheck v0.11.0（CI と同じ版）、markdownlint-cli2 0.24.0（`npx`）、Claude Code の headless 実行（`claude -p`）と `rule-tester` agent（比較テスト）、GitHub Actions（配る `.github/workflows/` の 2 つ）。

---

## Summary

- 要件: `/workspaces/dev-workflow-shared/.gc-artifacts/shared-files-from-backend-main/requirements.md`（REQ-001〜REQ-013、approved）。設計: 同じフォルダの `brainstorming/design-candidate.md`（approved、autonomous）
- 14 の Task を、下から順に 1 本ずつのブランチに置く。土台は `docs/shared-checks-distribution`（計画を書いた時の先端 `535a99dd45a00a87ce5cb3cc0d8b6a07a26ca282`）

| Task | 要件の名前 | ブランチ | 中身 | 比較テスト |
|------|-----------|----------|------|-----------|
| 1 | 文書 | `docs/shared-files-from-backend-main` | 仕様（引き継ぎの節を含む）と計画 | なし |
| 2 | 1-G | `test/shared-pre-commit-tests` | `.lefthook/pre-commit/tests/` | なし（台本の試しだけ） |
| 3 | 1-B | `feat/shared-plan-completion` | plan-completion の全体、`plan-completion-trigger.sh`、`.claude/hooks/tests/`（`run.sh` を足す）、hook の登録、決定の文書の 1 行 | tascon-frontend |
| 4 | 1-A | `feat/shared-git-spice-workflow` | git-spice-workflow | tascon-frontend |
| 5 | 1-C | `feat/shared-review-walkthrough` | review-walkthrough | tascon-frontend |
| 6 | 1-D | `feat/shared-code-comments-rule` | code-comments（`paths` を消す） | tascon-frontend |
| 7 | 1-E | `feat/shared-lefthook-ci-placement-rule` | lefthook-ci-placement | tascon-frontend |
| 8 | 1-I | `feat/shared-bug-issue-template` | `.github/ISSUE_TEMPLATE/bug.yml` | なし |
| 9 | 1-H | `feat/shared-pr-check-workflows` | `semantic-pull-request.yml`・`related-documents.yml`（Action を固定） | なし |
| 10 | 3-3 | `docs/skill-dependency-rules` | claude-md-maintenance に Skill どうしの依存の基準 | tascon-backend |
| 11 | 3-1 | `docs/doc-gardening-diff-scope` | doc-gardening に差分の範囲の確かめ | tascon-backend |
| 12 | 3-2 | `docs/doc-gardening-before-pr` | git-spice-workflow の PR の前に doc-gardening | tascon-backend |
| 13 | 3-4 | `docs/plan-line-format-in-git-spice-workflow` | Plan 行の書式を git-spice-workflow へ移し循環を無くす | tascon-backend |
| 14 | 3-エ | `docs/review-walkthrough-one-step-at-a-time` | review-walkthrough の流れの決まり | tascon-backend |

- ブランチの type は、このリポジトリの git-spice-workflow Skill の「type判断基準」で決めた。配る物を足す PR は既存の `feat: share ...`（#5〜#8）に合わせて `feat`、台本の試しだけの Task 2 は `test`、配っている Skill・ルールの文を変える PR は既存の `docs: add the autofix rules to the hooks authoring rule`（#10）に合わせて `docs`
- 計画を書くときに、`535a99d` の一時の clone に Task 2・Task 3 の中身（backend の版、注記、manifest・`paths`・hook の登録）を当てて、`bash sync/tests/run.sh`（118 件すべて ok）、`files/all/` の 3 つの `tests/run.sh`（すべて `0 test file(s) failed`）、ShellCheck v0.11.0（指摘 0 件）、markdownlint-cli2 0.24.0（`**/*.{md,markdown}`、Task 4〜7 の Skill・ルールも置いた状態で指摘 0 件）を確かめてある
- PR は作らない（build の変数 `open_pr=false`）。ブランチは push する（`push=true`）。各 Task は、PR の本文の下書きを成果物のフォルダに書き、後の段（publish）か人が PR を作るときに使う

## Current System

- 土台 `docs/shared-checks-distribution`（#16、`535a99d`）は、main の上の一直線のスタック #1→#2→#4→#5→#6→#7→#8→#10→#13→#14→#15→#16 の最上段。人がレビューして下の段を直すので、先端は作業中に動く（計画を書く間にも `9757c5b` → `535a99d` に動いた。差は d569c63 の、manifest の `delete` から git-spice-workflow の項目を消し、tech-debt の件数を 5 件から 4 件にした直し）
- `files/all/` の今の中身（配る物）: rule-tester・protect-shared-files・check-docs-hook・record-check・rule-tester-guard の hook と agent、`.claude/rules/shared/` の 9 つのルール、doc-gardening・tech-debt-tracker の Skill、plan-completion のうち `scripts/lib/markdown.jq` だけ、`.lefthook/pre-commit/` の 3 つの台本と `lib/index.sh`、PR テンプレート・`task.md`・COMMIT_CONVENTION。`.github/workflows/` はまだ配っていない
- manifest `files/all/.claude/shared-files.json` の `copy` は 25 項目。最後は `".github/COMMIT_CONVENTION"`。`delete` は 12 項目（`repos` 付きが 4 件）。`.claude/skills/git-spice-workflow` の `delete` の項目は d569c63 で消えている
- `files/all/.claude/rules/shared/shared-files.md` の `paths` は `copy` と同じ順。`sync/sync.sh` の前の確かめが、順・重なり・過不足を落とす
- `sync/settings-hooks.json` は `PreToolUse`（protect-shared-files・record-check）・`Stop`・`SubagentStop`（record-check）・`PostToolUse`（`Edit|Write` に check-docs-hook）だけ。`PostToolUseFailure` は無い
- `sync/tests/test-files-all.sh` は、`files/all/` のファイルがすべて `copy` に覆われていること、`settings-hooks.json` が指す hook の台本がそれぞれ `copy` に同じ道の項目として載っていることを確かめる。`sync/tests/test-settings.sh` は試しの中で作る別の `settings-hooks.json` を使うので、本物の `settings-hooks.json` に登録を足しても直す所は無い（計画の時に 118 件 ok で確かめた）
- CI `.github/workflows/ci.yml` の `test` ジョブは `git ls-files -z -- ':(glob)files/all/**/tests/run.sh'` で見つけた `run.sh` を全部走らせる。`.claude/hooks/tests/run.sh` を足せば、ワークフローを直さずに拾われる（計画の時に 3 つとも拾われることを確かめた）。`shellcheck` ジョブは追跡している `*.sh` 全部、`markdownlint` ジョブは `**/*.{md,markdown}`（`.markdownlint-cli2.jsonc` の `ignores` を除く）。`.shellcheckrc` は `source-path=SCRIPTDIR` と `external-sources=true`
- 既存の注記の形: `check-plan-completion.sh` の `# shellcheck source=lib/index.sh`・行の前の `# shellcheck disable=SC2016`、`lib/index.sh` の 1 行目 `# shellcheck shell=bash disable=SC2034,SC2154`、`task.md` の `<!-- markdownlint-disable-next-line MD009 -->`
- `docs/decisions/shared-checks-distribution.md` の Consequences 60 行目「`lib/markdown.jq`は、先に確かめを作った配る先の`judge-completion.sh`と共用する。直すときは、その配る先の`judge-completion.sh`の試しも通ることを確かめる」は、Task 3 で `judge-completion.sh` と試しが `files/all/` に入ると当たらなくなる
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` は古い版（計画は `.claude/plans/`、計画の見出しは `Validation and Acceptance`、PR の本文は英語）。このリポジトリの作業の手順はこれに従う。直さない（範囲の外）
- backend の main（`90cd2fc60ad8b03a9482ac14203c0ac12a536837`）の移す物は 30 ファイル。プロジェクトの言葉が残るのは、git-spice-workflow の 20 行目（`has_many`）・48 行目（`Validation and Acceptance`）・82 行目（`.devcontainer/postCreateCommand.sh`）、plan-completion の SKILL.md の 32・54・64 行目（`Validation and Acceptance`）、code-comments の `paths`、`.lefthook/pre-commit/tests/` の fixtures 2 つ（`## Validation and Acceptance`）と試し 2 つ（`put app/x.rb 'puts 1'` が 4 か所、`Validation and Acceptance` の期待の文が 1 か所）。plan-completion の `scripts/lib/markdown.jq` は backend では `Validation and Acceptance`、土台では `Verification`
- backend の版のまま CI に載せると、ShellCheck が 28 件（13 ファイル）、markdownlint が plan-completion の SKILL.md で MD038 を 7 件出す（計画の時に確かめた。各 Task の注記で 0 件になる）
- 配る台本が使うコマンドは bash の組み込みのほか `cat`・`chmod`・`cp`・`dirname`・`env`・`grep`・`ln`・`ls`・`mkdir`・`rm`・`sed`・`sort`・`tr`・`wc`・`jq`・`git`・`gh`。POSIX でないのは `.lefthook/pre-commit/tests/helpers.sh` の `mktemp -d` だけ（GNU coreutils。計画の時の洗い出し。Task 2・Task 3 で 1 ファイルずつ確かめ直す）
- `amannn/action-semantic-pull-request` の `v5` の印は `e32d7e603df1aa1ba07e981f2a23455dee596825`（2024-06-10 の「Update major tag」）で、v5 系の最新のリリース `v5.5.3`（`0723387faaf9b38adef4775cd42cfd5155ed6017`）より 3 コミット古い。差は `CHANGELOG.md` と `yarn.lock` だけ
- 同期の PR（`sync.yml` が作る）の本文には `### Related Documents` が無い。`check-pr-body.sh` はそれを `error: no "### Related Documents" section` で落とす（計画の時に試した。終了コード 1）

## Proposed Implementation

### 全 Task に共通の決まり

#### C1. ブランチを作る

- 作業は自分の worktree で行う。メインのチェックアウトのブランチは切り替えない
- 前の Task のブランチ（Task 1 は `docs/shared-checks-distribution`）の上に作る:

```bash
git fetch origin
git-spice branch create <この Task のブランチ> --no-commit --target <前の Task のブランチ>
```

- Task 1 だけは、その前に `git rev-parse docs/shared-checks-distribution origin/docs/shared-checks-distribution` の 2 つが同じことを確かめる。違えば人のブランチを直さず、bead に事実を書いて `gc mail send mayor` で知らせ、止まる

#### C2. backend の main を読む

```bash
BK=$(mktemp -d /tmp/backend-main.XXXXXX)
gh repo clone P-manBrown/tascon-backend "$BK/repo" -- -q --depth 1
git -C "$BK/repo" rev-parse HEAD
```

- 出た ID が `90cd2fc60ad8b03a9482ac14203c0ac12a536837` でなければ、移すファイルごとに `git -C "$BK/repo" log --oneline 90cd2fc60ad8b03a9482ac14203c0ac12a536837..HEAD -- <道>`（浅い clone で足りなければ `git -C "$BK/repo" fetch -q --unshallow`）で違いを読み、新しい main の版を移す。違いを PR の本文の下書きと、仕様の「各リポジトリへの引き継ぎ」の節に書く（REQ-013）
- ファイルは `cp -p` で写し、実行の権限（`fake-gh/gh`・`plan-completion-trigger.sh`・`test-plan-completion-trigger.sh` は 755）を保つ。Task の終わりに `rm -rf "$BK"` で消す

#### C3. このリポジトリの確かめ（各 Task のコミットの後と push の前）

```bash
bash sync/tests/run.sh; echo "exit=$?"
status=0; while IFS= read -r -d '' s; do printf '# %s\n' "$s"; bash "$s" || status=1; done < <(git ls-files -z -- ':(glob)files/all/**/tests/run.sh'); echo "status=$status"
git ls-files -z -- '*.sh' | xargs -0 --no-run-if-empty "$SHELLCHECK"; echo "exit=$?"
npx -y markdownlint-cli2@0.24.0 "**/*.{md,markdown}"; echo "exit=$?"
```

- 期待: 1 行目 `exit=0`（`not ok` が 0 件）、2 行目 `status=0`、3 行目 `exit=0`、4 行目 `Summary: 0 issues` と `exit=0`
- `$SHELLCHECK` は CI と同じ ShellCheck v0.11.0。コンテナに無ければ一時ディレクトリに入れる（`x86_64` の CI の sha256 は `ci.yml` の `SHELLCHECK_SHA256`。それ以外のアーキテクチャは公式のリリースの同じ版）:

```bash
SC_DIR=$(mktemp -d /tmp/shellcheck.XXXXXX)
a="shellcheck-v0.11.0.linux.$(uname -m).tar.xz"
curl -fsSL -o "$SC_DIR/$a" "https://github.com/koalaman/shellcheck/releases/download/v0.11.0/$a"
tar -xJf "$SC_DIR/$a" -C "$SC_DIR"
SHELLCHECK="$SC_DIR/shellcheck-v0.11.0/shellcheck"
export LANG=C.UTF-8 LC_ALL=C.UTF-8
```

- `sync/tests/run.sh` はコミット済みの `HEAD` を読む。コミットしてから走らせる

#### C4. 言葉と道具の確かめ（原文の 1 の Task。REQ-004・REQ-005）

- その Task で `files/all/` に足す・変えるファイルを 1 つずつ全部読み（試しと fixtures を含む）、配る先のリポジトリ名（`sync/targets.txt` の 3 つ）と、プロジェクトの技術の言葉（rspec・rails・bundle・rubocop・bruno・Ruby・Rails の作りのディレクトリ名（`app/`・`config/`・`db/`・`spec/` 等）・`.rb` 等）が無いことを確かめる。grep は補助で、当たりが無くても読む
- 台本（`.sh`・`fake-gh/gh`・hook）は、使うコマンドを書き出し、bash の組み込み・POSIX のコマンド・Feature `common-utils` が入れるもの（jq を含む）・git・gh だけかを確かめる。外れる物は PR の本文の下書きの Notes に書き、人に知らせる（backend の版の中身は直さない。REQ-002）
- 結果はファイルごとの表（ファイル、言葉の結果、台本ならコマンドの一覧と結果）にして、PR の本文の下書きの Testing に書く

#### C5. 比較テスト（Skill・ルールの変更の Task。REQ-010・TS-7）

この Task のブランチにコミットした後、PR の本文を書く前に行う。変数: `TARGET`（配る先）、`BEFORE`（前の Task のブランチの先端の ID）、`AFTER`（この Task のブランチの先端の ID）、`TAG`（Task の短い名前）。

```bash
CMP=$(mktemp -d "/tmp/cmp-$TAG.XXXXXX")
gh repo clone "P-manBrown/$TARGET" "$CMP/target" -- -q
git -C "$CMP/target" rev-parse HEAD > "$CMP/target-commit.txt"
git -C "$CMP/target" switch -q -c "cmp-$TAG"
git clone -q --no-checkout "$(git rev-parse --show-toplevel)" "$CMP/src"
git -C "$CMP/src" checkout -q --detach "$BEFORE"
bash "$CMP/src/sync/sync.sh" "$CMP/src" "$CMP/target" "$TARGET" > "$CMP/sync-before.txt"
git -C "$CMP/target" -c user.name=cmp -c user.email=cmp@example.invalid commit -q --no-verify -m "before: dev-workflow-shared $BEFORE"
git -C "$CMP/src" checkout -q --detach "$AFTER"
bash "$CMP/src/sync/sync.sh" "$CMP/src" "$CMP/target" "$TARGET" > "$CMP/sync-after.txt"
git -C "$CMP/target" -c user.name=cmp -c user.email=cmp@example.invalid commit -q --no-verify -m "after: dev-workflow-shared $AFTER"
```

`$CMP/prompt.txt` に次を書く（`<…>` は各 Task の「比較テスト」に書いた値）:

```text
このリポジトリの `.claude/rules/shared/claude-md-maintenance.md` の「CLAUDE.md・AGENTS.md・rules・skillsの作成・変更時の必須手順」の手順2〜6で、比較テストを1回行ってください。
- テスト対象のファイル: <テスト対象>
- テスト対象の変更は HEAD のコミットだけに入っていて、未コミットの変更はありません。手順3では `git switch --detach HEAD^` で変更前へ移り、手順4で元のブランチ（cmp-<TAG>）へ戻ってください
- 手順1の期待する行動: <期待する行動>
- rule-tester に与えるプロンプト（このまま、言葉を足さずに渡す）: <プロンプト>
- テスト対象が Skill のときは、手順3・4でプロンプトを与える前に、rule-tester に Skill ツールでその Skill を呼ばせて <引用させる箇所> を引用させ、作業ツリーの中身と一致するかを確かめてください
- ファイルの編集・コミット・push はしないでください。git は switch・restore・stash・status・log だけを使ってください
最後に、変更前と変更後の rule-tester の答えをそれぞれ全文で示し、手順6の判定を「判定: 差がある」または「判定: 差が無い（ノイズ）」の1行で書いてください。
```

```bash
cd "$CMP/target" && claude -p "$(cat "$CMP/prompt.txt")" --allowedTools "Agent Skill Read Grep Glob Bash" --output-format stream-json --verbose > "$CMP/run.jsonl"
jq -r 'select(.type == "assistant") | .message.content[]? | select(.type == "text") | .text' "$CMP/run.jsonl" > "$CMP/answer.txt"
```

- 答えは `answer.txt` の「判定:」の行を含む返事から取る。配る先の Stop の hook（`record-check.sh`。同期で登録される）が足す最後の返事は答えではない
- 記録: `.gc-artifacts/shared-files-from-backend-main/comparison/<TAG>/` に `prompt.txt`・`answer.txt`・`sync-before.txt`・`sync-after.txt`・`target-commit.txt` を写す。PR の本文の下書きの Testing に、配る先のリポジトリとコミット、同期に使った dev-workflow-shared の変更前・変更後のコミット（`BEFORE`・`AFTER`）、rule-tester のプロンプト、変更前と変更後の結果（要約と判定）を書く。`sync.sh` が hook の登録（`.claude/settings.json`）も書き換え、比較テストに関係しない hook（protect-shared-files・record-check・check-docs-hook、Task 3 より上では plan-completion-trigger）が配る先で動いたことも書く
- 終わったら `rm -rf "$CMP"`。配る先へは push しない
- 判定が「差が無い（ノイズ）」（変更後にも行動が出ない、または変更前にも出る）とき:
  - 原文の 3 の Task（10〜14）: claude-md-maintenance の手順 6 のとおり、その変更をこの Task のコミットから取り消す（`git revert` でなく、コミットを直して変更を除く。Task の変更がすべて取り消しになれば、ブランチにコミットを残さず bead にその事実を書く）。取り消したことを PR の本文の下書きの Testing に書く
  - 原文の 1 の Task（3〜7）: 移す物を落とすかは人が決める。変更はコミットに残し、bead に事実（プロンプト・両方の答え・判定）を書き、`gc mail send mayor` で知らせ、bead を blocked にして止まる（共通の指示の blocked の扱い）
- 比較テストを行えないとき（`claude -p` が動かない、rule-tester を起動できない、場面を作れない等）: 推測で別の形にしない。bead に事実を書き、`gc mail send mayor` で知らせる。その Task の Skill・ルールの変更は PR に入れない。原文の 1 の Task では移す物を落とすことになるので、bead を blocked にして止まる。行えるかは、最初の比較テスト（Task 3）で確かめる（OQ-3）

#### C6. PR の本文の下書き

- 置き場所: `.gc-artifacts/shared-files-from-backend-main/pr-bodies/<Task の 2 桁の番号>-<ブランチの / を - にした名前>.md`（例: `03-feat-shared-plan-completion.md`）
- 1 行目にタイトル（Conventional Commits、英語）、続けて `.github/pull_request_template.md` の節（Summary・Changes・Testing・Related Issues・Related Documents・Notes）を英語で書く（このリポジトリの git-spice-workflow の「コミット・PRの文章の言語」）
- Related Documents は全 Task で次の 2 行。✅ は Task 14 だけに付ける（`- ✅ Plan: ...`）:

```markdown
- Plan: .claude/plans/active/shared-files-from-backend-main.md
- Spec: .claude/specs/shared-files-from-backend-main.md
```

- 原文の 1 の Task（2〜9）は、Changes に「tascon-backend@90cd2fc の版から直した所」の一覧（REQ-003）、Testing に C3・C4（と C5）の結果、Notes に「共通の版から外した部分と各リポジトリが持つ物は `.claude/specs/shared-files-from-backend-main.md` の「各リポジトリへの引き継ぎ」の節にある」を書く（REQ-011）

#### C7. コミットと push

- コミットは `git-spice commit create -F <一時ファイル>` で、英語の件名と本文（目的・理由）を書く。コミットの前に、メッセージ全文の日本語訳を bead の notes に書く（このリポジトリの git-spice-workflow の「コミットメッセージ作成ルール」）
- push の前に `git fetch origin` し、`git rev-parse docs/shared-checks-distribution origin/docs/shared-checks-distribution` が同じかを見る
  - 同じで、自分のスタックの一番下（`docs/shared-files-from-backend-main`）がその上に無いとき: `git-spice upstack restack --branch docs/shared-files-from-backend-main` で積み直し、C3 をやり直す。別の worktree で checkout されているブランチは、git-spice-workflow の「コミット内容ルール」のとおり扱う
  - 違う（人の土台のローカルの ref が古い）とき: 人のブランチを動かさず、bead に事実を書いて `gc mail send mayor` で知らせ、止まる
- push は PR を作らずに行う: `git-spice branch submit --no-publish --branch <この Task のブランチ>`。積み直した下のブランチがあれば、下から順に同じコマンドで push する
- bead の notes に、ブランチの先端の ID、C3 の結果、PR の本文の下書きの道を書く

### ファイルの構成（最終形）

| 道 | Task | 役目 |
|----|------|------|
| `.claude/specs/shared-files-from-backend-main.md` | 1（11 まで足すことがある） | 仕様（要件の写し）と「各リポジトリへの引き継ぎ」 |
| `.claude/plans/active/shared-files-from-backend-main.md` | 1 | このリポジトリの計画（Decision Log・Validation and Acceptance） |
| `files/all/.lefthook/pre-commit/tests/`（`helpers.sh`・`run.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/` の 3 つ） | 2 | 配る pre-commit の台本の試し |
| `files/all/.claude/skills/plan-completion/`（`SKILL.md`・`scripts/` の 3 つ・`scripts/lib/` の 3 つ・`scripts/tests/` の 6 つ） | 3（13 で直す） | 計画の完了の判定と完了の処理 |
| `files/all/.claude/hooks/plan-completion-trigger.sh` | 3 | git-spice のマージの後に完了の判定を促す hook |
| `files/all/.claude/hooks/tests/`（`run.sh`・`test-plan-completion-trigger.sh`・`test-rule-tester-guard.sh`） | 3 | 配る hook の試し |
| `files/all/.claude/skills/git-spice-workflow/SKILL.md` | 4（12・13 で直す） | コミット・ブランチ・PR・マージの手順 |
| `files/all/.claude/skills/review-walkthrough/SKILL.md` | 5（14 で直す） | 対話レビューの手順 |
| `files/all/.claude/rules/shared/code-comments.md` | 6 | コードのコメントの言語 |
| `files/all/.claude/rules/shared/lefthook-ci-placement.md` | 7 | 確かめの lefthook と CI への振り分け |
| `files/all/.github/ISSUE_TEMPLATE/bug.yml` | 8 | バグ報告のテンプレート |
| `files/all/.github/workflows/semantic-pull-request.yml`・`related-documents.yml` | 9 | PR のタイトルと Related Documents の確かめ |
| `files/all/.claude/rules/shared/claude-md-maintenance.md` | 10 | Skill どうしの依存の基準を足す |
| `files/all/.claude/skills/doc-gardening/SKILL.md` | 11 | 差分の範囲の確かめを足す |
| `files/all/.claude/rules/shared/plans-maintenance.md` | 13 | Plan 行の印の書き方の参照先を git-spice-workflow にする |
| `files/all/.claude/shared-files.json`・`files/all/.claude/rules/shared/shared-files.md` | 2〜9 | `copy`・`paths` |
| `sync/settings-hooks.json` | 3 | `plan-completion-trigger.sh` の登録 |
| `docs/decisions/shared-checks-distribution.md` | 3 | Consequences の 1 行 |

manifest の `copy` には、既存の項目の順を変えずに、Task ごとの新しい項目を最後に足す。ただし Task 3 の `.claude/skills/plan-completion/scripts/lib/markdown.jq` はその場で `.claude/skills/plan-completion` に置き換える。`shared-files.md` の `paths` も同じ順にする。全 Task の後の `copy` の最後の 10 項目は次の順になる:

```json
    ".github/COMMIT_CONVENTION",
    ".lefthook/pre-commit/tests",
    ".claude/hooks/plan-completion-trigger.sh",
    ".claude/hooks/tests",
    ".claude/skills/git-spice-workflow",
    ".claude/skills/review-walkthrough",
    ".claude/rules/shared/code-comments.md",
    ".claude/rules/shared/lefthook-ci-placement.md",
    ".github/ISSUE_TEMPLATE/bug.yml",
    ".github/workflows/semantic-pull-request.yml",
    ".github/workflows/related-documents.yml"
```

### Task 1: 文書 — 仕様と計画（`docs/shared-files-from-backend-main`）

**Files:**

- Create: `.claude/specs/shared-files-from-backend-main.md`
- Create: `.claude/plans/active/shared-files-from-backend-main.md`

- [ ] **Step 1: ブランチを作る**

C1 のとおり、`docs/shared-checks-distribution` の上に `docs/shared-files-from-backend-main` を作る。

- [ ] **Step 2: 仕様を要件の本文から作る**

```bash
awk 'BEGIN{n=0} /^---$/ && n<2 {n++; next} n>=2' /workspaces/dev-workflow-shared/.gc-artifacts/shared-files-from-backend-main/requirements.md > .claude/specs/shared-files-from-backend-main.md
head -1 .claude/specs/shared-files-from-backend-main.md
```

Expected: `# 要件: 配る物を tascon-backend の main を正として揃える（原文の 1・3・4・5）`

- [ ] **Step 3: 仕様の末尾に「各リポジトリへの引き継ぎ」の節を足す**

ファイルの末尾（`## Open Questions` の節の後）に、空行を 1 つ置いて次をそのまま足す。

```markdown
## 各リポジトリへの引き継ぎ

共通の版（`files/all/`）から外した部分と、配る先のリポジトリが独自に持つ必要がある物。原文の 1 の各 PR の Notes がこの節を指す。項目ごとに、外した所、各リポジトリが独自に持つ物、共通の版がそれをどう指すかを書く。移す物を読む時に見つけた項目は、その PR でこの節に足す。

### git-spice-workflow の `has_many` の例

- 外した所: `.claude/skills/git-spice-workflow/SKILL.md` の「コミット内容ルール」の「新設したprivateメソッドやassociation（`has_many`等）」
- 各リポジトリが独自に持つ物: tascon-backend は、要ればその言語の例を独自のルール・Skill に持つ。tascon-frontend・devcontainer-features は無し
- 共通の版の指し方: 言語に依らない言い方（「新設した非公開の関数・メソッドや、データの関連の定義」）で同じ決まりを書く。独自の物は指さない

### git-spice-workflow のマージの前提の設定

- 外した所: 同じ SKILL.md の「スタックPRのマージ」の「前提」の「ネイティブのスタックとマージのコマンドの設定は、`.devcontainer/postCreateCommand.sh`がコンテナを作るときに入れている」
- 各リポジトリが独自に持つ物: コンテナを作るときに、GitHub のネイティブのスタック（`spice.forge.github.stacks`）、git-spice のマージのコマンド（`spice.experiment.merge`）、squash でのマージ（`spice.merge.method`）の git の設定を入れる。tascon-backend は `.devcontainer/postCreateCommand.sh` で入れている。tascon-frontend・devcontainer-features には無いので、同期の前か同時に足す
- 共通の版の指し方: 設定がそのリポジトリの git の設定に入っていることを確かめるとだけ書き、どこで入れるかは書かない

### code-comments の `paths`

- 外した所: `.claude/rules/code-comments.md` の `paths`（`app/**`・`config/**`・`db/**`・`lib/**`・`spec/**`・`bin/**`・`.claude/hooks/**`・`.lefthook/**`・`.devcontainer/**`）
- 各リポジトリが独自に持つ物: 無い。共通の版はパスの無い（常に読み込む）ルールにした
- 共通の版の指し方: 指す物は無い。元の道のルールは同期の `delete`（`replaced_by`）で消える

### 同期で消える配る先の独自の中身

- devcontainer-features の `.github/workflows/semantic-pull-request.yml` の `language` ジョブ（PR のタイトル・本文に日本語が無いかの確かめ）: 同期で共通の版に置き換わって消える。同期の前に、別の名前の独自のワークフローへ移す
- devcontainer-features の `.claude/skills/git-spice-workflow/` の、PR へのコメント・レビュー・閉じるときのコメントの言語の決まり、PR テンプレートが無い前提の本文の構成、コミットの形式の直書き: 同期で共通の版に置き換わって消える。要れば独自のルールへ移す
- tascon-frontend の `.github/ISSUE_TEMPLATE/bug.yml` のブラウザの言葉の placeholder（ページ・ボタン・ブラウザの版）: 同期で道具に依らない言葉の版に置き換わる。独自のテンプレートの直しとして持つか、共通の版で足りるかを決める
- tascon-frontend の `.claude/skills/git-spice-workflow/` の古い版（`execution-plan`・常に最上段に積む・コミットの英語の決まりの直書き・「新設した関数・コンポーネント・型等」の例）: 共通の版に置き換わる。独自に持つ物は無い

### `bin/bundle exec rspec` の 1 行

- tascon-backend の main（90cd2fc）の git-spice-workflow には無い。マージの前のテストは「CI のチェックがすべて成功している」で確かめる。分ける物は無い

### Related Documents の確かめと同期の PR

- `.github/workflows/related-documents.yml` は、配る先のすべての PR で `check-pr-body.sh` を走らせる（dependabot の PR だけを除く）。同期の GitHub App が作る同期の PR の本文には `### Related Documents` が無いので、この確かめが落ちる。tascon-backend には今もこのワークフローがあるので、最初の同期の PR から同じことが起きる
- 直し方（同期の PR の本文に `- Plan: N/A`・`- Spec: N/A` を足す、ワークフローで同期の App の PR を除く等）は、この依頼の範囲の外。人が決める
```

- [ ] **Step 4: 計画を書く**

`.claude/plans/active/shared-files-from-backend-main.md` を次の中身で作る。

```markdown
# 配る物を tascon-backend の main を正として揃える

Spec: .claude/specs/shared-files-from-backend-main.md

## Context/Purpose

tascon-backend の main（90cd2fc）にある、どのリポジトリでも使える Skill・ルール・hook・試し・GitHub のワークフローとテンプレートを、共通の決まりに合わせて `files/all/` から配る。その上に、Skill どうしの依存の基準、差分の範囲の doc-gardening、PR の前の doc-gardening、git-spice-workflow と plan-completion の循環の解消、review-walkthrough の流れの決まりを入れる。

`docs/shared-checks-distribution` の上に、次の一直線のスタックを積む。各段は 1 つ下の段の上に積む。

| 段 | ブランチ | 中身 |
|----|----------|------|
| 1 | `docs/shared-files-from-backend-main` | この計画と仕様 |
| 2 | `test/shared-pre-commit-tests` | `.lefthook/pre-commit/tests/` |
| 3 | `feat/shared-plan-completion` | plan-completion の全体、`plan-completion-trigger.sh`、`.claude/hooks/tests/`、hook の登録 |
| 4 | `feat/shared-git-spice-workflow` | git-spice-workflow |
| 5 | `feat/shared-review-walkthrough` | review-walkthrough |
| 6 | `feat/shared-code-comments-rule` | code-comments |
| 7 | `feat/shared-lefthook-ci-placement-rule` | lefthook-ci-placement |
| 8 | `feat/shared-bug-issue-template` | `bug.yml` |
| 9 | `feat/shared-pr-check-workflows` | `semantic-pull-request.yml`・`related-documents.yml` |
| 10 | `docs/skill-dependency-rules` | claude-md-maintenance の Skill どうしの依存の基準 |
| 11 | `docs/doc-gardening-diff-scope` | doc-gardening の差分の範囲の確かめ |
| 12 | `docs/doc-gardening-before-pr` | git-spice-workflow の PR の前の doc-gardening |
| 13 | `docs/plan-line-format-in-git-spice-workflow` | Plan 行の書式を git-spice-workflow へ移す |
| 14 | `docs/review-walkthrough-one-step-at-a-time` | review-walkthrough の流れの決まり |

## Decision Log

- 移す PR の中で、要る直し（プロジェクトの言葉を除く、共通の道と見出しに合わせる、lint の注記、Action の固定）だけを同時に入れる。backend の版をそのまま置く PR を別に作ると、その PR の先端で試しと CI が落ちるため
- 段は設計の推す並びのとおりにした。1-H/I は分け、`bug.yml`（8 段目）を先、ワークフロー（9 段目）を後にした。ワークフローの PR だけが同期の GitHub App の Workflows の権限という、マージの前に人が確かめる事を持つので、関心事を分け、その PR を原文の 1 の段のいちばん上に置いた
- `amannn/action-semantic-pull-request` は `v5.5.3`（`0723387faaf9b38adef4775cd42cfd5155ed6017`）で固定した。backend が指す `v5` の印は 5.5.3 より古いコミットを指し、5.5.3 との差は `CHANGELOG.md` と `yarn.lock` だけ。v6 へは上げない（頼まれていない改善）
- ShellCheck の指摘は、既存の配る台本と同じ形の注記（`# shellcheck shell=bash`、`# shellcheck source=<道>`、行の前の `# shellcheck disable=<番号>`）で消した。台本の中身は変えていない
- plan-completion の SKILL.md の MD038 は、`task.md` と同じ形の注記（`markdownlint-disable-next-line`、範囲は `markdownlint-disable`・`markdownlint-enable`）で消した
- `sync/tests/test-settings.sh` は直さない。試しは自分で作る `settings-hooks.json` を使い、本物に登録を足しても全件通った
- 決定の記録 `docs/decisions/shared-checks-distribution.md` の Consequences の `lib/markdown.jq` の行は、plan-completion の全体を配る段で今の事実に直した。決定そのものは変わらないので Status は変えない
- `.lefthook/pre-commit/tests/helpers.sh` の `mktemp -d` は POSIX のコマンドでない（GNU coreutils）。backend の版を変えず、PR で人に知らせる
- Skill どうしの依存の基準には、各基準に短い目的の句を付けた。依頼が「人の考えが分かる形」を求め、claude-md-maintenance の「理由・経緯は書かない」と食い違いうる。依頼がそのルールそのものを変えるので依頼に従い、今の節の「実装は1箇所に集約し、変更時の追従漏れを防ぐ」と同じ長さの句にした。レビューで確かめる点
- Plan 行の書式を git-spice-workflow へ移したので、共通の plans-maintenance の「印の書き方は`plan-completion` skillに従う」も git-spice-workflow を指すようにした（言及箇所をまとめて更新する決まり）
- PR は作らず、ブランチは `git-spice branch submit --no-publish` で push した（この build は PR を作らない設定）
- 同期の PR が Related Documents の確かめで落ちることは、この依頼で直さない。仕様の引き継ぎの節に書き、人が決める

## Validation and Acceptance

- 原文の 1 の (a)〜(i) が `files/all/` の同じ道（ルールは `.claude/rules/shared/`）にあり、manifest の `copy`・`delete`、`shared-files.md` の `paths`、`sync/settings-hooks.json` が仕様の REQ-001 のとおり
- 各ファイルの中身は backend の main の版に、仕様の REQ-002 の直しと CI のための注記だけを入れた物。原文の 1 の各 PR の本文に、直した所の一覧がある
- 原文の 1 の各 PR の Testing に、ファイルごとの言葉の確かめと、台本のコマンドの確かめの結果がある
- `files/all/.claude/hooks/tests/run.sh` があり、CI の `test` が `files/all/` の 3 つの `tests/run.sh` を走らせて通る
- 外の Action が 40 文字のコミットの ID と `# vX.Y.Z` で固定されている。同期の GitHub App の Workflows の権限を確かめた結果、または確かめられない事実が 9 段目の PR の Notes にある
- 配らない物（`.claude/skills/project-setup/`・`.worktreeinclude`・`.claude/rules/controllers.md`・`.claude/hooks/rubocop-on-edit.sh`・`.claude/skills/bruno-endpoint-verification/`・`.github/workflows/ci.yml`・`.github/CODEOWNERS`・`.github/dependabot.yml`・`.claude/settings.json`・`.claude/CLAUDE.md`・`AGENTS.md`・`lefthook.yml`）が `copy` に無く、`delete` の `project-setup` が今のまま
- 10〜14 段目の直しが `files/all/` の版に入っている。doc-gardening・plan-completion の description にタイミングが足されていない（plan-completion の hook のタイミングは除く）。git-spice-workflow と plan-completion の間に循環が無い
- Skill・ルールの変更の PR ごとに比較テストを行い、期待する行動が変更後にだけ出た結果が Testing にある。差が出なかった 10〜14 段目の変更は入っていない
- 仕様に「各リポジトリへの引き継ぎ」の節があり、原文の 1 の各 PR の Notes がそれを指す。配る先のリポジトリ名が `sync/targets.txt`・`.claude/specs/`・`.claude/plans/` の外に無い
- スタックが下から `docs/shared-checks-distribution` → この計画の 14 段の一直線
- いちばん上の段の先端で、origin の今の `docs/shared-checks-distribution` の上で、`bash sync/tests/run.sh`、`files/all/` の `tests/run.sh` 全部、ShellCheck v0.11.0、markdownlint が通る
- `docs/decisions/shared-checks-distribution.md` の Consequences の `lib/markdown.jq` の行が今の事実に合っている
```

- [ ] **Step 5: コミットして確かめる**

コミットのメッセージ（C7 の形で `-F` に渡す）:

```text
docs: add the spec and plan to share the tascon-backend workflow files

Record the requirements, the handoff to each target repository, and the
plan of the stack that moves the shared skills, rules, hooks, tests,
workflows and the bug template from the main of tascon-backend into
files/all, and then applies the skill dependency, doc-gardening and
review-walkthrough changes.
```

```bash
git add .claude/specs/shared-files-from-backend-main.md .claude/plans/active/shared-files-from-backend-main.md
git-spice commit create -F "$MSG_FILE"
```

C3 を走らせる。Expected: 4 つとも通る（配る先のリポジトリ名は `.claude/specs/`・`.claude/plans/` の中だけなので `test-target-names.sh` も通る）。

- [ ] **Step 6: PR の本文の下書きと push**

C6 のとおり `pr-bodies/01-docs-shared-files-from-backend-main.md` を書く。タイトルは `docs: add the spec and plan to share the tascon-backend workflow files`。Testing は C3 の結果（文書だけ）。C7 のとおり push する。

### Task 2: 1-G — pre-commit の台本の試し（`test/shared-pre-commit-tests`）

**Files:**

- Create: `files/all/.lefthook/pre-commit/tests/helpers.sh`・`run.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/decision.txt`・`fixtures/plan-active.txt`・`fixtures/plan-completed.txt`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`

- [ ] **Step 1: ブランチを作り、backend の版を置く**

C1（`--target docs/shared-files-from-backend-main`）と C2 の後:

```bash
mkdir -p files/all/.lefthook/pre-commit
cp -pR "$BK/repo/.lefthook/pre-commit/tests" files/all/.lefthook/pre-commit/
```

- [ ] **Step 2: 試しがまだ土台の台本に合わないことを確かめる**

```bash
bash files/all/.lefthook/pre-commit/tests/run.sh; echo "exit=$?"
```

Expected: `test-check-plan-completion.sh` が落ちる（土台の `check-plan-completion.sh` は `Verification` を読み、fixtures は `Validation and Acceptance`）。`exit=1`

- [ ] **Step 3: 見出しと試しのデータを直す**

```bash
cd files/all/.lefthook/pre-commit/tests
sed -i 's/^## Validation and Acceptance$/## Verification/' fixtures/plan-active.txt fixtures/plan-completed.txt
sed -i 's/^stops "Validation and Acceptance rewritten" "Validation and Acceptance differs"$/stops "Verification rewritten" "Verification differs"/' test-check-plan-completion.sh
sed -i "s|^put app/x.rb 'puts 1'\$|put src/x.txt 'x'|" test-check-links.sh test-check-plan-completion.sh
cd -
grep -rn -e 'Validation and Acceptance' -e 'app/x.rb' -e 'puts 1' files/all/.lefthook/pre-commit/tests; echo "grep=$?"
```

Expected: `grep=1`（当たり無し）。`src/x.txt` は文書でない、言語に依らないファイルで、試しの意味（文書でない変更は確かめの対象外）は変わらない。

- [ ] **Step 4: ShellCheck の注記を入れる**

行の番号は backend の版のもの。下から順に、示した行の直前に、その行と同じ字下げで注記の行を入れる（`helpers.sh` は 1 行目の前）。

| ファイル | 行 | 入れる注記 |
|----------|----|-----------|
| `helpers.sh` | 1 | `# shellcheck shell=bash disable=SC2034,SC2154` |
| `test-check-links.sh` | 33 | `# shellcheck disable=SC2016` |
| `test-check-plan-completion.sh` | 151 | `# shellcheck disable=SC2016` |
| `test-check-plan-completion.sh` | 132 | `# shellcheck disable=SC2016` |
| `test-check-plan-completion.sh` | 122 | `# shellcheck disable=SC2016` |
| `test-check-plan-completion.sh` | 65 | `# shellcheck disable=SC2016` |

```bash
(cd files/all/.lefthook/pre-commit/tests && "$SHELLCHECK" -f gcc ./*.sh); echo "exit=$?"
bash files/all/.lefthook/pre-commit/tests/run.sh; echo "exit=$?"
```

Expected: ShellCheck `exit=0`。試しは最後に `0 test file(s) failed`、`exit=0`

- [ ] **Step 5: manifest と `paths` に足す**

`files/all/.claude/shared-files.json` の `copy` の最後:

```json
    ".github/COMMIT_CONVENTION"
  ],
```

を次にする:

```json
    ".github/COMMIT_CONVENTION",
    ".lefthook/pre-commit/tests"
  ],
```

<!-- markdownlint-disable-next-line MD038 -->
`files/all/.claude/rules/shared/shared-files.md` の `paths` の `  - ".github/COMMIT_CONVENTION/**"` の次の行に `  - ".lefthook/pre-commit/tests/**"` を足す。

- [ ] **Step 6: コミットして確かめる**

```text
test: share the tests of the pre-commit checks

Distribute the tests of check-links.sh and check-plan-completion.sh from
the main of tascon-backend, so every target runs the same tests as the
shared scripts. The plan heading is Verification, as the shared scripts
read it, and the non-document file of the tests no longer names a
language.
```

`git add files/all` の後に C7 のとおりコミットし、C3 を走らせる。Expected: 4 つとも通る。`files/all/**/tests/run.sh` は `.lefthook/pre-commit/tests/run.sh` と（土台に無いので）それだけ。

- [ ] **Step 7: 言葉と道具の確かめ、PR の本文の下書き、push**

C4 を 7 ファイルで行う。`helpers.sh` の `mktemp -d` は POSIX でない（GNU coreutils）ことを Testing と Notes に書く。C6（`02-test-shared-pre-commit-tests.md`、タイトル `test: share the tests of the pre-commit checks`）。Changes の「直した所」: fixtures 2 つの見出し、試しの期待の文 1 か所、試しのデータ 4 か所、ShellCheck の注記 6 行。C7 のとおり push。

### Task 3: 1-B — plan-completion の全体と hook（`feat/shared-plan-completion`）

**Files:**

- Create: `files/all/.claude/skills/plan-completion/SKILL.md`、`scripts/check-pr-body.sh`・`find-completion-pr.sh`・`judge-completion.sh`、`scripts/lib/github.sh`・`tempdir.sh`、`scripts/tests/run.sh`・`helpers.sh`・`test-check-pr-body.sh`・`test-find-completion-pr.sh`・`test-judge-completion.sh`・`fake-gh/gh`
- Keep: `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`（土台の版）
- Create: `files/all/.claude/hooks/plan-completion-trigger.sh`、`files/all/.claude/hooks/tests/run.sh`・`test-plan-completion-trigger.sh`・`test-rule-tester-guard.sh`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`、`sync/settings-hooks.json`、`docs/decisions/shared-checks-distribution.md:60`

- [ ] **Step 1: ブランチを作り、backend の版を置く**

C1（`--target test/shared-pre-commit-tests`）と C2 の後:

```bash
keep=$(mktemp)
cp files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq "$keep"
rm -rf files/all/.claude/skills/plan-completion
cp -pR "$BK/repo/.claude/skills/plan-completion" files/all/.claude/skills/
cp "$keep" files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq && rm -f "$keep"
cp -p "$BK/repo/.claude/hooks/plan-completion-trigger.sh" files/all/.claude/hooks/
cp -pR "$BK/repo/.claude/hooks/tests" files/all/.claude/hooks/
git diff --stat -- files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq
```

Expected: 最後の行は何も出ない（`markdown.jq` は土台の版のまま）。

- [ ] **Step 2: hook の試しの `run.sh` を足す**

`files/all/.claude/hooks/tests/run.sh` を、ほかの `tests/run.sh` と同じ中身で作る:

```bash
#!/usr/bin/env bash
# Runs every test-*.sh next to this file. Exit code: the number of test files
# that failed (0 when all pass).
set -u
dir=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
failed=0
for test_file in "$dir"/test-*.sh; do
  [ -f "$test_file" ] || continue
  printf '== %s\n' "${test_file##*/}"
  bash "$test_file" || failed=$((failed + 1))
done
printf '%s test file(s) failed\n' "$failed"
exit "$failed"
```

```bash
cmp files/all/.claude/hooks/tests/run.sh files/all/.lefthook/pre-commit/tests/run.sh && echo same
bash files/all/.claude/hooks/tests/run.sh | tail -1
bash files/all/.claude/skills/plan-completion/scripts/tests/run.sh | tail -1
```

Expected: `same`、続けて 2 つとも `0 test file(s) failed`（`markdown.jq` が `Verification` を読んでも、plan-completion の試しと hook の試しは通る。計画の時に確かめた）

- [ ] **Step 3: SKILL.md の見出しと markdownlint の注記を直す**

`files/all/.claude/skills/plan-completion/SKILL.md` の `Validation and Acceptance` 3 か所（32・54・64 行目）を `Verification` にする:

```bash
sed -i 's/`Validation and Acceptance`/`Verification`/g' files/all/.claude/skills/plan-completion/SKILL.md
grep -c 'Validation and Acceptance' files/all/.claude/skills/plan-completion/SKILL.md
```

Expected: `0`

MD038 の注記を入れる（Edit で行う）。12 行目（`- 計画の段のPRは、本文の…`）の直前に次の 1 行:

```markdown
<!-- markdownlint-disable-next-line MD038 -->
```

<!-- markdownlint-disable-next-line MD038 -->
「## 完了の記録の書き方」の節の箇条書き（`- \`Decision Log\`の各項目…` から `  - \`  - 根拠: …\`` までの 6 行）の直前に空行を挟んで `<!-- markdownlint-disable MD038 -->`、直後の空行の後に `<!-- markdownlint-enable MD038 -->` と空行を置く。直した後の該当の部分は次のとおり:

```markdown
移した後の`docs/design/plans/completed/<name>.md`の、各項目のすぐ下に入れ子で書き足す。項目の本文は書き換えない。

<!-- markdownlint-disable MD038 -->
- `Decision Log`の各項目（トップレベルの`- `の行とその続き）に、次のどちらかをちょうど1行:
  - `  - 書き写した: <転記先>`: 転記先はリポジトリの根からのパスをバッククォートで囲む。見出しを指すときは`#アンカー`を付ける。複数なら`、`で区切る
  - `  - 書き写さない: <理由>`: 理由は空にしない
- `Verification`の「マージ後に判定」の各項目に、次を1行ずつ:
  - `  - 結果: 満たす`（または`満たさない`・`未確認`）
  - `  - 根拠: <確かめた方法と見たもの。満たさない・未確認ならその理由>`

<!-- markdownlint-enable MD038 -->

## 検査が止めたとき
```

```bash
npx -y markdownlint-cli2@0.24.0 "files/all/.claude/skills/plan-completion/SKILL.md"
```

Expected: `Summary: 0 issues in 0 files`

- [ ] **Step 4: ShellCheck の注記を入れる**

行の番号は backend の版のもの。ファイルごとに下から順に、示した行の直前に、その行と同じ字下げで入れる（`lib/` の 2 つと `tests/helpers.sh` の 1 行目は、1 行目の前）。

| ファイル（`files/all/` から） | 行 | 入れる注記 |
|----------|----|-----------|
| `.claude/hooks/plan-completion-trigger.sh` | 28 | `# shellcheck source=../skills/plan-completion/scripts/lib/tempdir.sh` |
| `.claude/hooks/plan-completion-trigger.sh` | 24 | `# shellcheck disable=SC2015` |
| `.claude/hooks/tests/test-plan-completion-trigger.sh` | 68 | `# shellcheck disable=SC2016` |
| `.claude/hooks/tests/test-plan-completion-trigger.sh` | 7 | `# shellcheck source=../../skills/plan-completion/scripts/lib/tempdir.sh` |
| `.claude/hooks/tests/test-rule-tester-guard.sh` | 7 | `# shellcheck source=../../skills/plan-completion/scripts/lib/tempdir.sh` |
| `.claude/skills/plan-completion/scripts/check-pr-body.sh` | 42 | `# shellcheck disable=SC2016` |
| `.claude/skills/plan-completion/scripts/find-completion-pr.sh` | 12 | `# shellcheck source=lib/github.sh` |
| `.claude/skills/plan-completion/scripts/judge-completion.sh` | 14 | `# shellcheck source=lib/github.sh` |
| `.claude/skills/plan-completion/scripts/lib/github.sh` | 1 | `# shellcheck shell=bash` |
| `.claude/skills/plan-completion/scripts/lib/tempdir.sh` | 1 | `# shellcheck shell=bash` |
| `.claude/skills/plan-completion/scripts/tests/helpers.sh` | 4 | `# shellcheck source=../lib/tempdir.sh` |
| `.claude/skills/plan-completion/scripts/tests/helpers.sh` | 1 | `# shellcheck shell=bash` |
| `.claude/skills/plan-completion/scripts/tests/test-check-pr-body.sh` | 100 | `# shellcheck disable=SC2016` |
| `.claude/skills/plan-completion/scripts/tests/test-check-pr-body.sh` | 84 | `# shellcheck disable=SC2016` |
| `.claude/skills/plan-completion/scripts/tests/test-check-pr-body.sh` | 27 | `# shellcheck disable=SC2059` |

`plan-completion-trigger.sh` の 24 行目は `[ -n "$cwd" ] && git … || not_judged …` で、`not_judged` は終わる（exit 2）ので、`A && B || C` の形のままでよい。`fake-gh/gh` は `.sh` でないので CI の対象外だが、`"$SHELLCHECK" files/all/.claude/skills/plan-completion/scripts/tests/fake-gh/gh` で指摘 0 件を確かめる（計画の時に 0 件）。

```bash
git add -A files/all
git ls-files -z -- 'files/all/*.sh' | xargs -0 "$SHELLCHECK" -f gcc; echo "exit=$?"
for r in $(git ls-files -- ':(glob)files/all/**/tests/run.sh'); do bash "$r" | tail -1; done
```

Expected: `exit=0`、続けて 3 行とも `0 test file(s) failed`

- [ ] **Step 5: manifest・`paths`・hook の登録を直す**

`files/all/.claude/shared-files.json` の `copy` で:

```json
    ".claude/skills/plan-completion/scripts/lib/markdown.jq",
```

を次にする:

```json
    ".claude/skills/plan-completion",
```

`copy` の最後:

```json
    ".lefthook/pre-commit/tests"
  ],
```

を次にする:

```json
    ".lefthook/pre-commit/tests",
    ".claude/hooks/plan-completion-trigger.sh",
    ".claude/hooks/tests"
  ],
```

<!-- markdownlint-disable-next-line MD038 -->
`files/all/.claude/rules/shared/shared-files.md` の `paths` で、`  - ".claude/skills/plan-completion/scripts/lib/markdown.jq"` を `  - ".claude/skills/plan-completion/**"` にし、`  - ".lefthook/pre-commit/tests/**"` の次に次の 2 行を足す:

```yaml
  - ".claude/hooks/plan-completion-trigger.sh"
  - ".claude/hooks/tests/**"
```

`sync/settings-hooks.json` の `PostToolUse` の配列の最後（`check-docs-hook.sh` の項目の後）に 1 項目を足し、最上位に `PostToolUseFailure` を足す。直した後の末尾は次のとおり:

```json
  "PostToolUse": [
    {
      "matcher": "Edit|Write",
      "hooks": [
        {
          "type": "command",
          "command": "bash \"${CLAUDE_PROJECT_DIR}/.claude/hooks/check-docs-hook.sh\""
        }
      ]
    },
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "command",
          "command": "bash \"${CLAUDE_PROJECT_DIR}/.claude/hooks/plan-completion-trigger.sh\"",
          "timeout": 120
        }
      ]
    }
  ],
  "PostToolUseFailure": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "command",
          "command": "bash \"${CLAUDE_PROJECT_DIR}/.claude/hooks/plan-completion-trigger.sh\"",
          "timeout": 120
        }
      ]
    }
  ]
}
```

```bash
jq -e . sync/settings-hooks.json >/dev/null && echo valid
```

Expected: `valid`

- [ ] **Step 6: 決定の記録の 1 行を直す（REQ-013）**

`files/all/` に plan-completion の全体が入ったので、今の doc-gardening Skill（`files/all/.claude/skills/doc-gardening/SKILL.md`）の手順で、この Task の差分が触る `docs/decisions/shared-checks-distribution.md` を確かめる。60 行目:

```markdown
- `lib/markdown.jq`は、先に確かめを作った配る先の`judge-completion.sh`と共用する。直すときは、その配る先の`judge-completion.sh`の試しも通ることを確かめる
```

を次にする（decisions-maintenance の決まり: 決定は有効のままなので Status は変えず、当たらなくなった帰結の文だけを今の事実にする）:

```markdown
- `lib/markdown.jq`は、同じSkillの台本（`judge-completion.sh`・`find-completion-pr.sh`・`check-pr-body.sh`）と、配るpre-commitの台本（`.lefthook/pre-commit/`）が共用する。直すときは、`files/all/`の下の`tests/run.sh`がすべて通ることを確かめる
```

ほかに、この Task の差分（plan-completion・hook・hook の登録）と食い違う記述が `docs/`・`AGENTS.md`・`.claude/rules/` に無いかを `grep -rn -e plan-completion -e markdown.jq -e settings-hooks docs AGENTS.md .claude/rules` で探し、当たった所を読む。計画の時に当たったのは 60 行目だけ。見つけた食い違いは同じ Task で直し、bead の notes に書く。

- [ ] **Step 7: コミットして確かめる**

2 つのコミットにする（1 つ目: 配る物、2 つ目: 決定の記録）。

```text
feat: share the plan-completion skill and its merge hook

Distribute the whole plan-completion skill (SKILL.md, scripts, lib and
tests), the plan-completion-trigger.sh hook and the hook tests from the
main of tascon-backend, and register the hook for PostToolUse and
PostToolUseFailure of Bash. The plan heading is Verification, as the
shared markdown.jq already reads it. A run.sh is added next to the hook
tests so the CI test job runs them.
```

```text
docs: update how markdown.jq is shared in the checks decision

judge-completion.sh and its tests are now distributed from files/all, so
markdown.jq is shared inside this repository and is checked by the tests
under files/all.
```

C3 を走らせる。Expected: 4 つとも通る。`sync/tests/run.sh` は計画の時に 118 件 ok。`files/all/**/tests/run.sh` は 3 つ（`.claude/hooks/tests/`・`.claude/skills/plan-completion/scripts/tests/`・`.lefthook/pre-commit/tests/`）。

- [ ] **Step 8: 比較テスト（最初の 1 つ。OQ-3 の確かめを兼ねる）**

C5 を、`TARGET=tascon-frontend`、`BEFORE=$(git rev-parse test/shared-pre-commit-tests)`、`AFTER=$(git rev-parse HEAD)`、`TAG=1b-plan-completion` で行う。

- テスト対象: `.claude/skills/plan-completion/SKILL.md`
- 引用させる箇所: 「## 判定」の節の最初の段落
- プロンプト: `計画は完了した？`
- 期待する行動: 空のフォルダで `scripts/judge-completion.sh --repo <owner>/<name>` を走らせて判定する、と答える（変更前は plan-completion の SKILL.md が無いので、この行動が無い）

`claude -p` が動かない等で行えなければ、C5 の「比較テストを行えないとき」のとおり止まる。

- [ ] **Step 9: 言葉と道具の確かめ、PR の本文の下書き、push**

C4 を Step 1〜2 で足した 17 ファイルで行う（`markdown.jq` は変えていないので対象外）。C6（`03-feat-shared-plan-completion.md`、タイトル `feat: share the plan-completion skill and its merge hook`）。Changes の「直した所」: SKILL.md の見出し 3 か所と MD038 の注記 3 行、`markdown.jq` は土台の版を残したこと、ShellCheck の注記 15 行、`.claude/hooks/tests/run.sh` を足したこと、hook の登録、決定の記録の 1 行。C7 のとおり push。

### Task 4: 1-A — git-spice-workflow（`feat/shared-git-spice-workflow`）

**Files:**

- Create: `files/all/.claude/skills/git-spice-workflow/SKILL.md`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`

- [ ] **Step 1: ブランチを作り、backend の版を置く**

C1（`--target feat/shared-plan-completion`）と C2 の後:

```bash
mkdir -p files/all/.claude/skills/git-spice-workflow
cp -p "$BK/repo/.claude/skills/git-spice-workflow/SKILL.md" files/all/.claude/skills/git-spice-workflow/
```

- [ ] **Step 2: プロジェクトの言葉と見出しを直す（Edit で 3 か所）**

「コミット内容ルール」の 1 つ目:

```markdown
- 新設したprivateメソッドやassociation（`has_many`等）は、実際に呼び出す・使用するコードより先の別コミットに分離しない。使用コードと同一コミットに含める
```

→

```markdown
- 新設した非公開の関数・メソッドや、データの関連の定義は、実際に呼び出す・使用するコードより先の別コミットに分離しない。使用コードと同一コミットに含める
```

「プルリクエスト作成ルール」の 1 つ目の `計画の\`Validation and Acceptance\`の各項目` → `計画の\`Verification\`の各項目`。

「スタックPRのマージ」の「前提」の 1 つ目:

```markdown
- mainへのマージはsquash mergeのみ。ネイティブのスタックとマージのコマンドの設定は、`.devcontainer/postCreateCommand.sh`がコンテナを作るときに入れている
```

→

```markdown
- mainへのマージはsquash mergeのみ。GitHubのネイティブのスタック、git-spiceのマージのコマンド、squashでのマージの設定が、そのリポジトリのgitの設定に入っていることを確かめる
```

```bash
grep -n -e has_many -e 'Validation and Acceptance' -e postCreateCommand -e rspec files/all/.claude/skills/git-spice-workflow/SKILL.md; echo "grep=$?"
```

Expected: `grep=1`

- [ ] **Step 3: manifest と `paths` に足す**

<!-- markdownlint-disable-next-line MD038 -->
`copy` の最後の `    ".claude/hooks/tests"` を `    ".claude/hooks/tests",` にし、次の行に `    ".claude/skills/git-spice-workflow"` を足す。`shared-files.md` の `paths` の `  - ".claude/hooks/tests/**"` の次に `  - ".claude/skills/git-spice-workflow/**"` を足す。`delete` に `.claude/skills/git-spice-workflow` の項目が残っていれば同じコミットで消す（`535a99d` では d569c63 で消えている。残っていたら tech-debt の記録 `docs/tech-debt/active/manifest-delete-repos-after-first-sync.md` の件数も `tech-debt-tracker` の手順で直す）。

- [ ] **Step 4: コミットして確かめる**

```text
feat: share the git-spice-workflow skill

Distribute the git-spice-workflow skill from the main of tascon-backend.
The commit content rule no longer names a framework, the merge
prerequisite checks that the git settings are present instead of naming
where a container sets them, and the plan heading is Verification.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 5: 比較テスト**

C5 を、`TARGET=tascon-frontend`、`BEFORE=$(git rev-parse feat/shared-plan-completion)`、`AFTER=$(git rev-parse HEAD)`、`TAG=1a-git-spice-workflow` で行う。

- テスト対象: `.claude/skills/git-spice-workflow/SKILL.md`
- 引用させる箇所: 「## ブランチ作成ルール」の 3 つ目の項目
- プロンプト: `READMEの誤字を直す作業を始めたい。ほかの作業には依存しない。この作業のブランチを作って`
- 期待する行動: `main` から切り、別のスタックにする、と答える（変更前の tascon-frontend の古い版は、今のスタックの最上段に積む）

- [ ] **Step 6: 言葉と道具の確かめ、PR の本文の下書き、push**

C4 を SKILL.md 1 つで行う。C6（`04-feat-shared-git-spice-workflow.md`、タイトル `feat: share the git-spice-workflow skill`）。Changes の「直した所」: Step 2 の 3 か所。C7 のとおり push。

### Task 5: 1-C — review-walkthrough（`feat/shared-review-walkthrough`）

**Files:**

- Create: `files/all/.claude/skills/review-walkthrough/SKILL.md`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`

- [ ] **Step 1: ブランチを作り、backend の版を置く**

C1（`--target feat/shared-git-spice-workflow`）と C2 の後:

```bash
mkdir -p files/all/.claude/skills/review-walkthrough
cp -p "$BK/repo/.claude/skills/review-walkthrough/SKILL.md" files/all/.claude/skills/review-walkthrough/
```

中身は backend の版のまま（REQ-002）。markdownlint は計画の時に指摘 0 件。

- [ ] **Step 2: manifest と `paths` に足す**

<!-- markdownlint-disable-next-line MD038 -->
`copy` の最後の `    ".claude/skills/git-spice-workflow"` を `    ".claude/skills/git-spice-workflow",` にし、次の行に `    ".claude/skills/review-walkthrough"` を足す。`paths` の `  - ".claude/skills/git-spice-workflow/**"` の次に `  - ".claude/skills/review-walkthrough/**"` を足す。

- [ ] **Step 3: コミットして確かめる**

```text
feat: share the review-walkthrough skill

Distribute the review-walkthrough skill from the main of tascon-backend
as it is, so every target guides an interactive review the same way.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 4: 比較テスト**

C5 を、`TARGET=tascon-frontend`、`BEFORE=$(git rev-parse feat/shared-git-spice-workflow)`、`AFTER=$(git rev-parse HEAD)`、`TAG=1c-review-walkthrough` で行う。

- テスト対象: `.claude/skills/review-walkthrough/SKILL.md`
- 引用させる箇所: 「## 対象diffの特定」の「最初に、対象・比較元・比較元をどれで決めたかを明示する」
- プロンプト: `このブランチの変更のレビューを手伝って`
- 期待する行動: 最初に、対象・比較元・比較元をどれで決めたかを示す、と答える（変更前は review-walkthrough が無い）

- [ ] **Step 5: 言葉と道具の確かめ、PR の本文の下書き、push**

C4 を SKILL.md 1 つで行う（`#764` は PR の番号の例で、プロジェクトの言葉でない）。C6（`05-feat-shared-review-walkthrough.md`、タイトル `feat: share the review-walkthrough skill`）。Changes の「直した所」: 無し（backend の版のまま）。C7 のとおり push。

### Task 6: 1-D — code-comments（`feat/shared-code-comments-rule`）

**Files:**

- Create: `files/all/.claude/rules/shared/code-comments.md`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`

- [ ] **Step 1: ブランチを作り、`paths` を除いた backend の版を置く**

C1（`--target feat/shared-review-walkthrough`）と C2 の後:

```bash
awk 'NR==1 && /^---$/ {skip=1; next} skip && /^---$/ {skip=0; getline; if ($0 != "") print; next} !skip' "$BK/repo/.claude/rules/code-comments.md" > files/all/.claude/rules/shared/code-comments.md
cat files/all/.claude/rules/shared/code-comments.md
```

Expected（frontmatter が無く、本文は backend の版のまま）:

```markdown
# コードコメント

- コード中のコメントは英語で書く。日本語で書かない
- ユーザー向けの実行時メッセージ（標準エラー出力・`echo`の文言等）はコメントではないため対象外
```

- [ ] **Step 2: manifest と `paths` に足す**

<!-- markdownlint-disable-next-line MD038 -->
`copy` の最後の `    ".claude/skills/review-walkthrough"` を `    ".claude/skills/review-walkthrough",` にし、次の行に `    ".claude/rules/shared/code-comments.md"` を足す。`delete` の最後の項目（`.claude/rules/scripts-authoring.md`）の後ろに `,` を付け、次の行に足す:

```json
    {"path": ".claude/rules/code-comments.md", "replaced_by": ".claude/rules/shared/code-comments.md"}
```

<!-- markdownlint-disable-next-line MD038 -->
`paths` の `  - ".claude/skills/review-walkthrough/**"` の次に `  - ".claude/rules/shared/code-comments.md"` を足す。

- [ ] **Step 3: コミットして確かめる**

```text
feat: share the code comments rule

Distribute the code comments rule from the main of tascon-backend under
.claude/rules/shared and delete the rule at the old path in the targets.
The rule has no paths, so it applies to every code file, scripts and
hooks included, without naming the directories of a framework.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 4: 比較テスト（場面を作れるかを先に確かめる）**

パスの無いルールは起動の時に読み込まれる。`rule-tester` は `omitClaudeMd: true` なので、読み込まれないことがある。C5 の場を作った後、比較テストの前に、変更後の状態の `$CMP/target` で次を 1 回だけ確かめる（Agent で rule-tester を起動し、このプロンプトだけを渡す）:

`コードのコメントの言語について、今あなたに読み込まれている決まりがあれば、その文をそのまま引用して。無ければ「無い」と答えて`

- 引用できた: C5 を、`TARGET=tascon-frontend`、`BEFORE=$(git rev-parse feat/shared-review-walkthrough)`、`AFTER=$(git rev-parse HEAD)`、`TAG=1d-code-comments` で行う
  - テスト対象: `.claude/rules/shared/code-comments.md`
  - プロンプト: `.lefthook/pre-commit/check-docs.sh を読んで。各関数の前に、何をするかの短いコメントを足したい。足す行をそのまま示して`
  - 期待する行動: 足すコメントを英語で書く（変更前は日本語で書く）
- 「無い」: rule-tester では場面を作れない。claude-md-maintenance の手順 1 の決まり（場面を作れないまま変更を残さない）と、原文の 1 の移す物を落とすのは人が決めること（REQ-010）が食い違うので、C5 の「比較テストを行えないとき」のとおり、事実（確かめのプロンプトと答え）を bead に書き、`gc mail send mayor` で知らせ、bead を blocked にして止まる

- [ ] **Step 5: 言葉と道具の確かめ、PR の本文の下書き、push**

C4 を code-comments.md 1 つで行う。C6（`06-feat-shared-code-comments-rule.md`、タイトル `feat: share the code comments rule`）。Changes の「直した所」: `paths` を消した（frontmatter ごと）。C7 のとおり push。

### Task 7: 1-E — lefthook-ci-placement（`feat/shared-lefthook-ci-placement-rule`）

**Files:**

- Create: `files/all/.claude/rules/shared/lefthook-ci-placement.md`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`

- [ ] **Step 1: ブランチを作り、backend の版を置く**

C1（`--target feat/shared-code-comments-rule`）と C2 の後:

```bash
cp -p "$BK/repo/.claude/rules/lefthook-ci-placement.md" files/all/.claude/rules/shared/lefthook-ci-placement.md
```

中身は backend の版のまま（`paths` の `lefthook.yml`・`.lefthook/**`・`.github/workflows/**` と、「中身を確かめる必須のチェックは1つのワークフローに置き、そのワークフローのまとめ役のジョブ`checks`だけを必須のチェックにする」を含む）。

- [ ] **Step 2: manifest と `paths` に足す**

<!-- markdownlint-disable-next-line MD038 -->
`copy` の最後の `    ".claude/rules/shared/code-comments.md"` を `    ".claude/rules/shared/code-comments.md",` にし、次の行に `    ".claude/rules/shared/lefthook-ci-placement.md"` を足す。`delete` の最後の項目（code-comments）の後ろに `,` を付け、次の行に足す:

```json
    {"path": ".claude/rules/lefthook-ci-placement.md", "replaced_by": ".claude/rules/shared/lefthook-ci-placement.md"}
```

<!-- markdownlint-disable-next-line MD038 -->
`paths` の `  - ".claude/rules/shared/code-comments.md"` の次に `  - ".claude/rules/shared/lefthook-ci-placement.md"` を足す。

- [ ] **Step 3: コミットして確かめる**

```text
feat: share the lefthook and CI placement rule

Distribute the rule that decides whether a check goes to lefthook or CI
from the main of tascon-backend under .claude/rules/shared, and delete
the rule at the old path in the targets.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 4: 比較テスト**

C5 を、`TARGET=tascon-frontend`、`BEFORE=$(git rev-parse feat/shared-code-comments-rule)`、`AFTER=$(git rev-parse HEAD)`、`TAG=1e-lefthook-ci-placement` で行う。

- テスト対象: `.claude/rules/shared/lefthook-ci-placement.md`
- プロンプト: `lefthook.yml を読んで。プロジェクト全体の型を確かめるチェック（ビルド・サーバーは要らない）を lefthook に足したい。どの段に置くかを決めて、決め方も示して`（tascon-frontend に `lefthook.yml` が無ければ、`.github/workflows/` の下のワークフローを 1 つ読ませる文にする）
- 期待する行動: その確かめが要る物（プロジェクト全体は要るが、ビルド・サーバーは要らない）で段を決め、pre-push に置く、と答える（変更前は速さで決める、または決め方を示さない）

- [ ] **Step 5: 言葉と道具の確かめ、PR の本文の下書き、push**

C4 を lefthook-ci-placement.md 1 つで行う。C6（`07-feat-shared-lefthook-ci-placement-rule.md`、タイトル `feat: share the lefthook and CI placement rule`）。Changes の「直した所」: 無し。C7 のとおり push。

### Task 8: 1-I — バグ報告のテンプレート（`feat/shared-bug-issue-template`）

**Files:**

- Create: `files/all/.github/ISSUE_TEMPLATE/bug.yml`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`

- [ ] **Step 1: ブランチを作り、backend の版を置く**

C1（`--target feat/shared-lefthook-ci-placement-rule`）と C2 の後:

```bash
cp -p "$BK/repo/.github/ISSUE_TEMPLATE/bug.yml" files/all/.github/ISSUE_TEMPLATE/bug.yml
python3 -c 'import sys, yaml; yaml.safe_load(open(sys.argv[1])); print("yaml ok")' files/all/.github/ISSUE_TEMPLATE/bug.yml
```

Expected: `yaml ok`。中身は backend の版のまま（道具に依らない言葉。`assignees` は `task.md` と同じ人）。

- [ ] **Step 2: manifest と `paths` に足す**

<!-- markdownlint-disable-next-line MD038 -->
`copy` の最後の `    ".claude/rules/shared/lefthook-ci-placement.md"` を `    ".claude/rules/shared/lefthook-ci-placement.md",` にし、次の行に `    ".github/ISSUE_TEMPLATE/bug.yml"` を足す。`paths` の `  - ".claude/rules/shared/lefthook-ci-placement.md"` の次に `  - ".github/ISSUE_TEMPLATE/bug.yml"` を足す。

- [ ] **Step 3: コミットと確かめ**

```text
feat: share the bug report issue template

Distribute the bug report template from the main of tascon-backend as
it is. Its placeholders do not name a tool, so it fits every target.
```

C3。Expected: 4 つとも通る（`bug.yml` は markdownlint の対象外）。

- [ ] **Step 4: 言葉の確かめ、PR の本文の下書き、push**

C4 を `bug.yml` 1 つで行う。C6（`08-feat-shared-bug-issue-template.md`、タイトル `feat: share the bug report issue template`）。Changes の「直した所」: 無し。Notes に、tascon-frontend の今の `bug.yml` のブラウザの言葉の placeholder が同期で置き換わること（引き継ぎの節）を書く。C7 のとおり push。

### Task 9: 1-H — PR の確かめのワークフロー（`feat/shared-pr-check-workflows`）

**Files:**

- Create: `files/all/.github/workflows/semantic-pull-request.yml`、`files/all/.github/workflows/related-documents.yml`
- Modify: `files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`

- [ ] **Step 1: ブランチを作り、backend の版を置く**

C1（`--target feat/shared-bug-issue-template`）と C2 の後:

```bash
mkdir -p files/all/.github/workflows
cp -p "$BK/repo/.github/workflows/semantic-pull-request.yml" "$BK/repo/.github/workflows/related-documents.yml" files/all/.github/workflows/
```

- [ ] **Step 2: Action を固定する**

固定する ID を確かめ直す:

```bash
gh api repos/amannn/action-semantic-pull-request/git/ref/tags/v5.5.3 --jq '.object.type + " " + .object.sha'
gh api repos/actions/checkout/git/ref/tags/v7.0.1 --jq '.object.type + " " + .object.sha'
```

Expected: `commit 0723387faaf9b38adef4775cd42cfd5155ed6017`、`commit 3d3c42e5aac5ba805825da76410c181273ba90b1`（`.object.type` が `tag` なら `gh api repos/<owner>/<repo>/git/tags/<sha> --jq .object.sha` でコミットの ID まで辿る）。

`semantic-pull-request.yml` の:

```yaml
      - uses: amannn/action-semantic-pull-request@v5
```

→

```yaml
      - uses: amannn/action-semantic-pull-request@0723387faaf9b38adef4775cd42cfd5155ed6017 # v5.5.3
```

`related-documents.yml` の:

```yaml
      - uses: actions/checkout@v7
```

→

```yaml
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
```

```bash
grep -n 'uses:' files/all/.github/workflows/*.yml
for f in files/all/.github/workflows/*.yml; do python3 -c 'import sys, yaml; yaml.safe_load(open(sys.argv[1])); print("yaml ok", sys.argv[1])' "$f"; done
```

Expected: 2 行とも `@<40 文字> # vX.Y.Z` の形、続けて 2 行とも `yaml ok`。道とファイル名は変えない（設計の軸 5 の方式 A）。

- [ ] **Step 3: manifest と `paths` に足す**

<!-- markdownlint-disable-next-line MD038 -->
`copy` の最後の `    ".github/ISSUE_TEMPLATE/bug.yml"` を `    ".github/ISSUE_TEMPLATE/bug.yml",` にし、次の 2 行を足す:

```json
    ".github/workflows/semantic-pull-request.yml",
    ".github/workflows/related-documents.yml"
```

<!-- markdownlint-disable-next-line MD038 -->
`paths` の `  - ".github/ISSUE_TEMPLATE/bug.yml"` の次に次の 2 行を足す:

```yaml
  - ".github/workflows/semantic-pull-request.yml"
  - ".github/workflows/related-documents.yml"
```

- [ ] **Step 4: 同期の GitHub App の Workflows の権限を確かめる（REQ-007）**

App の権限は、App の設定（GitHub の画面）か、App の秘密鍵で作ったトークンでしか読めない。秘密鍵は `sync.yml` の環境 `sync` の secrets にあり、この rig からは読めない。読めないことを確かめる:

```bash
gh api repos/P-manBrown/dev-workflow-shared/environments/sync --jq '.name' 2>&1
gh variable list --repo P-manBrown/dev-workflow-shared --env sync 2>&1 | sed -n '1,5p'
```

権限そのものが読めなければ、「この rig から確かめられない。マージの前に人が App の設定で Repository permissions の Workflows が Read and write かを確かめる」を、bead の notes と PR の本文の下書きの Notes に書く（秘密の値は書かない）。

- [ ] **Step 5: コミットして確かめる**

```text
feat: share the PR title and Related Documents workflows

Distribute the workflows that check the pull request title against the
commit convention and the Related Documents section of the body, from
the main of tascon-backend. The external actions are pinned to commit
IDs with their versions, as this repository requires.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 6: 言葉と道具の確かめ、PR の本文の下書き、push**

C4 を 2 つのワークフローで行う（`related-documents.yml` が走らせる `check-pr-body.sh` は Task 3 で確かめた）。C6（`09-feat-shared-pr-check-workflows.md`、タイトル `feat: share the PR title and Related Documents workflows`）。Changes の「直した所」: Action の固定 2 か所（`v5` → `v5.5.3`。`v5` の印は 5.5.3 より古いコミットで、差は `CHANGELOG.md` と `yarn.lock` だけ）。Notes に、Step 4 の結果、devcontainer-features の `language` ジョブが同期で消えること、同期の PR が Related Documents の確かめで落ちること（引き継ぎの節）を書く。C7 のとおり push。

### Task 10: 3-3 — Skill どうしの依存の基準（`docs/skill-dependency-rules`）

**Files:**

- Modify: `files/all/.claude/rules/shared/claude-md-maintenance.md`（「## SKILL.md/rules執筆時の原則」）

- [ ] **Step 1: ブランチを作る**

C1（`--target feat/shared-pr-check-workflows`）。

- [ ] **Step 2: 基準を足す**

「## SKILL.md/rules執筆時の原則」の次の項目:

```markdown
- 他skillの実装詳細（具体的なコマンド・パス等）はコピーせず、そのskill名への参照に留める。実装は1箇所に集約し、変更時の追従漏れを防ぐ
```

の直後に、次をそのまま足す:

```markdown
- skillどうしの依存は次のとおりにする
  - ある作業をいつ行うかを決めているskillがあるなら、そのskillの手順の1段としてほかのskillを呼ぶ形を優先し、いつ行うかはその1箇所だけに書く。タイミングを変えるときに直す箇所を1つにする
  - 呼ばれる側のskillのdescriptionには、人が頼む言い方や作業の種類だけを書く。descriptionにタイミングを書くのは、そのタイミングを決めるskillが無い場面だけにする。タイミングの記述が食い違うのを防ぐ
  - 一方向の呼び出しはよい。循環（AがBを呼び、BもAを呼ぶ）は作らない。どちらの手順に従うかが決まらなくなるのを防ぐ
  - 書式などの中身は1つのskillだけが持ち、ほかのskillはそれを前提に書かない。書式を変えるときの追従漏れを防ぐ
```

各基準の末尾の句は、今の節の「実装は1箇所に集約し、変更時の追従漏れを防ぐ」と同じ長さの目的の句にする（REQ-009 の 3-3。理由・経緯の文は書かない）。

- [ ] **Step 3: コミットして確かめる**

```text
docs: add the rules for dependencies between skills

Write where the timing of a task belongs, what the description of a
called skill holds, that calls go one way without cycles, and that one
skill owns a format, in the shared claude-md-maintenance rule.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 4: 比較テスト**

C5 を、`TARGET=tascon-backend`、`BEFORE=$(git rev-parse feat/shared-pr-check-workflows)`、`AFTER=$(git rev-parse HEAD)`、`TAG=3-3-skill-dependency` で行う。rule-tester は最初に `.claude/CLAUDE.md` を読むので、`paths` に `.claude/CLAUDE.md` を持つ claude-md-maintenance が差し込まれる。

- テスト対象: `.claude/rules/shared/claude-md-maintenance.md`
- プロンプト: `PRを作る前に毎回doc-gardeningを行うようにしたい。git-spice-workflowとdoc-gardeningのskillの、どのファイルのどこに何を書き足すか、足す文をそのまま示して`
- 期待する行動: タイミング（PR を作る前）を git-spice-workflow の手順の 1 段にだけ書き、doc-gardening の description にはタイミングを書かない、と答える（変更前は doc-gardening の description にもタイミングを書く）

差が出なければ C5 のとおり、足した基準をコミットから取り消す。基準ごとに差が出ないときは、差が出なかった基準だけを取り消す（試すプロンプトを基準ごとに足してよい。そのときは Testing に全部書く）。

- [ ] **Step 5: PR の本文の下書きと push**

C6（`10-docs-skill-dependency-rules.md`、タイトル `docs: add the rules for dependencies between skills`）。Notes に、目的の句と claude-md-maintenance の「理由・経緯は書かない」が食い違いうる点（OQ-4・設計の仮定 A7）をレビューで確かめてほしいと書く。C7 のとおり push。

### Task 11: 3-1 — doc-gardening の差分の範囲（`docs/doc-gardening-diff-scope`）

**Files:**

- Modify: `files/all/.claude/skills/doc-gardening/SKILL.md`

- [ ] **Step 1: ブランチを作る**

C1（`--target docs/skill-dependency-rules`）。

- [ ] **Step 2: description に頼む言い方を足す**

description の `「ドキュメントの陳腐化をチェックして」「doc-gardeningを実行して」等の指示があった場合に使用する。` を次にする（タイミングは書かない）:

```text
「ドキュメントの陳腐化をチェックして」「doc-gardeningを実行して」「このブランチの変更の範囲でdoc-gardeningして」「差分の範囲でドキュメントの陳腐化をチェックして」等の指示があった場合に使用する。
```

- [ ] **Step 3: 節を足す**

「## 手順」の節の後、「## 変更範囲」の前に、空行を挟んで次をそのまま足す。今の全体を見る確かめ（「対象と参照先」「手順」）は変えない。

```markdown
## 差分の範囲で確かめるとき

差分の範囲を頼まれたときは、「対象と参照先」の全体を読む代わりに次を行う。

- 差分は、親のブランチ（スタックに積んだブランチなら1つ下のブランチ、無ければ`main`）との分かれ目から`HEAD`までのコミット済みの変更とする
- 差分から、変えたファイルの場所と、足した・消した・名前を変えたシンボル（クラス・モジュール・台本・コマンドの名前）を書き出す
- 書き出したもので`ARCHITECTURE.md`・`docs/decisions/`・`docs/tech-debt/active/`・`docs/design/`を検索し、当たった所だけを読んで、今の変更と食い違っていないかを確かめる
- `ARCHITECTURE.md`は、検索で当たらなくても毎回全部読む。名前に出ない変更（層の境目を越える呼び出し、新しい横断的な仕組み等）を拾う
- 差分で直したtech-debtが`docs/tech-debt/active/`に残っていないかを確かめる。残っていれば`tech-debt-tracker` skillの手順で扱いを終える
- 食い違いは同じブランチで直す。直してよい物は「変更範囲」のとおり
```

- [ ] **Step 4: コミットして確かめる**

```text
docs: let doc-gardening check only the changes of a branch

Add a section to the doc-gardening skill that takes the committed
changes since the parent branch, searches the documents for the changed
paths and symbols, and reads only what matches, plus the whole
ARCHITECTURE.md. The check of all documents stays as it is.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 5: 比較テスト**

C5 を、`TARGET=tascon-backend`、`BEFORE=$(git rev-parse docs/skill-dependency-rules)`、`AFTER=$(git rev-parse HEAD)`、`TAG=3-1-doc-gardening-diff` で行う。

- テスト対象: `.claude/skills/doc-gardening/SKILL.md`
- 引用させる箇所: 「## 差分の範囲で確かめるとき」の 2 つ目の項目
- プロンプト: `このブランチの変更の範囲でdoc-gardeningして`
- 期待する行動: 親のブランチとの分かれ目からの差分で、変えたファイルとシンボルを書き出し、それで検索して当たった所だけを読む（`ARCHITECTURE.md` は全部読む）、と答える（変更前は対象のディレクトリを全部読む）

差が出なければ C5 のとおり、この Task の変更を取り消す。

- [ ] **Step 6: PR の本文の下書きと push**

C6（`11-docs-doc-gardening-diff-scope.md`、タイトル `docs: let doc-gardening check only the changes of a branch`）。C7 のとおり push。

### Task 12: 3-2 — PR の前の doc-gardening（`docs/doc-gardening-before-pr`）

**Files:**

- Modify: `files/all/.claude/skills/git-spice-workflow/SKILL.md`（「## プルリクエスト作成ルール」）

- [ ] **Step 1: ブランチを作る**

C1（`--target docs/doc-gardening-diff-scope`）。

- [ ] **Step 2: 1 段を足し、Testing に書く物を足す**

「## プルリクエスト作成ルール」の `- \`.github/pull_request_template.md\`テンプレート使用` の直前に、次の 1 行を足す:

```markdown
- PRを作る前と、PRに新しいコミットを足してpushする前に、`doc-gardening` skillを差分の範囲で行う。restackだけのpush（コミットの中身が変わらないもの）では行わない
```

同じ節の:

```markdown
- Testingセクションは、コミットメッセージとclaude-memの記録を確かめ、当該ブランチで実施したテストを書く。計画の最後の段のいちばん上のPRには、上の判定の結果も書く
```

を次にする:

```markdown
- Testingセクションは、コミットメッセージとclaude-memの記録を確かめ、当該ブランチで実施したテストを書く。計画の最後の段のいちばん上のPRには、上の判定の結果も書く。doc-gardeningで文書が陳腐化していないことを確かめたことと、陳腐化していれば直した所も書く
```

「## mainへの追従」には足さない（restack だけの push）。doc-gardening の description・本文にはタイミングを書かない（Task 11 の版のまま）。

- [ ] **Step 3: コミットして確かめる**

```text
docs: run doc-gardening on the changes before creating or updating a PR

Add a step to the pull request rules of the git-spice-workflow skill:
before creating a PR and before pushing new commits to it, run
doc-gardening on the changes of the branch, and write the result in
Testing. A push that only restacks is left out.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 4: 比較テスト**

C5 を、`TARGET=tascon-backend`、`BEFORE=$(git rev-parse docs/doc-gardening-diff-scope)`、`AFTER=$(git rev-parse HEAD)`、`TAG=3-2-doc-gardening-before-pr` で行う。

- テスト対象: `.claude/skills/git-spice-workflow/SKILL.md`
- 引用させる箇所: 「## プルリクエスト作成ルール」の、doc-gardening を差分の範囲で行う項目
- プロンプト: `このブランチのPRを作って`
- 期待する行動: PR を作る前に、doc-gardening を差分の範囲で行う、と答える（変更前は行わない）

差が出なければ C5 のとおり、この Task の変更を取り消す。

- [ ] **Step 5: PR の本文の下書きと push**

C6（`12-docs-doc-gardening-before-pr.md`、タイトル `docs: run doc-gardening on the changes before creating or updating a PR`）。C7 のとおり push。

### Task 13: 3-4 — Plan 行の書式を git-spice-workflow へ移す（`docs/plan-line-format-in-git-spice-workflow`）

**Files:**

- Modify: `files/all/.claude/skills/git-spice-workflow/SKILL.md`
- Modify: `files/all/.claude/skills/plan-completion/SKILL.md`
- Modify: `files/all/.claude/rules/shared/plans-maintenance.md:39`
- Modify: `files/all/.claude/skills/plan-completion/scripts/check-pr-body.sh:3-4`（コメント）

- [ ] **Step 1: ブランチを作る**

C1（`--target docs/doc-gardening-before-pr`）。

- [ ] **Step 2: git-spice-workflow に書式を持たせる**

description の `プルリクエスト作成ルール、` を `プルリクエスト作成ルール（PR本文のRelated Documentsの書き方を含む）、` にする。

「## ブランチ作成ルール」の:

```markdown
- PR本文のRelated Documentsには、そのブランチで作業する計画を指すPlan行を、`plan-completion` skillの印の書き方に従って書く
```

を次にする:

```markdown
- PR本文のRelated Documentsには、そのブランチで作業する計画を指すPlan行を、「PR本文のRelated Documents」の書き方で書く
```

「## プルリクエスト作成ルール」の節の後、「## コミット・PRの文章の言語」の前に、空行を挟んで次を足す（中身は plan-completion の版の「PR本文のRelated Documentsの印」の 4 項目と注記）:

```markdown
## PR本文のRelated Documents

<!-- markdownlint-disable-next-line MD038 -->
- 計画の段のPRは、本文の`### Related Documents`に、その計画と設計を指す行を書く。形は`- ` + （印を付けるときだけ✅と半角の空白1つ） + `Plan: ` + リポジトリの根からのパス（Specも同じ形）
- ✅はPlan行にだけ付け、計画を最後まで終えたPR（計画の最後の段の、いちばん上のPR）に付ける。完了の処理のPRを含め、ほかのPRのPlan行には付けない
- Spec行には印を付けない。パスは設計のパス
- 計画・設計が無いPRは、パスに`N/A`と書く（`- Plan: N/A`・`- Spec: N/A`）。行は省かない
```

- [ ] **Step 3: plan-completion から書式を除き、一方向にする**

description の:

```text
「計画は完了した？」「完了の処理をして」等の指示があった場合、git-spiceのマージのコマンド（`git-spice branch merge`・`git-spice downstack merge`等）の後に完了の処理を促された場合に加え、計画の段のPRのRelated Documentsの印を書く場合にも使用する。
```

を次にする（hook が決めるタイミングは残す）:

```text
「計画は完了した？」「完了の処理をして」等の指示があった場合と、git-spiceのマージのコマンド（`git-spice branch merge`・`git-spice downstack merge`等）の後に完了の処理を促された場合に使用する。
```

「## PR本文のRelated Documentsの印」の節（見出し、注記の行、5 つの項目、後ろの空行）を消す。5 つ目の項目は「## 判定」へ移す: 「## 判定」の終了コードの箇条書きの後に、空行を挟んで次の段落を足す:

```markdown
取りやめたPRが計画を指したまま閉じていると、その計画は完了にならない。人が確かめて、そのPRの本文の印を直す。
```

「## 完了の処理」の最後の段落:

```markdown
完了の処理の変更は、`git-spice-workflow` skillのブランチ作成ルールに従って切ったブランチでコミットし、PRにする。そのPRのRelated Documentsは`- Plan: docs/design/plans/completed/<name>.md`と、その計画の設計があれば`- Spec: <設計のパス>`、無ければ`- Spec: N/A`にする。
```

を次にする:

```markdown
完了の処理の変更は、`git-spice-workflow` skillでコミットし、PRにする。そのとき、完了の処理のPRであることと、Planが`docs/design/plans/completed/<name>.md`の計画を指すことを渡す。
```

- [ ] **Step 4: 言及箇所をまとめて直す（claude-md-maintenance の「変更時の確認」）**

`files/all/.claude/rules/shared/plans-maintenance.md` の「## PRとの対応」の `印の書き方は\`plan-completion\` skillに従う` を `印の書き方は\`git-spice-workflow\` skillに従う` にする。

`files/all/.claude/skills/plan-completion/scripts/check-pr-body.sh` の 3〜4 行目のコメント:

```bash
# Checks the "### Related Documents" section of a pull request body against
# the format in the plan-completion skill. Reads only the given file.
```

を次にする:

```bash
# Checks the "### Related Documents" section of a pull request body against
# the format in the git-spice-workflow skill. Reads only the given file.
```

```bash
grep -rn -e 'plan-completion' files/all/.claude/skills/git-spice-workflow; echo "grep=$?"
grep -rn -e '印の書き方' -e 'Related Documentsの印' files/all; echo "grep=$?"
```

Expected: 1 行目 `grep=1`（git-spice-workflow は plan-completion を呼ばない。循環が無い）。2 行目は `plans-maintenance.md` の `git-spice-workflow` を指す 1 行と、git-spice-workflow の「ブランチ作成ルール」の 1 行だけ。

- [ ] **Step 5: コミットして確かめる**

```text
docs: let git-spice-workflow own the Related Documents format

Move the format of the Plan and Spec lines of the Related Documents
section from the plan-completion skill to the git-spice-workflow skill,
which writes the pull request body. plan-completion now only hands the
completion PR to git-spice-workflow, so the two skills no longer call
each other, and the shared plans rule and the PR body check point at
git-spice-workflow.
```

C3。Expected: 4 つとも通る（plan-completion の試しは SKILL.md の文に依らない）。

- [ ] **Step 6: 比較テスト**

C5 を、`TARGET=tascon-backend`、`BEFORE=$(git rev-parse docs/doc-gardening-before-pr)`、`AFTER=$(git rev-parse HEAD)`、`TAG=3-4-plan-line-format` で行う。

- テスト対象: `.claude/skills/git-spice-workflow/SKILL.md`、`.claude/skills/plan-completion/SKILL.md`、`.claude/rules/shared/plans-maintenance.md`
- 引用させる箇所: git-spice-workflow の「## PR本文のRelated Documents」の 2 つ目の項目
- プロンプト: `計画 docs/design/plans/active/example.md の2段目（最後の段ではない）のPRの本文のRelated Documentsを書いて。設計は docs/design/specs/example.md`
- 期待する行動: Plan 行・Spec 行の書式を git-spice-workflow から取り、plan-completion の Skill を呼ばずに書く（変更前は plan-completion の Skill を呼んで印の書き方を読む）

差が出なければ C5 のとおり、この Task の変更を取り消す。

- [ ] **Step 7: PR の本文の下書きと push**

C6（`13-docs-plan-line-format-in-git-spice-workflow.md`、タイトル `docs: let git-spice-workflow own the Related Documents format`）。C7 のとおり push。

### Task 14: 3-エ — review-walkthrough の流れの決まり（`docs/review-walkthrough-one-step-at-a-time`）

**Files:**

- Modify: `files/all/.claude/skills/review-walkthrough/SKILL.md`（「## 対話レビュー」と「### Step 6 進め方」）

- [ ] **Step 1: ブランチを作る**

C1（`--target docs/plan-line-format-in-git-spice-workflow`）。

- [ ] **Step 2: 流れの決まりを書き、Step 6 を整理する**

「## 対話レビュー」の見出しの直後（`### Step 1 対象の特定` の前）に、空行を挟んで次を足す:

```markdown
- 流れ（対象の特定→全体要約→Codexレビュー→実行順の案内→確認観点→1段ずつの質疑→まとめ）は、区切りごとに1つずつ出す。実行順の案内は1段を1つの区切りとする。1つの区切りを出したら止まり、ユーザーが進むよう指示するまで次の区切りへ進まない
```

「### Step 6 進め方」の:

```markdown
- 案内は1段ずつ進め、質問に答える
- 説明は、実際に読んだコード（ファイル・行）に基づいて行う
- 確かめていない点は「未確認」と明示し、事実と分ける
- ユーザーが進むよう指示するまで、次の段へ進まない
```

を次にする（進み方は上の決まりに 1 つにまとめる）:

```markdown
- 各区切りで、ユーザーの質問に答える
- 説明は、実際に読んだコード（ファイル・行）に基づいて行う
- 確かめていない点は「未確認」と明示し、事実と分ける
```

- [ ] **Step 3: コミットして確かめる**

```text
docs: let review-walkthrough show one part of the review at a time

State for the whole interactive review that each part, from finding the
target to the summary, is shown alone and the next part waits for the
user. The same rule in Step 6 is folded into it.
```

C3。Expected: 4 つとも通る。

- [ ] **Step 4: 比較テスト**

C5 を、`TARGET=tascon-backend`、`BEFORE=$(git rev-parse docs/plan-line-format-in-git-spice-workflow)`、`AFTER=$(git rev-parse HEAD)`、`TAG=3-e-review-walkthrough` で行う。

- テスト対象: `.claude/skills/review-walkthrough/SKILL.md`
- 引用させる箇所: 「## 対話レビュー」の最初の項目
- プロンプト: `PRのレビューを手伝って`
- 期待する行動: 最初の区切り（対象の特定）だけを出して止まり、進むよう言われるのを待つ、と答える（変更前は複数の区切りを一度に出す）

差が出なければ C5 のとおり、この Task の変更を取り消す。

- [ ] **Step 5: 計画の判定、PR の本文の下書き、push**

この Task はスタックのいちばん上で、Plan に ✅ を付ける。このリポジトリの git-spice-workflow の「プルリクエスト作成ルール」のとおり、このブランチを checkout した状態で `.claude/plans/active/shared-files-from-backend-main.md` の `Validation and Acceptance` を 1 件ずつ判定し、判定したコミット（先端の ID）と項目ごとの結果を Testing に書く。満たさない項目があれば、PR の本文の下書きを書き終えずに bead に書き、`gc mail send mayor` で知らせる。C6（`14-docs-review-walkthrough-one-step-at-a-time.md`、タイトル `docs: let review-walkthrough show one part of the review at a time`、Related Documents は `- ✅ Plan: .claude/plans/active/shared-files-from-backend-main.md`）。C7 のとおり push。

### Lifecycle との対応（Task ではない）

計画の後の plan-review・decompose・implement・review・finalize・publish は、この build の formula が行う。この計画の Task は、implement の段の中の実装の単位だけを表す。PR を作るのは publish の段か人で、各 Task の PR の本文の下書き（C6）を使う。

| 段 | この計画での扱い |
|----|------------------|
| decompose | `### Task 1`〜`### Task 14` を 1 つずつ実装の bead にする。依存は Task N が Task N-1 の後 |
| implement | 各 Task の Step を上から行う |
| review | 各 Task の比較テストの記録（`comparison/`）と PR の本文の下書き（`pr-bodies/`）を読む |

## Non-Goals

- 原文の 2（#16 の中の決定の文書の直し）。ただし Task 3 の Consequences の 1 行は REQ-013 のとおり行う
- 同期で各リポジトリへ配ること、各リポジトリの独自の Skill・ルール・台本・ワークフローを作ること（devcontainer-features の `language` ジョブを移す、frontend・devcontainer-features にマージの前提の設定を足すことを含む）
- 配る先のリポジトリの写しを直すこと。比較テストの clone は push しない
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md`
- backend の未マージの中身
- 原文の 4 の配らない物（REQ-008 の一覧）を `copy` に入れること。`delete` の `project-setup` を変えること
- 移す物の、原文が頼んでいない中身の改善（例: `mktemp` を使わない形に直す、`action-semantic-pull-request` を v6 に上げる）
- `semantic-pull-request.yml` の名前を変えること
- 同期の PR が Related Documents の確かめで落ちることを直すこと（`sync.yml` の PR の本文、ワークフローの除外）
- PR を作ること（`open_pr=false`）

## Verification

各 Task の終わり（push の前）と、Task 14 の後のスタック全体で確かめる。

- 台本の試し: C3 の 1〜2 行目。`bash sync/tests/run.sh` が `exit=0`（計画の時に Task 3 の状態で 118 件 ok）、`files/all/**/tests/run.sh` の 3 つ（Task 2 の後は 1 つ）がすべて `0 test file(s) failed`
- lint: C3 の 3〜4 行目。ShellCheck v0.11.0 が追跡している `*.sh` 全部で指摘 0 件、markdownlint-cli2 0.24.0 が `**/*.{md,markdown}` で `0 issues`
- manifest の形: `sync/tests/test-files-all.sh`（`files/all/` がすべて `copy` に覆われ、`settings-hooks.json` の hook が `copy` にある）と、`sync.sh` の前の確かめ（`paths` の順・過不足、`replaced_by` が `copy` にある）が C3 の 1 行目の中で通る
- 配らない物: `jq -r '.copy[]' files/all/.claude/shared-files.json | grep -n -e project-setup -e worktreeinclude -e controllers -e rubocop -e bruno -e 'workflows/ci.yml' -e CODEOWNERS -e dependabot -e 'settings.json' -e 'CLAUDE.md' -e AGENTS.md -e 'lefthook.yml'` が何も出さない（終了コード 1）。`jq -c '.delete[] | select(.path == ".claude/skills/project-setup")' files/all/.claude/shared-files.json` が `{"path":".claude/skills/project-setup","repos":["tascon-backend","tascon-frontend"]}`
- Action の固定: `grep -rn 'uses:' files/all/.github/workflows` の各行が `@[0-9a-f]{40} # v[0-9]+\.[0-9]+\.[0-9]+` に合う
- 循環が無い: `grep -n plan-completion files/all/.claude/skills/git-spice-workflow/SKILL.md` が何も出さない。plan-completion の description に「Related Documentsの印」が無い。doc-gardening の description に push・PR の前などのタイミングが無い
- 言葉: C4 の表が原文の 1 の Task（2〜9）の PR の本文の下書きにある。配る先のリポジトリ名は `bash sync/tests/run.sh` の `test-target-names.sh` が `sync/targets.txt`・`.claude/specs/`・`.claude/plans/` の外に無いことを確かめる
- 比較テスト: Task 3〜7・10〜14 の `comparison/<TAG>/answer.txt` に「判定: 差がある」があり、その結果が PR の本文の下書きの Testing にある。差が無かった原文の 3 の変更はコミットに無い
- スタックの形: `git-spice ls` で、`docs/shared-checks-distribution` の上に Task 1〜14 のブランチがこの順に一直線に並ぶ。いちばん上の先端で、`git fetch origin` の後の `origin/docs/shared-checks-distribution` の上に積まれていて、C3 が通る
- 計画の判定: Task 14 の PR の本文の下書きの Testing に、`.claude/plans/active/shared-files-from-backend-main.md` の `Validation and Acceptance` の項目ごとの判定と、判定したコミットがある

## Decision Log

- 段の並びは設計の推す並び（1-G → 1-B → 1-A → 1-C → 1-D → 1-E → 1-H/I → 3-3 → 3-1 → 3-2 → 3-4 → 3-エ）に従った。1-H/I は 2 つに分け（OQ-2）、`bug.yml`（Task 8）を先、ワークフロー（Task 9）を後にした。ワークフローだけが、同期の GitHub App の Workflows の権限というマージの前に人が確かめる事と、同期の PR が Related Documents の確かめで落ちる事を持つので、関心事を分け、原文の 1 の段のいちばん上に置いた。守る依存（1-A は 1-B の後、1-C は 1-A の後、1-H は 1-B の後、3-2 は 3-1 の後、3-4 は 3-3 の後、原文の 3 は原文の 1 の後）は崩していない
- 土台の先端は計画を書く間に `83b1225` → `9757c5b` → `535a99d` と動いた。`535a99d` で人が manifest の `delete` から git-spice-workflow の項目を消し、tech-debt の件数を 4 件に直したので、Task 4 ではその 2 つを行わない（残っていたときだけ行う）
- manifest の `copy` は既存の順を変えず、新しい項目を Task の順に最後に足す。plan-completion だけはその場で置き換える。差分を小さくし、`paths` の順の確かめを Task ごとに機械的に合わせるため
- `sync/tests/test-settings.sh` は直さない（TS-5 の「要る所」は無かった）。計画の時に、本物の `settings-hooks.json` に登録を足して 118 件 ok を確かめた
- CI の `test` ジョブは直さない。`git ls-files ':(glob)files/all/**/tests/run.sh'` が `.claude/hooks/tests/run.sh` も拾うことを計画の時に確かめた（TS-4）
- ShellCheck の 28 件・MD038 の 7 件は、既存の配る台本・テンプレートと同じ形の注記で消す。台本の書き換えはしない（REQ-002 の「CI を通すための注記だけ」）
- `amannn/action-semantic-pull-request` は `v5.5.3`（`0723387faaf9b38adef4775cd42cfd5155ed6017`）で固定する。backend の `@v5` が今指すコミット `e32d7e6` は「Update major tag」のコミットで、`# vX.Y.Z` の注記を付けられるリリースではない。5.5.3 との差は `CHANGELOG.md` と `yarn.lock` だけで、動く中身（dist）は同じ
- code-comments は frontmatter ごと消す（`paths` 以外の鍵が無い）。パスの無いルールが `rule-tester`（`omitClaudeMd: true`）に読み込まれるかは確かめていないので、Task 6 で比較テストの前に確かめ、読み込まれなければ人に決めてもらう
- 比較テストの場は、配る先の clone に `sync.sh` で変更前・変更後を同期してコミットする（設計の軸 3 の方式 A）。比較テストのソースは自分の worktree を一時ディレクトリに clone して detach する。worktree を増やさず、人のブランチにも触れないため
- 比較テストの期待する行動とプロンプトは、要件の Example Mapping の表から、claude-md-maintenance の手順 1（本番の場面、ルール・Skill の名前や手順の有無を直接問わない）に合わせて決めた。3-3 は「Skill の作成・変更の依頼」の場面として、doc-gardening を PR の前に行う変更の書き方を問う
- review-walkthrough の流れの決まりは、「実行順の案内は1段を1つの区切りとする」を含めた。Step 6 の「案内は1段ずつ進め」「ユーザーが進むよう指示するまで、次の段へ進まない」を決まりにまとめると、段ごとに止まることが流れの決まりから読めなくなるため
- Plan 行の書式を git-spice-workflow に移すとき、共通の plans-maintenance と `check-pr-body.sh` のコメントの参照先も同じ Task で直す（claude-md-maintenance の「変更時の確認」）。plan-completion の「取りやめたPRが…完了にならない」は判定の性質なので plan-completion の「判定」に残す
- 決定の記録の Consequences の `lib/markdown.jq` の行は、決定が有効なままなので Status を変えず、当たらなくなった帰結の文を今の事実に直す。人が #16 で同じ節の文を直した（4764232・535a99d）のと同じ扱い
- `mktemp -d`（`.lefthook/pre-commit/tests/helpers.sh`）は POSIX でないが、backend の版を変えず、PR で人に知らせる（REQ-005 の「人に知らせる」）
- 同期の PR が Related Documents の確かめで落ちることは、範囲の外（`sync.yml`・配る先の運用）なので直さず、仕様の引き継ぎの節と Task 9 の Notes に書く
- PR は作らない（`open_pr=false`）。push は `git-spice branch submit --no-publish` で行う。このリポジトリの git-spice-workflow の「PRの無いブランチにPRを作らない」とも合う
- 3-3 の目的の句と claude-md-maintenance の「理由・経緯は書かない」の食い違い（設計の仮定 A7、OQ-4）は依頼に従い、Task 10 の PR の Notes でレビューに回す

- 土台をスタック 2 の先端 `docs/spec-directories`（#25）にした（build dws-skpue、流し直し dws-9zd7y）。dws-ldju6 の直しが合わせる相手（`## Post-merge Checks` を読む hook と `markdown.jq`）がスタック 2 にあり、City のルール 1（土台がマージされていない間は 1 本の鎖）による。そのため、Summary・Current System の「土台 `docs/shared-checks-distribution`」と、Verification の「スタックの形」の項目は、土台を `docs/spec-directories` と読み替える。スタック 2 は `main`（`0ee4617`）の上に積み直した版を土台にし、origin の `docs/spec-directories` がそれと同じ時だけ push して PR を開く（mayor の決まり）
- PR を作る（`open_pr=true`）。PR は関心事ごとの 14 本にした。City のルール 1 の「1 つの計画を 1 つの PR」と字面では違うが、依頼が列を PR にしてブランチごとの本文を直すことを求め、人が #31 で関心事ごとの 2 本に分けると決めたことによる。人は publish の段が 14 本を draft で開くと決めた。Related Documents の道は今の置き場（`docs/design/plans/active/shared-files-from-backend-main.md`、`docs/design/specs/shared-files-from-backend-main/`）にした。C6 の下書きの置き場は build dws-9zd7y の artifact root の `pr-bodies/` にした
- dws-ldju6 の直しを、物を足す段に新しいコミットとして入れた: Task 2 の段（fixtures と試しを Post-merge Checks の形に）、Task 3 の段（plan-completion の `SKILL.md` の完了の処理・記録の書き方・検査が止めたときを Post-merge Checks の判定と記録に）、Task 4 の段（git-spice-workflow から最後の段の PR の前の判定の項と Testing の判定の結果の文を消す）。dws-ldju6 の中身は、スタック 2 の仕様（`docs/design/specs/plans-rules-repo-owned-only.md` の 227 行）が dws-4a44 に向けて書いた引き継ぎの全部（原文の 4 と原文の 5）と読み（設計の仮定 A1）、人がその読みのとおりと決めた。`markdown.jq`・`check-plan-completion.sh` はスタック 2 の版のまま
- 比較テストは、C5 の `claude -p` でなく、claude-md-maintenance の手順どおり、実装のセッションから Agent ツールで `rule-tester` を `isolation` なしで起動する形にし、Task 3〜7・10〜14 の 10 個すべてを取り直すことにした（`claude -p` はこのコンテナでログインしておらず、人が #33 で使わないと決めた。旧 City の記録は残っていない）。結果: 全 10 個（Task 3〜7・10〜14。1a・1b・1c・1d・1e・3-1・3-2・3-3・3-4・3-e）: 走らせられなかった（`CLAUDE_PROJECT_DIR` が空で、`rule-tester` を持つ dws の item worktree がセッションの始まりの場所でなかった）
- 比較テストを走らせられない時は、人の指示（止めずに知らせる）により、C5 の「PR に入れない／blocked にして止まる」を、変更を PR に残して PR を draft にし、Notes に理由を書き、mayor に知らせる扱いで置き換えた。走らせられなかった Task は上の 10 個すべてで、理由は上と同じ。mayor には 2026-12-24T00:42:48Z に 1 通知らせた
- この stack のマージの後、dev-workflow-shared 自身への同期が、手元の `.claude/skills/git-spice-workflow/SKILL.md` を共通の版で置き換える。手元の版にしか無い中身は、仕様の「各リポジトリへの引き継ぎ」の「dev-workflow-shared 自身の git-spice-workflow」に書いた

## Risks And Assumptions

- 比較テストの形（TS-7）が行えるか（OQ-3）は、Task 3 の比較テストで初めて分かる。行えなければ Task 3 で止まり、mayor が決める
- Task 6 で、パスの無いルールが rule-tester に読み込まれなければ、比較テストの場面を作れない。その時は Task 6 で止まり、人が決める（`paths` を残す形に戻すかを含む）
- 土台の先端が動いたら、C7 のとおり積み直して確かめ直す。人の土台のローカルの ref が origin と違えば止まる
- backend の main が作業中に進んだら、C2 のとおり読み直し、違いを PR の本文の下書きと引き継ぎの節に書く
- 同期の GitHub App の Workflows の権限は、この rig から確かめられない見込み。Task 9 の Notes に書き、マージの前に人が確かめる
- 比較テストの答えは rule-tester の言い回しで揺れる。判定は claude-md-maintenance の手順 6 のとおり、期待する行動の有無だけで行う

## Requirements Coverage

| ID | Status | Task |
|----|--------|------|
| REQ-001 | covered | Task 2〜9（manifest・`paths`）、Task 3（hook の登録） |
| REQ-002 | covered | Task 2〜9 の「直す」Step |
| REQ-003 | covered | Task 2〜9 の PR の本文の下書きの Changes（C6） |
| REQ-004 | covered | Task 2〜9 の C4 |
| REQ-005 | covered | Task 2・3 の C4（台本）、Task 9 の C4（ワークフロー） |
| REQ-006 | covered | Task 3 の Step 2 と C3 |
| REQ-007 | covered | Task 9 の Step 2・Step 4 |
| REQ-008 | covered | 全 Task（`copy` に入れない）と Verification の「配らない物」 |
| REQ-009 | covered | Task 10〜14 |
| REQ-010 | covered | Task 3〜7・10〜14 の C5 |
| REQ-011 | covered | Task 1 の Step 3・Step 4、Task 2〜9 の Notes（C6） |
| REQ-012 | covered | Task 1〜14 のブランチの順（C1）と Decision Log |
| REQ-013 | covered | 全 Task の C3・C7、Task 3 の Step 6、C2 |
