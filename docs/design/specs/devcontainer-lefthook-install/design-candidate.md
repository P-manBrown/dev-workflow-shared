---
artifact: design-candidate
target: devcontainer-lefthook-install
root_bead: dws-5621j
work_bead: dws-36fd
iteration: 1
approval_mode: autonomous
---
# 設計の候補: dws 自身の Dev Container に lefthook の hook を入れる（仕事 2 の (4)）

## Superpowers checklist（1-5）の状態

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | プロジェクトの文脈を調べる | done | 「確かめた文脈」「過去の記録」 |
| 2 | 見た目の問いがあるか／Visual Companion | done（申し出ない） | 問いは設定ファイルとシェルの中身だけで、見た目の問いが無い |
| 3 | 確かめの問い（1 つずつ） | done（人に問う点無し） | autonomous なので答えを作らない。決めた点はどれも下の文脈から言える（「autonomous の承認の根拠」） |
| 4 | 2-3 の方式と長所・短所・推し | done | 「方式の比較」の軸 1-3 |
| 5 | 推す設計を節に分けて示す | done | 「設計」の 1-6 |

## 依頼（求める結果）

dws-36fd（人の依頼 mc-wisp-jpc7 の「仕事 2」の (4) だけ）:

> dws の .devcontainer/postCreateCommand.sh（dws 自身の Dev Container）を直す。
> (4) lefthook の hook を入れる（今は gh の設定だけで、依存の install も lefthook install もしない）。

mayor の補足（2026-12-22）: 土台は `build/devcontainer-git-spice-merge`（PR #28、未マージ。(5)(6) はそこで済み）。(4) だけを行う。main は PR #31・#33 が入り、計画と仕様を `docs/design/` に置く。土台は積み直すまで古い置き場のままのことがある。この build の設計と計画は `docs/design/` の下（artifact_root・plan_path）に置く。

## 確かめた文脈

### 土台と main

- 土台 `origin/build/devcontainer-git-spice-merge`（PR #28、base は PR #26 `chore/disable-git-spice-navigation-comment`、PR #26 の base は main）は、今の `origin/main`（e56673d）を含まない。PR #26・#28 はどちらも OPEN
- 土台の `.devcontainer/postCreateCommand.sh` は `Setting up Git...`（git-spice の 3 つの `--local` 設定）と `Setting up GitHub CLI...`（未ログインの案内だけ）の 2 節。依存の install も `lefthook install` も無い
- 土台の `.devcontainer.json`: 像 `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`、features に common-utils・git・git-spice・github-cli・Local Feature `gh-git-credential`・bun・claude-code・claude-mem・codex・rtk。lefthook の Feature は無い
- main は PR #31（自身を同期の配る先にする）で、同期の写し `.lefthook/pre-commit/check-docs.sh`・`check-links.sh`・`check-plan-completion.sh`・`lib/index.sh` と `.claude/skills/plan-completion/scripts/lib/markdown.jq` を根に持つ。土台にはこれらが無い（土台は #31 より前）
- どのブランチの根にも `lefthook.yml`・`package.json` は無い。`.gitignore`（main）は `/.claude/settings.local.json` と `/.claude/hook-state/` だけ
- `.markdownlint-cli2.jsonc` の `ignores` は `**/node_modules/**` を含む。CI の ShellCheck は `git ls-files '*.sh'` だけを見る

### 同期の写しの hook の台本

- `check-links.sh`・`check-plan-completion.sh` は「run from lefthook pre-commit」と書かれ、index（`git show :<path>`）だけを読む。jq が無いと exit 1。`check-plan-completion.sh` の注記は「lefthook runs it only for commits that touch docs/design/」
- `check-docs.sh` は作業木の `docs/tech-debt`・`docs/decisions`・`docs/design/plans`・`ARCHITECTURE.md` を見る。Claude Code の hook `check-docs-hook.sh` からも呼ばれる（Edit・Write の後）
- PR #7（これらを配り始めた PR）の本文: 「Each repository keeps its own `lefthook.yml`.」。`lefthook.yml` は配る物ではなく、各リポジトリが持つ
- jq は common-utils が入れる（このコンテナで `/usr/bin/jq`）。`scripts-authoring.md` の「明示的に入れてある道具」に当たる

### 配る先の今の形（台本の正本の元）

- tascon-backend（台本の元。PR #7 は tascon-backend@4c79d39 から写した）の `lefthook.yml`:
  - `pre-commit.jobs`: `bash .lefthook/pre-commit/check-plan-completion.sh`（glob `docs/design/**`）、`bash .lefthook/pre-commit/check-links.sh`、台本の試し 2 つ（`.lefthook/pre-commit/tests/run.sh`、`.claude/skills/plan-completion/scripts/tests/run.sh`）。どれも `fail_text: 'Read the report above.'`
  - `pre-push.jobs`: `bash .lefthook/pre-commit/check-docs.sh`（glob `ARCHITECTURE.md`・`docs/*.md`・`docs/**/*.md`）
  - ほかに、そのリポジトリだけの `commands`（rubocop・htmlbeautifier・protect-branch・debride・check-git-clean）
- tascon-frontend の `lefthook.yml` は `min_version: 2.0.0`、`check-docs.sh` を pre-commit で古い置き場（`.claude/plans/**` など）の glob 付きで走らせる
- 道具の入れ方: backend は Gemfile の gem、frontend は `package.json` の devDependency `@evilmartians/lefthook`（`^2.0.4`）。どちらも postCreateCommand.sh の最後の節 `echo 'Setting up Lefthook...'` で `bin/bundle exec lefthook install`／`yarn lefthook install` を走らせる
- npm の `@evilmartians/lefthook` の今の版は 2.3.3（`postinstall` は `node postinstall.js`）。このコンテナには node 22.16.0・npm・bun 1.4.4 がある。lefthook は無い

## 過去の記録（AGENTS.md「過去の記録を必ず確認する」）

- **PR #28 の設計**（`docs/design/specs/devcontainer-post-create-setup/design-candidate.md`、dws-s75）: (4) を L1「この PR では入れず、前提が無いことを mayor に返す」に決めた。理由は「dws に入れる hook の定義も道具も依存も無く、足せば作り話になる」「`lefthook.yml` があるときだけ走らせる行は投機的な実装」。mayor へのメール（`gc.build.lefthook_request_mail_sent` 2026-12-19）で、足りない物を「入れる hook の選び方・`lefthook.yml`・道具の入れ方」と返した
  - 今回との関係: L1 の理由のうち「入れる hook の定義が dws に無い」は、PR #31 で `.lefthook/pre-commit/*.sh` の写しが main に入り、変わった。mayor はこの bead（dws-36fd）を dws-wqrd（自身の同期）の完了を待ってから流した。L2（入れる）が退けられたのは前提が無かったからで、失敗した方式ではない。今回の設計は L2 にあたるが、前の理由（作り話になる）を下の文脈で解消して出す
  - L3（設定があるときだけ `lefthook install`）は今回も採らない（`lefthook.yml` をこの PR で足すので条件が要らない）
- **自身の同期の設計**（main の `docs/design/specs/dws-design-docs-and-self-sync/design-candidate.md`・`requirements.md`）: 「dws に `lefthook.yml` を足して Git の hook を動かすこと」を **やらないこと** に入れた（写しの `.lefthook/` は `check-docs-hook.sh` からだけ使う）。範囲外にしただけで、退けた方式ではない。今回の人の依頼 (4) がその作業にあたる
- **`shared-checks-distribution.md`**: 配る経路は `files/all/` を manifest の `copy` で写す 1 つ。今回は配る物を足さない（`lefthook.yml` と道具はこのリポジトリだけの物）ので、この決定に触れない
- dws のどの記録にも、lefthook の道具の入れ方（Feature・npm・package.json）を退けた記録は無い

## 制約

- AGENTS.md: 依頼範囲の外を足さない、投機的な実装をしない、既存の形に合わせる、変えた行がすべて依頼に結びつく
- `hooks-authoring.md`（`paths` に `lefthook.yml`・`.lefthook/**`）: Git の hook で直させる道具は安全な直しだけ。作成・変更したら、発火すべき場面と発火すべきでない場面をコミット前に確かめる
- `scripts-authoring.md`: 台本・hook は、環境で明示的に入れてある道具だけを使う（features、像、common-utils、パッケージの管理ファイル）
- 写し（`.lefthook/`・`.claude/` の共通ファイル）はこのリポジトリでも直さない（`sync-this-repository-itself.md` の Consequences）
- City の決まり 1: 1 つの計画を 1 つの PR にする。土台がマージされていない間は土台の上につなげる
- City の決まり 2: 範囲の外の作業は自分の PR に入れず、mayor に 1 通のメールで返す
- docker はこの環境に無い。コンテナの build・作り直しは人が確かめる

## やらないこと

- 配る物（`files/all/`・manifest）を変えること。`lefthook.yml` を配る物にすること
- 写しの `.lefthook/pre-commit/*.sh` を直すこと
- CI の確かめ（ShellCheck・markdownlint・sync の試し・共通の台本の試し）を Git の hook にも足すこと
- 配る先にある、そのリポジトリだけの hook（protect-branch・check-git-clean など）を dws に足すこと
- 台本の試しの job（backend の `.lefthook/pre-commit/tests/run.sh`・`plan-completion/scripts/tests/run.sh`）。dws には写しの側に試しが無く、試しは `files/all/` の側で CI が走らせる
- lefthook を Feature で入れること（下の T2・T3）
- `--skip-post-create` で作ったコンテナに hook を入れること（(5) と違い、依頼は postCreateCommand.sh の (4) だけ）
- PR #26・#28 を main の上に積み直すこと、#28 の置き場（`.claude/plans`・`.claude/specs`）を `docs/design/` に移すこと（#28 の作業。設計 5 で mayor に返す）

## 方式の比較

### 軸 1: lefthook の道具の入れ方

#### T1（推す）: 根に `package.json` を置き、devDependency に `@evilmartians/lefthook` を入れる。postCreateCommand.sh で `npm ci` と `npx lefthook install`

- 長所: 依頼の文「依存の install も lefthook install もしない」の 2 つにそのまま当たる。tascon-frontend と同じ形（package の名前・`Setting up Lefthook...` の節）。版は lockfile で固定され、npm で上げられる。像は node の像で npm は初めからある
- 短所: 根に `package.json`・`package-lock.json` が増え、作業木に `node_modules/` ができる（`.gitignore` に足す）。`npm ci` は postCreate で registry に繋ぐ

#### T2: Local Feature（`gh-git-credential` と同じ形）で lefthook のバイナリを版と sha256 を固定して入れる

- 長所: `package.json` が要らない。`--skip-post-create` のコンテナにも道具が入る。CI の ShellCheck と同じ固定の仕方
- 短所: 配る先のどちらにも前例が無い。アーキテクチャ（amd64・arm64）ごとの取得と sha256 を書き、版を手で上げ続ける。依頼の「依存の install」に当たる物が無い。`lefthook install` は結局 postCreate で走らせる。採らない

#### T3: devcontainers-extra の Feature `lefthook-asdf`

- 短所: asdf ごと入る。dws の features の作者（devcontainers・P-manBrown）の外の、道具の管理の層が増える。採らない

#### T4: postCreateCommand.sh で `npm install -g` する

- 短所: 版も lockfile も無く、作り直すたびに違う版が入りうる。採らない

### 軸 2: 走らせる hook

#### H1（推す）: dws にある hook の台本（同期の写し `.lefthook/pre-commit/*.sh`）を、台本の元の tascon-backend と同じ hook・glob で走らせる

- `pre-commit`: `check-plan-completion.sh`（glob `docs/design/**`）と `check-links.sh`
- `pre-push`: `check-docs.sh`（glob `ARCHITECTURE.md`・`docs/*.md`・`docs/**/*.md`）
- 長所: 「lefthook の hook」の中身が dws に既にある物だけで決まり、作り話にならない（前の L1 の理由を解く）。台本の注記（「run from lefthook pre-commit」「only for commits that touch docs/design/」）と合う。台本の元と同じ置き方で、配る先と揃う
- 短所: CI の確かめは手元では走らない（push の後に CI で落ちる）

#### H2: H1 に CI の確かめ（ShellCheck・markdownlint・sync の試し）を足す

- 長所: 手元で早く落ちる
- 短所: 依頼にも文脈にも無い。ShellCheck・markdownlint はコンテナに無く、道具を増やす（依頼より大きい）。採らない（やらないこと）

#### H3: H1 に配る先だけの hook（protect-branch・check-git-clean）を足す

- 短所: 配る先のそれぞれが自分で決めた hook で、dws にそれを求める記録が無い。採らない（やらないこと）

### 軸 3: 土台に `.lefthook/` が無いこと

この PR の土台（#28）は main の #31 を含まず、`.lefthook/pre-commit/*.sh` が無い。`lefthook.yml` が指す台本は、スタックが main の上に積み直されて初めてこのブランチに現れる。

#### B1（推す）: この build では #26・#28 を積み直さず、mayor に返す。確かめは main とこの変更を合わせた一時の作業木で行う

- 長所: #26・#28 は人がレビューしている別の PR。#28 を main に積み直すと、#28 の `.claude/plans`・`.claude/specs` を #33 の `docs/design/` に移す作業も要り、それは #28 の作業（範囲の外）。City の決まり 2 に合う
- 短所: 積み直されるまで、このブランチで `lefthook install` しても台本が見つからず hook が落ちる。PR 本文にそれを書く

#### B2: この build の中で #26・#28 を main に積み直して push する

- 短所: 別の PR の書き換えと、#28 の置き場の移動を、この PR の作業に入れることになる。採らない

#### B3: このブランチに `.lefthook/` の写しを入れる

- 短所: 写しは同期の出力で、手で入れると #31 の物と二重になり、積み直しで衝突する。写しを直さない決まりにも反する。採らない

## 設計

### 1. 道具: `package.json` と `package-lock.json`（T1）

- 根に `package.json` を足す。中身は `"private": true` と `devDependencies` の `@evilmartians/lefthook` だけ（`name`・`version`・`scripts` は持たない）
- 版の範囲は、実装の時点の npm の版で `npm install --save-dev @evilmartians/lefthook` が書く `^<その版>`（今は `^2.3.3`）。`package-lock.json` は同じ操作で像の npm（node 22）が作った物をそのままコミットする
- `.gitignore` に `/node_modules/` を足す

### 2. hook の定義: `lefthook.yml`（H1）

根に足す。tascon-backend の同じ台本の job と同じ hook・glob・`fail_text`。`min_version` は使う lefthook の主の版に合わせて `2.0.0`（tascon-frontend と同じ）。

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

- どの台本もファイルを直さない（確かめだけ）ので、`stage_fixed` は使わない（`hooks-authoring.md` の「自動の直し」に当たらない）
- 台本が使う道具は bash・git・jq・GNU の grep・date で、どれも像と common-utils が入れる

### 3. postCreateCommand.sh: `Setting up Lefthook...` の節

`.devcontainer/postCreateCommand.sh` の最後（`Setting up GitHub CLI...` の節の後）に、配る先と同じ見出しで足す。

```bash
echo 'Setting up Lefthook...'
npm ci
npx lefthook install
```

- `npm ci` が「依存の install」、`npx lefthook install` が「lefthook install」。`@evilmartians/lefthook` の `postinstall` も hook を入れるが、それに頼らず、配る先と同じく明示の行で入れる
- `set -eu` のままにする。`npm ci` か `lefthook install` が落ちれば postCreate も落ちる（配る先と同じ）
- 既存の 2 節と注記には触れない

### 4. 作業木と City への影響

- `lefthook install` は clone の共通の `.git/hooks` に書く。同じ clone の worktree すべてに効く（`.git/config` と同じ。注記は足さない）
- City のコンテナは `--skip-post-create` で作られるので、この節は走らず、City の clone に hook は入らない
- hook が入った clone の、`node_modules/` の無い worktree で、lefthook の作った hook がどう振る舞うか（道具を見つけられないときに通すか落とすか）は、実装で確かめて PR の Testing に書く（R1）

### 5. 土台に `.lefthook/` が無いこと（B1）

- 実装の時点で、この PR のブランチが `origin/main` を含むかを確かめる。含まない（#26・#28 が main の上に積み直されていない）間は、この build の中で #26・#28 を積み直さない
- mayor へのメール（City の決まり 2 の「足りない物がある」依頼。1 通。日本語）。送るのは実装か PR の lane で、設計の pass は送らない。入れること:
  - 何が足りないか: PR #26・#28 のスタックが main（#31 の `.lefthook/pre-commit/*.sh` と `plan-completion/scripts/lib/markdown.jq`）の上に積み直されていないこと。#28 を積み直すには、#28 の `.claude/plans`・`.claude/specs` を `docs/design/` に移す作業も要りうること
  - どの rig の話か: dev-workflow-shared
  - なぜ要るか: この PR の `lefthook.yml` が指す台本がこのブランチに無く、積み直されるまでこのブランチで入れた hook は台本を見つけられずに落ちる
  - どこまで要るか: マージは要らず、#26・#28 が main の上に積み直されて push されていること（その後この PR も積み直す）
  - この PR はそれを待たずに、main と合わせた一時の作業木での確かめで終えること
- PR 本文の Notes に、同じこと（積み直しの後に hook が動くこと）を書く
- 実装の時点で既に `origin/main` を含んでいれば、メールは送らず、このブランチで直接確かめる

### 6. 確かめ方

- `bash -n` と ShellCheck（CI と同じ v0.11.0 があればそれ、無ければ手元の版を書く）を `.devcontainer/postCreateCommand.sh` にかける
- 一時の作業木（`origin/main` から detached で作り、この PR の変更を当てる。設計 5 で含んでいればこのブランチそのもの）で:
  - `npm ci` の後、`npx lefthook validate` が通る。`npx lefthook install` の後、`.git/hooks/pre-commit` と `.git/hooks/pre-push` が lefthook の物になる。`lefthook.yml` が既にあるので、既定の `lefthook.yml` は作られない（`git status` に新しいファイルが出ない）
  - 発火すべき場面: `docs/design/` の Markdown に存在しない道へのリンクを足してコミットすると、pre-commit が `check-links.sh` の報告と `Read the report above.` で止める。`docs/design/plans/active/` の計画を `completed/` に移さずに消すと `check-plan-completion.sh` が止める
  - 発火すべきでない場面: `docs/design/` に触れないコミットでは `check-plan-completion.sh` が skip と出る。正しいリンクだけのコミットは通る
  - pre-push: `npx lefthook run pre-push --file <docs の Markdown>` で `check-docs.sh` が走り、`docs/` の外のファイルだけでは skip と出る
  - postCreateCommand.sh の `Setting up Lefthook...` の 3 行を一時の clone で走らせ、上と同じ hook が入る
  - R1: hook が入った clone の、`node_modules/` の無い別の worktree でコミットしたときの出力と終了コードを記録する
- `.gitignore`: `npm ci` の後の `git status` に `node_modules/` が出ない
- コンテナの build と postCreate の実際の走りは docker のある所でしかできない。PR の Testing に、行った確かめと、人に頼む確かめ（新しく作ったコンテナで `Setting up Lefthook...` が出て、`.git/hooks/pre-commit` が lefthook の物になり、壊れたリンクのコミットが止まる）を分けて書く

## 受け入れの基準

- AC1: 根に `package.json`（`private: true`、devDependencies は `@evilmartians/lefthook` だけ）と、それに合う `package-lock.json` がある。`npm ci` が通る
- AC2: `.gitignore` に `/node_modules/` があり、`npm ci` の後に `node_modules/` が `git status` に出ない
- AC3: 根の `lefthook.yml` が設計 2 の中身（pre-commit に `check-plan-completion.sh`（glob `docs/design/**`）と `check-links.sh`、pre-push に `check-docs.sh`（3 つの glob））で、`npx lefthook validate` が通る
- AC4: `.devcontainer/postCreateCommand.sh` の最後に `Setting up Lefthook...` の節（`npm ci`・`npx lefthook install`）があり、ほかの節は変わらない。`bash -n` と ShellCheck が通る
- AC5: main と合わせた作業木で、設計 6 の発火すべき場面で止まり、発火すべきでない場面で skip・通過する
- AC6: 写し（`.lefthook/`・`.claude/` の共通ファイル）・`files/all/`・manifest・CI のワークフローに変更が無い
- AC7: PR #26・#28 のブランチを書き換えていない。この PR のブランチが `origin/main` を含まなければ、mayor への 1 通のメール（設計 5 の中身）を送り、PR 本文にも書いた
- AC8: PR の Testing に、行った確かめ・R1 の結果・人に頼むコンテナの確かめを分けて書いた

## 仮定

- A1: 「lefthook の hook」は、dws にある lefthook の hook の台本（同期の写し `.lefthook/pre-commit/*.sh`）を指す。根拠: dws にある lefthook の物はそれだけで、台本の注記が lefthook から走らせると書き、mayor はそれが main に入る作業（dws-wqrd）の完了を待ってこの bead を流した
- A2: 置き方（どの hook・glob）は台本の元の tascon-backend に合わせる。根拠: PR #7 は tascon-backend の版を写し、tascon-frontend の glob は古い置き場を指す
- A3: 道具は frontend と同じ npm の package（`@evilmartians/lefthook`）。根拠: 依頼の「依存の install」、像が node の像、配る先の前例
- A4: 設計と計画は `docs/design/` の下（mayor の補足）。土台は古い置き場のままでも、この build の成果物の置き場は変えない

## 残る問い（人の答えが要る）

無し。

## 危うい点

- R1: `node_modules/` の無い worktree での hook の振る舞い（設計 4）。落とす振る舞いなら、その worktree では `npm ci` が要ることを PR の Notes に書く（設計は変えない）
- R2: 積み直されるまで、このブランチで入れた hook は台本を見つけられず落ちる（設計 5）
- R3: `npm ci` は postCreate で npm の registry に繋ぐ。繋がらないと postCreate が落ちる（配る先と同じ）

## autonomous の承認の根拠

- 答えの出ていない問いが無い: 依頼の (4) の 3 つの空き（どの hook、道具の入れ方、`lefthook install` の置き場）は、それぞれ dws にある台本（A1）、台本の元の置き方（A2）、依頼の文と像と配る先の前例（A3）から決まる。前の build（dws-s75）が「作り話になる」とした理由は、#31 で台本が main に入ったことで解けた
- 範囲が依頼に結びつく: 足すのは `package.json`・`package-lock.json`・`.gitignore` の 1 行・`lefthook.yml`・postCreateCommand.sh の 3 行だけ。CI の確かめ・配る先だけの hook・Feature は「やらないこと」に置いた
- 範囲の外は返す: 土台の積み直しは #26・#28 の作業として mayor に返す（設計 5）
- placeholder が無い: 版は「実装の時点の npm の版」と決め方を書いた（今は 2.3.3）

## 承認の状態

approved（autonomous。iteration 1、承認の gate dws-52gvh、要約は `docs/design/specs/devcontainer-lefthook-install/brainstorming/design-approval.md`）。

## 改訂の記録

- iteration 1（dws-a8dgm）: 最初の候補。T1・H1・B1 を推した
