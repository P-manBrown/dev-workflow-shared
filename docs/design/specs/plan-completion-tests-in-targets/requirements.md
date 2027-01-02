---
schema: gc.build.requirements.v1
workflow:
  id: dws-lb6in
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 2
status: approved
trace:
  upstream:
    - path: docs/design/specs/plan-completion-tests-in-targets/design-candidate.md
      hash: sha256:7e6f171fb5f43e9244f5f40b6c5e323d85e84389685e99574b15ad4c0aef86d7
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011]
    - path: beads/dws-c0d5w
      hash: bead:dws-c0d5w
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
    - id: REQ-009
      status: covered
    - id: REQ-010
      status: covered
    - id: REQ-011
      status: covered
---

# Requirements: 配る plan-completion の確かめが配る先の試しで落ちるのを、試しも配って直す（plan-completion-tests-in-targets）

- Workflow root: dws-lb6in（superpowers-build）／入力の convoy: dws-kquoe／依頼の部分: dws-c0d5w（人のメール mc-wisp-4i1tbv の (2) だけ。(1) は別の bead dws-ur7tt）
- 書いた bead: dws-138qq（step `requirements.write-requirements-spec`、written-spec loop の iteration 1、attempt 1）。iteration 2（dws-smlb2、attempt 2）で、iteration 1 の review の直し（計画の確かめの節は `Verification`、trace はコミットする文書だけを指す）を保ったまま、元の設計と `main` の事実を確かめ直した
- 元の設計: `docs/design/specs/plan-completion-tests-in-targets/design-candidate.md`（dws-dugg2 が書き、dws-uctmn が autonomous で承認、2027-01-02）。workflow root の `gc.build.design_path` もこの道
- 要求の番号: REQ-001〜REQ-011 は、設計の受け入れの条件 AC-1〜AC-5 と、S1〜S4・失敗の扱いを分けて番号を振ったもの。対応は「Acceptance Criteria」の表
- この要件の事実は 2027-01-02 に手元で確かめ直した: `main` は `2fbf37a`。`main` の `files/all/.lefthook/pre-commit/` には `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh`・`lib/index.sh` があり、`tests/` は無い。manifest の `copy` の最後は `".github/COMMIT_CONVENTION"`、`shared-files.md` の `paths` の最後は `".github/COMMIT_CONVENTION/**"`。`038529f`（「test: share the tests of the pre-commit checks」）は 9 ファイル・+417/−1 で、`tests/` の 7 ファイルと manifest・`shared-files.md` を変える

## Problem Statement

tascon-backend の同期の PR #861 の CI `checks` が、plan-completion の試しの `FAIL post-merge item without 根拠: exit / reason` など 8 件で落ちている（設計の F1）。落ちているのは tascon-backend が自分で持つ `.lefthook/pre-commit/tests/test-check-plan-completion.sh` で、原因は版の食い違い: 同期で配る台本 `check-plan-completion.sh` と `markdown.jq` は計画の `## Verification` を読むが、配っていない試しの fixtures は tascon-backend の古い節 `## Validation and Acceptance` のまま残るので、「マージ後に判定」の項目が読まれず、止まるはずの場面で終了 0 になる（F2）。

dws の決定の文書 `docs/decisions/shared-checks-distribution.md` と `.claude/rules/shared-files-source.md` は「配る台本の試しは `files/all/<台本の道>/tests/run.sh` に置く」と決めているが、main はこの台本でまだ満たしていない（F3）。開いているスタックの #39 のコミット `038529f` がすでに試しを `files/all/` に置いて直しているが、スタックは #20〜#52 まで未マージで、#39 は #20・#21・#23・#24・#25・#38 の上にある（F4）。

依頼は、配る物（配る台本・試し）が配る先の CI を通るように dev-workflow-shared で直し、#861 を更新すること。配る先の設定では直さない。

### 依頼の (2)（dws-c0d5w の説明の要約）

> tascon-backend の同期の PR #861 の CI `checks` が、plan-completion の試しの `FAIL post-merge item without 根拠: exit / reason` で落ちる。配る物（配るスクリプト・試し）が配り先の CI を通るように dev-workflow-shared で直し、#861 を更新する。プロジェクト側の設定では直さない。

### mayor の補足（dws-c0d5w の notes）

- (2) だけを行う。(1)（同期の PR の本文の Related Documents）は別の bead dws-ur7tt
- 土台は main。直しが main に入ると `.github/workflows/sync.yml` が動き、#861 が更新される
- 開いているスタック（#20〜#25・#38〜#52。#41 `feat/shared-plan-completion` を含む）が同じ plan-completion のファイルを変えている。それがすでに同じ問題を直していないか、main の版と配る先の版の食い違いが原因でないかを確かめる（確かめた結果: 原因は食い違い（F2）、スタックの `038529f` が直している（F4））

### 制約

- C1: 直すのは dws の `files/all/`（と manifest・`shared-files.md`）だけ。配る先のファイル・設定は直さない（依頼）
- C2: 土台は main。スタックの上には積まない。1 本のブランチ・1 本の PR（mayor、City の規則 1）
- C3: 共通ファイルを足すときは、manifest・`shared-files.md` の `paths` を同じ PR で直し、`bash sync/tests/run.sh` を全件通す（`.claude/rules/shared-files-source.md`）
- C4: 配る台本の試しは `files/all/<台本の道>/tests/run.sh`（決定の文書・同じルール）
- C5: AGENTS.md の「シンプル最優先」「外科的変更」: 要る最小限だけを変える

### 仮定（autonomous のため人に問わず、ここに記録）

- A1: 依頼の「配る物が配り先の CI を通るように」は、配る先が自分で持つ試しを配る版で上書きしてよいことを含む。決定の文書が「確かめの正本は `files/all/` の版だけ」「移した後は `files/all/` だけを直す」と決めているため
- A2: `shared-files.md` の `paths` の 1 行の追加は、ルールの振る舞いの変更ではなく manifest と揃える機械的な変更とみなし、ルール・skill の比較テストをしない。スタックの計画の Task 2 も「比較テスト なし（台本の試しだけ）」としている
- A3: PR の type は `test`（配る台本の試しを足すだけ。スタックの #39 と同じ）。最終の決定は計画と `git-spice-workflow` skill による

## W6H

| 問い | 答え |
|------|------|
| Who（誰が使うか） | 配る台本（`check-plan-completion.sh`・`check-links.sh`）を直す dws の保守者と agent。配る先の CI と lefthook |
| Whom（誰のためか） | 同期の PR を受け取る配る先（まず tascon-backend #861）と、その PR をレビュー・merge する人 |
| What（何を変えるか） | 配る台本の試し `files/all/.lefthook/pre-commit/tests/` の 7 ファイル（中身は `038529f` と同じ）を足し、manifest の `copy` と `shared-files.md` の `paths` の最後に足す |
| When（いつ効くか） | dws の CI では、この PR から（`test` ジョブが `files/all/**/tests/run.sh` を拾う。F8）。配る先では、main に merge された後の `sync.yml` の同期から |
| Where（どこを変えるか） | `files/all/.lefthook/pre-commit/tests/`、`files/all/.claude/shared-files.json`、`files/all/.claude/rules/shared/shared-files.md`。ほかに PR に入るのは、workflow root が記録したこの flow の文書（requirements・design・plan の道）だけ |
| Why（なぜ） | 配る台本とその試しが別の版になるのが原因で、#861 が merge できないため。試しも配れば、以後台本を直すときに dws の CI が試しも走らせ、同じ食い違いが起きない |
| How（どう作るか） | 方式 A（試しも配る。`038529f` の中身を main の上に置く）。節の名前を戻す方式（B）と両方の節を読む方式（C）は原因を残してスタックと衝突するので採らず、スタックのマージを待つ方式（D）は依頼を満たさないので採らない |

## User Stories

- US-1: tascon-backend の保守者として、同期の PR #861 の CI `checks` が、配る先の設定を変えずに通ってほしい。同期の PR を merge できるようにするため（REQ-001・REQ-006・REQ-011）
- US-2: dws の保守者として、配る台本を直したら、その試しも dws の CI で走り、同じ版で配られてほしい。配る先で初めて食い違いに気づくことを無くすため（REQ-001・REQ-002・REQ-004）
- US-3: tascon-frontend・devcontainer-features の保守者として、試しが新しく足されても同期が止まらず、足された試しが通ってほしい（REQ-007）
- US-4: 開いているスタックの持ち主として、この PR が main に入った後に積み直すと何が起きるかを前もって知りたい（REQ-010）

## Technical Stories

- TS-1: 実装者として、試しの中身を `038529f` の版からそのまま取りたい。中身はすでにスタックで作られ、main に衝突なく当たり、dws と tascon-backend の両方で通ることを確かめてある（F5・F6）。スタックを積み直したとき `038529f` の追加が同じ中身になる（REQ-001）
- TS-2: 実装者として、直す前の main から tascon-backend の main の一時の clone へ同期して、F1 の 8 件で落ちることを先に確かめたい。直しが原因を取り除いたことを、落ちる確かめと比べて示すため（REQ-005）
- TS-3: 実装者として、同期の確かめは manifest・`paths` を直した版をコミットして HEAD にしてから走らせたい。`sync/sync.sh` と `sync/tests/run.sh` は source の HEAD の木を読む（F7）（REQ-004・REQ-006・REQ-007）
- TS-4: 実装者として、CI のワークフローは変えたくない。`ci.yml` の `test` ジョブは `git ls-files -z -- ':(glob)files/all/**/tests/run.sh'` で `run.sh` を全部拾う（F8）（REQ-003・REQ-004）

### 採る設計（承認した設計の S1〜S4 の要約）

1. S1. 変えるファイル（1 つの PR、土台は main）:
   - 足す: `files/all/.lefthook/pre-commit/tests/` の 7 ファイル（`run.sh`・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/decision.txt`・`fixtures/plan-active.txt`・`fixtures/plan-completed.txt`）。中身は `038529f` の版と同じ（tascon-backend の main の試しから、節を `Verification` にし、プロジェクトの言葉を除いた物）
   - 直す: `files/all/.claude/shared-files.json` の `copy` の最後に `".lefthook/pre-commit/tests"`、`files/all/.claude/rules/shared/shared-files.md` の `paths` の最後に `".lefthook/pre-commit/tests/**"`（`copy` と同じ順）
   - 変えない: 配る台本 `check-plan-completion.sh`・`check-links.sh`・`markdown.jq`、ルール `plans-maintenance.md`、CI のワークフロー
   - このリポジトリ自身の根の写し（`.lefthook/pre-commit/tests/`）は、merge の後の自身への同期の PR が足す。この PR では写さない
2. S2. 試しを先に落とす順（TDD）: 下の「確かめ方」の 1〜6
3. S3. #861 の更新: merge の後に `sync.yml` が #861（`sync/dev-workflow-shared`）に試しの上書きを足す。#861 の CI `checks` が通ることは merge の後でないと確かめられないので、計画の `Verification` の「マージ後に判定」の項目に置く。#861 の Related Documents（(1)）は dws-ur7tt の仕事で、この PR では直らない
4. S4. 開いているスタックへの影響: この PR が main に入った後にスタックを積み直すと、#39 の `038529f` の追加は中身の無いコミットになるか衝突なく落ちる。#21 は台本と `markdown.jq` を `Post-merge Checks` にするが、main から来た fixtures は `Verification` のままなので、#21〜#38 の先端で dws の CI の `test` が落ちる。`1f0da33`（fixtures と期待の文を `Post-merge Checks` に合わせる）を #21 に下ろすと直る。スタックを直すのは範囲の外で、mayor に知らせる
5. 失敗の扱い: 確かめで試しが落ちる、または同期が止まる時は、推測で中身を変えず、落ちた試しと出力を記録して mayor に知らせる。`038529f` が実装の時の main に当たらない（main が動いた）時は、main の版の台本に合わせて同じ直し（節を `Verification`、プロジェクトの言葉を除く）を当て直し、同じ確かめをする

## Behavior Requirements

| ID | 要求 |
|----|------|
| REQ-001 | `files/all/.lefthook/pre-commit/tests/` に 7 ファイル（`run.sh`・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/decision.txt`・`fixtures/plan-active.txt`・`fixtures/plan-completed.txt`）を足す。中身と実行の権限は `038529f` の版と同じ（`git diff 038529f -- files/all/.lefthook/pre-commit/tests/` が空）。ただし `038529f` が実装の時の main に当たらない時は、main の版の台本に合わせて同じ直し（節を `Verification`、プロジェクトの言葉を除く）を当てた物にし、その差を計画の Decision Log に記す |
| REQ-002 | `files/all/.claude/shared-files.json` の `copy` の最後に `".lefthook/pre-commit/tests"` を 1 つ、`files/all/.claude/rules/shared/shared-files.md` の `paths` の最後に `".lefthook/pre-commit/tests/**"` を 1 つ足す（同じ順）。manifest と `paths` のほかの項目は変えない |
| REQ-003 | 配る台本 `files/all/.lefthook/pre-commit/check-plan-completion.sh`・`check-links.sh`・`files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`、ルール `files/all/.claude/rules/shared/plans-maintenance.md`、`.github/workflows/` の下、根の写し（根の `.lefthook/pre-commit/tests/` を足さない）、配る先のファイルは変えない。PR で変わるファイルは REQ-001・REQ-002 のものと、workflow root が記録したこの flow の文書（`gc.build.requirements_path`・`gc.build.design_path`・`gc.build.plan_path` の道）だけ |
| REQ-004 | dws で `bash files/all/.lefthook/pre-commit/tests/run.sh` が `0 test file(s) failed`、`bash sync/tests/run.sh` が全件通る（manifest・`paths` を直した版をコミットした HEAD で）。PR の CI の `test` ジョブが足した `run.sh` を走らせ、`checks` が通る |
| REQ-005 | 直す前の確かめ（再現）: 直す前の main（REQ-001・REQ-002 のコミットを含まない版）から、tascon-backend の main の一時の clone へ `sync/sync.sh` を走らせると、`.lefthook/pre-commit/tests/run.sh` が F1 の 8 件（`post-merge item without 根拠`・`post-merge item with an unknown 結果`・`Validation and Acceptance rewritten`・`completed plan loses a 根拠 line` の各 `exit`／`reason`）で FAIL し、`1 test file(s) failed` |
| REQ-006 | 直した後の確かめ: REQ-001・REQ-002 をコミットした HEAD から、tascon-backend の main の一時の clone へ `sync/sync.sh` を走らせると、同期が終了 0 で、`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh` がどちらも `0 test file(s) failed` |
| REQ-007 | 同じ HEAD から、tascon-frontend・devcontainer-features の main の一時の clone へ `sync/sync.sh` を走らせると、どちらも同期が終了 0 で、足された `.lefthook/pre-commit/tests/run.sh` が `0 test file(s) failed` |
| REQ-008 | ShellCheck v0.11.0（CI と同じ版）を追跡している `*.sh` に、markdownlint（repo の `.markdownlint-cli2.jsonc`）を変えた Markdown に走らせ、指摘 0 件 |
| REQ-009 | ブランチは main から切り、PR は 1 本。ほかの作業のブランチ（開いているスタック #20〜#25・#38〜#52）の上に積まない。`main..HEAD` のコミットはこの作業のものだけ。コミットメッセージと PR のタイトル・本文は `git-spice-workflow` skill と COMMIT_CONVENTION に従う（PR の type の見込みは `test`。仮定 A3） |
| REQ-010 | City の規則 2 と設計の失敗の扱いに従い、mayor にメールを送る（PR には入れない）: (1) S4 のスタックへの影響（#21〜#38 の先端で `test` が落ちること、`1f0da33` を #21 に下ろすと直ること）を、plain mail の提案として 1 通（dev-workflow-shared の仕事。`tech-debt-tracker` skill で記録）。(2) REQ-005〜REQ-007 の確かめで試しが落ちる、または同期が止まった時だけ、落ちた試しと出力を wake mail で知らせ、推測で中身を変えない |
| REQ-011 | merge の後（計画の `Verification` の「マージ後に判定」の項目）: `sync.yml` の同期で更新された tascon-backend #861 の CI `checks` が通る |

## Example Mapping

### 規則 1: 試しの中身は `038529f` と同じで、節は `Verification`（REQ-001）

- 例 1-1: `git diff 038529f -- files/all/.lefthook/pre-commit/tests/` → 何も出ない
- 例 1-2: `git ls-files -s files/all/.lefthook/pre-commit/tests/` の mode → `038529f` の同じ道の mode と同じ（`run.sh` などの実行の権限を含む）
- 例 1-3: `grep -rn 'Validation and Acceptance' files/all/.lefthook/pre-commit/tests/fixtures/` → 何も出ない。`plan-active.txt`・`plan-completed.txt` の確かめの節は `## Verification`
- 例 1-4: 実装の日に main が動いて `git cherry-pick -n 038529f` が衝突する → 推測で別の中身にせず、main の版の台本に合わせて同じ直しを当て直し、差を Decision Log に記し、規則 3 の確かめをする

### 規則 2: manifest と `paths` は最後に 1 つずつ、同じ順（REQ-002・REQ-003）

- 例 2-1: `jq -r '.copy[-1]' files/all/.claude/shared-files.json` → `.lefthook/pre-commit/tests`
- 例 2-2: `shared-files.md` の front matter の `paths` の最後 → `".lefthook/pre-commit/tests/**"`
- 例 2-3: `git diff main -- files/all/.claude/shared-files.json files/all/.claude/rules/shared/shared-files.md` → manifest は `".github/COMMIT_CONVENTION"` の後ろに `,` を付ける変更と `".lefthook/pre-commit/tests"` の追加だけ（+2/−1）、`shared-files.md` は `".lefthook/pre-commit/tests/**"` の 1 行の追加だけ
- 例 2-4: `git diff --name-only main...HEAD` → REQ-001 の 7 ファイル、manifest、`shared-files.md`、この flow の文書だけ。`check-plan-completion.sh`・`markdown.jq`・`plans-maintenance.md`・`ci.yml` は出ない

### 規則 3: 落ちる確かめを先に、直った確かめを後に（REQ-004・REQ-005・REQ-006・REQ-007）

- 例 3-1: 直す前の main から tascon-backend（`90cd2fc` かその時の main）の一時の clone へ同期 → `.lefthook/pre-commit/tests/run.sh` が 8 件 FAIL、`1 test file(s) failed`
- 例 3-2: 直した HEAD から同じ clone の新しい写しへ同期 → `.lefthook/pre-commit/tests/` の 5 ファイル（fixtures 2 つ・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`）が上書きされ、2 つの `run.sh` が `0 test file(s) failed`、同期は終了 0
- 例 3-3: 直した HEAD から tascon-frontend・devcontainer-features の一時の clone へ同期 → 終了 0、`.lefthook/pre-commit/tests/` が新しく足され、その `run.sh` が `0 test file(s) failed`
- 例 3-4: dws で `bash files/all/.lefthook/pre-commit/tests/run.sh` → `0 test file(s) failed`。`bash sync/tests/run.sh` → 全件 ok
- 例 3-5: 例 3-2 で試しが 1 件でも落ちる → 推測で中身を変えず、落ちた試しと出力を記録して mayor に wake mail で知らせる（REQ-010 の (2)）

### 規則 4: PR は main から 1 本、スタックの影響は mayor へ（REQ-009・REQ-010）

- 例 4-1: `git merge-base HEAD main` → main の先端。`git log --oneline main..HEAD` → この作業のコミットだけ（`038529f` そのものや #38 以前のスタックのコミットを含まない）
- 例 4-2: S4 の影響 → mayor に plain mail（件名に `[wake]` を付けない）を 1 通。何か・どの rig か（dev-workflow-shared）・`tech-debt-tracker` skill で記録することを書く

### 問い

無し（下の Open Questions）。

## Acceptance Criteria

| AC | 基準 | 要求 |
|----|------|------|
| AC1 | main の上の 1 つの PR が、`files/all/.lefthook/pre-commit/tests/` の 7 ファイル（中身は `038529f` と同じ）を足し、manifest の `copy` と `shared-files.md` の `paths` の最後に同じ順で足す。他の配る物・CI のワークフロー・根の写しは変えない（設計の AC-1） | REQ-001・REQ-002・REQ-003・REQ-009 |
| AC2 | dws で `bash files/all/.lefthook/pre-commit/tests/run.sh` と `bash sync/tests/run.sh` が通り、PR の CI の `checks` が通る。ShellCheck と markdownlint の指摘は 0 件（設計の AC-2） | REQ-004・REQ-008 |
| AC3 | 直した版から tascon-backend の main の一時の clone へ同期すると、`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh` がどちらも `0 test file(s) failed`。同じ手順を直す前の main から行うと F1 の 8 件が FAIL（再現が先にある）（設計の AC-3） | REQ-005・REQ-006 |
| AC4 | tascon-frontend・devcontainer-features への同期が終了 0 で、足された試しが通る（設計の AC-4） | REQ-007 |
| AC5 | S4 のスタックへの影響が mayor に plain mail で 1 通送られている。確かめで試しが落ちた場合は、その出力が wake mail で送られ、中身を推測で変えていない | REQ-010 |
| AC6（merge の後） | merge の後の同期で更新された #861 の CI `checks` が通る（設計の AC-5） | REQ-011 |

計画の `Verification` は AC1〜AC5 を元に書き、AC6 は `Verification` の中に「マージ後に判定」と明記した項目として置く（計画の lane が書く）。

### 確かめ方（testing expectations）

実装の lane の中で、落ちる確かめを先に行う（設計の S2）:

1. 直す前: main の上で、tascon-backend の main の一時の clone に `sync/sync.sh` を走らせ、`.lefthook/pre-commit/tests/run.sh` が F1 の 8 件で落ちることを見る（例 3-1）
2. `files/all/.lefthook/pre-commit/tests/` を足し、dws で `bash files/all/.lefthook/pre-commit/tests/run.sh` が通ることを見る（例 1-1・1-2・3-4）
3. manifest・`paths` を直してコミットし、`bash sync/tests/run.sh` が全件通ることを見る（例 2-1〜2-4・3-4）
4. その HEAD から tascon-backend の一時の clone に `sync/sync.sh` を走らせ、2 つの `run.sh` が `0 test file(s) failed` になることを見る（例 3-2）
5. tascon-frontend・devcontainer-features の一時の clone でも、同期が終了 0 で、足された `run.sh` が通ることを見る（例 3-3）
6. ShellCheck v0.11.0 を追跡している `*.sh` に、markdownlint を変えた Markdown に走らせ、指摘 0 件を見る
7. `git merge-base`・`git log`・`git diff --name-only` で例 4-1・2-4 を見る
8. PR を作った後、CI の `test` と `checks` を見る（publish の段）

一時の clone は作業木の外（scratchpad）に作り、配る先のリポジトリに push しない。

merge の後（人が merge した後）:

- `sync.yml` の同期の後、tascon-backend #861 の CI `checks` を見る（AC6）

### Coverage

| ID | Status | 満たす所 |
|----|--------|----------|
| REQ-001 | covered | 採る設計 1・5、AC1 |
| REQ-002 | covered | 採る設計 1・制約 C3、AC1 |
| REQ-003 | covered | 採る設計 1・制約 C1・C5、AC1 |
| REQ-004 | covered | 採る設計 2・制約 C3・C4、AC2 |
| REQ-005 | covered | 採る設計 2、AC3 |
| REQ-006 | covered | 採る設計 2、AC3 |
| REQ-007 | covered | 採る設計 2、AC4 |
| REQ-008 | covered | 採る設計 2、AC2 |
| REQ-009 | covered | 制約 C2・仮定 A3、AC1 |
| REQ-010 | covered | 採る設計 4・5、AC5 |
| REQ-011 | covered | 採る設計 3、AC6 |

## Out Of Scope

- (1) 同期の PR の本文の Related Documents（dws-ur7tt の仕事）
- 計画の節の名前を変えること（`Verification` → `Post-merge Checks` はスタックの #21 の仕事）
- plan-completion の SKILL.md・`judge-completion.sh` などを配ること（スタックの #41 の仕事。#861 の CI はこれで落ちていない）
- tascon-backend に残る `Validation and Acceptance` の計画・SKILL.md の扱い（設計の F9。配る先の側の事で、スタックの引き継ぎで扱う）
- `check-links.sh` の試しの中身を変えること（同じ `tests/` に入るので一緒に配るが、中身は `038529f` のまま）
- 開いているスタックを直す・積み直すこと（S4 の影響を mayor に知らせるだけ）
- 配る先のファイル・設定を直すこと、配る先のブランチ（#861 の `sync/dev-workflow-shared` を含む）に push すること
- 根の `.lefthook/pre-commit/tests/` をこの PR で写すこと（merge の後の自身への同期の PR が足す）
- 方式 B（節の名前を `Validation and Acceptance` に戻す）・C（両方の節を読む）・D（スタックのマージを待つ）

## Open Questions

無し。承認した設計の Q1 は解決済み（F10）。Q2（スタック #21 への影響をどう扱うか）は mayor とスタックの持ち主が決める事で、この PR の成否に関わらない。この PR がするのは REQ-010 の (1) で mayor に知らせることだけ。

### 危うい点（問いではないが、実装と確かめで気にかけること）

- R1: 実装の日までに main が動き、`038529f` が衝突なく当たらなくなる恐れ。REQ-001 の但し書きと例 1-4 の扱い
- R2: 別の build（shared-files-json-formatting、根 dws-plf00）も main の上で同じ manifest を変える（`delete` の並べ方を直し、CI に `files/all/` の下の JSON を確かめる `biome` のジョブを足す）。どちらが先に main に入っても、後の PR は manifest を載せ直す。この PR が足すのは `copy` の文字列の 1 行で、その並べ方（`copy` は 1 行に 1 つの文字列）と食い違わない。後に入る方は、載せ直した後も REQ-004 の確かめを走らせ直す
- R3: tascon-backend の `docs/design/plans/active/git-spice-merge-and-ci-gates.md` の `## Validation and Acceptance` にある「マージ後に判定」の 2 項目は、同期後の台本が読まない（設計の F9）。試しを配っても配らなくても変わらず、この PR の範囲の外
