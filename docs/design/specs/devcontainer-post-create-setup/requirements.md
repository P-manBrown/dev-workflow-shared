---
schema: gc.build.requirements.v1
workflow:
  id: dws-s75
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-brainstorming
producer:
  formula: superpowers-brainstorming
  stage: write-requirements-spec
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/devcontainer-post-create-setup/design-candidate.md
      hash: sha256:7588a98c5be3477fc2b38c9da3e6874f96f62a7533cfb99f687537308e193889
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: docs/design/specs/devcontainer-post-create-setup/brainstorming/design-approval.md
      hash: sha256:1a100491d2fc181099c68f3bb8862d86f1937753cf121d9f6c5f152804d8e138
    - path: beads/dws-nwl
      hash: bead:dws-nwl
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
      status: deferred
      rationale: 依頼の (4)（lefthook の hook）は前提が dws に無いのでこの PR では作らない。作るかは REQ-008 のメールで mayor に返した別の作業で決める（採る設計 3）
    - id: REQ-008
      status: covered
    - id: REQ-009
      status: covered
---

# Requirements: dws 自身の Dev Container の作り方を直す（仕事 2）

- Workflow root: dws-s75（superpowers-build）／依頼: dws-nwl（human→mayor のメール mc-wisp-jpc7 の「仕事 2」）
- 元の設計: `docs/design/specs/devcontainer-post-create-setup/design-candidate.md`（iteration 2、autonomous で承認。判定は同じ所の `design-approval.md`）
- 書いた lane: dws-zpf（`requirements.write-requirements-spec`、written-spec loop の iteration 1、attempt 1）
- 写し: `docs/superpowers/specs/` には写さない。dws の設計の文書の置き場は `docs/design/specs/` で、`docs/superpowers/` は無い。また実装は `main` ではなく土台のブランチの上の別のブランチで行うので、この lane が `main` の作業木に文書を足すのは安全でない。正本はこのファイル（`gc.build.requirements_path`）だけ

## Problem Statement

dws（dev-workflow-shared）自身の Dev Container は、git の資格情報の helper（`gh auth git-credential`）と `~/.config/gh`（gh-config のボリューム）の所有者の直しを `postCreateCommand.sh` でしか入れていない。City は devcontainer CLI の `up --skip-post-create` でコンテナを作り直すので、そのコンテナでは `postCreateCommand.sh` が走らず、gh のログインで git が push・fetch できず、ボリュームが root の物のままで `gh auth login` が書けない。

また、git-spice 0.33 の downstack merge に要る 2 つの設定（`spice.experiment.merge true`・`spice.merge.method squash`）が clone に入らない。

依頼の (4)（lefthook の hook を入れる）は、入れる hook の定義・lefthook の道具・依存の定義が dws に無いため、この作業では作れない。

### 依頼の原文（dws-nwl の「仕事 2」）

> 仕事 2（PR 2。土台: ブランチ chore/disable-git-spice-navigation-comment（dws の PR #26）の上に積む）
> dws の .devcontainer/postCreateCommand.sh（dws 自身の Dev Container）を直す。
> (4) lefthook の hook を入れる（今は gh の設定だけで、依存の install も lefthook install もしない）。
> (5) 作り直したコンテナ（devcontainer CLI の --skip-post-create で作られ、postCreateCommand が動かない）にも、git の資格情報の helper（gh auth git-credential）と、~/.config/gh（gh-config のボリューム）の chown が入るようにする。
> (6) git-spice の 2 つの設定を clone に入れる: git config --local spice.experiment.merge true と git config --local spice.merge.method squash（git-spice 0.33 の downstack merge に要る。spice.forge.github.stacks は既定が true なので足さない）。

### 制約

- 作業は PR #26 のブランチ `chore/disable-git-spice-navigation-comment` の上に git-spice で積む 1 本のブランチ・1 本の PR（City の決まり 1）
- 変えてよいのは dws 自身の Dev Container の物（`.devcontainer.json`・`.devcontainer/` の下）だけ。`files/all/` の正本・同期・CI は触らない
- 台本は CI の ShellCheck（`git ls-files '*.sh'` の全部）を、Markdown は markdownlint を通る
- 実装の lane のコンテナには docker が無い。像の build と `devcontainer up --skip-post-create` は lane では試せない
- AGENTS.md の「シンプル最優先」「外科的変更」: 依頼の (5)(6) と (4) を入れない説明に直接つながる行だけを変える

### 仮定（文脈で決まり、人に問わなかった点）

- A1: 「作り直したコンテナ」は、dws の `.devcontainer.json` を使って City が `devcontainer up --skip-post-create` で作るコンテナ。City の手順は変えず、dws の側の像の build で入れる
- A2: (6) は `postCreateCommand.sh` に入れれば足りる。`.git/config` は clone の作業木のボリュームの上にあり、コンテナを作り直しても残る
- A3: 資格情報の helper は global（`~/.gitconfig`）ではなく system（`/etc/gitconfig`）に書いてよい。git の効き目は同じ
- A4: 前の版で root の物として作られ、中身のある gh-config のボリュームは無い

## W6H

| 問い | 答え |
|------|------|
| Who（誰が使うか） | dws の Dev Container で作業する人と City の agent（`remoteUser` は `node`） |
| Whom（誰のためか） | dws で git-spice のスタックを push・merge し、gh で PR を作る人と agent |
| What（何を変えるか） | (6) `postCreateCommand.sh` に git-spice の 2 つの設定を足す。(5) 資格情報の helper と `~/.config/gh` の所有者を、dws の中の Local Feature `gh-git-credential` に移して像の build で入れる。(4) は入れず、理由を PR 本文に書き mayor に返す |
| When（いつ効くか） | (5) は像の build のとき（`--skip-post-create` でも普通の作り方でも）。(6) は postCreateCommand が走るとき（一度入れれば clone に残る） |
| Where（どこを変えるか） | `.devcontainer.json`、`.devcontainer/postCreateCommand.sh`、新しい `.devcontainer/gh-git-credential/devcontainer-feature.json`・`.devcontainer/gh-git-credential/install.sh` |
| Why（なぜ） | 作り直したコンテナで gh のログインによる git の認証と `gh auth login` が効かないのを直すため。git-spice 0.33 の downstack merge を squash で使うため |
| How（どう作るか） | 方式 A（Local Feature）。`install.sh` が root で `${_REMOTE_USER_HOME}/.config/gh` を作って `${_REMOTE_USER}` の物にし、`git config --system` で helper を入れる。方式 B（Dockerfile）は、Local Feature が R1 の確かめと違う振る舞いをしたときだけの代わり |

## User Stories

- US-1: dws の Dev Container を `--skip-post-create` で作り直した人・agent として、gh にログインすれば `git push`・`git fetch` が gh の資格情報で通ってほしい。postCreateCommand が走らなくても GitHub に書けるようにするため（REQ-002）
- US-2: 新しい gh-config のボリュームで作ったコンテナの利用者として、`gh auth login` が `~/.config/gh` に書けてほしい。ログインのたびに `sudo chown` を手で走らせなくて済むようにするため（REQ-003）
- US-3: dws でスタックの PR をマージする人・agent として、git-spice の downstack merge が squash で使えてほしい。マージの前提の設定を手で入れずに済むようにするため（REQ-001）
- US-4: PR をレビューする人として、依頼の (4) が入っていない理由と、その判断がどこに回されたかを PR 本文で知りたい。満たされていない依頼を見落とさないため（REQ-007・REQ-008）

## Technical Stories

- TS-1: Dev Container の保守者として、資格情報の helper と `~/.config/gh` の所有者を入れる所を 1 か所（Local Feature の `install.sh`）にしたい。`postCreateCommand.sh` と像の両方に同じ設定が散らばらないようにするため（REQ-002・REQ-003・REQ-004）
- TS-2: Dev Container の保守者として、Local Feature を `installsAfter` で common-utils・git・github-cli の後に入れたい。git Feature が入れた git の system の設定（`/etc/gitconfig`）に書くため（REQ-002）
- TS-3: Dev Container の保守者として、`image` と `.devcontainer-lock.json` を変えずに済ませたい。Local Feature（`./` で始まる id）は lock に入らないので、固定した版を動かさずに済むため（REQ-005）

### 採る設計（design.md の「設計」1-3 の要約）

1. (6): `.devcontainer/postCreateCommand.sh` の `Setting up Git...` の中、`git config --local spice.submit.navigationComment false` の行に並べて、次の 2 行を足す。注記は PR #26 の「.git/config is shared by every worktree, so setting it once here is enough.」を使い、git-spice の downstack merge を squash で使うための設定だと 1 行で足す（tascon-backend の注記に倣い、stacks を除いた文）。`spice.forge.github.stacks` は足さない

   ```bash
   git config --local spice.experiment.merge true
   git config --local spice.merge.method squash
   ```

2. (5): Local Feature `gh-git-credential`
   - `.devcontainer/gh-git-credential/devcontainer-feature.json`: `id` は `gh-git-credential`（CLI は folder の名前を id に使うので同じにする）。`version`・`name`・`description` を持ち、`installsAfter` は `ghcr.io/devcontainers/features/common-utils`・`ghcr.io/devcontainers/features/git`・`ghcr.io/devcontainers/features/github-cli`。options は持たない
   - `.devcontainer/gh-git-credential/install.sh`（root で走る。`set -eu`）:
     - `${_REMOTE_USER_HOME}/.config/gh` を作り、作った `~/.config` と `~/.config/gh` を `${_REMOTE_USER}` の物にする（中身は持たない）
     - github.com・gist.github.com ごとに、`git config --system "credential.https://${host}.helper" ''` と `git config --system --add "credential.https://${host}.helper" '!gh auth git-credential'`
     - 今の `postCreateCommand.sh` の注記（ボリュームの mount point が root の物になる理由、ログイン前でも新しい clone が使える理由）を、移す先の行に移す
   - `.devcontainer.json`: `features` に `"./.devcontainer/gh-git-credential": {}` を足す
   - `.devcontainer/postCreateCommand.sh`: `sudo chown -R ...` の行と資格情報の helper の `for` 文を消す。`Setting up GitHub CLI...` の見出しと、gh にログインしていないときの案内は残す
   - 実装で Local Feature が R1 と違う振る舞いをしたときだけ方式 B（`image` をやめて Dockerfile の `RUN` で同じことをする）に切り替え、計画の Decision Log に書く
3. (4): この PR では入れない（design.md の L1）。理由は、入れる hook の定義・道具・依存が dws に無く足せば作り話になること、設定があるときだけ走らせる行は投機的な実装になること、(5)(6) は (4) 無しで正しく作れること

## Behavior Requirements

| ID | 要求 |
|----|------|
| REQ-001 | `.devcontainer/postCreateCommand.sh` が clone に `git config --local spice.experiment.merge true` と `git config --local spice.merge.method squash` を入れる。`spice.forge.github.stacks` は書かない |
| REQ-002 | 像の build で、github.com・gist.github.com の資格情報の helper が、`''` と `!gh auth git-credential` の順で system の git の設定に入る。`--skip-post-create` で作ったコンテナでも `git config --get-all credential.https://github.com.helper` がその 2 つを順に返す |
| REQ-003 | 像の build で `${_REMOTE_USER_HOME}/.config/gh`（と、作った `~/.config`）が `remoteUser`（`node`）の物になる。新しい gh-config のボリュームで作ったコンテナ（`--skip-post-create` を含む）で、`~/.config/gh` が `node` の物で、`gh auth login` がそこに書ける |
| REQ-004 | `.devcontainer/postCreateCommand.sh` に資格情報の helper の行と `sudo chown` の行が残らない（入れる所は Local Feature の 1 か所）。gh にログインしていないときの案内は残る |
| REQ-005 | Dev Container の振る舞いのために変えるファイルは `.devcontainer.json` と `.devcontainer/` の下だけ。`image` と `.devcontainer-lock.json` は変わらない。ほかに PR に入ってよいのは、この作業の計画と spec の文書（`docs/design/plans/active/devcontainer-post-create-setup.md` と `docs/design/specs/devcontainer-post-create-setup/` の下。PR #10 と同じく dws は計画と spec を PR に入れる）だけ |
| REQ-006 | ShellCheck と markdownlint の CI（`checks`）が通る |
| REQ-007 | 依頼の (4)（lefthook の hook を入れる）は、この PR では作らない。`lefthook.yml`・lefthook の道具・依存の定義・`lefthook install` の行を足さない。作るかは mayor に返した別の作業で決める |
| REQ-008 | PR 本文に (4) を入れていない理由を書く。実装か PR の lane が、mayor に「足りない前提がある」依頼のメールを日本語で 1 通送る（中身は下の「mayor へのメール」） |
| REQ-009 | ブランチは `chore/disable-git-spice-navigation-comment` の上に git-spice で積んだ 1 本で、PR は 1 本 |

### mayor へのメール（REQ-008 の中身）

送るのは実装か PR の lane。この lane と設計の lane は送らない。入れること:

- 何が足りないか: dws に入れる Git の hook の選び方（どの hook で何を走らせるか）・`lefthook.yml`・lefthook の道具の入れ方（Feature・npm・`package.json` など）
- どの rig の話か: dev-workflow-shared
- なぜ要るか: これらが無いと依頼の (4)（`postCreateCommand.sh` で lefthook の hook を入れる）を正しく作れない
- どこまで要るか: 上の決めが dws にマージされている（`lefthook.yml` と道具の入れ方が dws にある）こと
- この PR はそれを待たずに (5)(6) で終えること

## Example Mapping

### 規則 1: 資格情報の helper は像に入り、作り方に依らず効く（REQ-002・REQ-004）

- 例 1-1: `devcontainer up --skip-post-create` で作ったコンテナで `git config --get-all credential.https://github.com.helper` を走らせる → 1 行目が空、2 行目が `!gh auth git-credential`
- 例 1-2: 同じコンテナで `git config --show-origin --get-all credential.https://gist.github.com.helper` → 2 つの値がどちらも `file:/etc/gitconfig` から来る
- 例 1-3: 変えた後の `postCreateCommand.sh` を `grep -E 'credential|sudo chown'` で見る → 何も出ない
- 例 1-4: gh にログインしていないコンテナで postCreateCommand が走る → 今と同じログインの案内が出る

### 規則 2: 新しい gh-config のボリュームは `node` の物で作られる（REQ-003）

- 例 2-1: 新しい gh-config のボリュームで `--skip-post-create` のコンテナを作り、`ls -ld ~/.config/gh` → 所有者が `node`
- 例 2-2: そのコンテナで `gh auth login` → `~/.config/gh/hosts.yml` が書け、続く `git ls-remote origin` が gh のログインで通る
- 例 2-3: 前の版で作られた、空で root の物のボリュームを使い続ける場合（R3）→ 像の所有者が写らないことがある。そのときは今の `sudo chown` と同じく一度直せば残る。AC は新しいボリュームで確かめる

### 規則 3: git-spice のマージの設定は clone に入り、stacks は足さない（REQ-001）

- 例 3-1: 一時の clone で変えた後の `postCreateCommand.sh` の Git の節を走らせる → `git config --local --get spice.experiment.merge` が `true`、`git config --local --get spice.merge.method` が `squash`
- 例 3-2: 同じ clone で `git config --local --get spice.forge.github.stacks` → 何も返さない（終了コード 1）
- 例 3-3: 同じ clone の別の worktree で `git config --get spice.merge.method` → `squash`（`.git/config` は worktree の間で共有）

### 規則 4: (4) は入れず、理由と行き先を示す（REQ-007・REQ-008）

- 例 4-1: PR の diff → `lefthook.yml`・`package.json`・`lefthook install` の行が無い
- 例 4-2: PR 本文 → (4) を入れていない理由（hook の定義・道具・依存が dws に無い）と、mayor に返したことが書かれている
- 例 4-3: mayor の受け取ったメール → 上の「mayor へのメール」の 5 点が日本語で書かれた 1 通

### 問い

無し（下の Open Questions）。

## Acceptance Criteria

| AC | 基準 | 要求 |
|----|------|------|
| AC1 | `.devcontainer/postCreateCommand.sh` が `git config --local spice.experiment.merge true` と `git config --local spice.merge.method squash` を走らせる。`spice.forge.github.stacks` を書かない | REQ-001 |
| AC2 | 像の build で、github.com・gist.github.com の資格情報の helper が `''` と `!gh auth git-credential` の順で system の git の設定に入る。`--skip-post-create` で作ったコンテナでも `git config --get-all credential.https://github.com.helper` がその 2 つを返す | REQ-002 |
| AC3 | 新しい gh-config のボリュームで作ったコンテナ（`--skip-post-create` を含む）で、`~/.config/gh` が `remoteUser`（`node`）の物で、`gh auth login` がそこに書ける | REQ-003 |
| AC4 | `postCreateCommand.sh` に資格情報の helper と `sudo chown` の行が残らず（1 か所で入れる）、ログインしていないときの案内は残る | REQ-004 |
| AC5 | 変えたファイルが `.devcontainer.json`・`.devcontainer/` の下と、この作業の計画と spec の文書（REQ-005）だけ。`.devcontainer-lock.json` は変わらない | REQ-005 |
| AC6 | ShellCheck と markdownlint の CI（`checks`）が通る | REQ-006 |
| AC7 | (4) に触れない（`lefthook.yml`・lefthook の道具・依存・`lefthook install` の行を足さない）。PR 本文で (4) を入れていない理由を示し、REQ-008 の中身の依頼のメールを mayor に 1 通送った | REQ-007・REQ-008 |
| AC8 | ブランチが `chore/disable-git-spice-navigation-comment` の上に git-spice で積まれ、PR が 1 本 | REQ-009 |

### 確かめ方（testing expectations）

lane の中で行う:

- `bash -n` と ShellCheck を `.devcontainer/postCreateCommand.sh` と `.devcontainer/gh-git-credential/install.sh` にかける（CI の `shellcheck` と同じ）
- `install.sh` を一時のディレクトリで試す: `_REMOTE_USER`・`_REMOTE_USER_HOME` を一時の値にし、`GIT_CONFIG_SYSTEM` を一時のファイルに向けて走らせる（root が要る所は `sudo`）。作ったディレクトリの所有者と、`git config --system --get-all credential.https://github.com.helper`（gist.github.com も）が `''` と `!gh auth git-credential` を順に返すことを見る
- 変えた後の `postCreateCommand.sh` の Git の節を一時の clone で走らせ、例 3-1・3-2 を見る
- `git diff --name-only chore/disable-git-spice-navigation-comment...HEAD` が `.devcontainer.json`・`.devcontainer/` の下と、この作業の計画と spec の文書（REQ-005）だけを返すことを見る（AC5）
- markdownlint を PR に入れる Markdown（計画と spec の文書）にかける

人に頼む（docker のある所でしかできない。R2）。PR の Testing に、行った確かめと分けて書く:

- 新しい gh-config のボリュームで `devcontainer up --skip-post-create` したコンテナで、`ls -ld ~/.config/gh` が `node` の物であること
- 同じコンテナで `git config --get-all credential.https://github.com.helper` が 2 つの値を返すこと
- 同じコンテナで `gh auth login` の後に `git ls-remote origin` が通ること

### Coverage

| ID | Status | 満たす所 |
|----|--------|----------|
| REQ-001 | covered | 採る設計 1、AC1 |
| REQ-002 | covered | 採る設計 2、AC2 |
| REQ-003 | covered | 採る設計 2、AC3 |
| REQ-004 | covered | 採る設計 2、AC4 |
| REQ-005 | covered | 採る設計 2（`image` を変えず Local Feature）、AC5 |
| REQ-006 | covered | 確かめ方、AC6 |
| REQ-007 | deferred | 採る設計 3。作るかは mayor に返した別の作業で決める |
| REQ-008 | covered | mayor へのメール、AC7 |
| REQ-009 | covered | 制約、AC8 |

## Out Of Scope

- 仕事 1（共通の git-spice-workflow の SKILL.md）・仕事 3（plan-completion の ✅）
- `spice.forge.github.stacks` を足すこと（依頼が足さないと決めている）
- (4) lefthook の hook を入れること（`lefthook.yml`・lefthook の道具・依存・`lefthook install` の行）。前提がこのリポジトリに無いため mayor に返す（REQ-007・REQ-008）
- 配る先（tascon-backend・tascon-frontend・devcontainer-features）の Dev Container を直すこと
- `files/all/` の正本・同期の仕組み・CI の workflow を変えること
- City がコンテナを作る手順（`--skip-post-create` を使うこと自体）を変えること
- `--skip-post-create` のコンテナで、新しい clone に (6) の設定を入れること（依頼は (5) だけを作り直したコンテナに求めている。`.git/config` は clone に残る）
- gh へのログインを自動にすること
- 前の版で root の物として作られ、中身のあるボリュームを直すこと（A4）

## Open Questions

無し。design.md の iteration 1 の Q1（(4) lefthook）は、確かめた事実から L1（この PR では入れない）に決めて閉じた（REQ-007）。dws に lefthook を入れるかの判断は、REQ-008 のメールで mayor に回す。

### 危うい点（問いではないが、実装と確かめで気にかけること）

- R1（確かめ済み）: devcontainer CLI は、根の `.devcontainer.json` からの Local Feature `./.devcontainer/gh-git-credential` を受け付ける（`devcontainers/cli` の `processFeatureIdentifier` の `file-path` の枝は、解いた道の `.devcontainer/` からの相対に `..` があるときだけ拒む）。id は folder の名前。`./` で始まる id は lock を引かない。実際の build での確かめは R2 のとおり人に頼む
- R2: 実装の lane のコンテナに docker が無く、像の build と作り直しを試せない。台本の単体の確かめまでを lane で行い、コンテナでの確かめは PR の Testing で人に頼む
- R3: 空の既存のボリュームに像のディレクトリの所有者が写るかは Docker の振る舞いに依る。写らない場合でも一度直せば残る。AC3 は新しいボリュームで確かめる
