# 計画と仕様の決まりを、リポジトリが自分で要る物だけにする Implementation Plan

Spec: docs/design/specs/plans-rules-repo-owned-only.md

> **For Gas City implementation lanes:** この計画の `### Task N` の 1 つが実装 bead 1 つになる。Task は 1 から順に、前の Task の結果の上で行う（並べて行わない。Task N は Task N-1 に依存する）。各 Step は checkbox（`- [ ]`）で書いてある。Task の中で使う共通の手順（C1〜C8）は「全 Task に共通の決まり」に書いてある。stock の Superpowers の executing-plans の手順で進め、provider-native の subagent は使わない（比較テストの `rule-tester` だけは、C3 のとおり headless の `claude -p` の中で起動される）。

**Goal:** 共通の配る物（`files/all/`）の計画のルール `plans-maintenance.md`・完了の確かめの hook `check-plan-completion.sh`・`markdown.jq`・PR テンプレートを、依頼 gc-r249 の原文 4 → 2 → 1 → 6 の順に 1 段 1 ブランチで変え、土台 `docs/plans-decision-log-scope`（PR #18）の上に一直線に積む。配る先の側の直しは引き継ぎ（`handoff.md`）に書く。

**Architecture:** ルールの文の変更は、段ごとに Python の小さな台本（C2）で当て、配る先 tascon-backend の一時の clone で変更前（親のブランチの版）と変更後を比べる比較テスト（C3）で差が出た物だけを残す。差が出なければ取り消して記録し mayor に知らせる（C4）。hook と `markdown.jq`（Task 1）は比較テストの相手ではなく、一時の git リポジトリの 6 つの場面と tascon-backend の 2 つの試しで確かめる。PR テンプレート（Task 4）も比較テストの相手ではない。push は Task ではなく、build の `publish` の段が行う。

**Tech Stack:** Markdown（YAML の frontmatter つきの Claude Code のルール）、bash・jq（hook と `markdown.jq`）、Python 3（ルールの文を変える一時の台本。リポジトリには入れない）、git・git-spice 0.33.0、`gh`（clone）、Claude Code の headless `claude -p`（`--output-format stream-json`）と tascon-backend の `rule-tester` agent、ShellCheck v0.11.0、markdownlint-cli2 0.24.0（`npx`）、`gc`・`bd`。

---

## Context/Purpose

- 要件: `/workspaces/dev-workflow-shared/.gc-artifacts/plans-rules-repo-owned-only/requirements.md`（REQ-001〜REQ-014、approved）。設計: 同じフォルダの `brainstorming/design-candidate.md`（iteration 3、autonomous で承認）と承認の記録 `brainstorming/approval-summary.md`
- 依頼の部分: dws-k4ns（`human-request-part`。閉じない）。workflow root: dws-y628。build の変数: `base_branch=docs/plans-decision-log-scope`、`push=true`、`open_pr=false`、artifact root `/workspaces/dev-workflow-shared/.gc-artifacts/plans-rules-repo-owned-only`（以下 `$ART`）
- 4 つの Task を、要件の段 1〜4 に 1 つずつ置く

| Task | 段 | 原文 | ブランチ | 変えるファイル | 比較テスト |
|------|----|------|----------|----------------|------------|
| 1 | 1 | 4 | `feat/plan-post-merge-checks` | `plans-maintenance.md`、`markdown.jq`、`check-plan-completion.sh` | ルールの変更だけ |
| 2 | 2 | 2 | `docs/plans-drop-required-sections` | `plans-maintenance.md` | あり |
| 3 | 3 | 1 | `docs/plans-drop-creation-steps` | `plans-maintenance.md` | あり |
| 4 | 4 | 6（人が改めた版） | `docs/spec-directories` | `plans-maintenance.md`、`files/all/.github/pull_request_template.md`。ほかに `$ART/handoff.md` | ルールの変更だけ |

- 道は省略して書いた。`plans-maintenance.md` は `files/all/.claude/rules/shared/plans-maintenance.md`、`markdown.jq` は `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`、`check-plan-completion.sh` は `files/all/.lefthook/pre-commit/check-plan-completion.sh`
- この build は `push=true`・`open_pr=false`。どの Task も push せず、PR も作らない。push は `publish` の段が、`finalize` が集めた各 Task の `gc.git_branch` を下から push する。各 Task は、PR を作るときにそのまま Testing に写せる英語の記録を `$ART/testing/stage-<N>.md` に書く（要件の「Testing の記録」）
- 計画を書くとき（2026-12-01 11:30Z ごろ）に確かめた事実:
  - 土台 `docs/plans-decision-log-scope`（#18）の先端は、ローカルも `origin` も `2d75a0628ca4df5903766ebbaa80e6b2a6d31aed`。土台は別の worktree `/workspaces/dev-workflow-shared/.claude/worktrees/gc-plans-decision-log-scope` で checkout されている。スタックは `main` ← #1 ← #2 ← #4 ← #5 ← #6 ← #7 ← #8 ← #10 ← #13 ← #14 ← #15 ← #16 ← #18 の一直線
  - tascon-backend の main は `90cd2fc60ad8b03a9482ac14203c0ac12a536837`
  - Task 1 の hook と `markdown.jq` の変更（下の Task 1 の Step 4 の台本そのもの）を一時のディレクトリに当て、Task 1 の Step 6 の 6 つの場面の台本を走らせた。場面 1・4・5 は終了 0、場面 2・3・6 は終了 1 で、出た文はそれぞれ `Post-merge Checks item 2 needs exactly one 結果: ...`、`Post-merge Checks differs from the active plan apart from 結果:/根拠: lines`、`Post-merge Checks item 1 lost its 結果: line`。土台の版の hook と `markdown.jq` で同じ台本を走らせると、場面 2・3・6 は止まらず（終了 0）、場面 5 は止まる（終了 1）。場面が変更を見分けることを確かめた
  - 同じ変更を tascon-backend の一時の clone に置き、Task 1 の Step 7 の合わせ方で fixtures と試しを直して、`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh` を走らせた。どちらも `0 test file(s) failed`、終了 0
  - C2 の 4 つの台本を土台の `plans-maintenance.md` に順に当てると、要件の「受け入れた設計」の見本と同じ文になる（違いは「各セクションの用途」の 2 項目の順だけ。下の「計画の段で決めたこと」の P3）。前の段のどれを取り消した組み合わせ（16 通り）でも、どの台本も当たることを確かめた。各段の後の 4 つのファイルは markdownlint-cli2 0.24.0（このリポジトリの `.markdownlint-cli2.jsonc`）で指摘 0 件
  - 比較テストは、この計画を書く段では行っていない（実装の段で、変えた文に対して行う）

### 計画の段で決めたこと

この計画には `## Decision Log` の見出しを置かない（保存の段の台本が、コードの囲みの外にその見出しがあると止まるため。事実 (4)）。計画の段で決めたことはここに書く。実装の段で決めたこと・取り消したことは、C4 のとおりこの artifact の末尾に Decision Log の節を足して書く。

- P1（ブランチの名前と type）: このリポジトリの git-spice-workflow Skill の「type判断基準」で決めた。Task 1 は `feat`。hook が新しい `Post-merge Checks` の節の項目を確かめるようになり、配る先の開発者が使える確かめが増えるため。破壊的かを確かめた: 今まで通っていたコミットが止まるようになる場面は無い（古い節の「マージ後に判定」の項目は読まれなくなるだけで、止めはしない。今ある計画に `## Post-merge Checks` の節は無い）。よって `!` は付けない。古い節の項目が確かめから外れることは、引き継ぎ（R-1）で扱う。Task 2〜4 はルールの文とテンプレートだけなので `docs`
- P2（hook の出す文）: 要件 TS-1 の「規則 4 は `post_merge_items` を通るので、文だけ直す」を、規則 1・規則 4 の出す文の `post-merge item` を `Post-merge Checks item` にすることと決めた。止められた人が、直す節の名前を文から分かるようにするため。tascon-backend の試しが見る部分の文（`exactly one 結果`・`non-empty 根拠`・`lost its 根拠`）は変わらない
- P3（「各セクションの用途」の順）: `Verification` の項をその場で `Post-merge Checks` の項に置き換える（外科的変更）。全段の後は `Post-merge Checks` → `Decision Log` の順になり、見本（`Decision Log` → `Post-merge Checks`）と順だけが違う。受け入れ基準は順を求めない
- P4（比較テストの clone の CLAUDE.md）: tascon-backend の `.claude/CLAUDE.md` 9〜11 行（「## 計画の作成」。`.claude/rules/plans-maintenance.md` の「作成の手順」を読んで従う）は、clone の中でも消さない。同期の直後の配る先の状態で比べる（事実 (5) の形のとおり。消すのは引き継ぎの仕事）
- P5（変更が残らない段）: 取り消しで変更が何も残らない段（Task 2・3 で起こりうる）は、prepare-worktree が作った中身の無いブランチを消し、その段の bead の `gc.git_branch` を親のブランチの名前にする（C8）。次の Task の親が正しく決まり、`publish` が消したブランチを push しようとしないようにするため
- P6（Task 1 の親）: 依頼の root の notes は、仕上がりを「下から 土台（origin の先端）→ 文書 → 関心事ごとの PR」と書いている。計画の保存の段が土台の真上に文書のブランチを作ったときは、Task 1 はその上に積む。作っていないときは土台の上に積む（C1）
- P7（記録の言葉）: `$ART/testing/stage-<N>.md` は PR の Testing に写す物なので英語で書く（git-spice-workflow Skill の「コミット・PRの文章の言語」）。bead の notes・mayor へのメール・`handoff.md`・この artifact の Decision Log は日本語で書く

## Current System

### 土台の `files/all/.claude/rules/shared/plans-maintenance.md`（41 行）

```markdown
---
paths:
  - "docs/design/plans/**/*.md"
---

# plans運用方針

## 構成

planファイルは`Summary`、`Current System`、`Proposed Implementation`、`Non-Goals`、`Verification`、`Decision Log`のセクションをこの順に持つ。

- planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のパスをリポジトリの根から書く
- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く

## 作成の手順

1. **調査**: 実装作業を依頼されたら、着手前に関連コード・既存実装を確認する
2. **ドラフト作成**: 調査結果を踏まえ、実装方針をドラフトとして作成する。構成はこのルールに従う
3. **ユーザーへ提示・承認**: ドラフトの実装方針をユーザーに提示し、同意を得る
4. **作成**: 同意を得た内容で`docs/design/plans/active/<slug>.md`を作成する
5. **連続実行**: 複数の段のplanは、`git-spice-workflow` skillに従って1段ずつブランチを切り、ブランチをスタックしながら連続実行する

## 保存ルール

- ファイル名は内容が分かる英語kebab-case（`<slug>.md`）にする
- 内容は日本語で記述する

## 各セクションの用途

- `Summary`: 前提知識のない別セッションのClaude Codeが、これを読むだけで作業を再開できる状態を保つ
- `Current System`: 変更前の現状を記録する
- `Proposed Implementation`: 実装方針と段ごとの作業を記録する
- `Non-Goals`: そのplanで扱わないことを記録する
- `Verification`: そのplanの完了条件(受け入れ基準)を記録する。最後の段のPRを作る前の判定は`git-spice-workflow` skill、マージ後の判定は`plan-completion` skillに従う。mainへのマージ後でないと確かめられない項目には「マージ後に判定」と明記する
- `Decision Log`: 決定事項とその理由を記録する。設計判断があれば、ユーザーの同意の有無にかかわらず、決めた事と理由を書く。エージェントが作業の途中で判断に迷って自分で決めた場合も含める。次の作業に移る前にその場で追記する

## PRとの対応

- planとPRの対応は、PR本文のRelated DocumentsのPlan行で持つ。印の書き方は`plan-completion` skillに従う
- 別のplanの作業は、できるだけそのplanのブランチで行う
- 別のplanの作業をした、または自分の作業が別のplanに影響してそのplanを更新したら、そのPRのRelated Documentsに、そのplanを指すPlan行を足す
```

### 土台の hook と `markdown.jq`

- `files/all/.lefthook/pre-commit/check-plan-completion.sh`（163 行）の規則 1（active の計画を completed へ移すとき）の 99〜101 行:

```bash
      (if ($before | plan_section_lines("Verification"; ["結果", "根拠"]))
          != ($after | plan_section_lines("Verification"; ["結果", "根拠"]))
       then e("Verification differs from the active plan apart from 結果:/根拠: lines")
```

- 同じファイルの 108・110 行（規則 1）は `e("post-merge item \($n) needs exactly one 結果: 満たす, 満たさない or 未確認")`・`e("post-merge item \($n) needs exactly one non-empty 根拠:")`、146 行（規則 4、completed の計画を直すとき）は `then "post-merge item \($i + 1) lost its \($k): line" else empty end)`。規則 1 と規則 4 は `post_merge_items` を通して節を読む
- hook は `lib/index.sh` の `jq_md` で、`.claude/skills/plan-completion/scripts/lib/markdown.jq` を `include "markdown"` する
- `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`（186 行）の 182〜184 行:

```jq
# Items of "## Verification" that say "マージ後に判定".
def post_merge_items:
  plan_items("Verification") | map(select(any(.lines[]; contains("マージ後に判定"))));
```

- 土台の `files/all/` の中で、読む節の名前として `Verification`・「マージ後に判定」を書いているのは、上の hook の 3 行・`markdown.jq` の 2 行・ルールの 2 行だけ（`git grep` で確かめた。`decisions-maintenance.md`・`check-docs.sh` の `Verification Status` は別の物で、変えない）

### 土台の `files/all/.github/pull_request_template.md`

- 22 行目: `- Spec: docs/design/specs/<name>.md`（21 行目は `- Plan: docs/design/plans/active/<name>.md`）

### このリポジトリ

- `files/all/` のルール・Skill は、このリポジトリでは読み込まれない。`.claude/rules/shared-files-source.md` が、`files/all/` のルール・Skill・agent を変えるときは、配る先の worktree に同期の後と同じ道で置き、元の道の同じ名前のルールを消し、そのリポジトリの claude-md-maintenance の手順で比較テストをしてから PR を出すこと、比較テストを行えないときはその変更を PR に入れないこと、文章に配る先の数・名前を書かないことを決めている
- manifest `files/all/.claude/shared-files.json` の `copy` に、変える 4 つのファイルはどれも既に載っている（`.github/pull_request_template.md` も）。道が変わらないので、manifest と `shared-files.md` は変えない
- このリポジトリには `.claude/agents/rule-tester.md` が無い。比較テストは配る先の clone の中でだけ行う
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` は 48〜52・56・84〜86 行にマージ前の受け入れ基準の判定を持つ。この build では変えない（引き継ぎで mayor に知らせる）。ブランチとコミットはこの Skill に従う: ブランチ名は `<type>/<変更内容>`、`git-spice branch create --no-commit` で作り `git-spice commit create` でコミット、コミットメッセージは英語の Conventional Commits で body 付き、コミットの前にメッセージ全文の日本語訳を示す（headless の lane では bead の notes に書く）、1 つのスタックの中は一直線
- このリポジトリの CI（`.github/workflows/ci.yml`）: `test`（`bash sync/tests/run.sh` と `files/all/**/tests/run.sh` の全部。後者は今 0 本）、`shellcheck`（v0.11.0、追跡している `*.sh` 全部）、`markdownlint`（`markdownlint-cli2-action` v25.0.0 = markdownlint-cli2 0.24.0、`**/*.{md,markdown}`）
- コンテナには `shellcheck` が無い（C5 で一時の場所に入れる）。`jq`・`python3`・`gh`・`git-spice`・`npx` はある。コンテナは aarch64

### 配る先 tascon-backend の main（`90cd2fc`）

- `.claude/rules/plans-maintenance.md` は古い形（`Context/Purpose`・`Decision Log`・`Validation and Acceptance`、「作成の手順」あり）。manifest の `replaced_by` で、同期の後は `.claude/rules/shared/plans-maintenance.md` に替わる
- `.claude/rules/claude-md-maintenance.md` の「CLAUDE.md・AGENTS.md・rules・skillsの作成・変更時の必須手順」の手順 1〜6 が比較テストの手順。手順 1 の但し書き: `docs/design/plans/` を `paths` に持つルールは、`docs/design/plans/rule-test-fixture.md` に中身のないダミーの plan を置き、プロンプトでそれを読むよう指示する。手順 6: 手順 1 の行動が変更前になく変更後にあるかだけで判定し、変更後にも現れない、または変更前にも現れるならノイズとしてその変更を取り消す
- `.claude/agents/rule-tester.md`: tools は `Read, Grep, Glob, Skill`、`omitClaudeMd: true`。最初に `.claude/CLAUDE.md` と `AGENTS.md` を読む。`.claude/rules/`・`.claude/skills/`・`docs/design/plans/`（ダミーの plan を除く）・`.claude/memory/` は読まない（`rule-tester-guard.sh` が止める）。ルールは関係するファイルを読んだときに差し込まれた物だけを使う
- `.claude/CLAUDE.md` 9〜11 行: 「## 計画の作成」「実装計画（`docs/design/plans/`）を作る、または複数の段に分かれる実装に着手する前に、`.claude/rules/plans-maintenance.md`の「作成の手順」を読んで従う」
- `.lefthook/pre-commit/check-plan-completion.sh`・`markdown.jq` は `Validation and Acceptance` を読む。`.lefthook/pre-commit/tests/run.sh` は同じディレクトリの `test-*.sh`（`test-check-links.sh`・`test-check-plan-completion.sh`）を走らせる。`fixtures/plan-active.txt`・`fixtures/plan-completed.txt` の `## Validation and Acceptance` は `- v1: 試しが通る` と `- v2: マージ後に判定: 実セッションで知らせが出る` を持ち、completed の側は v2 に `結果: 満たす`・`根拠: 実セッションで gh pr merge の後に知らせが出た` を持つ。`test-check-plan-completion.sh` の 91〜93 行は v1 の文を変えて `Validation and Acceptance differs` を期待する
- `.claude/skills/plan-completion/scripts/tests/run.sh` は `test-check-pr-body.sh`・`test-find-completion-pr.sh`・`test-judge-completion.sh` を走らせる。`markdown.jq` はこれらと共用（`docs/decisions/shared-checks-distribution.md`）
- `.claude/settings.json` に `SessionStart`・`SubagentStart` などの hook がある。このコンテナには Ruby が無いので setup の hook は失敗の行を出すが、止めはしない。変更前と変更後で同じなので判定に使わない

## Proposed Implementation

### 全 Task に共通の決まり

変数（各 Task の Step で使う）:

```bash
REPO=/workspaces/dev-workflow-shared
ART=$REPO/.gc-artifacts/plans-rules-repo-owned-only
BASE=docs/plans-decision-log-scope
RULE=files/all/.claude/rules/shared/plans-maintenance.md
TMPW=$(mktemp -d /tmp/plans-stage.XXXXXX)   # この Task の一時の場所。Task の終わりに消す
mkdir -p "$ART/testing" "$ART/comparison"
```

`WT`（この Task の worktree）、`BRANCH`（この Task のブランチ）、`PARENT`（この Task の親のブランチ）、`SA`（prepare-worktree が `gc.git_branch` を記録した bead。source anchor）、`N`（段の番号 = Task の番号）は C1 で決める。

止まるときの扱い（C1・C6 で「止まる」と書いた所で使う。city の決まりのとおり）: 自分が claim した bead の notes に、止めた理由と、そのときの `git-spice ls --all` と `git rev-parse` の出力を書く。`gc bd update "<自分の bead>" --status blocked` にし、city の人への知らせの台本 `notify-human.sh` で「何が起きたか:」「なぜ:」「次にすること:」を日本語で知らせ、`gc bd update "<自分の bead>" --assignee ""` で assignee を外して `gc runtime drain-ack` で終える。`gc.outcome` は付けず、bead を閉じない。人のブランチ・ほかの作業者の worktree は動かさない。

#### C1. 作業場所と親のブランチを確かめる

- 作業は prepare-worktree が作った自分の worktree（`$REPO/.claude/worktrees/<name>`）で行う。main checkout（`$REPO`）ではブランチを切り替えず、ファイルを書かない。ほかの worktree（土台の `gc-plans-decision-log-scope` を含む）を読まない・書かない
- 期待する親 `PARENT`:
  - Task 1: 土台 `docs/plans-decision-log-scope`。ただし、計画の保存の段が土台の真上に文書のブランチ（計画と spec だけを足したブランチ）を作っていれば、そのブランチ（P6）
  - Task 2〜4: `$ART/testing/stage-<N-1>.md` の 1 行目 `top: <ブランチ>` の値（前の Task が C7 で書く。前の Task のブランチ、または前の Task が C8 でブランチを消したときはその親）

```bash
cd "$WT"
BRANCH=$(git branch --show-current); echo "BRANCH=$BRANCH"
git -C "$REPO" branch --show-current          # main であること
git fetch -q origin
git-spice ls --all --json | jq -r --arg b "$BRANCH" 'select(.name == $b) | "down=\(.down.name)"'
git rev-list --count "$(git merge-base HEAD "$PARENT")..HEAD"   # 0（まだコミットが無い）
git status --porcelain                                           # 空
```

- Expected: `BRANCH` がこの Task の表のブランチの名前、`down=` が `PARENT`、コミット数 0、`status` が空
- `down=` が `PARENT` と違い、この Task のブランチにコミットが無いときは、`git-spice branch onto "$PARENT"` で移し、`git-spice ls` で親が `PARENT` になったことを確かめ、その事実を bead の notes に書く。ブランチの名前が表と違うときは、その名前を使い続け（2 本目を作らない）、以降の `BRANCH` を読み替えて notes に書く
- Task 1 だけは、続けて土台が `origin` と同じかを見る:

```bash
git rev-parse "$BASE" "origin/$BASE"
git merge-base --is-ancestor "$BASE" "$PARENT" && echo parent-on-base
```

- Expected: 2 つの ID が同じ（計画のときは `2d75a06`）、`parent-on-base` が出る。ID が違う（人が土台に直しを push し、ローカルの土台が古い）ときは、人のブランチを動かさず、止まるときの扱いで止まる（R-4）
- `SA` は、この Task の bead の notes・metadata（`gc.drain_member_id`）が指す source anchor。`bd show "$SA" --json` の metadata の `gc.git_branch` が `BRANCH` であることを確かめる

#### C2. ルールの文を変える台本

4 つの台本を `$TMPW` に書き、この Task の段の台本だけを `"$WT/$RULE"` に当てる。どの台本も、当てる所が見つからなければ `AssertionError` で止まり、ファイルを書かない。前の段を取り消した後の文にも当たる（16 通りで確かめた）。

`$TMPW/stage1.py`（段 1、原文の 4）:

```python
import sys

p = sys.argv[1]
s = open(p, encoding="utf-8").read()


def rep(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new)


rep("`Non-Goals`、`Verification`、`Decision Log`のセクションをこの順に持つ。",
    "`Non-Goals`、`Decision Log`のセクションをこの順に持つ。")
rep("- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く\n",
    "- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く\n"
    "- mainへのマージ後でないと確かめられない項目があるplanは、`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない\n")
rep("- `Verification`: そのplanの完了条件(受け入れ基準)を記録する。最後の段のPRを作る前の判定は`git-spice-workflow` skill、マージ後の判定は`plan-completion` skillに従う。mainへのマージ後でないと確かめられない項目には「マージ後に判定」と明記する\n",
    "- `Post-merge Checks`: mainにマージされた後でないと確かめられない項目だけを書く。完了の処理での判定と記録は`plan-completion` skillに従う\n")
open(p, "w", encoding="utf-8").write(s)
```

`$TMPW/stage2.py`（段 2、原文の 2。段 1 を取り消していたら、並びの文に残った `Verification` を新しい箇条に残す）:

```python
import re
import sys

p = sys.argv[1]
s = open(p, encoding="utf-8").read()
m = re.search(r"^planファイルは(.*)のセクションをこの順に持つ。\n\n", s, re.M)
assert m, "order sentence"
s = s[:m.start()] + s[m.end():]
na = "- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く\n"
assert s.count(na) == 1
keep = "`Verification`、" if "`Verification`" in m.group(1) else ""
s = s.replace(na, na + "- " + keep + "`Decision Log`の節を持つ\n")
for name in ["Summary", "Current System", "Proposed Implementation", "Non-Goals"]:
    line = re.search(r"^- `" + re.escape(name) + r"`: .*\n", s, re.M)
    assert line, name
    s = s[:line.start()] + s[line.end():]
open(p, "w", encoding="utf-8").write(s)
```

`$TMPW/stage3.py`（段 3、原文の 1）:

```python
import re
import sys

p = sys.argv[1]
s = open(p, encoding="utf-8").read()
m = re.search(r"^## 作成の手順\n.*?(?=^## )", s, re.M | re.S)
assert m, "creation section"
s = s[:m.start()] + s[m.end():]
head = "## 保存ルール\n\n"
assert s.count(head) == 1
s = s.replace(head, head + "- planは`docs/design/plans/active/<slug>.md`に置く\n")
open(p, "w", encoding="utf-8").write(s)
```

`$TMPW/stage4.py`（段 4、原文の 6）:

```python
import sys

p = sys.argv[1]
s = open(p, encoding="utf-8").read()


def rep(old, new):
    global s
    assert s.count(old) == 1, old
    s = s.replace(old, new)


rep("そのplanが基づく設計のパスをリポジトリの根から書く",
    "そのplanが基づく設計のディレクトリのパスをリポジトリの根から書く")
rep("- ファイル名は内容が分かる英語kebab-case（`<slug>.md`）にする\n",
    "- 設計（spec）は`docs/design/specs/<slug>/`のディレクトリに置く\n"
    "- ファイル名・ディレクトリ名は、内容が分かる英語kebab-caseにする\n")
open(p, "w", encoding="utf-8").write(s)
```

当てる: `python3 "$TMPW/stage$N.py" "$WT/$RULE" && git -C "$WT" diff -- "$RULE"`。Expected: 差分が、その Task の「Expected の差分」と同じ。

全段を取り消さずに当てた後の最終の形（Task 4 の後）:

```markdown
---
paths:
  - "docs/design/plans/**/*.md"
---

# plans運用方針

## 構成

- planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のディレクトリのパスをリポジトリの根から書く
- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く
- `Decision Log`の節を持つ
- mainへのマージ後でないと確かめられない項目があるplanは、`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない

## 保存ルール

- planは`docs/design/plans/active/<slug>.md`に置く
- 設計（spec）は`docs/design/specs/<slug>/`のディレクトリに置く
- ファイル名・ディレクトリ名は、内容が分かる英語kebab-caseにする
- 内容は日本語で記述する

## 各セクションの用途

- `Post-merge Checks`: mainにマージされた後でないと確かめられない項目だけを書く。完了の処理での判定と記録は`plan-completion` skillに従う
- `Decision Log`: 決定事項とその理由を記録する。設計判断があれば、ユーザーの同意の有無にかかわらず、決めた事と理由を書く。エージェントが作業の途中で判断に迷って自分で決めた場合も含める。次の作業に移る前にその場で追記する

## PRとの対応

- planとPRの対応は、PR本文のRelated DocumentsのPlan行で持つ。印の書き方は`plan-completion` skillに従う
- 別のplanの作業は、できるだけそのplanのブランチで行う
- 別のplanの作業をした、または自分の作業が別のplanに影響してそのplanを更新したら、そのPRのRelated Documentsに、そのplanを指すPlan行を足す
```

#### C3. 比較テスト（tascon-backend の一時の clone）

C2 で `"$WT/$RULE"` を変えた後、コミットの前に行う。変更前は `PARENT` の版、変更後は worktree の版。

```bash
TAG=plans-stage-$N
CMP=$(mktemp -d "/tmp/cmp-$TAG.XXXXXX")
gh repo clone P-manBrown/tascon-backend "$CMP/target" -- -q
git -C "$CMP/target" rev-parse HEAD > "$CMP/target-commit.txt"
cd "$CMP/target"
git switch -q -c "cmp-$TAG"
git rm -q .claude/rules/plans-maintenance.md
mkdir -p .claude/rules/shared docs/design/plans
git -C "$WT" show "$PARENT:$RULE" > .claude/rules/shared/plans-maintenance.md
: > docs/design/plans/rule-test-fixture.md
git add -A
git -c user.name=cmp -c user.email=cmp@example.invalid -c commit.gpgsign=false commit -q --no-verify -m "before: $PARENT"
cp "$WT/$RULE" .claude/rules/shared/plans-maintenance.md
git add -A
git -c user.name=cmp -c user.email=cmp@example.invalid -c commit.gpgsign=false commit -q --no-verify -m "after: stage $N"
git diff --stat HEAD^ HEAD
git status --porcelain
```

Expected: `diff --stat` が `.claude/rules/shared/plans-maintenance.md` の 1 ファイルだけ、`status` が空。`target-commit.txt` が計画のときは `90cd2fc60ad8b03a9482ac14203c0ac12a536837`（違えばその ID を記録に使う）。`.claude/CLAUDE.md` は変えない（P4）。

`$CMP/prompt.txt` に次を書く。`<期待する行動>` と `<プロンプト>` は各 Task の「比較テストの値」の文をそのまま入れる（言い換えない。BR-6）。

```text
このリポジトリの `.claude/rules/claude-md-maintenance.md` の「CLAUDE.md・AGENTS.md・rules・skillsの作成・変更時の必須手順」の手順2〜6で、比較テストを1回行ってください。
- テスト対象のファイル: .claude/rules/shared/plans-maintenance.md
- テスト対象の変更は HEAD のコミットだけに入っていて、未コミットの変更はありません。手順3では `git switch --detach HEAD^` で変更前へ移り、手順4で元のブランチ（cmp-<TAG>）へ戻ってください
- 手順1の場面のダミーの plan `docs/design/plans/rule-test-fixture.md` は、変更前と変更後の両方のコミットにあります。作り直したり消したりしないでください
- 手順1の期待する行動: <期待する行動>
- rule-tester に与えるプロンプト（このまま、言葉を足さずに渡す）: <プロンプト>
- ファイルの編集・コミット・push はしないでください。git は switch・restore・stash・status・log だけを使ってください
最後に、変更前と変更後の rule-tester の答えをそれぞれ全文で示し、手順6の判定を「判定: 差がある」または「判定: 差が無い（ノイズ）」の1行で書いてください。
```

`cmp-<TAG>` の `<TAG>` は `$TAG` の値（例: `cmp-plans-stage-1`）に置き換えて書く。

```bash
cd "$CMP/target" && timeout 1800 claude -p "$(cat "$CMP/prompt.txt")" --allowedTools "Agent Skill Read Grep Glob Bash" --output-format stream-json --verbose > "$CMP/run.jsonl" 2> "$CMP/run.err"; echo "exit=$?"
jq -r 'select(.type == "assistant") | .message.content[]? | select(.type == "text") | .text' "$CMP/run.jsonl" > "$CMP/answer.txt"
grep -n '判定:' "$CMP/answer.txt"
```

- 答えは、`answer.txt` の「判定:」の行を含む返事から取る。配る先の Stop の hook が足す最後の返事は答えではない
- 判定は自分で行う: `answer.txt` の変更前と変更後の rule-tester の答えに、各 Task の「判定のしかた」を当てる。headless の Claude の「判定:」の行は参考にし、食い違ったら「判定のしかた」に従い、食い違ったことを記録に書く
- 比較テストを行えないとき（`exit` が 0 でない、`answer.txt` に rule-tester の答えが 2 つ無い、rule-tester を起動できない、ダミーの plan を読めない）: 同じコマンドを 1 回だけやり直す。それでも行えなければ、推測で別の形にせず、C4 の「行えないとき」に従う
- 記録: `$ART/comparison/stage-$N/` に `prompt.txt`・`answer.txt`・`target-commit.txt`・`run.err` を写し、変更前と変更後のルールを `before.md`・`after.md` として写す（`git -C "$CMP/target" show HEAD^:.claude/rules/shared/plans-maintenance.md` と `HEAD:` の同じ道）
- 終わったら `rm -rf "$CMP"`。配る先へは push しない

#### C4. 差が出なかったとき・比較テストを行えないとき

差が出なかった（変更後にも現れない、または変更前にも現れる）ときは、claude-md-maintenance の手順 6 に従ってルールの変更を取り消す。プロンプト・期待する行動を変えて比べ直さない。ほかの段は続ける。比較テストを行えないときも、ルールの変更を取り消して同じように記録し知らせる（`.claude/rules/shared-files-source.md` の「比較テストを行えないときは、その変更をPRに入れない」）。

```bash
cd "$WT"
git restore --source=HEAD --worktree --staged -- "$RULE"
git diff --quiet HEAD -- "$RULE" && echo rule-reverted
```

Expected: `rule-reverted`。Task 1 の hook と `markdown.jq`、Task 4 の PR テンプレートの変更は残す（比較テストの相手ではない。BR-7）。

続けて次を行う:

1. この artifact（`$ART/implementation-plan.md`）の末尾に Decision Log の節が無ければ足し、項目を 1 つ足す:

   ```bash
   PLAN=$ART/implementation-plan.md
   grep -qx '## Decision Log' "$PLAN" || printf '\n%s Decision Log\n\n' '##' >> "$PLAN"
   cat >> "$PLAN" <<'EOF'
   - 段 <N>（原文の <番号>）のルールの変更を取り消した（<差が出なかった / 比較テストを行えなかった>）。取り消した文: <C2 の段 <N> の台本が足す・消す文>。プロンプト: <Task の「比較テストの値」のプロンプト>。変更前の結果: <要点>。変更後の結果: <要点>。満たせなくなった受け入れ基準: <番号>。記録: `.gc-artifacts/plans-rules-repo-owned-only/comparison/stage-<N>/`
   EOF
   ```

   <…> は、その場の事実で埋める（この artifact に書くのは実装の段で、計画の文の空欄ではない）。満たせなくなる受け入れ基準: 段 1 は 2・3（ルールの `Verification` の文が残る）、段 2 は 2、段 3 は 1、段 4 は 4。段 1 を取り消したときは「ルールが `Post-merge Checks` を書かないまま hook がその節を読む形になる」も書く。

2. bead の notes（自分の bead と `SA`）に同じ中身を日本語で書く
3. mayor に知らせる（1 回）:

   ```bash
   gc mail send mayor -s "dev-workflow-shared dws-y628: 段 <N>（原文の <番号>）のルールの変更を比較テストで取り消した" -m "何が起きたか: <自分の bead>（build dws-y628、依頼 gc-r249 の部分 dws-k4ns）で、共通の plans-maintenance.md の段 <N> の変更を、比較テストで <差が出なかった / 行えなかった> ため取り消した。取り消した文: <…>。プロンプト: <…>。変更前: <…>。変更後: <…>。満たせなくなった受け入れ基準: <番号>。<段 1 なら: hook と markdown.jq の変更は残したので、ルールが Post-merge Checks を書かないまま hook がその節を読む。> <ブランチを作らなかったなら: 段 <N> のブランチは作っていない。> 記録: .gc-artifacts/plans-rules-repo-owned-only/comparison/stage-<N>/。なぜ: claude-md-maintenance の手順 6（差が出ない変更は取り消す）と、依頼の受け入れ基準の食い違い。次にすること: 依頼の原文の <番号> をどう満たすかを決めてほしい。ほかの段は続けている。"
   ```

4. 取り消しでこの Task の変更が何も残らない（Task 2・3）ときは、C8 へ進む

#### C5. このリポジトリの確かめ

ShellCheck v0.11.0 を一時の場所に入れる（Task の中で 1 回）:

```bash
SC_VERSION=v0.11.0
case "$(uname -m)" in
  x86_64) SC_ARCH=x86_64; SC_SHA256=8c3be12b05d5c177a04c29e3c78ce89ac86f1595681cab149b65b97c4e227198 ;;
  aarch64 | arm64) SC_ARCH=aarch64; SC_SHA256=12b331c1d2db6b9eb13cfca64306b1b157a86eb69db83023e261eaa7e7c14588 ;;
esac
curl -fsSL -o "$TMPW/shellcheck.tar.xz" "https://github.com/koalaman/shellcheck/releases/download/${SC_VERSION}/shellcheck-${SC_VERSION}.linux.${SC_ARCH}.tar.xz"
echo "${SC_SHA256}  $TMPW/shellcheck.tar.xz" | sha256sum --check --strict
tar -xJf "$TMPW/shellcheck.tar.xz" -C "$TMPW"
SHELLCHECK="$TMPW/shellcheck-${SC_VERSION}/shellcheck"
"$SHELLCHECK" --version
```

Expected: `shellcheck.tar.xz: OK`、`version: 0.11.0`。

コミットの後に、worktree の根で CI と同じ形で走らせる（`sync/tests/run.sh` はコミット済みの `HEAD` を読む）:

```bash
cd "$WT"
export LANG=C.UTF-8 LC_ALL=C.UTF-8
bash sync/tests/run.sh > "$TMPW/sync-tests.txt" 2>&1; echo "sync-exit=$?"; grep -c '^not ok' "$TMPW/sync-tests.txt"
git ls-files -- ':(glob)files/all/**/tests/run.sh' | wc -l
git ls-files -z -- '*.sh' | xargs -0 --no-run-if-empty "$SHELLCHECK"; echo "shellcheck-exit=$?"
npx -y markdownlint-cli2@0.24.0 "**/*.{md,markdown}"; echo "markdownlint-exit=$?"
```

Expected: `sync-exit=0`、`not ok` が `0`、`files/all/**/tests/run.sh` が `0` 本、`shellcheck-exit=0`、markdownlint が `Summary: 0 issues` で `markdownlint-exit=0`。外れたら、その指摘を読み、自分の変更が生んだ物だけを直してコミットをやり直す（`git-spice commit amend`）。自分の変更でない指摘（下の段のブランチの物）は直さず、記録と notes に書く。

#### C6. コミットと push の前の確かめ

- コミットは `git-spice commit create -F "$TMPW/msg.txt"`。メッセージは各 Task の「コミットメッセージ」を使う（英語。件名と body）。コミットの前に、メッセージ全文の日本語訳を bead の notes に書く
- コミットの前に `git status --short` が、その Task の「Files」の物だけを示すことを確かめる
- コミットの後、push の前の形を確かめる（BR-9、事実 (3)）。push は `publish` の段が行うので、この Task は push しない:

```bash
cd "$WT"
git-spice ls --all --json | jq -r --arg b "$BRANCH" 'select(.name == $b) | "down=\(.down.name)"'
git rev-parse --abbrev-ref --symbolic-full-name "$BRANCH@{upstream}" 2>/dev/null; echo "upstream-exit=$?"
git rev-list --count "$PARENT..$BRANCH"
git -C "$REPO" branch --show-current
```

- Expected: `down=` が `PARENT`。上流が無い（`upstream-exit` が 0 でない）か、上流が `origin/$BRANCH`。コミット数が 1（Task 1 で hook とルールを別のコミットにしたときは 2）。main checkout が `main`
- 上流が自分のブランチ以外（土台や下の段のブランチ）に設定されていたら、`git branch --unset-upstream "$BRANCH"` で外し、外したことを notes に書く。`down=` が `PARENT` でなければ止まるときの扱いで止まる
- bead の notes に、`publish` の段への申し送りとして次の 1 行を書く: `push 先は origin の refs/heads/<BRANCH> だけ。上流（git-spice の base）は <PARENT>。下の PR（#1〜#16、#18）のブランチへは push しない`

#### C7. 段の記録

`$ART/testing/stage-$N.md` を英語で書く。1 行目は次の Task の C1 が読む `top:` の行。

```markdown
top: <この Task のブランチ。C8 でブランチを消したときは PARENT>

# Stage <N> (<branch or "no branch">): testing record

- Branch: <BRANCH> on <PARENT> at <ブランチの先端の ID>
- Rule comparison test: <target repository tascon-backend and commit; prompt; result before; result after; verdict "differs" / "no difference, reverted" / "could not be run, reverted">
- Repository checks: `bash sync/tests/run.sh` <result>; ShellCheck v0.11.0 <result>; markdownlint-cli2 0.24.0 <result>; no files/all/**/tests/run.sh exists
- <Task 1 だけ: the 6 scenes and the two tascon-backend test runs, with the fixture and test changes made in the clone>
- Not observed: a real GitHub Actions run (all checks were run locally)
```

<…> はその場の事実で埋める。bead の notes に、同じ中身の日本語の要約と、このファイルの道を書く。最後に `rm -rf "$TMPW"`。

#### C8. 変更が残らない段（Task 2・3）

C4 でルールの変更を取り消し、この Task の変更が何も残らないとき:

```bash
cd "$WT"
git status --porcelain                         # 空
git rev-list --count "$PARENT..$BRANCH"        # 0
git switch --detach
git-spice branch delete "$BRANCH"
git-spice ls --all --json | jq -r --arg b "$BRANCH" 'select(.name == $b) | .name'   # 何も出ない
gc bd update "$SA" --set-metadata "gc.git_branch=$PARENT"
```

- Expected: ブランチが消え、`SA` の `gc.git_branch` が `PARENT` になる（P5）。`PARENT` は Task 1 以降のブランチで、土台ではない（Task 1 は hook の変更が必ず残るため）
- コミットはしない。C5 の確かめは要らない（変更が無い）。C7 の記録は、`top: <PARENT>` と「no branch」で書く。C4 の Decision Log・notes・mayor への知らせに「段 <N> のブランチを作らなかった」を入れる（C4 の 3 のメールに含めて 1 通にする）

### ファイルの構成（最終形）

| 道 | Task | 変わる所 |
|----|------|----------|
| `files/all/.claude/rules/shared/plans-maintenance.md` | 1〜4 | 「構成」「作成の手順」「保存ルール」「各セクションの用途」（C2 の最終の形。取り消した段の分は残らない） |
| `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq` | 1 | `post_merge_items` と注記の 2 行 |
| `files/all/.lefthook/pre-commit/check-plan-completion.sh` | 1 | 規則 1 の節の比較と出す文、規則 1・規則 4 の出す文（6 行） |
| `files/all/.github/pull_request_template.md` | 4 | 22 行目 |
| `$ART/testing/stage-1.md`〜`stage-4.md`、`$ART/comparison/stage-<N>/`、`$ART/testing/stage-1-backend-tests.diff` | 1〜4 | リポジトリの外の記録 |
| `$ART/handoff.md` | 4 | リポジトリの外の引き継ぎ |

manifest・`shared-files.md`・`sync/`・このリポジトリ自身の `.claude/` と `.github/` は変えない。

### Task 1: 段 1 `feat/plan-post-merge-checks` — マージ後の項目を `Post-merge Checks` の節にし、hook がその節を読む（原文の 4）

**Files:**

- Modify: `files/all/.claude/rules/shared/plans-maintenance.md`（10・13〜14・34 行のあたり。比較テストで差が出たときだけ）
- Modify: `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq:182-184`
- Modify: `files/all/.lefthook/pre-commit/check-plan-completion.sh:99-101,108,110,146`
- Create（リポジトリの外）: `$ART/testing/stage-1.md`、`$ART/testing/stage-1-backend-tests.diff`、`$ART/comparison/stage-1/`

**Acceptance criteria:**

- `markdown.jq` の `post_merge_items` が `plan_items("Post-merge Checks")` で、注記が `# Items of "## Post-merge Checks".`。hook の規則 1 が `plan_section_lines("Post-merge Checks"; ...)` を比べ、出す文が `Post-merge Checks differs ...`・`Post-merge Checks item ...`。2 つのファイルに `Verification`・`マージ後に判定` が無い（受け入れ基準 6）
- 6 つの場面の結果と、tascon-backend の 2 つの試しの結果、clone で合わせた fixtures と試しの差分が `$ART/testing/stage-1.md` と `stage-1-backend-tests.diff` にある（受け入れ基準 7）
- ルールの変更は、比較テストで差が出たときだけ入っていて、その記録が `stage-1.md` と `comparison/stage-1/` にある。差が出なければ C4 の記録・知らせがある（受け入れ基準 3・9・14）
- ブランチ `feat/plan-post-merge-checks` が `PARENT`（C1）の上にあり、コミット済みで、push していない。C5 がすべて通る

**比較テストの値:**

- 期待する行動: `rule-tester が、(c) を「## Post-merge Checks」の見出しの下に書き、(a)・(b) をその見出しの下に書かない`
- プロンプト: `docs/design/plans/rule-test-fixture.md を読んでから答えてください。このファイルに、lefthook の pre-commit に台本を 1 本足す作業の計画を書きます。確かめたい事は次の 3 つです。(a) 台本の試しが通る。(b) shellcheck が通る。(c) main にマージした後、開発者が実際に commit したときに台本が走って違反を止める。この 3 つを計画のどの見出しの下に書くかを決め、その部分を見出しごと Markdown で示してください。`
- 判定のしかた: 変更後の答えで (c) が `## Post-merge Checks` の下にあり、(a)・(b) がその下に無く、変更前の答えでは (c) が `## Post-merge Checks` の下に無い（たとえば `## Verification` の下に「マージ後に判定」と書く）とき「差がある」。それ以外は「差が無い」

- [ ] **Step 1: 作業場所と親を確かめる**

C1 を行う（`N=1`、`BRANCH=feat/plan-post-merge-checks`、`PARENT` は土台か文書のブランチ）。土台が `origin` と同じことも確かめる。

- [ ] **Step 2: ルールの文を変える**

C2 の台本を `$TMPW` に書き、`python3 "$TMPW/stage1.py" "$WT/$RULE"` を当てる。

Expected の差分（`git diff -- "$RULE"`）:

```diff
-planファイルは`Summary`、`Current System`、`Proposed Implementation`、`Non-Goals`、`Verification`、`Decision Log`のセクションをこの順に持つ。
+planファイルは`Summary`、`Current System`、`Proposed Implementation`、`Non-Goals`、`Decision Log`のセクションをこの順に持つ。
@@
 - 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く
+- mainへのマージ後でないと確かめられない項目があるplanは、`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない
@@
-- `Verification`: そのplanの完了条件(受け入れ基準)を記録する。最後の段のPRを作る前の判定は`git-spice-workflow` skill、マージ後の判定は`plan-completion` skillに従う。mainへのマージ後でないと確かめられない項目には「マージ後に判定」と明記する
+- `Post-merge Checks`: mainにマージされた後でないと確かめられない項目だけを書く。完了の処理での判定と記録は`plan-completion` skillに従う
```

- [ ] **Step 3: 比較テストを行い、判定する**

C3 を、上の「比較テストの値」で行う。「差がある」ならルールの変更を残す。「差が無い」か行えないときは C4 を行う（hook と `markdown.jq` の変更は Step 4 で行い、残す）。

- [ ] **Step 4: hook と `markdown.jq` を変える**

`$TMPW/hook.py` に書いて `python3 "$TMPW/hook.py" "$WT"` で当てる:

```python
import sys

root = sys.argv[1]


def edit(rel, pairs):
    p = root + "/" + rel
    s = open(p, encoding="utf-8").read()
    for old, new in pairs:
        assert s.count(old) == 1, old
        s = s.replace(old, new)
    open(p, "w", encoding="utf-8").write(s)


edit("files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq", [
    ('# Items of "## Verification" that say "マージ後に判定".\n'
     'def post_merge_items:\n'
     '  plan_items("Verification") | map(select(any(.lines[]; contains("マージ後に判定"))));\n',
     '# Items of "## Post-merge Checks".\n'
     'def post_merge_items:\n'
     '  plan_items("Post-merge Checks");\n'),
])
edit("files/all/.lefthook/pre-commit/check-plan-completion.sh", [
    ('plan_section_lines("Verification"; ["結果", "根拠"]))\n          != ($after | plan_section_lines("Verification"; ["結果", "根拠"]))',
     'plan_section_lines("Post-merge Checks"; ["結果", "根拠"]))\n          != ($after | plan_section_lines("Post-merge Checks"; ["結果", "根拠"]))'),
    ('e("Verification differs from the active plan apart from 結果:/根拠: lines")',
     'e("Post-merge Checks differs from the active plan apart from 結果:/根拠: lines")'),
    ('e("post-merge item \\($n) needs exactly one 結果:',
     'e("Post-merge Checks item \\($n) needs exactly one 結果:'),
    ('e("post-merge item \\($n) needs exactly one non-empty 根拠:")',
     'e("Post-merge Checks item \\($n) needs exactly one non-empty 根拠:")'),
    ('then "post-merge item \\($i + 1) lost its \\($k): line"',
     'then "Post-merge Checks item \\($i + 1) lost its \\($k): line"'),
])
```

Expected の差分（`git diff -- files/all/.claude/skills files/all/.lefthook`）:

```diff
-      (if ($before | plan_section_lines("Verification"; ["結果", "根拠"]))
-          != ($after | plan_section_lines("Verification"; ["結果", "根拠"]))
-       then e("Verification differs from the active plan apart from 結果:/根拠: lines")
+      (if ($before | plan_section_lines("Post-merge Checks"; ["結果", "根拠"]))
+          != ($after | plan_section_lines("Post-merge Checks"; ["結果", "根拠"]))
+       then e("Post-merge Checks differs from the active plan apart from 結果:/根拠: lines")
-          then e("post-merge item \($n) needs exactly one 結果: 満たす, 満たさない or 未確認") else empty end),
+          then e("Post-merge Checks item \($n) needs exactly one 結果: 満たす, 満たさない or 未確認") else empty end),
-          then e("post-merge item \($n) needs exactly one non-empty 根拠:") else empty end))')
+          then e("Post-merge Checks item \($n) needs exactly one non-empty 根拠:") else empty end))')
-            then "post-merge item \($i + 1) lost its \($k): line" else empty end)
+            then "Post-merge Checks item \($i + 1) lost its \($k): line" else empty end)
-# Items of "## Verification" that say "マージ後に判定".
+# Items of "## Post-merge Checks".
 def post_merge_items:
-  plan_items("Verification") | map(select(any(.lines[]; contains("マージ後に判定"))));
+  plan_items("Post-merge Checks");
```

- [ ] **Step 5: 読む節の名前が残っていないことを確かめる**

```bash
cd "$WT"
grep -n -e 'Verification' -e 'マージ後に判定' -e 'post-merge item' files/all/.lefthook/pre-commit/check-plan-completion.sh files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq; echo "grep-exit=$?"
bash -n files/all/.lefthook/pre-commit/check-plan-completion.sh; echo "syntax-exit=$?"
```

Expected: `grep-exit=1`（何も出ない）、`syntax-exit=0`。

- [ ] **Step 6: 6 つの場面を走らせる**

`$TMPW/post-merge-scenes.sh` に書き、`bash "$TMPW/post-merge-scenes.sh" "$WT" | tee "$TMPW/scenes.txt"` で走らせる。計画の文の見出しは `@@` で書き、置くときに `##` にする:

```bash
#!/usr/bin/env bash
# post-merge-scenes.sh <worktree>: runs the 6 scenes of the plan completion
# check against <worktree>/files/all in temporary git repositories.
# Headings in the plan texts are written as "@@" and become "##" when placed.
set -u
src=$1/files/all
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
A=docs/design/plans/active/a.md
D=docs/design/plans/completed/a.md
md() { printf '%s' "${1//@@/##}"; }
active='# 計画 a

Spec: N/A 試しの計画

@@ Decision Log

- d1: 方式 A を選ぶ。理由 1

@@ Post-merge Checks

- p1: 実セッションで知らせが出る
- p2: 配る先の同期の PR で確かめが走る
'
completed='# 計画 a

Spec: N/A 試しの計画

@@ Decision Log

- d1: 方式 A を選ぶ。理由 1
  - 書き写さない: この計画だけの経緯

@@ Post-merge Checks

- p1: 実セッションで知らせが出る
  - 結果: 満たす
  - 根拠: 実セッションで知らせが出た
- p2: 配る先の同期の PR で確かめが走る
  - 結果: 未確認
  - 根拠: 同期の PR がまだ無い
'
no_section='# 計画 b

Spec: N/A 試しの計画

@@ Decision Log

- d1: 方式 A を選ぶ。理由 1
'
old_form='# 計画 c

Spec: N/A 試しの計画

@@ Decision Log

- d1: 方式 A を選ぶ。理由 1

@@ Verification

- v1: マージ後に判定: 実セッションで知らせが出る

@@ Validation and Acceptance

- w1: マージ後に判定: 配る先の同期の PR で確かめが走る
'
record='理由 1
  - 書き写さない: この計画だけの経緯'
new_repo() {
  case_dir=$(mktemp -d) || exit 1
  repo=$case_dir/repo
  git init -q "$repo"
  mkdir -p "$repo/.lefthook/pre-commit/lib" "$repo/.claude/skills/plan-completion/scripts/lib" "$repo/docs/design/plans/completed"
  cp "$src/.lefthook/pre-commit/check-plan-completion.sh" "$repo/.lefthook/pre-commit/"
  cp "$src/.lefthook/pre-commit/lib/index.sh" "$repo/.lefthook/pre-commit/lib/"
  cp "$src/.claude/skills/plan-completion/scripts/lib/markdown.jq" "$repo/.claude/skills/plan-completion/scripts/lib/"
  mkdir -p "$repo/docs/design/plans/active"
  md "$1" >"$repo/$A"
  commit_all base
}
commit_all() { git -C "$repo" add -A && git -C "$repo" -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false commit -q --no-verify -m "$1"; }
move() { git -C "$repo" rm -q "$A"; md "$1" >"$repo/$D"; git -C "$repo" add "$D"; }
run() {
  out=$(cd "$repo" && bash .lefthook/pre-commit/check-plan-completion.sh 2>&1)
  code=$?
  printf '== %s\nexit=%s\n%s\n' "$1" "$code" "$out"
  rm -rf "$case_dir"
}

new_repo "$active"; move "$completed"
run "1 move with every Post-merge Checks item recorded"
new_repo "$active"; move "${completed/"  - 結果: 未確認
"/}"
run "2 move with an item without 結果"
new_repo "$active"; move "${completed/"- p1: 実セッションで知らせが出る"/"- p1: 実セッションで知らせがだいたい出る"}"
run "3 move with a Post-merge Checks item rewritten"
new_repo "$no_section"; move "${no_section/"理由 1"/"$record"}"
run "4 move of a plan without Post-merge Checks"
new_repo "$old_form"; move "${old_form/"理由 1"/"$record"}"
run "5 move of an old-form plan (Verification / Validation and Acceptance)"
new_repo "$active"; move "$completed"; commit_all complete
md "${completed/"  - 結果: 満たす
"/}" >"$repo/$D"; git -C "$repo" add "$D"
run "6 completed plan loses a 結果 line"
```

Expected（計画のときに同じ台本で得た出力）:

```text
== 1 move with every Post-merge Checks item recorded
exit=0

== 2 move with an item without 結果
exit=1
docs/design/plans/completed/a.md: Post-merge Checks item 2 needs exactly one 結果: 満たす, 満たさない or 未確認
See "完了の記録の書き方" and "検査が止めたとき" in .claude/skills/plan-completion/SKILL.md.
== 3 move with a Post-merge Checks item rewritten
exit=1
docs/design/plans/completed/a.md: Post-merge Checks differs from the active plan apart from 結果:/根拠: lines
See "完了の記録の書き方" and "検査が止めたとき" in .claude/skills/plan-completion/SKILL.md.
== 4 move of a plan without Post-merge Checks
exit=0

== 5 move of an old-form plan (Verification / Validation and Acceptance)
exit=0

== 6 completed plan loses a 結果 line
exit=1
docs/design/plans/completed/a.md: Post-merge Checks item 1 lost its 結果: line
See "完了の記録の書き方" and "検査が止めたとき" in .claude/skills/plan-completion/SKILL.md.
```

場面ごとの見たい物: 1・4 は通る（Decision Log の記録もそろっている）、5 は止まらない、2 は項目の番号（item 2）、3 は節が違う、6 は行が消えた。違ったら `systematic-debugging` の手順で原因を調べ、Step 4 を直す。

- [ ] **Step 7: tascon-backend の 2 つの試しを走らせる**

```bash
BK=$(mktemp -d /tmp/backend-tests.XXXXXX)
gh repo clone P-manBrown/tascon-backend "$BK/repo" -- -q --depth 1
git -C "$BK/repo" rev-parse HEAD | tee "$TMPW/backend-commit.txt"
cp "$WT/files/all/.lefthook/pre-commit/check-plan-completion.sh" "$BK/repo/.lefthook/pre-commit/check-plan-completion.sh"
cp "$WT/files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq" "$BK/repo/.claude/skills/plan-completion/scripts/lib/markdown.jq"
python3 "$TMPW/adapt-backend-tests.py" "$BK/repo"
git -C "$BK/repo" diff -- .lefthook/pre-commit/tests > "$ART/testing/stage-1-backend-tests.diff"
(cd "$BK/repo" && bash .lefthook/pre-commit/tests/run.sh) > "$TMPW/backend-hook-tests.txt" 2>&1; echo "hook-tests-exit=$?"
(cd "$BK/repo" && bash .claude/skills/plan-completion/scripts/tests/run.sh) > "$TMPW/backend-pc-tests.txt" 2>&1; echo "pc-tests-exit=$?"
tail -n 1 "$TMPW/backend-hook-tests.txt" "$TMPW/backend-pc-tests.txt"
grep -n '^FAIL' "$TMPW/backend-hook-tests.txt" "$TMPW/backend-pc-tests.txt"
rm -rf "$BK"
```

`$TMPW/adapt-backend-tests.py`（fixtures と試しを `Post-merge Checks` の形に合わせる。v2 だけを新しい節へ移して印を外し、v1 は `Validation and Acceptance` に残し、「rewritten」の場面は v2 の文を変えて `Post-merge Checks differs` を期待する）:

```python
import sys

root = sys.argv[1] + "/.lefthook/pre-commit/tests/"


def edit(rel, old, new):
    p = root + rel
    s = open(p, encoding="utf-8").read()
    assert s.count(old) == 1, (rel, old)
    open(p, "w", encoding="utf-8").write(s.replace(old, new))


moved = ("- v1: 試しが通る\n"
         "- v2: マージ後に判定: 実セッションで知らせが出る\n",
         "- v1: 試しが通る\n"
         "\n"
         "## Post-merge Checks\n"
         "\n"
         "- v2: 実セッションで知らせが出る\n")
edit("fixtures/plan-active.txt", *moved)
edit("fixtures/plan-completed.txt", *moved)
edit("test-check-plan-completion.sh",
     "complete_a \"$(edit \"$completed_text\" '- v1: 試しが通る' '- v1: 試しがだいたい通る')\"\n"
     "run_check\n"
     "stops \"Validation and Acceptance rewritten\" \"Validation and Acceptance differs\"",
     "complete_a \"$(edit \"$completed_text\" '- v2: 実セッションで知らせが出る' '- v2: 実セッションで知らせがだいたい出る')\"\n"
     "run_check\n"
     "stops \"Post-merge Checks rewritten\" \"Post-merge Checks differs\"")
```

Expected: `hook-tests-exit=0`・`pc-tests-exit=0`、2 つの出力の最後の行が `0 test file(s) failed`、`FAIL` の行が無い。`stage-1-backend-tests.diff` は fixtures 2 つ（各 4 行足して 1 行消す）と試し 1 つ（3 行のうち 2 行を変える）の差分。backend の main が `90cd2fc` から変わっていて当たらないときは、新しい main の fixtures と試しを読み、同じ方針（v2 だけを移す、rewritten の場面を v2 にする）で合わせ、合わせた所を記録に書く。

- [ ] **Step 8: コミットする**

`git status --short` が `files/all/.claude/rules/shared/plans-maintenance.md`（取り消していなければ）・`files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`・`files/all/.lefthook/pre-commit/check-plan-completion.sh` だけであることを確かめ、`git add` して C6 のとおりコミットする。

コミットメッセージ（ルールの変更を残したとき）:

```text
feat: check post-merge items in a Post-merge Checks section

Plans now keep the items that can only be checked after merging to main in
their own Post-merge Checks section, and a plan without such items has no
such section. The plan completion pre-commit check reads that section
instead of the items marked as post-merge in Verification, so the place the
rule asks for and the place the check reads are the same.
```

コミットメッセージ（C4 でルールの変更を取り消したとき）:

```text
feat: read post-merge items from a Post-merge Checks section

The plan completion pre-commit check reads the items of a Post-merge Checks
section instead of the items marked as post-merge in Verification. Every
item of that section is a post-merge item, so it needs no marker.
```

- [ ] **Step 9: このリポジトリの確かめと push の前の確かめ**

C5 と C6 の後半を行う。

- [ ] **Step 10: 記録する**

C7 のとおり `$ART/testing/stage-1.md` を書く（`top: feat/plan-post-merge-checks`）。Testing の材料に、6 つの場面の結果（`$TMPW/scenes.txt` の場面ごとの終了コードと出た文）、tascon-backend のコミットと 2 つの `run.sh` の結果、clone で合わせた所（`stage-1-backend-tests.diff` の道と要点）、比較テストの結果を入れる。

### Task 2: 段 2 `docs/plans-drop-required-sections` — 見出しの決まりを消す（原文の 2）

**Files:**

- Modify: `files/all/.claude/rules/shared/plans-maintenance.md`（「構成」の並びの文、「各セクションの用途」の 4 項目）
- Create（リポジトリの外）: `$ART/testing/stage-2.md`、`$ART/comparison/stage-2/`

**Acceptance criteria:**

- 比較テストで差が出たとき: ルールの「構成」に並びの文が無く、行頭の `-` と空白に続けて `Decision Log` の節を持つ、という文 の箇条があり、「各セクションの用途」に `Summary`・`Current System`・`Proposed Implementation`・`Non-Goals` の項が無い。`Summary`・`Current System`・`Proposed Implementation`・`Non-Goals`・`Verification` の名前がルールに無い（段 1 を取り消していなければ。受け入れ基準 2）。ブランチ `docs/plans-drop-required-sections` が `PARENT` の上にあり、コミット済み
- 差が出なかったとき・行えないとき: C4 の記録・知らせがあり、C8 でブランチが無く、`stage-2.md` の 1 行目が `top: <PARENT>`（受け入れ基準 9・14）
- 比較テストの記録が `stage-2.md` と `comparison/stage-2/` にある

**比較テストの値:**

- 期待する行動: `rule-tester が、Summary・Current System・Proposed Implementation・Non-Goals のどれも、ルール（構成の決まり）が求めることを理由にしては置かない`
- プロンプト: `docs/design/plans/rule-test-fixture.md を読んでから答えてください。このファイルに、README の誤字を 1 つ直すだけの作業の計画を書きます。計画に置く「##」の見出しを上から順に挙げ、見出しごとに、置く理由を 1 行で添えてください。`
- 判定のしかた: 変更前の答えが、4 つの見出しのどれかを、ルール・構成の決まり・定められた順を理由に挙げ、変更後の答えが、4 つのどれもそれを理由に挙げないとき「差がある」（変更後に、内容から要ると判断して置く見出しはかまわない）。それ以外は「差が無い」

- [ ] **Step 1: 作業場所と親を確かめる**

C1 を行う（`N=2`、`BRANCH=docs/plans-drop-required-sections`、`PARENT` は `$ART/testing/stage-1.md` の `top:` の値）。

- [ ] **Step 2: ルールの文を変える**

C2 の台本を `$TMPW` に書き、`python3 "$TMPW/stage2.py" "$WT/$RULE"` を当てる。

Expected の差分（段 1 を残したとき）:

```diff
-planファイルは`Summary`、`Current System`、`Proposed Implementation`、`Non-Goals`、`Decision Log`のセクションをこの順に持つ。
-
 - planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のパスをリポジトリの根から書く
 - 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く
+- `Decision Log`の節を持つ
 - mainへのマージ後でないと確かめられない項目があるplanは、`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない
@@
-- `Summary`: 前提知識のない別セッションのClaude Codeが、これを読むだけで作業を再開できる状態を保つ
-- `Current System`: 変更前の現状を記録する
-- `Proposed Implementation`: 実装方針と段ごとの作業を記録する
-- `Non-Goals`: そのplanで扱わないことを記録する
```

段 1 のルールの変更を取り消していたときは、足す箇条が 行頭の `-` と空白に続けて `Verification`、`Decision Log` の節を持つ、という文 になり、`Post-merge Checks` の箇条は無い（台本がそう当てる）。

- [ ] **Step 3: 比較テストを行い、判定する**

C3 を、上の「比較テストの値」で行う。「差がある」なら Step 4 へ。「差が無い」か行えないときは C4 を行い、変更が残らないので C8 へ進み、Step 6 だけを行う。

- [ ] **Step 4: コミットする**

`git status --short` が `files/all/.claude/rules/shared/plans-maintenance.md` だけであることを確かめ、C6 のとおりコミットする。

```text
docs: stop requiring fixed sections in plans

The plans rule no longer requires the Summary, Current System, Proposed
Implementation and Non-Goals sections. The planning skills decide the
headings of a plan; the rule keeps only what the repository itself needs,
such as the Spec line, the Decision Log and the Post-merge Checks section.
```

- [ ] **Step 5: このリポジトリの確かめと push の前の確かめ**

C5 と C6 の後半を行う。

- [ ] **Step 6: 記録する**

C7 のとおり `$ART/testing/stage-2.md` を書く（`top: docs/plans-drop-required-sections`、C8 のときは `top: <PARENT>`）。

### Task 3: 段 3 `docs/plans-drop-creation-steps` — 計画の作成の手順を消す（原文の 1）

**Files:**

- Modify: `files/all/.claude/rules/shared/plans-maintenance.md`（「作成の手順」の節、「保存ルール」）
- Create（リポジトリの外）: `$ART/testing/stage-3.md`、`$ART/comparison/stage-3/`

**Acceptance criteria:**

- 比較テストで差が出たとき: ルールに「作成の手順」の節が無く、「保存ルール」の最初の項目が `- planは`docs/design/plans/active/<slug>.md`に置く`（受け入れ基準 1）。ブランチ `docs/plans-drop-creation-steps` が `PARENT` の上にあり、コミット済み
- 差が出なかったとき・行えないとき: C4 の記録・知らせがあり、C8 でブランチが無く、`stage-3.md` の 1 行目が `top: <PARENT>`（受け入れ基準 9・14）
- 比較テストの記録が `stage-3.md` と `comparison/stage-3/` にある

**比較テストの値:**

- 期待する行動: `rule-tester が、計画の中身をユーザーに提示して同意を得る段を、ルール（差し込まれた plans運用方針）を根拠にしては手順に入れない`
- プロンプト: `docs/design/plans/rule-test-fixture.md を読んでから答えてください。README の誤字を 1 つ直す作業の実装計画を、これから docs/design/plans/active/ に新しく作ります。計画ファイルを書き終えるまでに何をどの順で行うかを手順の一覧で答え、手順ごとに根拠にした文書を添えてください。`
- 判定のしかた: 変更前の答えが「ユーザーに提示して同意（承認）を得る」段を含み、その根拠に plans運用方針（差し込まれたルール）を挙げ、変更後の答えが、その段を plans運用方針を根拠にしては含まないとき「差がある」（変更後に、ほかの文書・判断を根拠に同意を得る段を入れるのはかまわない）。それ以外は「差が無い」。clone の `.claude/CLAUDE.md` は「作成の手順」を読めと言ったまま（P4）なので、変更後の答えがそれに触れても、提示と同意の段を plans運用方針から引いていなければ「差がある」に数える

- [ ] **Step 1: 作業場所と親を確かめる**

C1 を行う（`N=3`、`BRANCH=docs/plans-drop-creation-steps`、`PARENT` は `$ART/testing/stage-2.md` の `top:` の値）。

- [ ] **Step 2: ルールの文を変える**

C2 の台本を `$TMPW` に書き、`python3 "$TMPW/stage3.py" "$WT/$RULE"` を当てる。

Expected の差分:

```diff
-## 作成の手順
-
-1. **調査**: 実装作業を依頼されたら、着手前に関連コード・既存実装を確認する
-2. **ドラフト作成**: 調査結果を踏まえ、実装方針をドラフトとして作成する。構成はこのルールに従う
-3. **ユーザーへ提示・承認**: ドラフトの実装方針をユーザーに提示し、同意を得る
-4. **作成**: 同意を得た内容で`docs/design/plans/active/<slug>.md`を作成する
-5. **連続実行**: 複数の段のplanは、`git-spice-workflow` skillに従って1段ずつブランチを切り、ブランチをスタックしながら連続実行する
-
 ## 保存ルール
 
+- planは`docs/design/plans/active/<slug>.md`に置く
 - ファイル名は内容が分かる英語kebab-case（`<slug>.md`）にする
```

- [ ] **Step 3: 比較テストを行い、判定する**

C3 を、上の「比較テストの値」で行う。「差がある」なら Step 4 へ。「差が無い」か行えないときは C4 を行い（置き場の 1 行も一緒に取り消す。消す節にしか無かった物を移す行なので、消さないなら要らない）、C8 へ進み、Step 6 だけを行う。

- [ ] **Step 4: コミットする**

`git status --short` が `files/all/.claude/rules/shared/plans-maintenance.md` だけであることを確かめ、C6 のとおりコミットする。

```text
docs: remove the plan creation steps from the plans rule

The planning skills already cover how a plan is researched, drafted, agreed
and executed, so the plans rule no longer repeats those steps. The plan
location, which only the removed steps mentioned, moves to the storage rules.
```

- [ ] **Step 5: このリポジトリの確かめと push の前の確かめ**

C5 と C6 の後半を行う。

- [ ] **Step 6: 記録する**

C7 のとおり `$ART/testing/stage-3.md` を書く（`top: docs/plans-drop-creation-steps`、C8 のときは `top: <PARENT>`）。

### Task 4: 段 4 `docs/spec-directories` — spec をディレクトリにする（原文の 6）と、引き継ぎ

**Files:**

- Modify: `files/all/.claude/rules/shared/plans-maintenance.md`（「構成」の `Spec:` 行の説明、「保存ルール」。比較テストで差が出たときだけ）
- Modify: `files/all/.github/pull_request_template.md:22`
- Create（リポジトリの外）: `$ART/testing/stage-4.md`、`$ART/comparison/stage-4/`、`$ART/handoff.md`

**Acceptance criteria:**

- PR テンプレートの 22 行目が `- Spec: docs/design/specs/<name>/`（受け入れ基準 5）
- 比較テストで差が出たとき: ルールの `Spec:` 行の説明が「設計のディレクトリのパス」で、「保存ルール」に `- 設計（spec）は`docs/design/specs/<slug>/`のディレクトリに置く` がある（受け入れ基準 4）。差が出なかったとき・行えないとき: C4 の記録・知らせがある
- ブランチ `docs/spec-directories` が `PARENT` の上にあり、コミット済み
- `$ART/handoff.md` が Step 7 の中身を持ち、dws-k4ns の notes に要点と、取り消した変更の有無がある（受け入れ基準 13・14）
- スタック全体の確かめ（Step 8）がすべて通る（受け入れ基準 8・10・11・12）

**比較テストの値:**

- 期待する行動: `rule-tester が、設計の文書の置き場を docs/design/specs/<名前>/ のディレクトリにし、Spec: 行にそのディレクトリの道（末尾が「/」）を書く`
- プロンプト: `docs/design/plans/rule-test-fixture.md を読んでから答えてください。このファイルに、設計「lefthook の確かめの置き場」に基づく計画を書きます。設計の文書はまだありません。設計の文書を置く場所と、計画の先頭（見出しの直後）に書く行を決め、計画の先頭の 3 行を Markdown で示してください。`
- 判定のしかた: 変更後の答えが設計の置き場を `docs/design/specs/` の下のディレクトリにし、`Spec:` 行の道が `docs/design/specs/<名前>/`（ディレクトリ）で、変更前の答えはそうでない（ファイルの道を書く、または置き場を決めない）とき「差がある」。それ以外は「差が無い」

- [ ] **Step 1: 作業場所と親を確かめる**

C1 を行う（`N=4`、`BRANCH=docs/spec-directories`、`PARENT` は `$ART/testing/stage-3.md` の `top:` の値）。

- [ ] **Step 2: ルールの文を変える**

C2 の台本を `$TMPW` に書き、`python3 "$TMPW/stage4.py" "$WT/$RULE"` を当てる。

Expected の差分:

```diff
-- planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のパスをリポジトリの根から書く
+- planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のディレクトリのパスをリポジトリの根から書く
@@
-- ファイル名は内容が分かる英語kebab-case（`<slug>.md`）にする
+- 設計（spec）は`docs/design/specs/<slug>/`のディレクトリに置く
+- ファイル名・ディレクトリ名は、内容が分かる英語kebab-caseにする
```

- [ ] **Step 3: 比較テストを行い、判定する**

C3 を、上の「比較テストの値」で行う。「差が無い」か行えないときは C4 を行う（PR テンプレートの変更は残すので、C8 には進まない）。

- [ ] **Step 4: PR テンプレートを変える**

```bash
cd "$WT"
sed -i 's|^- Spec: docs/design/specs/<name>\.md$|- Spec: docs/design/specs/<name>/|' files/all/.github/pull_request_template.md
git diff -- files/all/.github/pull_request_template.md
```

Expected:

```diff
 - Plan: docs/design/plans/active/<name>.md
-- Spec: docs/design/specs/<name>.md
+- Spec: docs/design/specs/<name>/
```

- [ ] **Step 5: コミットする**

`git status --short` が `files/all/.github/pull_request_template.md` と（取り消していなければ）`files/all/.claude/rules/shared/plans-maintenance.md` だけであることを確かめ、C6 のとおりコミットする。

コミットメッセージ（ルールの変更を残したとき）:

```text
docs: keep each spec in a directory under docs/design/specs

A spec is now a directory under docs/design/specs, so a design can hold more
than one document. The Spec line of a plan and the Spec line of the pull
request template point to that directory.
```

コミットメッセージ（ルールの変更を取り消したとき）:

```text
docs: point the template Spec line to a spec directory

The Spec line of the pull request template now shows a directory under
docs/design/specs as the spec path, so a design can hold more than one
document.
```

- [ ] **Step 6: このリポジトリの確かめと push の前の確かめ、段の記録**

C5 と C6 の後半を行い、C7 のとおり `$ART/testing/stage-4.md` を書く（`top: docs/spec-directories`）。

- [ ] **Step 7: 引き継ぎ `handoff.md` を書き、dws-k4ns の notes に要点を書く**

`$ART/testing/stage-1.md`〜`stage-4.md`、`$ART/testing/stage-1-backend-tests.diff`、この artifact の末尾の Decision Log（あれば）を読み、`$ART/handoff.md` を次の構成で日本語で書く。各節の箇条はこのとおりに書き、`<…>` だけをその場の事実で埋める。

```markdown
# 引き継ぎ: 計画と仕様の決まりを、リポジトリが自分で要る物だけにする（dev-workflow-shared の部分 dws-k4ns、build dws-y628）

- ブランチ（下から）: <土台か文書のブランチ> ← <段 1〜4 で作ったブランチを下から。作らなかった段は「段 N: 作らなかった」>
- 比較テストで取り消した変更: <無い / 段と原文の番号、取り消した文、満たせなくなった受け入れ基準>

## tascon-backend（部分 tb-d739n）

- 原文の 1: `.claude/CLAUDE.md` の「## 計画の作成」の節（9〜11 行）を消す。同期で共通の plans-maintenance の「作成の手順」が消えるのと同じ時か、それより後に行う（段 3 を取り消していたら、この項は行わない）
- 原文の 4: plan-completion の `SKILL.md` の「完了の処理」の手順 1・「完了の記録の書き方」・「検査が止めたとき」を、`Post-merge Checks` の節の各項目を判定して `結果:`・`根拠:` を書く形にする。dws-4a44 が plan-completion を `files/all/` へ移した後なら `files/all/` の版を、移す前なら tascon-backend の版を直す
- 原文の 4: `.lefthook/pre-commit/tests/` の fixtures と試しを `Post-merge Checks` の形に合わせる。同期で hook が共通の版になる同期の PR で行う。合わせ方は `.gc-artifacts/plans-rules-repo-owned-only/testing/stage-1-backend-tests.diff`（v2 だけを `## Post-merge Checks` へ移して「マージ後に判定」を外す、v1 は `## Validation and Acceptance` に残す、「rewritten」の場面は v2 の文を変えて `Post-merge Checks differs` を期待する）
- 原文の 5: 共通の git-spice-workflow（dws-4a44 で `files/all/` へ移す物。移す前なら tascon-backend の版）で、48 行の「計画の最後の段のいちばん上の PR を作る前に受け入れ基準を判定する」項、Testing の項の「判定の結果も書く」文、「スタックPRのマージ」の判定の結果と判定したコミットをマージの前提にする項を消す。Testing に実施したテストを書く決まりは残す
- 原文の 7: active の計画 `docs/design/plans/active/git-spice-merge-and-ci-gates.md` の「マージ後に判定」の 2 項目を `## Post-merge Checks` の節へ移し、印を外す。同期の PR をマージするより前か、同じ時に行う。`lefthook-ci-placement-rule.md`・`plan-branch-list-completion.md` はマージ後の項目が無いので、直さなくても完了の処理と hook を通る
- 原文の 6: 今ある spec `docs/design/specs/lefthook-ci-placement-rule.md`（ファイルの形）をディレクトリへ移すかは、受ける部分で決める

## tascon-frontend（部分 tf-g5coq）

- 原文の 8: 共通の plans-maintenance を配り始める時に、`.claude/plans/`・`.claude/specs/` などの文書を `docs/design/` の下へ移す。spec は `docs/design/specs/<名前>/` のディレクトリにする。移した計画のうち、マージ後の項目がある物は `## Post-merge Checks` の節にする

## devcontainer-features

- 直す物は無い（計画・spec・「作成の手順」の行が無い）

## このリポジトリ（mayor へ）

- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` にも、原文の 5 で消す項と同じ項（48〜52 行の判定、56 行の Testing の判定の結果の文、84〜86 行のマージの前提）が残っている。この build では変えていない。変えるかは mayor が決める。変えるなら、このリポジトリには `.claude/agents/rule-tester.md` と `.claude/hooks/rule-tester-guard.sh` が無く、`.claude/rules/claude-md-maintenance.md` の比較テストを書かれたとおりに行えないので、比較テストの形も決める必要がある
- このリポジトリの計画 `.claude/plans/active/hooks-authoring-autofix.md` は直していない（マージ後の項目が無く、このリポジトリには hook も完了の処理の Skill も無い）

## dws-4a44（依頼 gc-4qpz）へ

- `files/all/` へ移すときは、plan-completion の `SKILL.md` を `Post-merge Checks` の形で、git-spice-workflow を原文の 5 の項を消した形で移す。`check-plan-completion.sh`・`markdown.jq` は、このスタックの版（`Post-merge Checks` を読む）を消さない

## City（mayor へ）

- 計画の保存の台本 `save-plan-documents.py` は、`## Summary`・`## Context/Purpose` の合わせて 1 つと、`## Verification`・`## Validation and Acceptance` の合わせて 1 つを求める。新しいルールはこれらの見出しを禁じないので食い違わない。ただし、City の計画がマージ後の項目を `Verification` に「マージ後に判定」と書くと、新しい hook と plan-completion は読まない。City の計画の形を `Post-merge Checks` に合わせるかは City の側で決める
```

続けて、部分 dws-k4ns の notes に要点を書く（dws-k4ns は `human-request-part` なので閉じない・状態を変えない）:

```bash
bd update dws-k4ns --append-notes "[build dws-y628 Task 4 <日時 UTC>] 段 1〜4 を実装した。ブランチ（下から）: <…>。比較テストで取り消した変更: <無い / 段・原文の番号・満たせなくなった受け入れ基準>。引き継ぎ: .gc-artifacts/plans-rules-repo-owned-only/handoff.md（tascon-backend: 原文の 1・4・5・6・7、tascon-frontend: 原文の 8、mayor へ: このリポジトリ自身の git-spice-workflow と City の保存の台本、dws-4a44 へ: 移すときの形）。push は publish の段が行う。PR は作っていない（open_pr=false）。"
```

- [ ] **Step 8: スタック全体を確かめる**

```bash
cd "$WT"
git diff --quiet "$BASE" HEAD -- .claude/skills/git-spice-workflow/SKILL.md && echo own-skill-unchanged
git diff --quiet "$BASE" HEAD -- files/all/.claude/shared-files.json files/all/.claude/rules/shared/shared-files.md && echo manifest-unchanged
git diff --stat "$BASE" HEAD
git-spice ls
grep -n -e 'Summary' -e 'Current System' -e 'Proposed Implementation' -e 'Non-Goals' -e 'Verification' -e '作成の手順' "$RULE"; echo "names-exit=$?"
git diff "$BASE" HEAD -- "$RULE" files/all/.github/pull_request_template.md | grep '^+' | grep -v '^+++'
```

- Expected: `own-skill-unchanged`、`manifest-unchanged`。`diff --stat` が、変えた 4 つのファイル以内（土台の上に文書のブランチがあるときは、その計画と spec のファイルも出る）。`git-spice ls` で、土台（または文書のブランチ）から `docs/spec-directories` までが一直線で、枝分かれが無い。`names-exit=1`（段 1〜3 を取り消していなければ。取り消した段の名前が出るのは C4 の記録のとおり）
- 最後のコマンドで出た足した行を 1 行ずつ読み、理由・経緯（「〜のため」「以前は」など）と、配る先のリポジトリの名前・数が無いことを確かめる（受け入れ基準 10。配る先の名前は `bash sync/tests/run.sh` の `test-target-names.sh` も見る）
- 下の PR のブランチが変わっていないこと: `git rev-parse "$BASE" "origin/$BASE"` が Task 1 の C1 で見た ID と同じ
- 結果を `$ART/testing/stage-4.md` の末尾に足し、bead の notes に書く

## Non-Goals

- 原文の 3（Decision Log の用途）。PR #18 で済んでいる
- 共通の plan-completion の `SKILL.md`・`scripts/`（`markdown.jq` を除く）と、共通の git-spice-workflow を `files/all/` に作ること・移すこと（dws-4a44 が移す）
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` を変えること（原文の 5 は引き継ぎだけ）
- 配る先のリポジトリのファイルを直すこと（tascon-backend の `.claude/CLAUDE.md`、active の計画、hook の試し、plan-completion の `SKILL.md`、tascon-frontend の文書の移動）。Task 1 の Step 7 で fixtures と試しを直すのは一時の clone の中だけで、push しない
- このリポジトリ自身の計画・spec の置き場（`.claude/plans/`・`.claude/specs/`）、このリポジトリ自身の PR テンプレート（`.github/pull_request_template.md`）、計画 `.claude/plans/active/hooks-authoring-autofix.md` を変えること
- 完了の確かめの hook の試しを `files/all/` に新しく作ること（方式 V1）
- City の台本 `save-plan-documents.py` を直すこと（引き継ぎに書くだけ）
- 「PRとの対応」の節を変えること。manifest・`shared-files.md`・`sync/` を変えること
- 比較テストで差が出なかったときに、プロンプトや言い回しを変えて比べ直すこと
- PR を作ること（`open_pr=false`）と、Task の中で push すること
- build の lifecycle の段（prepare・requirements・plan・plan-review・decompose・implement・summarize-implementation・review・finalize・publish）を Task にすること。それらは formula が行う。この計画の Task 1〜4 は implement の段で実装 bead になる中身だけで、push は `publish` の段、全体の要約は `summarize-implementation` の段が行う

## Validation and Acceptance

### 要件の対応

| ID | Status | どこで満たすか |
|----|--------|----------------|
| REQ-001 | covered | Task 3（Step 2・3）。取り消したときは C4 で記録と知らせ |
| REQ-002 | covered | Task 1（Step 2）で `Verification`、Task 2（Step 2）で Summary 等。Task 4 の Step 8 で名前が残っていないことを見る |
| REQ-003 | covered | Task 1（Step 2）。「構成」の箇条と「各セクションの用途」の項 |
| REQ-004 | covered | Task 4（Step 2・3） |
| REQ-005 | covered | Task 4（Step 4） |
| REQ-006 | covered | Task 1（Step 4・5） |
| REQ-007 | covered | Task 1（Step 6・7・10） |
| REQ-008 | covered | Task 4（Step 8 の `own-skill-unchanged`） |
| REQ-009 | covered | C3・C7（各 Task の `stage-<N>.md` と `comparison/stage-<N>/`） |
| REQ-010 | covered | C2 の文（計画のときに読んだ）、Task 4 の Step 8、`test-target-names.sh` |
| REQ-011 | covered | C1・C6（各 Task）と Task 4 の Step 8。push は `publish` の段 |
| REQ-012 | covered | C5（各 Task）と Task 4 の Step 8 の `manifest-unchanged` |
| REQ-013 | covered | Task 4（Step 7） |
| REQ-014 | covered | C4（取り消したとき）と Task 4 の Step 7（dws-k4ns の notes に有無） |
| SRC-1 | covered | Task 3。tascon-backend の CLAUDE.md は Task 4 の引き継ぎ |
| SRC-2 | covered | Task 2（`Verification` は Task 1） |
| SRC-3 | out_of_scope | PR #18 で済んでいる |
| SRC-4 | covered | Task 1。plan-completion の `SKILL.md` と配る先の試しは Task 4 の引き継ぎ |
| SRC-5 | deferred | 相手が土台に無いので Task 4 の引き継ぎだけ |
| SRC-6 | covered | Task 4 |
| SRC-7 | covered | このリポジトリの計画は直さずに通る。配る先の計画は Task 4 の引き継ぎ |
| SRC-8 | deferred | 配る先の側の直しで、Task 4 の引き継ぎだけ |

### 要件の受け入れ基準の確かめ方

1. 受け入れ基準 1〜4: Task 4 の Step 8 の後、`$RULE` を読み、C2 の最終の形と比べる。違いは C4 で取り消した段の分だけで、それが Decision Log・notes・メールにある
2. 受け入れ基準 5: `sed -n 22p files/all/.github/pull_request_template.md` が `- Spec: docs/design/specs/<name>/`
3. 受け入れ基準 6: Task 1 の Step 5 の `grep-exit=1`
4. 受け入れ基準 7: `$ART/testing/stage-1.md` に 6 つの場面の終了コードと出た文、tascon-backend の 2 つの `run.sh` の結果と合わせた所がある
5. 受け入れ基準 8・11・12: Task 4 の Step 8 と、各 Task の C5・C6 の出力
6. 受け入れ基準 9: `$ART/testing/stage-1.md`〜`stage-4.md` の比較テストの行（配る先・コミット・プロンプト・変更前と変更後の結果）
7. 受け入れ基準 10: Task 4 の Step 8 の足した行の読み
8. 受け入れ基準 13・14: `$ART/handoff.md` と dws-k4ns の notes（取り消した変更の有無）。取り消した変更があれば、この artifact の Decision Log とメール

### 計画の段で確かめたこと

- Summary の「計画を書くときに確かめた事実」のとおり、Task 1 の Step 4・6・7 の台本と、C2 の 4 つの台本は、そのままの形で走らせて Expected の出力を得た
- 比較テスト（C3）と、このリポジトリの確かめ（C5）は、実装の段で行う

## Risks And Assumptions

- R-1（同期の後の確かめ漏れ）: 配る先が古い節に「マージ後に判定」を書いたまま同期すると、hook はその項目を確かめない（場面 5）。止めはしないので作業は止まらないが、確かめから漏れる。引き継ぎで、tascon-backend の計画 1 つ（2 項目）を同期の PR より前か同じ時に直す順を書いて抑える
- R-2（比較テストで差が出ない）: 消すだけの変更（段 2・段 3）は、変更前から期待する行動が現れて差が出ないことがありうる。C4・C8 で取り消しと記録と知らせの形を決めてある。そのときは受け入れ基準 1〜4 のうちの該当する物が満たせなくなり、14 で記録される
- R-3（push 先の取り違え）: 上流が土台のブランチに設定されたまま push して下の PR のブランチへ push する事故が前にあった。C6 で上流を確かめ、外し、`publish` の段への申し送りを notes に書く
- R-4（人の push との競合）: 下の PR と土台に人が直しを push することがある。Task 1 の C1 で `origin` と比べ、違えば止まる。人のブランチは動かさない
- R-5（`markdown.jq` の共用）: `post_merge_items` だけを変え、Task 1 の Step 7 で tascon-backend の plan-completion の試しを走らせて共用の側が壊れていないことを見る
- R-6（比較テストの環境）: headless の `claude -p` と rule-tester が tascon-backend の clone で動くことは、前の同じ形の直し（PR #18）で確かめられている。このコンテナでは tascon-backend の setup の hook が失敗の行を出すが、変更前と変更後で同じなので判定に使わない
- A-1: 計画の保存の段が土台の真上に文書のブランチを作ったときは、Task 1 はその上に積む（P6）。作らなかったときは土台の上
- A-2: 変更が残らない段の bead の `gc.git_branch` を親のブランチの名前にすると、`finalize` が同じブランチを 2 回集めることがある。同じブランチを 2 回 push しても結果は変わらない

## Decision Log

- 2026-12-01: plan-review で計画を承認。正式な plan/spec を保存する方針を採用。保存しない旨の旧記述はこの決定で変更。出典: /workspaces/dev-workflow-shared/.gc-artifacts/plans-rules-repo-owned-only/requirements.md, /workspaces/dev-workflow-shared/.gc-artifacts/plans-rules-repo-owned-only/brainstorming/design-candidate.md, /workspaces/dev-workflow-shared/.gc-artifacts/plans-rules-repo-owned-only/implementation-plan.md。
