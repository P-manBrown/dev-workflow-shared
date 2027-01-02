---
schema: gc.build.requirements.v1
workflow:
  id: dws-plf00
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
    - path: docs/design/specs/shared-files-json-formatting/design.md
      hash: sha256:cb409cc6aae49f6e4b8d933330e1b33728dc5810453daa6bd8c3dd595f72f8e1
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011]
    - path: beads/dws-mhrmv
      hash: bead:dws-mhrmv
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

# Requirements: 配る `.claude/shared-files.json` が配る先の整形の検査（tascon-frontend の biome）を通るように直す（shared-files-json-formatting）

- Workflow root: dws-plf00（superpowers-build）／入力の convoy: dws-tg1mh／依頼: dws-mhrmv（human→mayor のメール mc-wisp-ym46nv）
- 書いた bead: dws-02u8u（step `requirements.write-requirements-spec`、written-spec loop の iteration 1、attempt 1）。iteration 1 のレビュー（dws-hghwq）の required の 3 点を dws-we6ja が直し、dws-9sgq0（iteration 2、attempt 2）がその直しを残したまま設計と事実を確かめ直した
- 元の設計: 承認した設計（dws-4duiq が書き、dws-6whdh が autonomous で承認、2027-01-02）。設計は workflow root が記録した道 `docs/design/specs/shared-files-json-formatting/design.md` にある。front matter の `trace.upstream` は、その設計のファイルとその hash を記す
- 要求の番号: REQ-001〜REQ-011 は、設計の受け入れの基準 AC1〜AC7 と、設計 1〜5・制約・残る問いを分けて番号を振り直したもの。対応は「Acceptance Criteria」の表
- この要件の事実は 2027-01-02 に手元の `main`（`2fbf37a`）で確かめ直した: `files/all/.claude/shared-files.json` の `delete` は 12 件で、1 行に 1 つの object。`files/all/` の下の追跡中の JSON はこの 1 つだけ。`.github/workflows/ci.yml` の `checks` は `needs: [test, shellcheck, markdownlint]`。`sync/tests/run.sh` がある

## Problem Statement

tascon-frontend の同期の PR #981 の CI で、`biome`（`yarn biome ci --error-on-warnings .`）が、dev-workflow-shared が配った `.claude/shared-files.json` で落ちている（`File content differs from formatting output`）。原因は正本 `files/all/.claude/shared-files.json` の `delete` の書き方（1 行に 1 つの object）で、biome 2.4.6 はこれを書き直したがる。同期の台本は正本をバイトのまま写すので（設計の F1）、直すべき所は正本の並べ方。

依頼は、配る物が配る先の整形の検査を通るように dev-workflow-shared で直し、#981 を更新すること。配る先の設定では直さない。mayor の補足で、土台は main、main に入ると `.github/workflows/sync.yml` が #981 を更新する、開いているスタックが同じ問題をすでに直していないかを確かめる、と決まっている。確かめた結果、開いているスタック（#39〜#47）も同じ 1 行の形で項目を足しており、直していない（設計の F10）。

### 依頼の原文（dws-mhrmv）

> tascon-frontend の sync の PR #981 の CI の biome（yarn biome ci --error-on-warnings .）が、配った .claude/shared-files.json の書式で落ちている（File content differs from formatting output）。配るファイルが配り先のプロジェクトの整形の検査を通るように dev-workflow-shared で直し、#981 を更新する。プロジェクト側の設定では直さない。

### 制約

- C1: 直すのは dev-workflow-shared の正本。配る先（tascon-frontend ほか）の `biome.json`・`.editorconfig`・無視の設定は変えない（依頼）
- C2: 土台は main。main から切った 1 本のブランチ・1 本の PR（City の規則 1、mayor の補足）
- C3: 配る経路は 1 つのまま（`docs/decisions/shared-checks-distribution.md`）。`sync/sync.sh`・`sync.yml` に配る先ごとの整形を入れない
- C4: 根の `.claude/shared-files.json`（正本の写し）はこのリポジトリでは直さない。同期の PR で受け取る（`files/all/.claude/rules/shared/shared-files.md`）
- C5: CI に足す確かめのジョブは `checks` の `needs` に入れ、外から取る物は版と sha256 で固定する（`.claude/rules/shared-files-source.md`、既存の `shellcheck` のジョブ）
- C6: 確かめの判定は tascon-frontend の設定（biome 2.4.6、`formatter.useEditorconfig: true`、`.editorconfig` の `indent_style = space`・`indent_size = 2`、行幅は既定の 80）と同じにする（設計の F4・F7）

### 仮定（文脈で決まり、人に問わなかった点）

- A1: 設定ファイル無しで `biome format --indent-style=space --indent-width=2` を当てた判定は、tascon-frontend の設定での判定と同じ（設計の F7 で、今の manifest と推す形の両方で確かめた）。ほかの JSON を配るようになって判定がずれたら、このジョブか配る先の CI の失敗で分かる
- A2: biome の単体の版（GitHub release の `biome-linux-x64`）は、npm の `@biomejs/biome@2.4.6` と同じ整形をする（同じ release）
- A3: #981 は merge の前に閉じられない。閉じられても次の同期が新しい同期の PR を開くので、REQ-011 はその PR で見る

## W6H

| 問い | 答え |
|------|------|
| Who（誰が使うか） | 正本の manifest を直す dev-workflow-shared の保守者と agent。CI |
| Whom（誰のためか） | 同期の PR を受け取る配る先（まず tascon-frontend）と、その PR をレビュー・merge する人 |
| What（何を変えるか） | 正本 `files/all/.claude/shared-files.json` の `delete` の並べ方（中身は変えない）。`.github/workflows/ci.yml` に `files/all/` の下の JSON を biome 2.4.6 で確かめる `biome` のジョブを足し、`checks` の `needs` に入れる |
| When（いつ効くか） | PR の CI では、この PR から。配る先では、main に merge された後の `sync.yml` の同期から |
| Where（どこを変えるか） | `files/all/.claude/shared-files.json`、`.github/workflows/ci.yml`。ほかに PR に入るのは、workflow root が記録したこの flow の文書（requirements・design・plan の道）だけ |
| Why（なぜ） | 配る先の整形の検査で同期の PR が落ち、merge できないため。また同じ崩れ（1 行の形の項目を足すこと。開いているスタックがしている）を、このリポジトリの CI で merge の前に止めるため |
| How（どう作るか） | 直し方 A（正本の並べ方を直す）と確かめ T1（CI に biome のジョブ）。同期の台本で書き直す方式（B）は jq の展開が biome で落ちるので採らず、配る先ごとに整形の道具を走らせる方式（C）は過剰なので採らない |

## User Stories

- US-1: tascon-frontend の保守者として、同期の PR の `biome` が、配る先の設定を変えずに通ってほしい。同期の PR を merge できるようにするため（REQ-001・REQ-002・REQ-003・REQ-004・REQ-011）
- US-2: dev-workflow-shared の保守者として、正本の manifest に配る先の biome が手を加える並べ方の項目を足したら、このリポジトリの PR の CI で落ちてほしい。配る先で初めて気づくことを無くすため（REQ-005・REQ-006）
- US-3: manifest に `delete` の項目を足す人として、桁を数えずにいつも同じ形で書きたい。どの項目も展開した形なら、80 桁に入るかどうかで形を変えなくてよい（REQ-002）
- US-4: PR をレビューする人として、manifest の中身が変わっていないこと、変わったファイルが決めたものだけであることを確かめたい（REQ-001・REQ-008）

## Technical Stories

- TS-1: 実装者として、確かめに使う biome の版を配る先の lockfile の版（2.4.6）に合わせ、CI では公開の単体の版を sha256 で確かめて取りたい。配る先と同じ判定を、外の物を固定して得るため（REQ-005）
- TS-2: 実装者として、確かめる対象を `git ls-files` で並べた `files/all/` の下の JSON に限りたい。配る物だけを確かめ、根の写しはこの PR の CI で落とさないため（REQ-005・REQ-008）
- TS-3: 実装者として、`git ls-files` の出力を一度一時のファイルに書いてから `xargs` に渡したい。`git ls-files` が失敗したときに step が落ちるようにするため（既存のジョブと同じ注記）（REQ-005）
- TS-4: 実装者として、書き直しの前と後で `jq -S .` の出力が同じであることを確かめたい。`sync/sync.sh`・`sync/check-target-names.sh`・試しは manifest を jq で読むか `git grep` で名前を探すだけで、行の並びに頼らない（設計の F8）。中身が同じなら同期の振る舞いは変わらない（REQ-001・REQ-007）

### 採る設計（承認した設計の「設計」1〜5 の要約）

1. manifest の並べ方（`files/all/.claude/shared-files.json`）:
   - 中身は変えない。`copy` と `delete` の項目の順も変えない
   - `copy` は今のまま（配列を展開し、1 行に 1 つの文字列）
   - `delete` の各 object を展開する（`{` の後で改行し、鍵ごとに 1 行、字下げは空白 2 つずつ。鍵の順は今のまま）。`repos` の配列は 1 行（例: `"repos": ["tascon-backend", "tascon-frontend"]`）
   - 終わりに改行 1 つ、改行は LF
   - 例（`delete` の 1 件目と、`replaced_by` を持つ最初の項目の 5 件目）:

     ```json
       "delete": [
         {
           "path": ".claude/skills/execution-plan",
           "repos": ["tascon-frontend"]
         },
         ...
         {
           "path": ".claude/rules/architecture-md-maintenance.md",
           "replaced_by": ".claude/rules/shared/architecture-md-maintenance.md"
         },
     ```

2. CI の `biome` のジョブ（`.github/workflows/ci.yml`）:
   - `shellcheck` のジョブと同じ形: `runs-on: ubuntu-latest`、`timeout-minutes: 5`、checkout は同じ固定の commit ID と `persist-credentials: false`
   - env に `BIOME_VERSION: 2.4.6` と `BIOME_SHA256: 6bc192f1f0b3495443472d95bd4dbfc9372c17f7ac51256d635192ca525da59d`
   - `https://github.com/biomejs/biome/releases/download/%40biomejs/biome%40${BIOME_VERSION}/biome-linux-x64` を `$RUNNER_TEMP` に取り、`sha256sum --check --strict` で確かめ、実行の権限を付ける
   - `git ls-files -z -- ':(glob)files/all/**/*.json'` を一時のファイルに書き、`xargs -0 --no-run-if-empty` で `biome format --indent-style=space --indent-width=2` に渡す。行幅は既定の 80
   - `checks` の `needs` に `biome` を足す（`needs: [test, shellcheck, markdownlint, biome]`）
3. ブランチ・コミット・PR: main から切った 1 本のブランチ・1 本の PR。ブランチ名・タイトル・コミットの分け方・type の最終の決定は計画と `git-spice-workflow` skill による。見込みは、確かめを足すコミット（type `ci`）を先に、manifest を書き直すコミット（type `fix`）を後に置き、PR のタイトルの type は `fix`（配る先の CI の失敗を直すため）
4. 確かめ: 下の「確かめ方」。落ちる確かめを先に見る
5. merge の後: `sync.yml` が tascon-frontend の `sync/dev-workflow-shared` を作り直して #981 を更新する。その後の #981 の `biome` を見る。merge は人がするので、計画の `Verification` の中に「マージ後に判定」と明記した項目として置く。このリポジトリ自身への同期の PR で、根の `.claude/shared-files.json` も同じ並べ方になる

## Behavior Requirements

| ID | 要求 |
|----|------|
| REQ-001 | `files/all/.claude/shared-files.json` の中身を変えない: 書き直しの前（`main` の版）と後で `jq -S .` の出力が同じ。`copy` と `delete` の項目の順と、各 object の鍵の順も変えない。`copy` の行は変えない |
| REQ-002 | `files/all/.claude/shared-files.json` の `delete` の各 object を、「採る設計 1」の形に展開する: `{` と `}` をそれぞれ 1 行に置き、鍵ごとに 1 行、字下げは空白 2 つずつ。`repos` の配列は 1 行に書く。ファイルの終わりに改行が 1 つ、改行は LF |
| REQ-003 | biome 2.4.6 の `biome format --indent-style=space --indent-width=2 files/all/.claude/shared-files.json`（設定ファイル無し、行幅は既定の 80）が、書き直した後の manifest に exit 0。書き直す前の manifest（`main` の版）には exit 1 で、`delete` の行の差を出す |
| REQ-004 | tascon-frontend と同じ整形の設定（`.editorconfig` の `[*]` に `indent_style = space`・`indent_size = 2`・`end_of_line = lf`・`insert_final_newline = true`、`biome.json` に `formatter.useEditorconfig: true`、`lineWidth` は書かない）を置いた一時のディレクトリで、書き直した後の manifest に biome 2.4.6 の `biome ci --error-on-warnings` が exit 0 |
| REQ-005 | `.github/workflows/ci.yml` に `biome` のジョブがあり、「採る設計 2」のとおり: 版（`BIOME_VERSION: 2.4.6`）と sha256（`BIOME_SHA256`）を env に固定して GitHub release の `biome-linux-x64` を取り、`sha256sum --check --strict` で確かめ、`git ls-files` で並べた `files/all/` の下の JSON（一時のファイルを経て `xargs -0 --no-run-if-empty`）に `biome format --indent-style=space --indent-width=2` を当てる。`checks` の `needs` に `biome` が入っている。ほかのジョブは変えない |
| REQ-006 | PR の CI で `biome` のジョブと `checks` が通る（ほかのジョブも通る） |
| REQ-007 | `bash sync/tests/run.sh` が全件通る |
| REQ-008 | PR で変わるファイルは、`files/all/.claude/shared-files.json`、`.github/workflows/ci.yml`、workflow root が記録したこの flow の文書（`gc.build.requirements_path`・`gc.build.design_path`・`gc.build.plan_path` の道）だけ。根の `.claude/shared-files.json`、`sync/` の下、配る先のファイルは変えない。`biome.json` をこのリポジトリに置かず、lefthook と `.claude/rules/shared-files-source.md` も変えない |
| REQ-009 | ブランチは main から切り、PR は 1 本。ほかの作業のブランチ（開いているスタック #20〜#25・#38〜#52）の上に積まない。コミットは目的ごとに分け（見込みは確かめのジョブの `ci` を先に、manifest の書き直しの `fix` を後に）、コミットメッセージと PR のタイトル・本文は `git-spice-workflow` skill と COMMIT_CONVENTION に従う |
| REQ-010 | この PR の外の仕事 2 つを、City の規則 2 に従い、mayor に plain mail の提案として 1 通ずつ送る（PR には入れない）: (1) R1: 開いているスタック #39〜#47 が足した 1 行の形の `delete` の項目は、この PR が先に main に入ると載せ直しで「採る設計 1」の形に直す必要がある（dev-workflow-shared の仕事。`tech-debt-tracker` skill で記録）。(2) R2: `sync/sync.sh` が配る先の `.claude/settings.json` を `jq --indent 2` で書き直すので、80 桁に入る文字列の配列があると tascon-frontend の biome で落ちうる（dev-workflow-shared の技術的負債。`tech-debt-tracker` skill で記録） |
| REQ-011 | merge の後（計画の `Verification` の「マージ後に判定」の項目）: `sync.yml` の同期で更新された tascon-frontend #981（閉じられていれば次の同期の PR。仮定 A3）の CI で `biome` が通る |

## Example Mapping

### 規則 1: 中身は変えず、並べ方だけ変える（REQ-001）

- 例 1-1: `diff <(git show main:files/all/.claude/shared-files.json | jq -S .) <(jq -S . files/all/.claude/shared-files.json)` → 差が無い
- 例 1-2: `git diff main -- files/all/.claude/shared-files.json` → 差は `delete` の行だけで、`copy` の行に差は無い
- 例 1-3: 書き直しの途中で項目の順を入れ替えた、または `repos` の名前の順を変えた → 例 1-1 は通りうるが、REQ-001 の「順を変えない」を満たさない。`git diff` で見て直す

### 規則 2: `delete` の object はいつも展開し、`repos` だけ 1 行（REQ-002・REQ-003）

- 例 2-1: `{"path": ".claude/skills/execution-plan", "repos": ["tascon-frontend"]}`（今の形。80 桁に入る） → 4 行に展開した形に直す（`{`、`"path": …,`、`"repos": ["tascon-frontend"]`、`}`）
- 例 2-2: `replaced_by` を持つ項目（1 行では 80 桁を超える） → 同じく 4 行に展開した形
- 例 2-3: `repos` の配列を `jq --indent 2` のように 1 行に 1 つの文字列へ展開する → biome 2.4.6 が 1 行にまとめよと言い、REQ-003 の確かめで exit 1（設計の F6 の 2 行目）
- 例 2-4: 書き直した後、後で誰かが `{"path": "…", "repos": ["…"]}` の 1 行の形で項目を足す → CI の `biome` のジョブが落ち、その出力の差か、手元の同じ命令に `--write` を付けて直せる

### 規則 3: 確かめは配る先と同じ判定で、直す前は落ちる（REQ-003・REQ-004）

- 例 3-1: 直す前に `npm exec @biomejs/biome@2.4.6 -- format --indent-style=space --indent-width=2 files/all/.claude/shared-files.json` → exit 1、`delete` の行の差が出る
- 例 3-2: 書き直した後に同じ命令 → exit 0
- 例 3-3: 一時のディレクトリに REQ-004 の `.editorconfig` と `biome.json` と書き直した manifest（`.claude/shared-files.json`）を置き、`npm exec @biomejs/biome@2.4.6 -- ci --error-on-warnings .` → exit 0

### 規則 4: CI のジョブは外の物を固定し、`checks` を通す（REQ-005・REQ-006）

- 例 4-1: `ci.yml` の `biome` のジョブ → env に `BIOME_VERSION: 2.4.6` と `BIOME_SHA256: 6bc192f1…da59d` があり、取った物を `sha256sum --check --strict` で確かめている
- 例 4-2: `ci.yml` の `checks` → `needs` に `biome` がある
- 例 4-3: PR の CI → `biome` と `checks` が success
- 例 4-4: `files/all/` の下に JSON が 1 つも無くなった場合 → `xargs --no-run-if-empty` で biome を呼ばず、ジョブは通る（今は 1 つある）
- 例 4-5: sha256 が合わない物が取れた → `sha256sum --check --strict` で step が落ちる

### 規則 5: 変わるのは決めたファイルだけ、PR は main から 1 本（REQ-007・REQ-008・REQ-009）

- 例 5-1: `git diff --name-only main...HEAD` → `files/all/.claude/shared-files.json`、`.github/workflows/ci.yml`、この flow の文書の道だけ。根の `.claude/shared-files.json` は出ない
- 例 5-2: `git merge-base HEAD main` → main の先端。`git log --oneline main..HEAD` → この作業のコミットだけ
- 例 5-3: `bash sync/tests/run.sh` → 全件通る

### 規則 6: PR の外の仕事は mayor に渡す（REQ-010）

- 例 6-1: R1 と R2 → mayor に plain mail（件名に `[wake]` を付けない）を 1 通ずつ。何か・どの rig か（dev-workflow-shared）・`tech-debt-tracker` skill で記録することを書く。PR の差には含めない

### 問い

無し（下の Open Questions）。

## Acceptance Criteria

| AC | 基準 | 要求 |
|----|------|------|
| AC1 | `files/all/.claude/shared-files.json` の中身が書き直しの前と同じ（`jq -S .` で比べる）で、項目と鍵の順も同じ。`delete` の各 object が「採る設計 1」の形（設計の AC1） | REQ-001・REQ-002 |
| AC2 | 書き直した後の manifest に、biome 2.4.6 の `biome format --indent-style=space --indent-width=2` が exit 0。書き直す前の manifest には exit 1（設計の AC2） | REQ-003 |
| AC3 | tascon-frontend と同じ整形の設定で、書き直した後の manifest に `biome ci --error-on-warnings` が exit 0（設計の AC3） | REQ-004 |
| AC4 | `ci.yml` に `biome` のジョブがあり、版と sha256 を固定して biome を取り、`files/all/` の下の JSON に当て、`checks` の `needs` に入っている。PR の CI で `biome` と `checks` が通る（設計の AC4） | REQ-005・REQ-006 |
| AC5 | `bash sync/tests/run.sh` が全件通る（設計の AC5） | REQ-007 |
| AC6 | PR は main から切った 1 本で、変えるファイルは REQ-008 のものだけ。配る先の設定と根の `.claude/shared-files.json` は変えていない。コミットと PR は `git-spice-workflow` skill に従う（設計の AC6） | REQ-008・REQ-009 |
| AC7 | R1・R2 の提案が mayor に plain mail で 1 通ずつ送られている | REQ-010 |
| AC8（merge の後） | 同期の後の tascon-frontend #981（または次の同期の PR）で `biome` が通る（設計の AC7） | REQ-011 |

計画の `Verification` は、この AC1〜AC7 を元に書き、AC8 は `Verification` の中に「マージ後に判定」と明記した項目として置く（計画の lane が書く）。

### 確かめ方（testing expectations）

実装の lane の中で、落ちる確かめを先に行う:

1. 直す前: 例 3-1 の命令が exit 1 で `delete` の行の差を出すことを見る（確かめが落ちることを示す。CI のジョブと同じ引数）
2. 確かめのジョブを足す: 例 4-1・4-2 のとおり `ci.yml` を見る。YAML として読めること（`ci.yml` の構文）を確かめる
3. 書き直した後: 例 3-2 が exit 0
4. 例 1-1 の `jq -S .` の比較で差が無く、例 1-2 の `git diff` で差が `delete` の行だけ
5. 例 3-3（配る先と同じ設定での `biome ci --error-on-warnings`）が exit 0
6. 例 5-3 の `bash sync/tests/run.sh` が全件通る
7. 例 5-1・5-2 の `git diff`・`git merge-base`・`git log` を見る
8. PR に入れる Markdown に、repo の `.markdownlint-cli2.jsonc` で markdownlint をかけて問題が無い
9. PR を作った後、CI の `biome` と `checks` を見る（publish の段）

merge の後（人が merge した後）:

- `sync.yml` の同期の後、tascon-frontend #981 の CI の `biome` を見る（AC8）

### Coverage

| ID | Status | 満たす所 |
|----|--------|----------|
| REQ-001 | covered | 採る設計 1、AC1 |
| REQ-002 | covered | 採る設計 1、AC1 |
| REQ-003 | covered | 採る設計 4、AC2 |
| REQ-004 | covered | 制約 C6、AC3 |
| REQ-005 | covered | 採る設計 2・制約 C5、AC4 |
| REQ-006 | covered | 採る設計 2、AC4 |
| REQ-007 | covered | Technical Stories TS-4、AC5 |
| REQ-008 | covered | 制約 C1・C3・C4、AC6 |
| REQ-009 | covered | 採る設計 3・制約 C2、AC6 |
| REQ-010 | covered | 設計の残る問い R1・R2、AC7 |
| REQ-011 | covered | 採る設計 5・仮定 A3、AC8 |

## Out Of Scope

- 配る先の設定（`biome.json` の `ignore`、`.editorconfig` など）を変えること（依頼）
- #981 を手で直すこと・#981 のブランチ（`sync/dev-workflow-shared`）に push すること（merge の後に `sync.yml` が更新する）
- 根の `.claude/shared-files.json` をこの PR で直すこと（同期の PR で受け取る）
- `sync/sync.sh` が書く配る先の `.claude/settings.json` の並べ方を変えること（今の #981 では通っている。R2 として mayor に提案する）
- 開いているスタック（#39〜#47）の manifest をこの PR で書き直すこと（R1 として mayor に提案する）
- manifest の中身（`copy`・`delete` の項目）を変えること
- `biome.json` をこのリポジトリに置くこと、lefthook に整形を足すこと、`.claude/rules/shared-files-source.md` に手順を書き足すこと（CI のジョブの出力が差と直し方を示すので足りる）
- `files/all/` の JSON 以外（Markdown・台本）の整形（配る先の検査で落ちていない）
- 同期の台本で manifest を書き直す方式（B）と、配る先ごとに整形の道具を走らせる方式（C）

## Open Questions

無し。承認した設計も「人に聞く問いは無い」で、承認の lane も autonomous の基準を満たすと判定している。通る並べ方は 2 つあるが（biome が書き直した形と、すべて展開した形）、どちらでも配る先の結果は同じで、すべて展開した形を選ぶ理由（項目を足す人が桁を数えなくてよい）はこのリポジトリの中で閉じる（REQ-002）。

### 危うい点（問いではないが、実装と確かめで気にかけること）

- R1: 開いているスタック #39〜#47 は 1 行の形の `delete` を 2 件足している。この PR が先に main に入ると、スタックを載せ直すときに manifest がぶつかり、足した 2 件も「採る設計 1」の形に直さないと `biome` のジョブが落ちる。また別の build（plan-completion-tests-in-targets）も main の上で `copy` の最後に 1 行足すので、後に入る方の PR は manifest を載せ直す。足すのは `copy` の文字列の行なので、この並べ方と食い違わない
- R2: 配る先の `.claude/settings.json` を `jq --indent 2` で書き直すので、80 桁に入る文字列の配列があると tascon-frontend の biome で落ちうる（今の #981 では通っている）
- R3: tascon-frontend が biome を上げて JSON の整形が変わると、このジョブ（2.4.6）と判定がずれうる。その時はジョブの版と sha256 を上げる
