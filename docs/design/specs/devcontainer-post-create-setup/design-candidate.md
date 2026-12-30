# Design candidate: dws 自身の Dev Container の作り方を直す（仕事 2）

- Bead: dws-5rnf（step `requirements.brainstorm-design`, iteration 2, attempt 2）。前の版: dws-8m3（iteration 1）、差し戻し: dws-opn（`design-approval.md`, verdict=iterate）
- Workflow root: dws-s75（superpowers-build）／依頼: dws-nwl（human→mayor のメール mc-wisp-jpc7 の「仕事 2」だけ）
- Approval mode: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）
- Approval status: **approved（autonomous。dws-sczq、iteration 2、`design-approval.md`）**。承認の根拠は下の「autonomous の承認の根拠」

## Superpowers checklist 1-5 の記録

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | project context の確認 | done | 下の「確かめた文脈」 |
| 2 | Visual Companion | 不要と判断 | 成果物はシェルの台本と JSON の数行。見て分かる問いがない。提案しない |
| 3 | 確かめの問い（1 つずつ） | done（残る問い無し） | autonomous なので自分で答えを作らない。iteration 1 で記録した Q1（(4) lefthook）は、すでに確かめた事実から L1 に決まるので、設計の決めとして閉じた（下の「(4) の扱い」）。ほかは文脈で決まった点を「仮定」に書いた |
| 4 | 2-3 の方式と推し | done | 下の「方式の比較」（(5) の入れ方: A/B/C/D、(4) の扱い: L1/L2/L3） |
| 5 | 推す設計を節ごとに提示 | done | 下の「設計」1-4。(4) は「この PR では入れない」の決め（設計 3） |

## 求められていること

依頼（dws-nwl の原文の「仕事 2」）:

> 仕事 2（PR 2。土台: ブランチ chore/disable-git-spice-navigation-comment（dws の PR #26）の上に積む）
> dws の .devcontainer/postCreateCommand.sh（dws 自身の Dev Container）を直す。
> (4) lefthook の hook を入れる（今は gh の設定だけで、依存の install も lefthook install もしない）。
> (5) 作り直したコンテナ（devcontainer CLI の --skip-post-create で作られ、postCreateCommand が動かない）にも、git の資格情報の helper（gh auth git-credential）と、~/.config/gh（gh-config のボリューム）の chown が入るようにする。
> (6) git-spice の 2 つの設定を clone に入れる: git config --local spice.experiment.merge true と git config --local spice.merge.method squash（git-spice 0.33 の downstack merge に要る。spice.forge.github.stacks は既定が true なので足さない）。

仕事 1・3 は別の bead。人が各 PR をレビューして決める。

## 確かめた文脈

### 土台のブランチ `chore/disable-git-spice-navigation-comment`（PR #26、33fed33、main の 1 つ上）

- `.devcontainer.json`: `image` は `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`。features に common-utils・git・git-spice・github-cli・bun・claude-code・claude-mem・codex・rtk。`mounts` に `source=gh-config-${devcontainerId},target=/home/node/.config/gh,type=volume`。`remoteUser: node`。`postCreateCommand: bash ./.devcontainer/postCreateCommand.sh`
- `.devcontainer/postCreateCommand.sh` の今の中身:
  - `Setting up Git...`: `git config --local spice.submit.navigationComment false`（PR #26 で足した。注記「.git/config is shared by every worktree, so setting it once here is enough.」）
  - `Setting up GitHub CLI...`: `sudo chown -R "$(whoami)" "${HOME}/.config/gh"`、github.com・gist.github.com ごとに `git config --global credential.https://<host>.helper ''` と `--add ... '!gh auth git-credential'`、gh にログインしていなければ案内を出す
  - 依存の install も `lefthook install` も無い
- PR #26 が変えたのは `.devcontainer/postCreateCommand.sh` の 5 行だけ

### lefthook について（Q1 の元）

- dws の根には、どのブランチ（main・開いている PR #20-#27・ほかの remote の枝の全部）にも `lefthook.yml`・`package.json` などの依存の定義が無い
- dws の Dev Container に lefthook の道具は入らない（features に無い。このコンテナで `lefthook` は見つからない）。P-manBrown/devcontainer-features にも lefthook の Feature は無い
- dws にある lefthook の物は、配る正本の `files/all/.lefthook/pre-commit/*.sh` だけ。根の `.lefthook/` は、PR の無いブランチ `feat/sync-shared-files-into-itself`（自身を同期の配る先にする）で同期の写しとして入るだけ
- その自身の同期の設計（同じブランチの `docs/design/specs/dws-design-docs-and-self-sync/design-candidate.md`・`requirements.md`・plan）は、「dws に `lefthook.yml` を足して Git の hook を動かすこと」を **やらないこと** に入れている（写しの `.lefthook/` は Claude Code の hook `check-docs-hook.sh` からだけ使う）。失敗した方式ではなく、範囲外にしただけ
- 配る先の今の形（参考）: tascon-backend は `bin/bundle exec lefthook install`、tascon-frontend は `yarn lefthook install`。どちらも根に `lefthook.yml` と依存の定義（Gemfile／package.json）がある。devcontainer-features には lefthook が無い
- `lefthook install` は、設定ファイルが無いと既定の `lefthook.yml` を作る。設定の無い dws でそのまま走らせると、意図しないファイルが clone に増える

### `--skip-post-create` で作ったコンテナについて

- devcontainer CLI の `up --skip-post-create` は、onCreateCommand・updateContentCommand・postCreateCommand・postStartCommand・postAttachCommand のすべてと dotfiles を飛ばす。像の build（Dockerfile・Features の install）と Features の entrypoint、`containerEnv`、`mounts` は効く
- いま動いている City のコンテナ（このセッション）がその例: features は dws の `.devcontainer.json` と同じ並び、PID 1 は Features の entrypoint（claude-code-init.sh ほか）を走らせ、`node` で動く。`~/.config/gh` はボリューム（所有者 `node:root` ＝人か City が後から `chown -R node` した形）。資格情報の helper は `~/.gitconfig` に、git-spice の 2 つの設定は clone の `.git/config` に、すでに手で入っている
- clone の作業木はボリューム（`/dev/vda1`）の上にあり、`.git/config` はコンテナを作り直しても残る
- git は git Feature が `/usr/local/bin/git`（2.49.0）に入れ、OS の `/usr/bin/git` もある。どちらも system の設定は `/etc/gitconfig`
- P-manBrown/devcontainer-features の Feature（git-spice 等）は、ボリュームを `mounts` で持ち、`installsAfter` で common-utils・git の後に入り、`entrypoint` の台本で所有者を直す形を使っている（この利用者の今の手本）

### 過去の記録（AGENTS.md「過去の記録を必ず確認する」）

- dws のどの枝の docs・specs・plans にも、`--skip-post-create`・資格情報の helper・gh-config のボリュームを扱った記録は無い
- `shared-files-from-backend-main`（枝 `feat/shared-*`）の設計と requirements: git-spice のマージの前提の設定（`spice.experiment.merge`・`spice.merge.method`）は「各リポジトリがコンテナを作るときに入れる。tascon-backend は `.devcontainer/postCreateCommand.sh` で入れている」。(6) はこの形に沿う
- tascon-backend の postCreateCommand.sh は `spice.forge.github.stacks true`・`spice.experiment.merge true`・`spice.merge.method squash`・`spice.submit.navigationComment false` を `--local` で入れている。依頼は `spice.forge.github.stacks` を足さないと決めている

## 制約

- 作業は PR #26 のブランチ `chore/disable-git-spice-navigation-comment` の上に積む 1 本のブランチ・1 本の PR（City の決まり 1、依頼の「PR 2」）。git-spice で積む（`git-spice-workflow` Skill）
- 変えてよいのは dws 自身の Dev Container の物（`.devcontainer.json`・`.devcontainer/` の下）だけ。`files/all/` の正本・同期・CI は触らない
- 台本は CI の ShellCheck（`git ls-files '*.sh'` 全部）を通る。Markdown は markdownlint を通る
- このコンテナには docker が無い。コンテナの build・`devcontainer up` の確かめは、実装の lane ではできない見込み（下の「危うい点」R2）
- AGENTS.md の「シンプル最優先」「外科的変更」: 依頼の 3 点に直接つながる行だけを変える

## やらないこと（Non-goals）

- 仕事 1（共通の git-spice-workflow の SKILL.md）・仕事 3（plan-completion の ✅）
- `spice.forge.github.stacks` を足すこと（依頼が足さないと決めている）
- (4) lefthook の hook を入れること（`lefthook.yml`・lefthook の道具・依存・`lefthook install` の行）。前提がこのリポジトリに無いため。設計 3 のとおり mayor に返す
- 配る先（tascon-backend・tascon-frontend・devcontainer-features）の Dev Container を直すこと
- City がコンテナを作る手順（`--skip-post-create` を使うこと自体）を変えること
- `--skip-post-create` のコンテナで、新しい clone に (6) の設定を入れること（依頼は (5) だけを作り直したコンテナに求めている。`.git/config` は clone に残るので、一度入れれば作り直しで消えない）
- gh へのログインを自動にすること

## 方式の比較

### (5) 資格情報の helper と `~/.config/gh` の所有者を、lifecycle の command に頼らずに入れる形

#### A（推し）: dws の中の Local Feature にする

`.devcontainer/` の下に Feature を 1 つ置き（`devcontainer-feature.json` と `install.sh`）、`.devcontainer.json` の `features` に足す。`install.sh` は像の build のときに root で走り、(a) `${_REMOTE_USER_HOME}/.config/gh` を作って `_REMOTE_USER` の物にし、(b) `git config --system` で github.com・gist.github.com の helper を入れる。`installsAfter` に common-utils・git・github-cli を書く。

- 長所:
  - 像に入るので、`--skip-post-create` でも普通の作り方でも同じに入る。1 か所で済む
  - 新しいボリュームは、像の中の同じ道のディレクトリの所有者を写して作られるので、`sudo chown` が要らない
  - `installsAfter` で git Feature の後に入るので、git の置き場が変わっても `git config --system` が同じ git の system の設定（`/etc/gitconfig`）に書く
  - Feature で入れる形は、この利用者の devcontainer-features と同じ作り
  - `image` を変えない。`.devcontainer-lock.json` も変わらない（Local Feature は lock に入らない）
- 短所:
  - 根の `.devcontainer.json` からの Local Feature `./.devcontainer/gh-git-credential` を CLI が受け付けるかが要（R1 で確かめ済み）
  - system の設定なので、`gh auth setup-git`（global に書く）と書く場所が違う。効き目は同じ
  - 前の版で root の物として作られ、空でないボリュームは直らない（R3）

#### B: `image` をやめて Dockerfile で build する

`.devcontainer.json` を `build.dockerfile` にし、Dockerfile の `RUN` で A の (a)(b) をする。

- 長所: Local Feature の道の制限が無い。Docker の書き方だけで済む
- 短所: Dockerfile は Features より先に走るので、後から入る Feature（common-utils・git）との順を `installsAfter` で決められない。`image` の固定の場所が `.devcontainer.json` から Dockerfile に移り、変える行が A より多い。A が R1 で使えないときの代わりにする

#### C: `containerEnv` の `GIT_CONFIG_COUNT`/`GIT_CONFIG_KEY_n`/`GIT_CONFIG_VALUE_n` で helper を入れる

- 長所: build が要らず、`.devcontainer.json` の数行で済む
- 短所: `~/.config/gh` の所有者は直せないので、(5) の半分しか満たさない。環境変数の設定は `git config --list` の global・system に出ず、City や他の道具が同じ環境変数を使うと上書きし合う。採らない

#### D: postStartCommand・postAttachCommand に移す

- 短所: `--skip-post-create` はこれらも飛ばす。依頼を満たさない。採らない

### (4) lefthook の扱い（L1 に決めた）

iteration 1 では Q1 として人に問う形にしたが、次の 3 つは上の「確かめた文脈」の事実だけから言えるので、要求を新しく作らずに L1 に決まる。

- L2 は、走らせる hook と道具の入れ方を作り話で決めることになる（依頼にも文脈にも無い）
- L3 は AGENTS.md の「投機的な実装はしない」に反する
- (5)(6) は (4) が無くても正しく作れる

#### L1（採る）: この PR では入れず、前提が無いことを mayor に返す

- 長所: 依頼の前提（入れる hook・依存）がこのリポジトリに無いことを、黙って補わない。自身の同期の設計が範囲外にした「dws に `lefthook.yml` を足す」を、別の決めとして扱える
- 短所: 依頼の (4) がこの PR で満たされない。dws に lefthook を入れるかは別の作業として決めてもらう

#### L2: この PR で dws に lefthook を入れる

`lefthook.yml` を足し、lefthook の道具を入れ（Feature・npm の global・`package.json` のどれか）、postCreateCommand.sh で `lefthook install` を走らせる。

- 長所: 依頼の文に最も近い
- 短所: どの hook を走らせるか（例: CI と同じ ShellCheck・markdownlint・sync の試し、配る正本の pre-commit の台本）が依頼にも文脈にも無く、作り話になる。道具の入れ方も決まっていない。自身の同期の設計の「やらないこと」と重なる。(5)(6) より大きい変更になる

#### L3: `lefthook.yml` があるときだけ `lefthook install` を走らせる行だけ足す

- 短所: 今は決して動かない行で、AGENTS.md の「投機的な実装はしない」に反する。道具も無いので動いても失敗する。採らない

## 設計

### 1. (6) git-spice の 2 つの設定を clone に入れる

`.devcontainer/postCreateCommand.sh` の `Setting up Git...` の中、`spice.submit.navigationComment false` の行に並べて、次の 2 行を足す。

```bash
git config --local spice.experiment.merge true
git config --local spice.merge.method squash
```

- 注記は PR #26 の「.git/config is shared by every worktree, so setting it once here is enough.」をそのまま使い、何のための設定か（git-spice の downstack merge を squash で使う）を 1 行で足す。tascon-backend の注記（「Native GitHub stacks and the merge commands of git-spice, merging by squash.」）に倣い、stacks を除いた文にする
- `spice.forge.github.stacks` は足さない

### 2. (5) 資格情報の helper と `~/.config/gh` を Local Feature に移す（方式 A）

- 新しいファイル: `.devcontainer/gh-git-credential/devcontainer-feature.json` と `.devcontainer/gh-git-credential/install.sh`
- `devcontainer-feature.json`: `id`（`gh-git-credential`。CLI は folder の名前を Feature の id に使うので、同じにする）・`version`・`name`・`description` と、`installsAfter` に `ghcr.io/devcontainers/features/common-utils`・`ghcr.io/devcontainers/features/git`・`ghcr.io/devcontainers/features/github-cli`。options は持たない
- `install.sh`（root で走る。`set -eu`）:
  - `${_REMOTE_USER_HOME}/.config/gh` を作り、作った `~/.config` と `~/.config/gh` を `${_REMOTE_USER}` の物にする（ボリュームの空の mount point の所有者になる。中身は持たない）
  - github.com・gist.github.com ごとに、`git config --system "credential.https://${host}.helper" ''` と `git config --system --add "credential.https://${host}.helper" '!gh auth git-credential'`。今の postCreateCommand.sh と同じ値で、`gh auth setup-git` が書く形
  - 今の postCreateCommand.sh の注記（ボリュームの mount point が root の物になる理由、ログイン前でも新しい clone が使える理由）を、移す先の行に移す
- `.devcontainer.json`: `features` に `"./.devcontainer/gh-git-credential": {}` を足す（この道を CLI が受け付けることは R1 で確かめた）
- `.devcontainer/postCreateCommand.sh`: `sudo chown -R ...` の行と資格情報の helper の `for` 文を消す。gh にログインしていないときの案内は残す（ログインの確かめは lifecycle の中でしか意味が無い）。`Setting up GitHub CLI...` の見出しは案内のために残す
- 方式 B（Dockerfile）は、実装で Local Feature が R1 の確かめと違う振る舞いをしたときだけの代わり。切り替えたら計画の Decision Log に書く

### 3. (4) lefthook: この PR では入れない（L1）

- この PR は (4) に触れない。`lefthook.yml`・lefthook の道具・依存の定義を足さず、postCreateCommand.sh に `lefthook install` の行も足さない
- 理由（「方式の比較 > (4) の扱い」の 3 つ）: dws には入れる hook の定義も道具も依存も無く、足せば作り話になる。設定があるときだけ走らせる行は投機的な実装になる。(5)(6) は (4) 無しで正しく作れる
- PR 本文に、(4) を入れていない理由（上の理由）と、mayor に返したことを書く
- mayor へのメール（City の決まり 2 の「足りない前提がある」依頼。1 通）。送るのは実装か PR の lane で、設計の pass は送らない。日本語で書く。入れること:
  - 何が足りないか: dws に入れる Git の hook の選び方（どの hook で何を走らせるか）・`lefthook.yml`・lefthook の道具の入れ方（Feature・npm・`package.json` など）
  - どの rig の話か: dev-workflow-shared
  - なぜ要るか: これらが無いと依頼の (4)（postCreateCommand.sh で lefthook の hook を入れる）を正しく作れない
  - どこまで要るか: (4) を作るには、上の決めが dws にマージされている（`lefthook.yml` と道具の入れ方が dws にある）必要がある
  - この PR はそれを待たずに (5)(6) で終えること

### 4. 確かめ方

- `bash -n` と ShellCheck を `.devcontainer/postCreateCommand.sh` と新しい `install.sh` にかける（CI の `shellcheck` と同じ）
- `install.sh` を一時のディレクトリで試す: `_REMOTE_USER`・`_REMOTE_USER_HOME` を一時の値にし、`GIT_CONFIG_SYSTEM` を一時のファイルに向けて走らせ、ディレクトリの所有者と、`git config --system --get-all credential.https://github.com.helper` が `''` と `!gh auth git-credential` の 2 つを順に返すことを見る（root が要る所は `sudo` で）
- postCreateCommand.sh の (6) は、一時の clone で走らせて（gh・sudo の行は (5) の移動で消えるので、残る行だけ）、`git config --local --get spice.experiment.merge` が `true`、`spice.merge.method` が `squash` になることを見る
- コンテナの build と `devcontainer up --skip-post-create` での確かめは、docker のある所でしかできない（R2）。PR の Testing に、行った確かめと、人に頼む確かめ（新しいボリュームで作り直したコンテナで `ls -ld ~/.config/gh` が `node` の物、`git config --get-all credential.https://github.com.helper` が 2 つの値、`git ls-remote` が gh のログインで通る）を分けて書く

## 受け入れの基準

- AC1（(6)）: `.devcontainer/postCreateCommand.sh` が `git config --local spice.experiment.merge true` と `git config --local spice.merge.method squash` を走らせる。`spice.forge.github.stacks` を書かない
- AC2（(5) helper）: 像の build で、github.com・gist.github.com の資格情報の helper が `''` と `!gh auth git-credential` の順で system の git の設定に入る。`--skip-post-create` で作ったコンテナでも `git config --get-all credential.https://github.com.helper` が その 2 つを返す
- AC3（(5) chown）: 新しい gh-config のボリュームで作ったコンテナ（`--skip-post-create` を含む）で、`~/.config/gh` が `remoteUser`（`node`）の物で、`gh auth login` がそこに書ける
- AC4: postCreateCommand.sh に資格情報の helper と `sudo chown` の行が残らず（1 か所で入れる）、ログインしていないときの案内は残る
- AC5: 変えたファイルが `.devcontainer.json`・`.devcontainer/` の下だけ。`.devcontainer-lock.json` は変わらない
- AC6: ShellCheck と markdownlint の CI（`checks`）が通る
- AC7（(4)）: (4) に触れない（`lefthook.yml`・lefthook の道具・依存・`lefthook install` の行を足さない）。PR 本文で (4) を入れていない理由を示し、設計 3 の中身の依頼のメールを mayor に 1 通送った
- AC8: ブランチが `chore/disable-git-spice-navigation-comment` の上に git-spice で積まれ、PR が 1 本

## 仮定（文脈で決まり、人に問わなかった点）

- A1: 「作り直したコンテナ」は、dws の `.devcontainer.json` を使って City が `devcontainer up --skip-post-create` で作るコンテナ（features の並びがこのセッションのコンテナと同じことから）。City の手順は変えられない前提で、dws の側の像の build で入れる
- A2: (6) は postCreateCommand.sh に入れれば足りる（依頼が「postCreateCommand.sh を直す」「clone に入れる」と言い、過去の記録も「コンテナを作るときに入れる。backend は postCreateCommand.sh」）。`.git/config` は作り直しで消えない
- A3: 資格情報の helper を global ではなく system に書いてよい。git の効き目は同じで、`~/.gitconfig` を像の build で作るより他の道具（dotfiles・common-utils）とぶつかりにくい
- A4: 前の版で root の物として作られ、中身のあるボリュームは無い（root の物のままでは gh が書けず、中身が入らない）。このセッションのボリュームは手で `node` の物にしてある

## 危うい点

- R1（確かめ済み）: devcontainer CLI は、根の `.devcontainer.json` からの Local Feature `./.devcontainer/gh-git-credential` を受け付ける。CLI のソース（`devcontainers/cli` の `src/spec-configuration/containerFeaturesConfiguration.ts`、`processFeatureIdentifier` の `file-path` の枝）は、道を `path.join(path.dirname(configPath), userFeatureId)` で解き、`path.relative(path.join(workspaceRoot, '.devcontainer'), 解いた道)` に `..` があるときだけ拒む。根の `.devcontainer.json` では `path.dirname(configPath)` が workspace の根なので、解いた道は根の下の `.devcontainer/gh-git-credential`、相対は `gh-git-credential` で通る。id は folder の名前（`path.basename`）。`./` で始まる id は lock を引かない（`.devcontainer-lock.json` は変わらない）。実際に build での確かめは R2 のとおり人に頼む
- R2: 実装の lane のコンテナに docker が無く、像の build と作り直しを試せない。台本の単体の確かめまでを lane で行い、コンテナでの確かめは PR の Testing で人に頼む
- R3: 空の既存のボリュームに、像のディレクトリの所有者が写るか（Docker は空のボリュームに像の中身と所有者を写す）。写らない場合でも、空の root の物のボリュームは今の postCreateCommand.sh の `sudo chown` と同じく一度直せば残る。AC3 は新しいボリュームで確かめる

## 残る問い（人の答えが要る）

無し。iteration 1 の Q1（(4) lefthook）は「(4) の扱い」で L1 に決めて閉じた（下の記録）。

### 閉じた問いの記録: Q1（iteration 1）

- **Q1（(4) lefthook）**: dws の根には `lefthook.yml` も依存の定義（`package.json` など）も無く、Dev Container に lefthook の道具も入っていません（自身の同期の設計 `feat/sync-shared-files-into-itself` は「dws に `lefthook.yml` を足して Git の hook を動かすこと」を範囲外にしています）。そのため、postCreateCommand.sh で `lefthook install` を走らせても入れる hook がありません。(4) をどう扱いますか？
  - L1（推し）: この PR では (4) を入れず、dws に lefthook を入れるかは別の作業として決める
  - L2: この PR で dws に lefthook を入れる。その場合、pre-commit などで走らせる hook（例: CI と同じ ShellCheck・markdownlint・sync の試し）と、lefthook の道具の入れ方（Feature・npm・`package.json`）を指定してください
  - 閉じ方（iteration 2）: dws-opn の差し戻しに従い、L1 を設計の決めとした。根拠は「(4) の扱い」の 3 つで、どれも確かめた事実から言え、要求を新しく作らない。dws に lefthook を入れるかの判断は、設計 3 の mayor へのメールで別の作業に回す

## autonomous の承認の根拠

- 答えの出ていない問いが無い: Q1 は確かめた事実から L1 に決まる（上の記録）。ほかに人に問う点は無く、文脈で決まる点は「仮定」A1-A4 に書いた
- placeholder が無い: Local Feature の名前を `gh-git-credential` に決めた
- 要求を作らずに進める文脈がある: (5)(6) の値（helper の 2 つの値・`spice.experiment.merge true`・`spice.merge.method squash`）は依頼と今の postCreateCommand.sh・tascon-backend の形から決まる。(5) の入れ方（方式 A）は CLI のソース（R1）と `--skip-post-create` の振る舞いから決まる

## 改訂の記録

- iteration 1（dws-8m3）: (5)(6) を設計。(4) は Q1 として人に問い、unapproved
- iteration 2（dws-5rnf）: dws-opn の差し戻し（`design-approval.md`）の 3 点を直した
  1. Q1 を L1 に決めて閉じた。設計 3・やらないこと・AC7・Approval status・checklist 3/5 を直し、mayor への依頼のメールの中身と送る lane を書いた
  2. Local Feature の名前の placeholder を `gh-git-credential` に決め、すべて置き換えた
  3. R1 を CLI のソースで確かめ、結果を書いた（方式 B は実装で違う振る舞いが出たときだけの代わり）
- (5)(6) の設計・方式 A-D・AC1-AC6・AC8・確かめ方は、dws-opn が書き直し不要とした内容をそのまま残した
