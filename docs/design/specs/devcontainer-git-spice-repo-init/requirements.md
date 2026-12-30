---
schema: gc.build.requirements.v1
workflow:
  id: dws-2l7pa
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
    - path: docs/design/specs/devcontainer-git-spice-repo-init/brainstorming/design-candidate.md
      hash: sha256:0066eaa3a46245a0558c302eea7224cb5cfb7ca217a129cf8b003c70f51fe165
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007]
    - path: beads/dws-dk2xn
      hash: bead:dws-dk2xn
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
# 要件: dws の postCreateCommand.sh に clone の git-spice の準備（repo init）を足す

- 依頼: dws-dk2xn（人の頼み 2026-12-26 23:34 JST の dev-workflow-shared の分）。build root dws-2l7pa
- 段: requirements.write-requirements-spec（bead dws-gfgq2）、written-spec loop の iteration 2、attempt 2（iteration 1 は bead dws-asign）
- iteration 1 からの引き継ぎ: review dws-71cbb は `approve`（Issues なし）。apply dws-lk4es が受け入れの基準の表の REQ-004 の行を直した（セルの `|` を validator がセルの区切りと読むため、`|` を除いた書き方に変えた。確かめる事は同じ）。approval dws-ei53m は、その直しがあったので `iterate` とし、直しを残したまま見直す事を求めた。この版はその直しを残し、要件の中身・範囲・REQ を変えていない。表のセルには `|` を（エスケープしても）書かない
- iteration 2 で照らし直した事実（2026-12-26）: 元の設計の sha256 は trace と同じ、土台の先端は `eec8942`、main の先端は `0ee4617`、土台の `postCreateCommand.sh` は 4 行目が `echo 'Setting up Git...'`、5〜7 行目がコメント、8〜10 行目が設定の行
- 元の設計: `docs/design/specs/devcontainer-git-spice-repo-init/brainstorming/design-candidate.md`（方式 A・P。autonomous で承認済み。承認の要約は同じディレクトリの `design-approval.md`、gate dws-fc2tx）
- 見た物の版: 土台 `origin/build/devcontainer-git-spice-merge`（PR #28）の先端 `eec8942`、main の先端 `0ee4617`
- 仕様の写しの置き場: `docs/superpowers/specs/` に写しを置かない。このリポジトリの仕様の置き場は `docs/design/specs/<slug>/`（PR #33）で、この成果物がその置き場にある。この成果物が要件の正
- 用語: 「dws」は dev-workflow-shared。「土台」はこの PR の base の `build/devcontainer-git-spice-merge`（PR #28。その下は PR #26 `chore/disable-git-spice-navigation-comment`、その下は main）。「足す行」は `git-spice --no-prompt repo init --trunk main --remote origin` の 1 行。「設定の行」は `git config --local spice.*` の 3 行。「設計 1〜5」「方式 A・P」は元の設計の節・方式
- 用語（確かめの場所）: 「一時の clone」は scratchpad に `git init` か `git clone` で作る、自分の `.git` を持つ clone。rig の clone の `refs/spice` を変えないため、足す行を試しで動かすのはいつも一時の clone の中だけにする

## Problem Statement

dws の Dev Container の `.devcontainer/postCreateCommand.sh`（土台の版）は、`Setting up Git...` の節で git-spice の設定の 3 行（`spice.submit.navigationComment`・`spice.experiment.merge`・`spice.merge.method`）を入れるが、clone の git-spice の準備（`repo init`）はしない。そのため、新しく作ったコンテナの clone では、人が手で `git-spice repo init` を打つまで git-spice の trunk と remote が決まらない。

求める結果は次のとおり。

- コンテナを作るたび（postCreate）に、clone の git-spice が trunk `main`・remote `origin` で準備される
- 既に準備済みで枝を追っている clone で動いても、追っている枝が消えない（`--reset` を付けない）
- 変えるのは足す行の 1 行だけで、土台（#26・#28）と同じ土台の上の兄弟（#35）の中身は変えない
- 新しい PR は #28 の上に積み、#26・#28・新しい PR を 1 つの native stack のまま、一番上の枝から downstack で submit する。人のレビューのために開いたまま残す

## W6H

- Who（誰が）: 実装と PR の作成は Gas City の実装・PR の段。レビューとマージは人。本当のコンテナの作り直しでの postCreate の確かめは人（docker はこの環境に無い）
- What（何を）: `.devcontainer/postCreateCommand.sh` の `echo 'Setting up Git...'` の次に足す行を 1 行足す
- When（いつ）: この build（dws-2l7pa）の計画・実装・PR の段
- Where（どこで）: `.devcontainer/postCreateCommand.sh` の 1 か所。計画は `docs/design/plans/active/devcontainer-git-spice-repo-init.md`、build の成果物は `docs/design/specs/devcontainer-git-spice-repo-init/`
- Why（なぜ）: 新しいコンテナの clone で、人が手で `repo init` を打たずに git-spice を使えるようにするため。既に揃っている設定の 3 行と同じ節で準備を済ませる
- How（どうやって）: 足す行を設定の行とそのコメントの前に置く（方式 A）。枝は #28 の枝から切る（方式 P）。`set -eu` のまま、分岐を足さない
- How much（どれだけ）: PR は 1 本（#28 の上）。コードの差分は 1 ファイルに 1 行の足しだけ

## User Stories

- US-1: dws で作業する人として、新しく作った Dev Container の clone で、手で `git-spice repo init` を打たずに git-spice の枝の操作を始めたい
- US-2: 既存の clone でコンテナを作り直す人として、git-spice で追っている枝とその積み方が、作り直しで消えないでほしい
- US-3: この PR をレビューする人として、差分が足す行の 1 行だけで、土台の #26・#28 の中身が変わっていないことを一目で確かめたい
- US-4: スタックを保つ人として、#26・#28・新しい PR が GitHub の 1 つの native stack に入り、ナビゲーションのコメントが付かないでほしい

## Technical Stories

- TS-1: 足す行は `--no-prompt` を持ち、postCreate の中で入力を待たない
- TS-2: git-spice 0.33.0 の `repo init` は、初期化済みの clone で同じ trunk・remote で再び打つと、追っている枝を残したまま終わる（終了コード 0）。`--reset` を付けた時だけ、保存した情報を捨てて枝の追いを外す。rig の clone の `refs/spice/data:repo` は `{"trunk": "main", "remote": "origin"}` で、足す行と同じ値
- TS-3: ローカルに `main` の枝が無い clone では、`repo init --trunk main` は `not a branch: main` で終了コード 1 になる。`set -eu` なので postCreate も止まる。この dev container は `main` を持つ clone で使うので、この場合の分岐や `|| true` を足さない（AGENTS.md「発生しないシナリオへのエラーハンドリング禁止」、人の「1 行だけ」）
- TS-4: `git-spice downstack submit` の `--update-only` は、PR の無い枝を飛ばし、新しい PR を作らない。そのため新しい PR は、downstack の submit の前に、新しい枝だけを submit して作る（REQ-006）。downstack の submit はその後で、#26・#28・新しい PR の 3 本を更新するために打つ
- TS-5: 試しで足す行を動かすのは一時の clone の中だけにする。rig の clone（その作業木を含む）で動かすと、値は同じでも `refs/spice` を書きうるので動かさない

## Behavior Requirements

各要件の詳しい中身は元の設計の 1〜5 にある。ここに無い変更は入れない。

- REQ-001（足す行と置き場、設計 1・方式 A）: `.devcontainer/postCreateCommand.sh` の `echo 'Setting up Git...'` の行のすぐ次の行に、次の 1 行を足す。設定の行の上のコメント 3 行（`# Stop git-spice ...` から `# .git/config is shared ...` まで）より前に置く。足す行にコメントを付けない

  ```bash
  git-spice --no-prompt repo init --trunk main --remote origin
  ```

  足した後の `Setting up Git...` の節は次のとおりになる。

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

- REQ-002（変えない物、設計 1・範囲の外）: `.devcontainer/postCreateCommand.sh` のほかの行（`set -eu`・コメント・設定の行・`Setting up GitHub CLI...` の節）、`.devcontainer.json`、git-spice の Feature、#26・#28 のコミットの中身、#35 の枝を変えない。新しい枝のコードの差分（build の成果物 `docs/design/` の下を除く）は `.devcontainer/postCreateCommand.sh` だけ
- REQ-003（動く時と結果、設計 2・TS-2）: 足す行は postCreate のたびに動く。未初期化の clone では trunk `main`・remote `origin` で初期化して終了コード 0。初期化済みで枝を追っている clone では、終了コード 0 で、追っている枝が `git-spice log short` と `refs/spice/data` に残る
- REQ-004（失敗の扱い、設計 3・TS-3）: `set -eu` のままにし、足す行が落ちれば postCreate も落ちる。そのための分岐・`|| true`・`main` の無い clone への備えを足さない。ローカルに `main` が無い clone では postCreate が止まるという制約を PR の Testing に書く（REQ-007）
- REQ-005（シェルの確かめ、設計 5）: `bash -n .devcontainer/postCreateCommand.sh` が通る。ShellCheck が警告なしで通る。ShellCheck は CI と同じ v0.11.0（`.github/workflows/ci.yml`）で走らせる。手元に入れられない時は手元で入る版で走らせ、その版を PR の Testing に書く。どれも手元で走らせられない時は、push の後の CI の ShellCheck の job の結果を確かめ、そう書く
- REQ-006（PR の積み方、設計 4・方式 P・TS-4）:
  - 新しい枝は #28 の枝 `build/devcontainer-git-spice-merge` から `git-spice` で切る（main から切らない）。#28 の子として追われる
  - コミット・PR のタイトルと本文は `git-spice-workflow` skill と `.github/pull_request_template.md` に従い、英語で書く
  - 新しい PR は draft にしない（skill に draft の決まりが無く、人は「私のレビュー用に残して」と言った。レビューを頼める形で開く）。マージしない
  - push の前に `git-spice downstack submit --dry-run` で、push の対象・base・新しく作る PR を確かめる
  - 新しい PR を、新しい枝だけの submit で作る（`--nav-comment=false --no-prompt`、base は #28 の枝、reviewers を足さない）。その後、新しい枝を checkout した状態で `git-spice downstack submit --update-only --nav-comment=false --no-prompt` を打ち、#26・#28・新しい PR を更新する
  - #26・#28 の枝が push の対象になる時は、ローカルの枝と origin の枝の patch-id（`git patch-id --stable`）が同じ事を確かめる。patch-id が違う時、どれかの PR の base が変わる時、reviewers が足される時、積み直しで衝突した時は、push せずに止まり、mayor に返す（rig の clone では #26 が `needs restack` と出ているので、ここを必ず確かめる）
  - git-spice の認証は、打つ命令にだけ `GITHUB_TOKEN="$(gh auth token)"` を付けて渡す。トークンをファイルや設定に保存しない
- REQ-007（PR の記録、設計 4・5）: PR の Testing に、(a) 確かめた事（REQ-001〜REQ-005 の結果と、どの一時の clone で行ったか）、(b) 確かめられなかった事（本当のコンテナの作り直しでの postCreate など）、(c) ローカルに `main` が無い clone では postCreate が止まるという制約、を分けて書く。PR の Notes に、#28 の上に draft の #35 が既に積まれていて、この PR で #28 の子が 2 つになる事（City のルール 1 の「1 つの鎖」と形が違うが、base は人と mayor が #28 と名指しで決めた事）を書く。PR は開いたまま残す

## Example Mapping

### 規則: 足す行の置き場（REQ-001・REQ-002）

| 例 | 結果 |
|----|----|
| 足した後の `postCreateCommand.sh` を行番号つきで見る | 4 行目 `echo 'Setting up Git...'`、5 行目が足す行、6〜8 行目がコメント 3 行、9〜11 行目が設定の行 |
| 土台との差分（`git diff build/devcontainer-git-spice-merge...HEAD -- .devcontainer/`） | 足す行の 1 行の足しだけで、消した行・変えた行が無い |
| 新しい枝の差分のファイルの一覧 | コードは `.devcontainer/postCreateCommand.sh` だけ（build の成果物 `docs/design/` の下を除く） |

### 規則: 動く時と結果（REQ-003・REQ-004）

1〜3 行目は実装の段が一時の clone で確かめる。4 行目は設計の扱いを写した物で、試しで再現してよいが、直す物は無い。5 行目は人が確かめる。

| 例 | 結果 |
|----|----|
| `main` を持つ未初期化の一時の clone で足す行を動かす | 終了コード 0。`refs/spice/data` に trunk `main`・remote `origin` が入る |
| `main` を持ち初期化済みの一時の clone で、枝 `feat` を `git-spice branch track --base main` で追った後に足す行を動かす | 終了コード 0。`git-spice log short` と `refs/spice/data` に `feat` が残る |
| 同じ clone で足す行をもう一度動かす | 終了コード 0。`feat` が残る（何度動いても同じ） |
| ローカルに `main` が無い clone（`git clone --branch other`）で動かす | `not a branch: main` で終了コード 1。`set -eu` で postCreate が止まる。備えは足さず、Testing に制約として書く |
| 新しく作った Dev Container の postCreate | `Setting up Git...` の後に `repo init` の出力が出て、続く設定の行と gh の節も走る（人が確かめる。REQ-007 の (b)） |

### 規則: PR の積み方（REQ-006）

| 例 | 行うこと |
|----|----|
| dry-run で、#26・#28 が push の対象にならない | 新しい PR を作り、downstack の submit を打つ |
| dry-run で、#26 か #28 が push の対象になり、ローカルと origin の patch-id が同じ | push してよい（中身は変わらない） |
| #26 か #28 の patch-id が違う、どれかの base が変わる、reviewers が足される、積み直しで衝突する | push せずに止まり、mayor に返す |
| downstack の submit に `--update-only` を付けて、新しい PR がまだ無い | 新しい枝は飛ばされて PR ができない。そのため新しい PR を先に新しい枝だけの submit で作る（TS-4） |
| #35 の枝 | submit の対象にならない（#28 から下と新しい枝だけが downstack に入る） |

## Acceptance Criteria

| ID | 受け入れの条件 | Status |
|----|----|----|
| REQ-001 | `.devcontainer/postCreateCommand.sh` の `echo 'Setting up Git...'` の直後の行が `git-spice --no-prompt repo init --trunk main --remote origin` そのもので、その行番号が `# Stop git-spice ...` のコメントと `git config --local spice.submit.navigationComment false` の行番号より小さい。足す行にコメントが付いていない | covered |
| REQ-002 | 土台との差分が足す行の 1 行の足しだけで、ほかの行・`.devcontainer.json`・#26・#28 のコミットの中身・#35 の枝が変わっていない | covered |
| REQ-003 | `main` を持つ未初期化の一時の clone で足す行が終了コード 0 で初期化する。`main` を持ち枝を追っている初期化済みの一時の clone で、足す行が終了コード 0 で、追っている枝が `git-spice log short` と `refs/spice/data` に残る | covered |
| REQ-004 | `set -eu` が残り、足す行の前後に分岐も失敗を握りつぶす書き方（REQ-004 の本文が挙げる `true` への逃げ）も無い。PR の Testing に `main` の無い clone の制約がある | covered |
| REQ-005 | `bash -n` が通る。ShellCheck（v0.11.0、無ければ手元の版、それも無ければ CI の job）が警告なしで通り、使った版か CI の結果が PR の Testing にある | covered |
| REQ-006 | 新しい PR の base が `build/devcontainer-git-spice-merge` で、draft でなく、開いたまま（マージされていない）。#26・#28・新しい PR が 1 つの native stack に入り、downstack の submit が `--update-only --nav-comment=false --no-prompt` で打たれ、push の前に dry-run と（#26・#28 が push の対象なら）patch-id の確かめが行われた。reviewers が足されていない | covered |
| REQ-007 | PR の Testing に確かめた事・確かめられなかった事・`main` の無い clone の制約が分けて書かれ、Notes に #35 と #28 の子が 2 つになる事が書かれている | covered |

### 試しの期待

- 置き場: `grep -n` で足す行・コメント・設定の行の行番号を出して比べる（REQ-001）
- 差分: `git diff --name-only build/devcontainer-git-spice-merge...HEAD` と `git diff build/devcontainer-git-spice-merge...HEAD -- .devcontainer/` で、足しの 1 行だけである事を見る（REQ-002）
- シェル: `bash -n` と ShellCheck を `.devcontainer/postCreateCommand.sh` にかける（REQ-005）
- git-spice の振る舞い: scratchpad の一時の clone（ネットに出ない、`main` を持つ物）で、未初期化の時と、`branch track` で枝を追った後の 2 通りに足す行を動かし、終了コードと `git-spice log short`・`git for-each-ref refs/spice`・`refs/spice/data` の中身を見る（REQ-003。TS-5 のとおり rig の clone では動かさない）
- lint: 足した Markdown（計画など）に markdownlint、文書に `check-docs.sh` を push の前に通す
- PR: dry-run の出力、patch-id の比べ、`gh pr view` での base・draft・reviewers の確かめ（REQ-006）
- コンテナ: 本当の作り直しでの postCreate は人に頼み、Testing に「確かめられなかった事」として書く（REQ-007）

### 起こりうる誤り

- R1: rig の clone で #26 が `needs restack` と出ている。downstack の submit で #26 が積み直されて push されると、人がレビューした #26 の中身が変わりうる。REQ-006 の patch-id の確かめで止める
- R2: `--update-only` を付けた downstack の submit だけを打つと、新しい PR ができない。REQ-006 の順（先に新しい枝だけを submit）で避ける
- R3: 試しで足す行を rig の clone で動かすと、rig の clone の `refs/spice` を書く。TS-5 のとおり一時の clone だけで動かす
- R4: 新しいコンテナで、`main` の無い clone から作ると postCreate が止まる。設計を変えず、Testing に制約として書く

## Out Of Scope

- devcontainer-features の #94 の上の 3 行（別の rig）
- #26・#28・#35 の中身の変更、#26・#28 を main の上に積み直すこと
- 足す行へのコメント、失敗の時の分岐、`main` が無い clone への備え
- `.devcontainer.json` や git-spice の Feature の変更
- #28 から上を 1 本の鎖にするために #35 の上に積むこと（方式 Q）
- 土台の古い置き場（`.claude/specs/`）を `docs/design/` に移すこと

## Open Questions

設計を止める問いは無い。次は答えを作らず、後の段と人が確かめる事として残す。

- OQ-1: 新しく作ったコンテナで postCreate が通り、足す行が clone を準備するか。docker のある所で人が確かめる（REQ-007 の (b)）
- OQ-2: 実装の時点で、#26・#28 が downstack の submit の push の対象になるか（rig の clone の #26 の `needs restack`）。実装・PR の段が dry-run で確かめ、REQ-006 の扱いを決める
- OQ-3: #28 の子が 2 つ（#35 と新しい PR）になる形を、人が後で 1 本の鎖に直したいか。この build では直さず、REQ-007 の Notes で伝える

この要件で決めた、元の設計に書かれていなかった事は次の 2 つ。どちらも設計の到達点を変えない。

- 新しい PR を作る順（TS-4・REQ-006）: 設計 4 の「downstack（`--update-only ...`）」は、`--update-only` が新しい PR を作らないため、先に新しい枝だけを submit して PR を作り、その後に downstack の submit を打つ、と読む
- draft にしない（REQ-006）: 設計 4 は「draft にするかもその手順に従う」としたが、skill に draft の決まりが無いので、人の「私のレビュー用に残して」から draft にしない、と決めた
