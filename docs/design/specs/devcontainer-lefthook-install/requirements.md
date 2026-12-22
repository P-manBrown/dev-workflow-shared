---
schema: gc.build.requirements.v1
workflow:
  id: dws-5621j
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
    - path: docs/design/specs/devcontainer-lefthook-install/brainstorming/design.md
      hash: sha256:ddabdc90e18f723f2efa95c9d618611e79e1e096d66d95d1dcf281318d4e1e88
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: beads/dws-36fd
      hash: bead:dws-36fd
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
# 要件: dws 自身の Dev Container に lefthook の hook を入れる（仕事 2 の (4)）

- 依頼: dws-36fd（人の依頼 mc-wisp-jpc7 の「仕事 2」の (4) だけ）。build root dws-5621j
- 段: requirements.write-requirements-spec（bead dws-fo42x）、written-spec loop の iteration 2、attempt 2。前の版は iteration 1（dws-vt4nl が書き、dws-8f0el がレビュー `brainstorming/spec-review-iteration-1.md` の RI-1 を当てた物）。その直しは残し、承認の要約 `brainstorming/spec-approval-iteration-1.md` の「見直すこと」に従って、確かめの場所の書き方をそろえた
- 元の設計: `docs/design/specs/devcontainer-lefthook-install/brainstorming/design.md`（方式 T1・H1・B1。autonomous で承認済み。承認の要約は同じディレクトリの `design-approval.md`、gate dws-52gvh）
- 見た物の版: 土台 `origin/build/devcontainer-git-spice-merge`（PR #28）、main の先端 e56673d
- 仕様の写しの置き場: `docs/superpowers/specs/` に写しを置かない。このリポジトリの仕様の置き場は `docs/design/specs/<slug>/`（PR #33）で、この成果物がその置き場にある。この成果物が要件の正
- 用語: 「dws」は dev-workflow-shared、「写し」は同期（`sync/sync.sh`）が `files/all/` から書いたファイル、「土台」はこの PR の base の `build/devcontainer-git-spice-merge`（PR #28）、「設計 1〜6」「T1」「H1」「B1」「A1〜A4」「R1〜R3」は元の設計の節・方式・仮定・危うい点
- 用語（確かめの場所）: 「rig の clone」は City が持つ dev-workflow-shared の clone で、`git worktree add` で作った作業木はすべてその共有の `.git`（`.git/hooks` を含む）を使う。「独立した一時の clone」は `git clone` で新しく作り、自分の `.git` を持つ一時の clone（rig の clone の道から clone してもよい）。この要件で `npm ci`・`npx lefthook …`・hook の発火・R1 を確かめる場所は、いつも独立した一時の clone か、その clone から `git worktree add` で作った作業木（TS-5）

## Problem Statement

dws 自身の Dev Container の `.devcontainer/postCreateCommand.sh` は、git-spice の設定（`Setting up Git...`）と gh の案内（`Setting up GitHub CLI...`）だけを行い、依存の install も `lefthook install` もしない。そのため、PR #31 で main に入った同期の写し `.lefthook/pre-commit/*.sh`（リンク・計画の完了・文書の確かめ）は、Claude Code の hook（`check-docs-hook.sh`）からしか走らず、Git のコミット・push の時には走らない。配る先（tascon-backend・tascon-frontend）は自分の `lefthook.yml` を持ち、postCreate の最後で `lefthook install` を走らせている。

求める結果は次のとおり。

- dws の Dev Container を作ると、lefthook がパッケージの管理ファイルで固定された版で入り、Git の hook が入る
- pre-commit で `check-plan-completion.sh`（`docs/design/` に触れるコミットだけ）と `check-links.sh`、pre-push で `check-docs.sh`（文書に触れる push だけ）が、台本の元の tascon-backend と同じ置き方で走る
- 足す物はこの依頼に結びつく物だけで、写し・配る物・CI・ほかの PR は変えない

## W6H

- Who（誰が）: 実装は Gas City の実装の段（superpowers.implementer）。レビューとマージは人。コンテナの build と postCreate の実際の走りの確かめは人（docker はこの環境に無い）
- What（何を）: 根に `package.json`・`package-lock.json`・`lefthook.yml` を足し、`.gitignore` に `/node_modules/` を足し、`.devcontainer/postCreateCommand.sh` の最後に `Setting up Lefthook...` の節を足す
- When（いつ）: この build（dws-5621j）の計画・実装の段。設計 5 の確かめ（ブランチが `origin/main` を含むか）は実装の時点で行う
- Where（どこで）: 根の `package.json`・`package-lock.json`・`lefthook.yml`・`.gitignore`、`.devcontainer/postCreateCommand.sh`。計画は `docs/design/plans/active/devcontainer-lefthook-install.md`
- Why（なぜ）: 同期の写しの hook の台本を、配る先と同じく Git の hook として走らせ、壊れたリンクや未完了の計画の削除をコミットの前に止めるため。前の build（dws-s75）が (4) を見送った理由（入れる hook の定義が dws に無い）は PR #31 で解けた
- How（どうやって）: npm の devDependency `@evilmartians/lefthook`（T1）、tascon-backend と同じ job（H1）、postCreate の明示の `npm ci`・`npx lefthook install`。土台の積み直しはこの build で行わず mayor に返す（B1）
- How much（どれだけ）: PR は 1 本（土台 PR #28 の上に積む）。足す・変える物は 5 ファイルだけ

## User Stories

- US-1: dws で作業する人として、新しく作った Dev Container で、何もせずに Git の hook が入っていてほしい。手で `lefthook install` を走らせずに済むように
- US-2: dws の文書を書く人として、壊れたリンクや `completed/` に移さずに消した計画を、コミットの前に止めてほしい。CI やレビューで後から見つけずに済むように
- US-3: dws の文書に触れないコミットをする人として、文書の確かめが走らず（skip され）、コミットが遅くならないでほしい
- US-4: 配る先と dws の両方を保つ人として、dws の hook の置き方が台本の元（tascon-backend）と同じであってほしい。台本の振る舞いをリポジトリごとに読み分けずに済むように

## Technical Stories

- TS-1: lefthook の道具は、根の `package.json` の devDependency `@evilmartians/lefthook` だけで入れる。版の範囲は実装の時点で `npm install --save-dev --ignore-scripts @evilmartians/lefthook` が書く `^<その版>`（2026-12-22 の時点で `^2.3.3`）。`package-lock.json` は同じ操作で像の npm（node 22）が作った物を手を加えずにコミットする（`--ignore-scripts` は lockfile の中身を変えない）
- TS-2: `lefthook.yml` の job は、写しの台本を `bash .lefthook/pre-commit/<台本>.sh` で呼ぶだけにし、台本の中身・置き場は変えない。どの台本もファイルを直さないので `stage_fixed` を使わない
- TS-3: postCreateCommand.sh の節は `npm ci` と `npx lefthook install` の明示の 2 行で hook を入れる。`@evilmartians/lefthook` の `postinstall` が hook を入れることには頼らない。`set -eu` のままにし、どちらかが落ちれば postCreate も落ちる
- TS-4: hook の台本が使う道具（bash・git・jq・GNU の grep・date）は像と common-utils の Feature が入れる物で、足す道具は lefthook だけ
- TS-5: `@evilmartians/lefthook` の `postinstall` は、環境変数 `CI` が無いと `lefthook install` を走らせる（`lefthook.yml` が無ければ既定の物を作る）。`git worktree add` で作った作業木の hook の置き場は元の clone の共有の `.git/hooks` なので、City の rig の clone とその作業木で npm を走らせると、rig の clone のすべての作業木に hook が入る。そのため、rig の clone とその作業木で npm を走らせる時は必ず `--ignore-scripts` を付け、`npm ci`・`npx lefthook install`・hook の発火・R1 の確かめは独立した一時の `git clone`（自分の `.git` を持つ物）とその clone の worktree でだけ行う。postCreate（コンテナの中）では postinstall も走ってよい。この要件は設計 5・6 の「一時の作業木」「このブランチで直接」を、確かめの場所として「独立した一時の clone」に絞る。確かめる中身と設計の到達点（設計 4 の「City の clone に hook は入らない」を含む）は変えない

## Behavior Requirements

各要件の詳しい中身は元の設計の 1〜6 にある。ここに無い変更は入れない。

- REQ-001（道具、設計 1）: 根に `package.json` を足す。中身は `"private": true` と `devDependencies` の `@evilmartians/lefthook` だけにし、`name`・`version`・`scripts`・ほかの依存を持たない。TS-1 のとおり版と `package-lock.json` を決める
- REQ-002（作業木、設計 1）: `.gitignore` に `/node_modules/` の 1 行を足す。既存の行は変えない
- REQ-003（hook の定義、設計 2）: 根に `lefthook.yml` を足し、中身を次のとおりにする。job の順・glob・`fail_text` も変えない

  ```yaml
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
  ```

- REQ-004（postCreate、設計 3）: `.devcontainer/postCreateCommand.sh` の最後（`Setting up GitHub CLI...` の節の後）に、次の 3 行の節を足す。既存の 2 節・注記・`set -eu` は変えない

  ```bash
  echo 'Setting up Lefthook...'
  npm ci
  npx lefthook install
  ```

- REQ-005（hook の振る舞い、設計 6）: `.lefthook/pre-commit/*.sh` がある独立した一時の `git clone`（自分の `.git` を持つ物）（REQ-007 のとおり、ブランチが `origin/main` を含まなければ `origin/main` から作ってこの変更を当てた物、含めばこのブランチから作った物。この変更の当て方は問わず、当てた後の 5 ファイルがこの PR の物と同じであること。rig の clone の `git worktree add` では行わない。TS-5）で `npm ci`・`npx lefthook install` の後、次の「規則: hook の発火」の表のとおりに止める・skip する・通す
- REQ-006（変えない物、設計の「やらないこと」）: 写し（`.lefthook/`・`.claude/` の共通ファイル）、`files/all/`、同期の manifest、CI のワークフロー（`.github/workflows/`）を変えない。CI の確かめ（ShellCheck・markdownlint・同期の試し）・配る先だけの hook（protect-branch・check-git-clean など）・台本の試しの job を `lefthook.yml` に足さない。lefthook を Feature で入れない。`--skip-post-create` で作ったコンテナに hook を入れる仕組みを足さない。実装の作業で、City の rig の clone（その作業木を含む）に hook や既定の `lefthook.yml` を入れない（TS-5）
- REQ-007（土台、設計 5）: 実装の時点で、この PR のブランチが `origin/main` を含むかを確かめる
  - 含まない間: PR #26・#28 のブランチを書き換えない（積み直さない、置き場を移さない）。実装か PR の lane が、mayor に日本語で 1 通のメール（City の決まり 2 の「足りない物がある」依頼）を送る。中身は、何が足りないか（PR #26・#28 のスタックが main の上に積み直されていないこと。#28 の `.claude/plans`・`.claude/specs` を `docs/design/` に移す作業も要りうること）、どの rig か（dev-workflow-shared）、なぜ要るか（この PR の `lefthook.yml` が指す台本がこのブランチに無く、積み直されるまでこのブランチで入れた hook は台本を見つけられずに落ちる）、どこまで要るか（マージは要らず、積み直されて push されていること。その後この PR も積み直す）、この PR はそれを待たずに `origin/main` から作った独立した一時の clone での確かめで終えること。PR 本文の Notes にも同じことを書く
  - 既に含む時: メールは送らず、このブランチから作った独立した一時の clone で REQ-005 を確かめる
- REQ-008（PR の記録、設計 4・6）: PR の Testing に、(a) 行った確かめ（REQ-001〜REQ-005 の結果と、どの clone で行ったか）、(b) R1 の結果（REQ-005 の独立した一時の clone に hook を入れ、その clone の `node_modules/` の無い別の worktree でコミットした時の出力と終了コード）、(c) 人に頼むコンテナの確かめ（新しく作ったコンテナで `Setting up Lefthook...` が出て、`.git/hooks/pre-commit` が lefthook の物になり、壊れたリンクのコミットが止まる）を分けて書く。R1 で落とす振る舞いだった時は、その worktree では `npm ci` が要ることを Notes に書く（設計は変えない）

## Example Mapping

### 規則: 道具の入れ方（REQ-001・REQ-002・REQ-004）

1 行目はコンテナの中の振る舞いで、人が確かめる（REQ-008 の (c)）。2・3 行目は実装の段が REQ-005 の独立した一時の clone で確かめる。4・5 行目は設計の扱い（R3・設計 4）を写した物で、実装の段に確かめを求めない。

| 例 | 結果 |
|----|----|
| 新しく作った Dev Container の postCreate | `Setting up Lefthook...` が出て、`npm ci` が `node_modules/` を作り、`npx lefthook install` が `.git/hooks/pre-commit` と `.git/hooks/pre-push` を書く |
| `npm ci` の後の `git status` | `node_modules/` が出ない |
| `npx lefthook install` の後の `git status` | 既定の `lefthook.yml` が作られず、新しいファイルが出ない（根に `lefthook.yml` が既にある） |
| postCreate で npm の registry に繋がらない | `npm ci` が落ち、`set -eu` で postCreate も落ちる（R3。配る先と同じ） |
| City のコンテナ（`--skip-post-create` で作る） | この節は走らず、hook は入らない（設計 4。足す物は無い） |

### 規則: hook の発火（REQ-003・REQ-005）

| 例 | 結果 |
|----|----|
| `docs/design/` の Markdown に存在しない道へのリンクを足してコミット | pre-commit の `check-links.sh` が報告し、`Read the report above.` でコミットを止める |
| `docs/design/plans/active/` の計画を `completed/` に移さずに消してコミット | pre-commit の `check-plan-completion.sh` がコミットを止める |
| `docs/design/` に触れないコミット | `check-plan-completion.sh` は skip と出る |
| 正しいリンクだけを足したコミット | 通る |
| `npx lefthook run pre-push --file <docs の Markdown>` | `check-docs.sh` が走る |
| `docs/` の外のファイルだけの push | `check-docs.sh` は skip と出る |
| 独立した一時の clone に hook を入れ、その clone の `node_modules/` の無い別の worktree でコミット | 実装で出力と終了コードを記録し、PR の Testing に書く（R1・REQ-008） |

### 規則: 土台に `.lefthook/` が無いこと（REQ-007）

| 例 | 行うこと |
|----|----|
| 実装の時点で、ブランチが `origin/main` を含まない | #26・#28 を書き換えず、mayor に 1 通のメールを送り、PR の Notes に書く。確かめは `origin/main` から作った独立した一時の `git clone` にこの変更を当てて行う（rig の clone の `git worktree add` は使わない） |
| 実装の時点で、ブランチが既に `origin/main` を含む | メールを送らず、このブランチから作った独立した一時の `git clone` で確かめる |
| rig の clone の作業木（この PR のブランチ）で `package-lock.json` を作る | `npm install --save-dev --ignore-scripts @evilmartians/lefthook` で作り、hook は入らない（TS-5） |
| 写しの台本に直したい所を見つけた | 写しを直さず、`files/all/` を変える別の作業として mayor に返す（City の決まり 2） |

## Acceptance Criteria

| ID | 受け入れの条件 | Status |
|----|----|----|
| REQ-001 | 根に `package.json`（`private: true`、devDependencies は `@evilmartians/lefthook` だけ、`name`・`version`・`scripts` が無い）と、それに合う `package-lock.json` がある。REQ-005 の独立した一時の clone で `npm ci` が通る | covered |
| REQ-002 | `.gitignore` に `/node_modules/` があり、既存の行が変わっていない。REQ-005 の独立した一時の clone で `npm ci` の後に `node_modules/` が `git status` に出ない | covered |
| REQ-003 | 根の `lefthook.yml` が REQ-003 の中身と一致し、REQ-005 の独立した一時の clone で `npx lefthook validate` が通り、`npx lefthook install` の後に `git status` に新しいファイルが出ない | covered |
| REQ-004 | `.devcontainer/postCreateCommand.sh` の最後に `Setting up Lefthook...` の節（`npm ci`・`npx lefthook install`）があり、ほかの節・注記・`set -eu` が変わっていない。`bash -n` と ShellCheck（CI と同じ v0.11.0、無ければ手元の版を書く）が通る。この節の 3 行を REQ-005 の独立した一時の clone で走らせると、その clone の `.git/hooks/pre-commit` と `.git/hooks/pre-push` が lefthook の物になる | covered |
| REQ-005 | `.lefthook/pre-commit/*.sh` がある独立した一時の `git clone`（rig の clone の `git worktree add` でない）で、「規則: hook の発火」の表の止める例で止まり、skip・通過の例で skip・通過する | covered |
| REQ-006 | 差分に、写し（`.lefthook/`・`.claude/` の共通ファイル）・`files/all/`・manifest・`.github/workflows/` の変更が無い。`lefthook.yml` に REQ-003 の外の job が無い。実装の後、City の rig の clone の hook の置き場（`git rev-parse --git-path hooks`）に lefthook の hook が無く、rig の clone の作業木に既定の `lefthook.yml` が作られていない | covered |
| REQ-007 | PR #26・#28 のブランチが書き換えられていない。この PR のブランチが `origin/main` を含まなければ、REQ-007 の中身の mayor への 1 通のメールが送られ、PR 本文の Notes にも同じことがある | covered |
| REQ-008 | PR の Testing に、行った確かめ・R1 の結果・人に頼むコンテナの確かめが分けて書かれている | covered |

### 試しの期待

- シェル: `bash -n` と ShellCheck を `.devcontainer/postCreateCommand.sh` にかける（REQ-004）
- lefthook: `npm ci` → `npx lefthook validate` → `npx lefthook install` を、REQ-007 で決まる独立した一時の `git clone` で走らせる（REQ-001・REQ-003）。rig の clone とその作業木で npm を走らせる時は `--ignore-scripts` を付ける（TS-5）
- hook の発火: 「規則: hook の発火」の表の例を、REQ-005 の独立した一時の clone で、それぞれ一時のコミット・`lefthook run` で走らせ、止まる・skip・通過を確かめる（REQ-005。`hooks-authoring.md` の「発火すべき場面と発火すべきでない場面をコミットの前に確かめる」）
- 変えない物: `git diff --name-only <base>...HEAD` が REQ-006 の物を含まない
- lint: 足した Markdown（計画など）に markdownlint、文書に `check-docs.sh` を各 push の前に通す
- コンテナ: build と postCreate の実際の走りは人に頼む（REQ-008 の (c)）

### 起こりうる誤り

- R1: hook を入れた独立した一時の clone の、`node_modules/` の無い worktree で lefthook の作った hook が道具を見つけられず、コミットを止めるかもしれない。REQ-008 のとおり記録し、止める振る舞いなら Notes に書く
- R2: 土台が積み直されるまで、このブランチで入れた hook は台本を見つけられずに落ちる。REQ-007 のとおり mayor と PR の Notes で知らせる
- R3: postCreate で npm の registry に繋がらないと postCreate が落ちる（配る先と同じ。設計を変えない）
- `npm install --save-dev --ignore-scripts` が `package.json` に `name`・`version` などを足した場合は、REQ-001 のとおり `private` と `devDependencies` だけに戻し、`npm install --ignore-scripts` で `package-lock.json` を作り直してから、独立した一時の clone で `npm ci` で確かめる
- TS-5 を守らずに rig の clone の作業木で npm を走らせると、postinstall が rig の clone の共有の `.git/hooks` に hook を入れ、台本の無いブランチ（この PR のブランチや土台）で City のほかの agent のコミットを止める（R2 が全員にかかる）。REQ-006 の受け入れの条件で、実装の後に無いことを確かめる

## Out Of Scope

- 配る物（`files/all/`・manifest）を変えること、`lefthook.yml` を配る物にすること
- 写しの `.lefthook/pre-commit/*.sh` や `.claude/` の共通ファイルを直すこと
- CI の確かめ（ShellCheck・markdownlint・同期の試し・共通の台本の試し）を Git の hook に足すこと（H2）
- 配る先だけの hook（protect-branch・check-git-clean など）を dws に足すこと（H3）
- 台本の試しの job（tascon-backend の `.lefthook/pre-commit/tests/run.sh`・`plan-completion/scripts/tests/run.sh`）
- lefthook を Feature（Local Feature・`lefthook-asdf`）や `npm install -g` で入れること（T2・T3・T4）
- `--skip-post-create` で作ったコンテナ（City のコンテナを含む）に hook を入れること
- PR #26・#28 を main の上に積み直すこと、#28 の置き場（`.claude/plans`・`.claude/specs`）を `docs/design/` に移すこと（#28 の作業。REQ-007 で mayor に返す）
- 依頼の仕事 2 の (4) の外（(5)(6) は土台 PR #28 で済み）

## Open Questions

設計を止める問いは無い。次は答えを作らず、後の段と人が確かめる事として残す。

- OQ-1: R1 の振る舞い（hook を入れた独立した一時の clone の、`node_modules/` の無い worktree で hook が止めるか通すか）。実装の段が確かめて PR の Testing に書く（REQ-008）。どちらでも要件は変えない
- OQ-2: 実装の時点で PR #26・#28 が main の上に積み直されているか。実装の段が確かめ、REQ-007 のどちらの扱いかを決める
- OQ-3: 新しく作ったコンテナで postCreate が通り hook が入るか。docker のある所で人が確かめる（REQ-008 の (c)）

設計の判断の仮定 A1〜A4 は元の設計の「仮定」の節にある。この要件はそれらに従う。
