---
schema: gc.build.requirements.v1
workflow:
  id: dws-blcjx
  formula: build-basic
methodology:
  pack: gascity
  name: build-basic
producer:
  formula: build-basic
  stage: requirements
  attempt: 1
status: approved
trace:
  upstream:
    - path: beads/dws-2oq3h
      hash: bead:dws-2oq3h
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/dws-066ek
      hash: bead:dws-066ek
    - path: files/all
      hash: git:5085408ffb618ae0daf5e91cb3ec1e68bcd4581b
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

# Requirements: 共有ファイル（`files/all/`）の技術用語を、日本語の技術文書で普通に使う書き方に直す

- Workflow root: dws-blcjx（build-basic）／入力の convoy: dws-066ek／依頼: dws-2oq3h（元は human→mayor のメール mc-wisp-oviasz、2027-01-02）
- 土台: ブランチ `docs/review-walkthrough-one-step-at-a-time`（PR #52、5085408）。この要求の行番号は、すべてこのコミットの `files/all/` の下のファイルの行番号
- 計画: `docs/design/plans/active/common-technical-terms-in-shared-files.md`

## Problem Statement

`files/all/` の下の共有ファイル（配る先とこのリポジトリ自身へ同期される Skill・rule・hook・template）に、技術用語を和語に置き換えた書き方（段・印・道・版・枝・載せ直す・走らせる・流れ・道具・写し・台本・知らせ・試し）が残っている。日本語の技術文書で普通に使う書き方（カタカナか英語）でないので、読む人と agent に分かりにくい。my-city は自分のファイルを直したが、共有ファイルは配る先で直さず正本の `files/all/` で直す決まりなので、dev-workflow-shared で直す。

### 依頼の原文

> 以前修正したようにおかしくなっている場所をすべて修正してください。

（人の言葉、2027-01-02。mayor がメール mc-wisp-oviasz で dws-2oq3h に渡した）

### 依頼で決まっていること（dws-2oq3h の説明と mayor の補足）

- 直す語の対応: 段→ステップ、印→マーカー、道→パス、版→バージョン、枝→ブランチ、載せ直す→restack、走らせる／流す→実行する、流れ（ワークフローの意味）→フロー、道具→ツール、写し→コピー、台本→スクリプト、知らせ→通知、試し→テスト
- 技術用語でない所は普通の日本語のまま残す
- 変えてはいけないもの: 完了の記録のマーカー `書き写した:`／`書き写さない:`／`結果:`／`根拠:`（`check-plan-completion.sh`・`markdown.jq` とそのテストが読む）、ほかに script が照合する文字列、人の言葉の引用
- Skill・rule の変更には、このプロジェクトの比較テストが要る
- 直すのは `files/all/` の下。一部のファイルは `main` にまだ無く、開いているスタックで入るので、スタックのいちばん上のブランチ `docs/review-walkthrough-one-step-at-a-time`（PR #52）の上に積む
- my-city の `docs/decisions/write-technical-terms-as-used-in-japanese.md` はこの rig から読めない。語の対応は上のものを使う

### 制約

- C1: 変えるのは `files/all/` の下の、下の「直す所の表」のファイルだけ（AGENTS.md の「外科的変更」と、共有ファイルの正本の決まり `.claude/rules/shared-files-source.md`）
- C2: このリポジトリの根にある共有ファイルのコピー（`.claude/rules/shared/` など）は直さない。同期の PR で受け取る
- C3: PR は 1 本で、`docs/review-walkthrough-one-step-at-a-time` の上に積む（City の規則 1、mayor の補足）
- C4: `files/all/` のルール・Skill を変えるので、`.claude/rules/shared-files-source.md` の「`files/all/`のルール・Skill・agentを変えるときのテスト」と、配る先の claude-md-maintenance ルールの比較テストを行う。比較テストを行えない変更は PR に入れない

### 仮定（autonomous のため人に問わず、文脈で決めた点。Open Questions にも記す）

- A1: 語の対応は、その語が技術の意味で使われている所にだけ当てる。同じ字でも別の語（`手段`・`段落`）や、ワークフローでない「処理の流れ」は直さない
- A2: 「知らせ→通知」は名詞の「知らせ」（通知そのもの）に当てる。人に伝える意味の動詞「知らせる」（`ユーザーに知らせる`・`人に知らせ`）は普通の日本語なので残す
- A3: 対応の「段→ステップ」は、計画やレビューの順の 1 つ分を指す「段」に当てる。同じ字が別の技術用語を指す所は、その技術用語で書く: スタックの上下の「上の段」は「上のブランチ」、lefthook の「どの段」は「どのhook」
- A4: 「枝→ブランチ」の対応で、スタックの「枝分かれ」は「分岐」と書く（「ブランチ分かれ」は日本語の技術文書の書き方でないため）
- A5: 「載せ直す→restack」は、文の中では「restackする」と書く（同じ文の後ろの `restack` と同じ書き方）
- A6: テストの入力・期待値（`tests/` の下と fixtures）の文字列は、script が照合するので直さない

## W6H

| 問い | 答え |
|------|------|
| Who（誰が使うか） | 配る先とこのリポジトリで Skill・rule・hook を読む agent と人、commit の template と issue の template を使う人 |
| Whom（誰のためか） | 共有ファイルを読む人と agent。PR をレビューする人 |
| What（何を変えるか） | `files/all/` の下の共有ファイルの技術用語を、下の「直す所の表」のとおりカタカナか英語に直す。意味・手順は変えない |
| When（いつ効くか） | この PR が merge され、同期の PR で配る先とこのリポジトリの根へコピーされた後 |
| Where（どこを変えるか） | `files/all/` の下の 13 ファイル（「直す所の表」）。ほかに PR に入るのはこのフローの文書（この requirements と計画） |
| Why（なぜ） | 和語に置き換えた技術用語は、日本語の技術文書で普通に使う書き方でなく読みにくいため。人が my-city と同じ直しを求めた |
| How（どう作るか） | 土台のブランチの上に `git-spice-workflow` skill の手順でブランチを切り、表の行を 1 つずつ直す。変えてはいけない文字列が残っていることを確かめ、テストを実行し、変えた rule・Skill ごとに比較テストを行う |

## User Stories

- US-1: 共有の Skill・rule を読む人として、技術用語が日本語の技術文書で普通に使う書き方（ステップ・マーカー・パス・バージョン・ツール・スクリプトなど）で書かれていてほしい。読んで意味を取り違えないようにするため（REQ-001・REQ-002）
- US-2: commit の template と issue の template を使う人として、「版」「道具」でなく「バージョン」「ツール」と書かれていてほしい（REQ-001）
- US-3: PR をレビューする人として、どの語をどう直したか、どの語を残したか、その理由を PR で知りたい。残した語が見落としでないと分かるようにするため（REQ-002・REQ-007）

## Technical Stories

- TS-1: plan-completion の script の保守者として、完了の記録のマーカーと script が照合する文字列が変わらないでほしい。`check-plan-completion.sh`・`markdown.jq`・hook とそのテストが今までどおり動くようにするため（REQ-003）
- TS-2: このリポジトリの保守者として、rule・Skill の書き換えごとに比較テストの結果が PR にあってほしい。プロジェクトの決まり（C4）を守るため（REQ-005）
- TS-3: 同期の仕組みの保守者として、根にある共有ファイルのコピーとこのリポジトリが持つファイルがこの PR で変わらないでほしい。コピーは同期の PR で受け取るため（REQ-004）

### 直す所の表（土台 5085408 の行番号）

パスは `files/all/` からの相対。「→」の左が今の書き方、右が直した後の書き方。

| # | ファイル | 行 | 直し |
|---|----------|----|------|
| 1 | `.claude/hooks/plan-completion-trigger.sh` | 55 | メッセージの文字列の中の `印` → `マーカー`（`人に知らせ` は A2 で残す） |
| 2 | `.claude/rules/shared/hooks-authoring.md` | 27 | `道具` → `ツール` |
| 3 | 同 | 29 | `道具` → `ツール`（2 か所） |
| 4 | 同 | 30 | `道具` → `ツール`、`走らせず` → `実行せず` |
| 5 | `.claude/rules/shared/lefthook-ci-placement.md` | 19 | `lefthookのどの段` → `lefthookのどのhook`（A3） |
| 6 | 同 | 20 | `走らせる` → `実行する` |
| 7 | 同 | 22 | `走らせる` → `実行する`（2 か所） |
| 8 | `.claude/rules/shared/plans-maintenance.md` | 29 | `印` → `マーカー` |
| 9 | `.claude/rules/shared/scripts-authoring.md` | 18, 19 | `道具` → `ツール` |
| 10 | `.claude/rules/shared/shared-files.md` | 42 | `同じ道` → `同じパス`、`写される` → `コピーされる` |
| 11 | 同 | 44 | `<同じ道>` → `<同じパス>` |
| 12 | `.claude/skills/doc-gardening/SKILL.md` | 29 | `台本` → `スクリプト` |
| 13 | `.claude/skills/git-spice-workflow/SKILL.md` | 13 | `複数の段は1段ずつ` → `複数のステップは1ステップずつ` |
| 14 | 同 | 14 | `枝分かれ` → `分岐`（2 か所。A4） |
| 15 | 同 | 15 | `上の段のrestack` → `上のブランチのrestack`（A3） |
| 16 | 同 | 64 | `計画の段のPR` → `計画のステップのPR`、`印を付ける` → `マーカーを付ける` |
| 17 | 同 | 65 | `計画の最後の段` → `計画の最後のステップ` |
| 18 | 同 | 66 | `印を付けない` → `マーカーを付けない` |
| 19 | 同 | 78 | `載せ直すとき` → `restackするとき`（A5） |
| 20 | 同 | 95 | `走らせる` → `実行する` |
| 21 | 同 | 111 | `走らせてよい` → `実行してよい` |
| 22 | `.claude/skills/plan-completion/SKILL.md` | 19 | `印` → `マーカー` |
| 23 | 同 | 23 | `走らせて` → `実行して` |
| 24 | `.claude/skills/review-walkthrough/SKILL.md` | 3 | `1段ずつの質疑` → `1ステップずつの質疑` |
| 25 | 同 | 22 | 行頭の `流れ` → `フロー`、`1段ずつの質疑` → `1ステップずつの質疑`、`1段を1つの区切り` → `1ステップを1つの区切り` |
| 26 | 同 | 47 | `各段` → `各ステップ`、`次の段` → `次のステップ` |
| 27 | 同 | 48, 55 | `各段` → `各ステップ` |
| 28 | 同 | 73 | `次の段` → `次のステップ` |
| 29 | `.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md` | 61, 62, 66 | `版` → `バージョン`（表の列の幅は、今と同じように空白でそろえる） |
| 30 | `.github/COMMIT_CONVENTION/.gitmessage` | 24, 25 | `版` → `バージョン` |
| 31 | `.github/ISSUE_TEMPLATE/bug.yml` | 48 | `道具` → `ツール` |

### 残す所の表（直さない。理由付き）

| ファイル | 行 | 残す字 | 理由 |
|----------|----|--------|------|
| `.claude/rules/shared/claude-md-maintenance.md` | 22 | `手段` | 技術用語の「段」でない（A1）。このファイルは直す所が無く、変えない |
| `.claude/skills/git-spice-workflow/SKILL.md` | 57 | `段落` | 技術用語の「段」でない（A1） |
| `.claude/skills/review-walkthrough/SKILL.md` | 34, 35, 46, 51 | `処理の流れ`・`流れ・依存`・`使われる流れ`・`流れの理解` | コードの処理の流れで、ワークフローの意味でない（A1） |
| `.claude/skills/plan-completion/SKILL.md` | 15 | `ユーザーに知らせる` | 人に伝える動詞（A2） |
| `.claude/hooks/plan-completion-trigger.sh` | 55 | `人に知らせ` | 人に伝える動詞（A2） |
| `.claude/skills/plan-completion/SKILL.md` | 47 | `書き写した:` | 完了の記録のマーカー（変えてはいけない） |
| `.claude/skills/plan-completion/scripts/lib/markdown.jq` | 149, 155, 186 | `書き写した`・`書き写さない` | script が照合するマーカー |
| `.lefthook/pre-commit/check-plan-completion.sh` | 73, 90, 93, 138 | `書き写した:`・`書き写さない:` | script が照合するマーカー |
| `.lefthook/pre-commit/tests/fixtures/plan-active.txt`・`plan-completed.txt` | — | `試しが通る`・`知らせが出る` など | テストの入力で、テストの script が照合する（A6） |
| `.lefthook/pre-commit/tests/test-check-plan-completion.sh` | — | 同上 | fixtures の文字列を照合する（A6） |
| `.claude/skills/plan-completion/scripts/tests/test-check-pr-body.sh` | 131 | `段2` | テストの入力と期待値（A6） |

## Behavior Requirements

| ID | 要求 |
|----|------|
| REQ-001 | 「直す所の表」の 31 行をすべて、表の右の書き方に直す。直した文の意味・手順・箇条書きの構成は変えない |
| REQ-002 | 「残す所の表」の字は変えない。`files/all/.claude/rules/shared/claude-md-maintenance.md` は変えない |
| REQ-003 | 完了の記録のマーカー（`書き写した:`・`書き写さない:`・`結果:`・`根拠:`）、script が照合する文字列（`tests/` の下と fixtures の文字列を含む）、人の言葉の引用は変えない。`bash files/all/.claude/hooks/tests/run.sh`・`bash files/all/.claude/skills/plan-completion/scripts/tests/run.sh`・`bash files/all/.lefthook/pre-commit/tests/run.sh`・`bash sync/tests/run.sh` が、土台と同じく全件通る |
| REQ-004 | PR で変わるファイルは、「直す所の表」の 13 ファイルと、このフローの文書（`docs/design/specs/common-technical-terms-in-shared-files/requirements.md` と `docs/design/plans/active/common-technical-terms-in-shared-files.md`）だけ。根にある共有ファイルのコピー（`files/` の外の `.claude/`・`.github/` など）と、このリポジトリが持つファイル（`AGENTS.md`・`.claude/rules/shared-files-source.md`・`docs/decisions/`・`docs/tech-debt/`）は変えない |
| REQ-005 | 変えた rule・Skill（`files/all/.claude/rules/shared/` の 5 ファイルと `files/all/.claude/skills/` の 4 つの SKILL.md）ごとに、`.claude/rules/shared-files-source.md` の「`files/all/`のルール・Skill・agentを変えるときのテスト」の手順で、配る先（このリポジトリ自身でよい）の claude-md-maintenance ルールの比較テストを行う。この書き換えは指示を足さず分かりやすくするだけの書き換えなので、行動が変わらなくても残してよい（claude-md-maintenance の手順 6）。ただし、変更後に行動が悪くなった（手順を取り違えた）場合はその書き換えを取り消す。比較テストを行えなかったファイルの変更は PR に入れない |
| REQ-006 | 直した後、`git grep -n -P '(?<!手)段(?!落)\|印\|道\|版\|枝\|載せ直\|走ら\|流す\|流れ\|道具\|(?<!書き)写\|台本\|知らせ\|試し' -- files/all` の出力が、次の行だけになる: `.claude/hooks/plan-completion-trigger.sh:55`（`知らせ`）、`.claude/skills/plan-completion/SKILL.md:15`、`.claude/skills/review-walkthrough/SKILL.md` の 34・35・46・51 行、`.claude/skills/plan-completion/scripts/tests/test-check-pr-body.sh:131`、`.lefthook/pre-commit/tests/` の下の fixtures とテスト（いずれも「残す所の表」の行。マーカー・`手段`・`段落` はこの `git grep` に当たらない） |
| REQ-007 | ブランチは `docs/review-walkthrough-one-step-at-a-time` の上に `git-spice-workflow` skill の手順で 1 本積み、PR は 1 本。コミットメッセージと PR のタイトル・本文は COMMIT_CONVENTION と `.github/pull_request_template.md` に従い英語で書く。PR の本文に、直した語の対応、「残す所の表」と同じ残した語とその理由、仮定 A1〜A6、比較テストの結果（REQ-005）を書く |
| REQ-008 | markdownlint（repo の `.markdownlint-cli2.jsonc`）と ShellCheck が、変えたファイルとこのフローの文書で通る。`COMMIT_CONVENTION.md` の表は列の区切りがそろったまま。PR の CI が通る |

## Example Mapping

### 規則 1: 技術の意味の語だけを直す（REQ-001・REQ-002）

- 例 1-1: `hooks-authoring.md` 27 行 `hookで道具にファイルを直させるとき` → `hookでツールにファイルを直させるとき`
- 例 1-2: `git-spice-workflow/SKILL.md` 13 行 `計画の複数の段は1段ずつブランチを切り` → `計画の複数のステップは1ステップずつブランチを切り`
- 例 1-3: `claude-md-maintenance.md` 22 行 `最後の手段` → 変えない（`手段` は技術用語の「段」でない）
- 例 1-4: `review-walkthrough/SKILL.md` 34 行 `主な処理の流れ` → 変えない。22 行の行頭の `流れ（対象の特定→…→まとめ）` → `フロー（対象の特定→…→まとめ）`

### 規則 2: 同じ字が別の技術用語を指すときは、その技術用語で書く（REQ-001。A3・A4・A5）

- 例 2-1: `git-spice-workflow/SKILL.md` 15 行 `上の段のrestack` → `上のブランチのrestack`（`上のステップ` にはしない）
- 例 2-2: `lefthook-ci-placement.md` 19 行 `lefthookのどの段に置くか` → `lefthookのどのhookに置くか`
- 例 2-3: `git-spice-workflow/SKILL.md` 14 行 `枝分かれさせない` → `分岐させない`、`枝分かれを含めた全ブランチ` → `分岐を含めた全ブランチ`
- 例 2-4: `git-spice-workflow/SKILL.md` 78 行 `最新の`main`の上に載せ直すときは` → `最新の`main`の上にrestackするときは`

### 規則 3: script が照合する文字列とマーカーは変えない（REQ-003）

- 例 3-1: `plan-completion/SKILL.md` 47 行の `書き写した: <転記先>` → 変えない
- 例 3-2: `plan-completion-trigger.sh` 55 行 → 文字列の中の `印` だけを `マーカー` にする。`$marks` の組み立てと終了コードは変えない。`bash files/all/.claude/hooks/tests/run.sh` が通る
- 例 3-3: `tests/fixtures/plan-completed.txt` の `- v1: 試しが通る` → 変えない（`test-check-plan-completion.sh` がこの文字列で置き換えを行う）
- 例 3-4: 4 つのテストの `run.sh` → どれも全件通る

### 規則 4: 人に伝える動詞は残す（REQ-002。A2）

- 例 4-1: `plan-completion/SKILL.md` 15 行 `ユーザーに知らせる` → 変えない
- 例 4-2: `plan-completion-trigger.sh` 55 行 `印を人に知らせ` → `マーカーを人に知らせ`

### 規則 5: 変わるファイルと確かめ（REQ-004・REQ-005・REQ-006）

- 例 5-1: `git diff --name-only docs/review-walkthrough-one-step-at-a-time...HEAD` → 「直す所の表」の 13 ファイルとこのフローの 2 つの文書だけ。`files/all/.claude/rules/shared/claude-md-maintenance.md` と `files/` の外の `.claude/`・`.github/` は出ない
- 例 5-2: REQ-006 の `git grep` → REQ-006 に挙げた行だけが出る
- 例 5-3: `git-spice-workflow/SKILL.md` の比較テスト → 変更前と変更後の両方で、計画の複数のステップを 1 つずつブランチにしてスタックするという同じ行動が出る → 分かりやすくするだけの書き換えとして残す

### 問い

Open Questions の Q1〜Q3（既定の答えで進められる）。

## Acceptance Criteria

| AC | 基準 | 要求 |
|----|------|------|
| AC1 | 「直す所の表」の 31 行が表の右の書き方になっている（`git diff` で行ごとに確かめる） | REQ-001 |
| AC2 | 「残す所の表」の字が土台と同じで、`claude-md-maintenance.md` に差が無い | REQ-002 |
| AC3 | マーカーと照合される文字列に差が無く、4 つのテストの `run.sh` が全件通る | REQ-003 |
| AC4 | `git diff --name-only` で変わったファイルが REQ-004 の 15 ファイルだけ | REQ-004 |
| AC5 | 変えた 9 つの rule・Skill ごとに比較テストを行い、テストした配る先とコミット、プロンプト、変更前と変更後の結果が PR の Testing にある。比較テストを行えなかったファイルの変更は PR に無い | REQ-005 |
| AC6 | REQ-006 の `git grep` の出力が REQ-006 に挙げた行だけ | REQ-006 |
| AC7 | ブランチが `docs/review-walkthrough-one-step-at-a-time` の上に積まれた 1 本で、PR が 1 本。コミットと PR が英語で決まりに従い、本文に語の対応・残した語と理由・仮定・比較テストの結果がある | REQ-007 |
| AC8 | markdownlint と ShellCheck が通り、`COMMIT_CONVENTION.md` の表の列がそろい、PR の CI が通る | REQ-008 |

計画の `Validation and Acceptance` は、この AC1〜AC8 を元に書く。

### Coverage

| ID | Status | 満たす所 |
|----|--------|----------|
| REQ-001 | covered | 直す所の表、AC1 |
| REQ-002 | covered | 残す所の表・仮定 A1・A2、AC2 |
| REQ-003 | covered | 残す所の表・仮定 A6、AC3 |
| REQ-004 | covered | 制約 C1・C2、AC4 |
| REQ-005 | covered | 制約 C4、AC5 |
| REQ-006 | covered | 直す所の表・残す所の表、AC6 |
| REQ-007 | covered | 制約 C3、AC7 |
| REQ-008 | covered | 直す所の表 #29、AC8 |

## Out Of Scope

- このリポジトリの根にある共有ファイルのコピーを直すこと（同期の PR で受け取る。C2）
- このリポジトリが持つファイル（`AGENTS.md` の `開発の流れ`・`試して`、`.claude/rules/shared-files-source.md` の `道`・`写す`・`台本`・`試し`、`docs/decisions/`・`docs/tech-debt/` の記録）を直すこと。共有ファイルでないので、この依頼の外。別の作業として mayor に提案する
- テストの入力・期待値と fixtures の文字列を直すこと（A6）
- 完了の記録のマーカーの名前を変えること
- 語の対応に無い語（`確かめ`・`直し`・`物` など）を直すこと
- 配る先のリポジトリを直すこと（同期の PR で届く）
- 文の意味・手順・構成を変えること（用語の書き換えだけ）

## Open Questions

autonomous のフローなので人に問わず、既定の答えで進める。PR の本文に書き、人のレビューで確かめてもらう。

- Q1: 動詞の「知らせる」（`plan-completion/SKILL.md` 15 行、`plan-completion-trigger.sh` 55 行）も「通知する」に直すか。既定: 直さない（A2）。人に伝える意味の普通の日本語で、対応の「知らせ→通知」は名詞の知らせと読む
- Q2: 「段」が計画のステップ以外を指す所（`git-spice-workflow/SKILL.md` 15 行の `上の段`、`lefthook-ci-placement.md` 19 行の `どの段`）を、対応どおり「ステップ」にするか、指す物の技術用語にするか。既定: 指す物の技術用語（`上のブランチ`・`どのhook`。A3）。「上のステップ」「lefthookのどのステップ」では意味が通らないため
- Q3: `git-spice-workflow/SKILL.md` 14 行の `枝分かれ` を、対応の「ブランチ」でどう書くか。既定: `分岐`（A4）

### 危うい点（問いではないが、実装と確かめで気にかけること）

- R1: 比較テストは 9 ファイル分あり、1 ファイルごとに変更前と変更後の 2 回 `rule-tester` を起動する。用語の書き換えだけなので行動は変わらない見込みで、claude-md-maintenance の手順 6 の「分かりやすくするだけの書き換え」として残す。行動が悪くなったファイルだけ取り消す
- R2: 土台のスタック（PR #20〜#25・#38〜#52）が先に merge・restack されると行番号がずれる。直す所は「直す所の表」の字で探し、REQ-006 の `git grep` で確かめる
- R3: 根にあるコピーは同期の PR が来るまで古い書き方のまま残る。この PR では直さない（C2）
