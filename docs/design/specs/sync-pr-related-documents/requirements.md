---
schema: gc.build.requirements.v1
workflow:
  id: dws-wfqlx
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
    - path: beads/dws-ur7tt
      hash: bead:dws-ur7tt
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: .github/workflows/sync.yml
      hash: git:2fbf37afa1c083dc4f5161cee6e930f6b55fa792
    - path: .claude/skills/plan-completion/scripts/lib/markdown.jq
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
# Requirements: sync の PR の本文に Related Documents の節を入れる（sync-pr-related-documents）

- Workflow root: dws-wfqlx（build-basic）／依頼: dws-ur7tt（input convoy dws-ge9f7）
- 依頼の範囲: 依頼の説明の (1)「Check Related Documents: sync の PR の本文に Related Documents の行が無い」だけ。(2)「checks: plan-completion の試しが FAIL post-merge item without 根拠: exit / reason で落ちる」は別の bead（dws-c0d5w）で扱う
- 土台: `main`（`2fbf37afa1c083dc4f5161cee6e930f6b55fa792`）。この要件の事実は 2027-01-02 に GitHub から読んで確かめた

## Problem Statement

dev-workflow-shared の `.github/workflows/sync.yml` は、配り先ごとに sync の PR（head `sync/dev-workflow-shared`、タイトル `chore: sync shared files from dev-workflow-shared`）を作り、本文を `pr-body.md` に書いて `gh pr create --body-file` または `gh pr edit --body-file` に渡す。今の本文は次の節だけを持ち、`### Related Documents` の節が無い。

```text
Sync the shared development workflow files from P-manBrown/dev-workflow-shared.

Source commit: P-manBrown/dev-workflow-shared@<sha>

## Copied
- `<path>` ...

## Deleted
- `<path>` ...（無ければ `- None`）

## Hook registrations in .claude/settings.json
- `<registration>` ...
```

配り先の tascon-backend の `main` には `.github/workflows/related-documents.yml`（ジョブ名 `Check Related Documents`、`pull_request` の `opened`・`edited`・`synchronize`・`reopened` で動く）があり、PR の本文を `.claude/skills/plan-completion/scripts/check-pr-body.sh --body-file` で確かめる。この台本は本文に `### Related Documents` の見出しが無いと `no "### Related Documents" section; ...` の error を出して終了コード 1 で終わる。このため tascon-backend の sync の PR #861 の `Check Related Documents` が落ちている。

ゴール: sync.yml が作る本文が、配り先の `check-pr-body.sh` を error も warning も出さずに通るようにし、main に入った後の sync の走りで #861 の本文を更新して `Check Related Documents` を通す。直すのは dev-workflow-shared の配る物だけで、配り先（プロジェクト側）の設定では直さない。

## W6H

- Who: sync の PR を作る・更新する `sync.yml`（GitHub App のトークンで動く）。本文を読むのは配り先の `Check Related Documents` と、計画の完了を判定する `plan-completion` の台本（`judge-completion.sh` は Plan 行を読む。`N/A` の行は計画を指さない）
- What: sync の PR の本文に、計画も設計も無い PR の形の `### Related Documents` 節（`- Plan: N/A` と `- Spec: N/A`）を足す
- When: `sync.yml` の「Commit, push, and open or update the sync PR」の段が本文を作るたび（PR を作る時と、開いている PR を更新する時の両方）
- Where: `.github/workflows/sync.yml` の、`pr-body.md` を書く `{ ... } >pr-body.md` の塊
- Why: 配り先の `Check Related Documents` が sync の PR を落とさないようにする。`plan-completion` skill の決まりでは、計画・設計が無い PR もパスに `N/A` と書き、行は省かない
- How: 本文の末尾に節を足す。既存の節と行は変えない
- How much: `sync.yml` の数行の追加だけ。新しい台本・設定・試しの仕組みは作らない

## User Stories

- US-1: 配り先のリポジトリの持ち主として、sync の PR が `Check Related Documents` で落ちず、共通ファイルの更新をそのまま取り込めるようにしたい
- US-2: 計画の完了を判定する人として、sync の PR がどの計画も指さない（`N/A`）ことが本文から読めるようにしたい

## Technical Stories

- TS-1: `sync.yml` の本文の生成に `### Related Documents` 節を足し、`gh pr create` と `gh pr edit` が同じ `pr-body.md` を使い続けるようにする
- TS-2: 配り先の sync の PR の中で走る `check-pr-body.sh` は、配り先の `main` の台本と、sync が写した dev-workflow-shared の `lib/markdown.jq`（`files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`）を組み合わせて動く。生成した本文を、この組み合わせで確かめる
- TS-3: `main` へのマージで `sync.yml` が動き、配り先で変更がある（`result: changed`）ので `gh pr edit` が #861 の本文を書き換え、`edited` の出来事で `Check Related Documents` が走り直す

## Behavior Requirements

| ID | 要件 |
| --- | --- |
| REQ-001 | `sync.yml` が書く `pr-body.md` は、見出し `### Related Documents` の行をちょうど 1 つ持つ。その節（次の見出しまで。節は本文の末尾に置くので本文の終わりまで）の空でない行は `- Plan: N/A` と `- Spec: N/A` の 2 行だけで、印（✅・🏃・⬜）は付けない。2 行の前後の空行はよい |
| REQ-002 | 既存の本文（1 行目の説明、`Source commit:` の行、`## Copied`・`## Deleted`・`## Hook registrations in .claude/settings.json` の各節とその行）は、中身も順も変えない。Related Documents の節はそれらの後、本文の末尾に置く |
| REQ-003 | PR を作る時（`gh pr create`）と開いている PR を更新する時（`gh pr edit`）の両方で、REQ-001 の節を持つ同じ本文を渡す |
| REQ-004 | 変えるのは `.github/workflows/sync.yml` の本文の生成だけ。配り先のリポジトリ（`related-documents.yml`・`check-pr-body.sh` など）、`files/all/` の下の配る物、`sync/sync.sh`、PR のタイトル、その他の `sync.yml` の段は変えない |
| REQ-005 | 生成した本文が配り先の確かめを通る証拠を残す: `sync.yml` の本文の生成の塊を、`copied:`・`deleted:`・`hook:` の行を含む `sync-output.txt` と、`deleted:` の行が無い `sync-output.txt` の 2 つで走らせ、できた本文それぞれを、tascon-backend の `main` の `check-pr-body.sh` と dev-workflow-shared の `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq` を同じフォルダ（`<dir>/check-pr-body.sh`・`<dir>/lib/markdown.jq`）に置いて `GITHUB_ACTIONS` を空にして確かめ、終了コード 0 で出力が 0 行であることを確かめる。直す前の `main` の本文の生成では、同じ確かめが終了コード 1 と `error: no "### Related Documents" section` で始まる行を出すことも確かめる（再現） |
| REQ-006 | dev-workflow-shared の CI（`checks`。中の `test`・`shellcheck`・`markdownlint`）がこの変更の先端で通る |
| REQ-007 | マージ後に判定: `main` へのマージの後の `Sync shared files` の走りが成功し、tascon-backend の #861 の本文に REQ-001 の節が入り、#861 の最新の `Check Related Documents` が success になる。#861 の `checks` は (2)（dws-c0d5w）の範囲なので、この判定に含めない |
| REQ-008 | PR は `main` 向けの 1 本。タイトルの type は `fix`（例: `fix: add the Related Documents section to the sync PR body`。最終の英文は計画の段が決める）。本文は英語で `.github/pull_request_template.md` の節（Summary・Changes・Testing・Related Issues・Related Documents・Notes）を持つ。Related Documents は、この PR で計画を終えるので `- ✅ Plan: docs/design/plans/active/sync-pr-related-documents.md` と `- Spec: docs/design/specs/sync-pr-related-documents/requirements.md`。Testing に REQ-005・REQ-006 の結果を書く |

## Coverage

| ID | Status |
| --- | --- |
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |
| REQ-008 | covered |

## Example Mapping

規則: 計画・設計が無い PR は、Plan 行と Spec 行のパスに `N/A` と書き、行は省かない（`plan-completion` skill）。

- 例 1（今の本文）: `### Related Documents` が無い → `check-pr-body.sh` は `error: no "### Related Documents" section; add it with a "- Plan: <path>" line and a "- Spec: <path>" line` を出して終了コード 1
- 例 2（直した本文、削除あり）: 本文の末尾が

  ```text
  ## Hook registrations in .claude/settings.json
  - `PreToolUse Edit|Write|NotebookEdit bash "${CLAUDE_PROJECT_DIR}/.claude/hooks/protect-shared-files.sh"`

  ### Related Documents

  - Plan: N/A
  - Spec: N/A
  ```

  → 出力 0 行、終了コード 0
- 例 3（直した本文、削除なし）: `## Deleted` の下が `- None` で、末尾が例 2 と同じ → 出力 0 行、終了コード 0
- 反例 A: 節を `## Copied` の前に置き、後ろの `## Copied` までを節にする → 確かめは通るが REQ-002 の「本文の末尾」に反する。選ばない
- 反例 B: `- ✅ Plan: N/A` → `a plan line with ✅ needs the plan path, not N/A` の error。sync の PR は計画を終えないので印を付けない
- 反例 C: 節の中に説明の文（例: `No plan for sync PRs.`）を書く → `not a plan or spec line` の error。説明が要れば節の外に書く（この要件では書かない）

## Acceptance Criteria

- AC-1（REQ-001・REQ-002・REQ-003）: 変更後の `sync.yml` の `pr-body.md` を書く塊が、既存の行を変えずに、本文の末尾へ空行・`### Related Documents`・空行・`- Plan: N/A`・`- Spec: N/A` を書く。`gh pr create` と `gh pr edit` はどちらも `--body-file pr-body.md` のまま。`git diff main -- .github/workflows/sync.yml` が本文の生成の塊への追加の行だけを示す
- AC-2（REQ-004）: `git diff --name-only main...HEAD` が、`.github/workflows/sync.yml` と、この build の文書（`docs/design/specs/sync-pr-related-documents/requirements.md`・`docs/design/plans/active/sync-pr-related-documents.md`）だけを示す
- AC-3（REQ-005）: REQ-005 の 2 つの本文のどちらでも、`check-pr-body.sh --body-file <本文>` が終了コード 0 で、標準出力も標準エラーも空。直す前の生成では終了コード 1 で、`error: no "### Related Documents" section` で始まる行が出る。使った tascon-backend の `check-pr-body.sh` の blob の ID と dev-workflow-shared のコミットの ID を記録する
- AC-4（REQ-006）: PR の先端で dev-workflow-shared の CI の `checks` が success
- AC-5（REQ-007、マージ後に判定）: マージのコミットでの `Sync shared files` の走りの tascon-backend の行列のジョブが success。`gh pr view 861 --repo P-manBrown/tascon-backend --json body` の本文の末尾が REQ-001 の節で、`Source commit:` がマージ後の `main` のコミット。#861 の最新の `Check Related Documents` の結論が success
- AC-6（REQ-008）: PR のタイトル・本文が REQ-008 のとおりで、`check-pr-body.sh` の決まり（✅ は Plan 行だけ、パスはリポジトリの根から）を満たす

## Out Of Scope

- 依頼の (2)（plan-completion の試しの `FAIL post-merge item without 根拠: exit / reason`。#861 の `checks`）。dws-c0d5w で扱う
- 配り先（tascon-backend など）の設定・ワークフロー・`check-pr-body.sh` の変更や、sync の PR を確かめの対象から外すこと
- sync の PR の本文全体を `.github/pull_request_template.md` の節（Summary・Changes など）に作り直すこと
- 本文の生成を別の台本に切り出すこと、`sync/tests/` に本文の試しを足すこと（確かめは REQ-005 の手での確かめで行う）
- `check-pr-body.sh` を dev-workflow-shared に移して配ること（`docs/decisions/shared-checks-distribution.md` の揃える作業）
- 開いている PR #25（`files/all/.github/pull_request_template.md` の Spec 行の形を変える）など、ほかの開いている PR の中身

## Open Questions

- OQ-1: 本文の生成に自動の試しを足すか。この要件は足さない（既定: 足さない。単発の数行の追加で、`sync.yml` の中の塊を走らせる手での確かめで足りる。Out Of Scope に置いた）。計画の review で足すべきと判断されたら、その時に範囲を決め直す
- OQ-2: tascon-frontend・devcontainer-features・dev-workflow-shared 自身には、今は `Check Related Documents` が無い。`N/A` の節はそれらの sync の PR にも入るが、どの確かめにも害はないと読んだ（`docs/decisions/shared-checks-distribution.md` により、この確かめは後でほかの配り先にも配られる予定）
- OQ-3: #861 の全部のチェックが通るのは、この直しと (2)（dws-c0d5w）の両方が `main` に入った後。この要件の判定（REQ-007）は `Check Related Documents` だけを見る
