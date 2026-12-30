---
artifact: design-candidate
target: devcontainer-git-spice-repo-init
root_bead: dws-2l7pa
work_bead: dws-0orzi
source_bead: dws-dk2xn
iteration: 1
approval_mode: autonomous
approval_status: approved（autonomous、dws-fc2tx、2026-12-26）
---
# 設計の候補: dws の postCreateCommand.sh に clone の git-spice の準備（repo init）を足す

## Superpowers checklist（1-5）の状態

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | プロジェクトの文脈を調べる | done | 「確かめた文脈」「過去の記録」 |
| 2 | 見た目の問いがあるか／Visual Companion | done（申し出ない） | 問いはシェルの 1 行の置き場と PR の積み方だけで、見た目の問いが無い |
| 3 | 確かめの問い（1 つずつ） | done（人に問う点無し） | autonomous なので答えを作らない。決めた点はどれも人の言葉・mayor の判断・下の文脈から決まる（「autonomous の承認の根拠」） |
| 4 | 2-3 の方式と長所・短所・推し | done | 「方式の比較」の軸 1・軸 2 |
| 5 | 推す設計を節に分けて示す | done | 「設計」の 1-5 |

## 依頼（求める結果）

dws-dk2xn（人の頼み 2026-12-26 23:34 JST の dev-workflow-shared の分）:

> dev-workflow-shared: 開いている #28（build/devcontainer-git-spice-merge。#26 の上）に設定は揃っているので、#28 の上に PR を 1 本積み、次の 1 行だけを設定の行の前に足す:
> `git-spice --no-prompt repo init --trunk main --remote origin`
>
> コンテナを作るたびに動く形にする（初期化済みの clone で動かしても、--reset を付けなければ追っている枝は消えない）。
> 1 つの native stack のまま一番上の枝から downstack で submit して（--update-only --nav-comment=false）、各プロジェクトのルールと skill の手順で作り、私のレビュー用に残して。

mayor の判断（人が決めた事ではない）: 変えるのは `.devcontainer/postCreateCommand.sh` への 1 行の足しだけ。#26・#28 の中身は変えない。新しい PR の base は #28 の枝。push の前に dry-run、下の枝が push される時は patch-id が同じ事を確かめ、違う・base が変わる・reviewers が足される・積み直しで衝突する時は止まって mayor に返す。マージしない。git-spice の認証は打つ時だけ gh のトークンを `GITHUB_TOKEN` で渡す。確かめた事と確かめられなかった事を PR の Testing に書く。

devcontainer-features の分（#94 の上に 3 行）はこの build の外（別の rig）。

## 確かめた文脈

### 土台

- `origin/build/devcontainer-git-spice-merge`（PR #28、OPEN、base は PR #26 `chore/disable-git-spice-navigation-comment`、#26 の base は main）。#28 の枝の先は `eec8942`
- 土台の `.devcontainer/postCreateCommand.sh`（全文）:

  ```bash
  #!/usr/bin/env bash
  set -eu

  echo 'Setting up Git...'
  # Stop git-spice from adding its stack navigation comment to pull requests.
  # Let the merge commands of git-spice merge a stack by squash.
  # .git/config is shared by every worktree, so setting it once here is enough.
  git config --local spice.submit.navigationComment false
  git config --local spice.experiment.merge true
  git config --local spice.merge.method squash

  echo 'Setting up GitHub CLI...'
  if ! gh auth status > /dev/null 2>&1; then
      echo 'GitHub CLI is not logged in. Log in with "gh auth login --with-token < <token file>".'
  fi
  ```

  「設定の行」は `git config --local spice.*` の 3 行。その上のコメント 3 行はこの 3 行の説明
- `.devcontainer.json` は `"postCreateCommand": "bash ./.devcontainer/postCreateCommand.sh"`。features に `ghcr.io/P-manBrown/devcontainer-features/git-spice:1` があり、像に `git-spice` が入る（このコンテナでは `git-spice 0.33.0`、`/usr/local/bin/git-spice`）

### 同じ土台の上の兄弟

- PR #35（`build/devcontainer-lefthook-install`、draft、OPEN）が #28 の上に積まれ、同じファイルの最後に `Setting up Lefthook...` の節を足す。rig の clone の git-spice でも #28 の子として追われている
- この build の行は `Setting up Git...` の節に入り、#35 の足しはファイルの最後。行が重ならない

### git-spice の `repo init` の振る舞い（0.33.0）

- `git-spice repo init --help`: 「Re-run the command on an already initialized repository to change the trunk or remotes. If the trunk branch is changed on re-initialization, existing branches stacked on the old trunk will be updated to point to the new trunk. Re-run with --reset to discard all stored information and untrack all branches.」
- rig の clone の `refs/spice/data:repo` は `{"trunk": "main", "remote": "origin"}`。足す行と同じ値なので、この clone で動かしても trunk も remote も変わらない
- 一時の clone で確かめた（scratchpad、ネットに出ない）:
  - 初めての `repo init --trunk main --remote origin` → 終了コード 0、`Initialized repository trunk=main`
  - `feat` を `branch track --base main` で追った後、同じ行をもう一度 → 終了コード 0。`log short` に `feat` が残り、`refs/spice/data` に `branches/feat` が残る
  - ローカルに `main` の枝が無い clone（`clone --branch other`）では、`ERR Are you sure main is a local branch?`・`FTL git-spice: not a branch: main`・終了コード 1

## 過去の記録（AGENTS.md「過去の記録を必ず確認する」）

- PR #26・#28 の設計（`docs/design/specs/devcontainer-post-create-setup/design-candidate.md`、土台の枝の中）: git-spice の設定を `postCreateCommand.sh` の `Setting up Git...` の節で `git config --local` で入れる形に決めた。この build はその節に 1 行を足すだけで、その方式を変えない
- PR #35 の設計（`docs/design/specs/devcontainer-lefthook-install/brainstorming/design.md`）: 同じ土台に別の節を足す。土台の中身は変えず、自分の足しだけを持つ。この build も同じ考え方に合わせる
- `repo init` を postCreate に入れる方式を試して止めた記録は無い（`docs/decisions/`・`docs/tech-debt/`・上の 2 つの設計を見た）

## 方式の比較

### 軸 1: 足す行の置き場

| 方式 | 中身 | 長所 | 短所 |
|------|------|------|------|
| **A（推し）** | `echo 'Setting up Git...'` のすぐ下、コメント 3 行の上に 1 行 | 「設定の行の前」を満たす。コメント 3 行は今と同じく設定の 3 行のすぐ上に残り、説明の向きが変わらない。git-spice の準備が Git の節の中に入る | 足す行にコメントが付かない（人が「1 行だけ」と決めたので足さない） |
| B | コメント 3 行と設定の 3 行の間に 1 行 | 設定の行のすぐ前 | 「Stop git-spice from adding...」のコメントが `repo init` の説明に読める |
| C | `echo 'Setting up Git...'` の上に 1 行 | 設定の行の前 | 節の見出しの外に出て、出力の上で何の準備か分からない |

### 軸 2: 新しい PR の base

| 方式 | 中身 | 長所 | 短所 |
|------|------|------|------|
| **P（推し）** | #28 の枝（`build/devcontainer-git-spice-merge`）を base にする | 人の言葉（「#28 の上に PR を 1 本積み」）と mayor の判断（「新しい PR の base は #28 の枝にする」）のとおり。downstack の submit は #26・#28・新しい PR だけを扱い、#35 に触れない | #28 の子が #35 と新しい PR の 2 つになり、#28 から上は 1 本の鎖でなくなる（City のルール 1 の「1 つの鎖」と形が違う） |
| Q | #35 の枝を base にする | #28 から上が 1 本の鎖になる | 人と mayor が決めた base と違う。人がまだレビューしていない draft の #35 に、この 1 行が依存する。downstack の submit で #35 も push の対象になる |

推し: A と P。P は人と mayor が名指しで決めた事で、この段で変える根拠が無い。City のルール 1 との形の違いは「未解決の問い」に残す（止める問いではない）。

## 設計

### 1. 変える物

`.devcontainer/postCreateCommand.sh` の 1 か所だけ。`echo 'Setting up Git...'` の行の次に、次の 1 行を足す（方式 A）:

```bash
git-spice --no-prompt repo init --trunk main --remote origin
```

足した後の `Setting up Git...` の節:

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

ほかの行、コメント、`.devcontainer.json`、#26・#28 のファイルは変えない。コメントも足さない（人が「1 行だけ」と決めた）。

### 2. 動く時と結果

- コンテナを作るたび（postCreate）に動く。初めての clone では trunk `main`・remote `origin` で初期化する。初期化済みの clone では同じ値でもう一度初期化し、追っている枝は残る（`--reset` を付けない）
- `--no-prompt` なので、postCreate の中で入力を待たない

### 3. 失敗した時

- `set -eu` のまま。`repo init` が失敗すれば postCreate は止まる（ローカルに `main` の枝が無い clone など）。この dev container は `main` を持つ clone で使われるので、そのための分岐や `|| true` は足さない（AGENTS.md「発生しないシナリオへのエラーハンドリング禁止」、人の「1 行だけ」）。この制約は PR の Testing に書く

### 4. PR の作り方（後の段の向け）

- 枝は #28 の枝から切る（方式 P）。main からは切らない
- コミット・PR のタイトルと本文は `git-spice-workflow` skill とリポジトリの PR テンプレートに従う。draft にするかもその手順に従う。マージしない
- submit は新しい枝から downstack（`--update-only --nav-comment=false --no-prompt`）。push の前に dry-run。#26・#28 が push される時は、ローカルの枝と origin の patch-id が同じ事を確かめる。違う時・base が変わる時・reviewers が足される時・積み直しで衝突した時は、push せずに止まって mayor に返す（rig の clone では #26 が `needs restack` と出ているので、ここを必ず確かめる）
- 認証は打つ時だけ `GITHUB_TOKEN="$(gh auth token)"` を渡す。保存しない
- この build の要件・設計・計画の置き場は `docs/design/` の下（artifact_root・plan_path）。土台は #33 より前で古い置き場（`.claude/specs/`）のままだが、土台は変えない

### 5. 確かめ方

- 足した行が `echo 'Setting up Git...'` の次の行で、`git config --local spice.submit.navigationComment false` より前にある事（行番号で比べる）
- `bash -n .devcontainer/postCreateCommand.sh` と ShellCheck が通る事
- 一時の clone（`main` を持つ）で、枝を 1 つ `branch track` で追った後、足した行を動かし、終了コード 0 で、`git-spice log short` と `refs/spice/data` にその枝が残る事。初めての clone（未初期化）でも終了コード 0 で初期化される事
- 確かめられなかった事（本当のコンテナの作り直しでの postCreate など）は、PR の Testing にそう書く

## 受け入れの基準

1. 差分は `.devcontainer/postCreateCommand.sh` への 1 行の足しだけで、その行は `git-spice --no-prompt repo init --trunk main --remote origin` そのもの
2. その行は `echo 'Setting up Git...'` の直後、コメント 3 行と `git config --local spice.*` の 3 行の前にある
3. ほかの行（コメント・設定・gh の節）と、#26・#28 のコミットの中身は変わらない
4. `bash -n` と ShellCheck が通る
5. 初期化済みで枝を追っている一時の clone で足した行を動かすと、終了コード 0 で、追っている枝が残る。未初期化の clone でも終了コード 0 で初期化される
6. 新しい PR の base は `build/devcontainer-git-spice-merge`（#28）。#26・#28・新しい PR が GitHub の 1 つの native stack に入り、downstack の submit は `--update-only --nav-comment=false --no-prompt` で打たれる
7. PR は開いたまま（マージしない）。Testing に確かめた事と確かめられなかった事が書かれる

## 範囲の外

- devcontainer-features の #94 の上の 3 行（別の rig）
- #26・#28・#35 の中身の変更
- 足す行へのコメント、失敗の時の分岐、`main` が無い clone への備え
- `.devcontainer.json` や git-spice の Feature の変更

## 未解決の問い

- 人に答えてもらわないと進めない問いは無い
- 記録だけ（止める問いではない）: #28 の上に #35（draft）が既に積まれているので、新しい PR を #28 に積むと #28 の子が 2 つになる。City のルール 1 は「未マージの base の上の兄弟の仕事は 1 つの鎖に積む」と言うが、人と mayor はこの PR の base を #28 と名指しで決めた。名指しの決めを優先し、形の違いは PR か mayor への返しで伝えられるよう残す

## autonomous の承認の根拠

- 足す行の中身は人が一字一句決めた。置き場は「設定の行の前」で、A・B・C のうち既存のコメントの向きを変えないのは A だけなので、人の言葉と AGENTS.md「外科的変更」から A に決まる
- base は人（「#28 の上に PR を 1 本積み」）と mayor（「新しい PR の base は #28 の枝にする」）が決めた
- 「初期化済みの clone でも追っている枝が消えない」は `repo init --help` と一時の clone での試しで確かめた
- 失敗の時の分岐を足さない事は、人の「1 行だけ」と AGENTS.md の「発生しないシナリオへのエラーハンドリング禁止」から決まる
- よって、人の答えを作らずに設計が決まる。承認の判定は approval の段が行う
