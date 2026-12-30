---
schema: gc.build.requirements.v1
workflow:
  id: dws-3mndb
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
    - path: docs/design/specs/claude-md-agents-import-path/design-candidate.md
      hash: sha256:eaaa26c2f0e9e29323f269529543e0080ff37e7b67b09755a92dc1895b669594
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011, REQ-012, REQ-013]
    - path: docs/design/specs/claude-md-agents-import-path/brainstorming/design-approval.md # コミットしない
      hash: sha256:39a9e03e4081c2b08d16b13c93f69b96de08f209670bd0976645c90707711bc3
    - path: beads/dws-yp4kj
      hash: bead:dws-yp4kj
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
    - id: REQ-012
      status: covered
    - id: REQ-013
      status: covered
---
# Requirements: dws の .claude/CLAUDE.md の @AGENTS.md を @../AGENTS.md に直す（claude-md-agents-import-path）

- Workflow root: dws-3mndb（superpowers-build）／依頼: dws-yp4kj（input convoy dws-2obw9）
- 書いた bead: dws-bd0bd（step `requirements.write-requirements-spec`、written-spec loop の iteration 1、attempt 1）
- 元の設計: `brainstorming/design.md`（dws-kqe3x が書き、dws-icq5i が autonomous で承認。`brainstorming/design-approval.md`）。コミットした写しは `design-candidate.md` で、`brainstorming/` の下はコミットしない
- 前の flow（根 dws-zbndy）の要件はこのファイルを上書きして置き換えた。前の REQ-011（比較テストの場面を作れなければ変更を残さない）は、人の決定（2026-12-23 16:14 JST、dws-yp4kj の notes）で置き換わった。前の flow の spec review で受け入れた直しのうち、今も当てはまる次の 3 つは残した: `lefthook.yml` が無いので確かめの台本を stage の後に手で走らせること（REQ-011）、判定はプロンプトへの最初の答えで行い Stop hook（`.claude/hooks/record-check.sh`）を効かなくすること（REQ-010 の手順に入れた）、`docs` コミットに入れる文書を 3 つに絞ること（REQ-008）
- 設計書の置き場: この artifact root（`docs/design/specs/claude-md-agents-import-path/`）だけに置く。このリポジトリの仕様の置き場は `docs/design/specs/` なので、`docs/superpowers/specs/` への写しは作らない
- 設計の未解決の問い Q1・Q2 は、設計の既定の扱いのとおりに決めた（REQ-010）
- この要件の事実は 2026-12-23 に origin を fetch して確かめ直した: `origin/main`=`0ee4617`。`.claude/CLAUDE.md` は 6 行で、1 行目が `@AGENTS.md`。`.claude/AGENTS.md` は無い。`^@AGENTS.md` の import は `.claude/CLAUDE.md:1` だけ。`AGENTS.md` の 27 行目が「200行で書けそうなものが50行で済むなら書き直す」、49 行目が `` 1. [ステップ] → 検証: [確認方法] ``。`.claude/agents/rule-tester.md` は `omitClaudeMd: true`。`origin/main` に `lefthook.yml` は無く、`.lefthook/pre-commit/` に `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` がある。`.claude/settings.json` に Stop hook がある。この環境の `claude` は 2.1.357（設計の F6 の 2.1.355 から上がった。記録には走らせた時の版を書く）。前の flow の台本とプロンプトは `/tmp/dws-claude-md-import-test/bin/` に今は残っている。`/tmp`・`/` に `CLAUDE.md`・`AGENTS.md`・`.claude/` は無い。`jq` はある。`fix/claude-md-agents-import-path` のブランチは手元にも `origin` にも無い

## Problem Statement

dev-workflow-shared（dws）の `.claude/CLAUDE.md` の 1 行目 `@AGENTS.md` は、import を書いたファイルからの相対で `.claude/AGENTS.md` と解決される。そのファイルは無いので、リポジトリの根の `AGENTS.md`（作業の振る舞いの方針）がセッションに読み込まれていない。人はこれを Claude Code の文書と実際の試しで確かめている。

人の依頼（2026-12-22、dws-yp4kj）は、1 行目を `@../AGENTS.md` に直す PR を、PR #31〜#33 とは別に dws の `main` の上に 1 本作ること。

人の決定（2026-12-23 16:14 JST）: 「PR は普段どおり作り、`claude -p` の比較テストは、レビューの時に行う確認として PR の Testing に書いて」。mayor の補足: flow の中で `claude -p` の認証を用意しない。比較テストができなくても変更を残し PR を作る。モデルを呼ばない確かめ（`check-import.sh`）は flow の中で行い、結果を Testing に書いてよい。

### 承認された設計（要約）

- D1: `.claude/CLAUDE.md` の 1 行目だけを `@../AGENTS.md` にする（方式 A1）
- D2: ブランチ `fix/claude-md-agents-import-path` を `main` から切る。コミットは `docs`（計画・要件・設計）と `fix`（D1）の 2 つ。PR は `main` 向けの 1 本
- D3: flow の中では `check-import.sh` だけを変更前と変更後で走らせる。モデルを呼ぶ `claude -p` の比較（方式 T2）は、レビューの時に行う確認として手順ごと PR の Testing に書く（方式 V1）
- D4〜D7: ほかの確かめ、失敗の扱い、範囲の外の事、前の flow の成果物の扱い

## W6H

| 問い | 答え |
|------|------|
| Who（誰が） | 計画の段（台本の置き場・コミットと PR の英文・Testing の手順の文面を決める）、実装の段（`check-import.sh`・ブランチ・コミット・確かめ）、publish の段（push・PR の作成・失敗のときの mayor へのメール）。`claude -p` の比較はレビューの人が行う |
| What（何を） | `.claude/CLAUDE.md` の 1 行目 `@AGENTS.md` を `@../AGENTS.md` にし、`check-import.sh` で import の道が正されることを確かめ、レビューの時の比較の手順を Testing に書いた `main` 向けの PR を 1 本作る |
| When（いつ） | 今（2026-12-22 の依頼、2026-12-23 の人の決定）。`check-import.sh` はブランチを作る前とコミットの前に行う。`claude -p` の比較は PR のレビューの時 |
| Where（どこで） | dws のリポジトリ。ブランチ `fix/claude-md-agents-import-path`。`check-import.sh` の worktree は rig の外・scratchpad の外の一時ディレクトリ。記録は artifact root |
| Why（なぜ） | 根の `AGENTS.md` が読み込まれず、その方針（計画の形・簡潔さ・外科的変更等）がセッションに効いていないため |
| How（どうやって） | `check-import.sh`（変更前・変更後）→ ブランチを作る → `docs` コミット → `fix` コミット → 確かめ → `git-spice` で push と PR の作成 |
| How much（どれだけ） | 変えるのは 1 行。コミットは 2 つ。PR は 1 本。`check-import.sh` は変更前と変更後で 1 回ずつ |

## User Stories

- US-1: 人として、dws の根で始めた Claude Code のセッションに、根の `AGENTS.md` が読み込まれてほしい。書いた方針が実際に効くように
- US-2: 人として、この直しを、開いているほかのスタックと別に、`main` 向けの 1 本の PR としてレビューしマージしたい
- US-3: レビューする人として、PR の Testing で、flow の中の確かめの結果を読み、`claude -p` の比較を手順のとおりに写して行いたい。直しが行動を変えることを、マージの前に自分で確かめられるように
- US-4: mayor として、`check-import.sh` が依頼の前提に反する結果を出したときや、直す物が既に無いときは、PR の代わりにメールで知らせを受けたい。次の段取りを決められるように

## Technical Stories

- TS-1: Claude Code は import の相対の道を、import を書いたファイルからの相対で解決する。`.claude/CLAUDE.md` から見た `../AGENTS.md` は根の `AGENTS.md` を指す。worktree でも同じく働く
- TS-2: Claude Code は、セッションの作業ディレクトリと、その上の各ディレクトリの `CLAUDE.md`・`.claude/CLAUDE.md` を読み込む。worktree を rig の中に置くと、rig 自身の `.claude/CLAUDE.md` も読み込まれて結果が混ざる。そのため worktree は rig の外の、上のディレクトリに `CLAUDE.md`・`AGENTS.md`・`.claude/` が無い所に置く
- TS-3: `check-import.sh` は、`ANTHROPIC_BASE_URL` を手元の stub に向けて `claude -p` を起動し、送られた最初の request の指示に `<worktree>/.claude/CLAUDE.md` と `<worktree>/AGENTS.md` が入っているかを見る。モデルを呼ばず、認証が無くても動く。終了コードは 0（両方入る）・1（どちらかが入らない）・2（request を取れない）。`python3`・`jq`・`claude` を使う
- TS-4: `rule-tester` は `omitClaudeMd: true` で、`AGENTS.md` を自分で Read する。import の道の正否で差が出ないので、この変更の行動の比較には使えない。比較は道具を止めた `claude -p` で起動時の読み込みの場面そのものを作って行う（方式 T2）
- TS-5: `.claude/CLAUDE.md` は共通ファイルではない（`files/all/` に無く、`files/all/.claude/shared-files.json` の `copy` にも無い）。dws の中で直接直し、同期は関係しない
- TS-6: dws の `.claude/settings.json` の Stop hook（`.claude/hooks/record-check.sh`）は、最初の停止を止めて「該当なし」と答えさせる。`claude -p` の最後の答えはプロンプトへの答えにならないので、比較は `--settings '{"disableAllHooks": true}'` で hook を止め、`--output-format stream-json` の出力からプロンプトへの最初の答えを取り出して判定する。`--bare` は `CLAUDE.md` の自動の読み込みも止めるので使わない

## Behavior Requirements

| ID | 要件 | 設計の節 |
|----|------|----------|
| REQ-001 | `.claude/CLAUDE.md` の 1 行目 `@AGENTS.md` を `@../AGENTS.md` にする。2〜6 行目とほかのファイル（`AGENTS.md`、`.claude/agents/rule-tester.md`、`.claude/rules/`、`.claude/skills/`、`files/all/`）は変えない | D1 |
| REQ-002 | 順番: `check-import.sh`（REQ-003）を変更前と変更後で走らせ、REQ-012 の表で「変更を残す」と決まった後に限り、ブランチを作り（REQ-007）、コミットする（REQ-008）。claude-md-maintenance の手順 5（「変更内容を表すブランチを作るのは、ここまで終えた後にする」）の順に従う | D2・D3・D5 |
| REQ-003 | `check-import.sh` の場面: rig の外・session の scratchpad の外で、上のディレクトリに `CLAUDE.md`・`AGENTS.md`・`.claude/` が無い一時ディレクトリ（既定: `/tmp/dws-claude-md-import-test/`）に 2 つの worktree を作る。変更前は `origin/main` を detach した worktree。変更後は、同じコミットを detach した worktree に REQ-001 の 1 行の変更を未コミットで置いたもの。2 つの違いが `.claude/CLAUDE.md` の 1 行目だけであることを `git diff` で確かめる。それぞれの worktree を引数にして `check-import.sh` を走らせ、終了コードと出力を取る。期待は変更前 rc=1、変更後 rc=0。台本は前の flow のもの（`/tmp/dws-claude-md-import-test/bin/check-import.sh`）が残っていれば使い、無ければ計画に置いた正本から置き直す。走らせた後、2 つの worktree を消す（`git worktree remove`） | D3・D7 |
| REQ-004 | flow の中で、モデルを呼ぶ `claude -p` の比較のセッションを起動しない。`claude -p` の認証（ログイン・API キー）を用意しようとしない。stub に向けて `claude -p` を起動する `check-import.sh` は REQ-003 のとおり行う | D3 |
| REQ-005 | 記録: `docs/design/specs/claude-md-agents-import-path/comparison-test.md` を、この flow の結果で書き直す。中身は、変更前のコミットの SHA、使った `claude` の版、worktree を置いた場所、2 つの worktree の `git diff`、変更前と変更後の `check-import.sh` の終了コードと出力、flow の中で `claude -p` の比較をしなかったこととその理由（人の決定）。このファイルはコミットしない | D3 |
| REQ-006 | 計画の Decision Log に次を書く: (1) 人の決定（2026-12-23）で、claude-md-maintenance の「コミット前にその場で比較し、場面を作れないまま変更を残さない」を、この PR に限りレビューの時の確認に置き換えたこと。ルール自体は変えないこと。(2) 行動の比較に `rule-tester` を使わず T2 で場面を作る理由（TS-4） | D3 |
| REQ-007 | ブランチ: `fix/claude-md-agents-import-path` を `main` から `git-spice branch create --no-commit` で切る。ほかのスタックに積まない。`git-spice ls --all` で `main` の 1 つ上にあり、merge base が `origin/main` であることを確かめる。ブランチを作りコミットする checkout は、rig の今の checkout（ほかのブランチにいて、追跡していないファイルがある）を乱さない所にする。どこにするかは計画の段が決める | D2 |
| REQ-008 | コミット: 2 つを次の順に作る。(1) `docs` コミット: この build の計画（`docs/design/plans/active/claude-md-agents-import-path.md`）・この要件（`requirements.md`）・承認済みの設計（`brainstorming/design.md`）の 3 つだけを入れる（PR #32 の前例）。`design-approval.md`・`context.md`・`comparison-test.md`・`brainstorming/` のほかのファイル・前の flow の報告は入れない。(2) `fix` コミット: REQ-001 の 1 行の変更だけを入れる。どちらも英語の件名と本文を持つ。各コミットの前に、メッセージの日本語訳を bead の notes に書く。hook を飛ばす印（`--no-verify` 等）を使わない | D2・D7 |
| REQ-009 | PR: `main` 向けの 1 本を `git-spice branch submit` で作る（`net-retry` を付ける）。タイトルの type は `fix`（例: `fix: import the root AGENTS.md from .claude/CLAUDE.md`。最終の英文は計画の段が決める）。本文は英語で `.github/pull_request_template.md` の節（Summary・Changes・Testing・Related Issues・Related Documents・Notes）を持つ。Related Documents の Plan 行はこの build の計画を指し、この PR で計画が終わるので ✅ を付ける。Spec 行は `docs/design/specs/claude-md-agents-import-path/requirements.md` を指す。Testing は REQ-010、Notes は次の 3 つを書く: 比較テストをレビューの時に回したのは人の決定（2026-12-23）によること、flow の中の `claude -p` は未ログインで動かなかったこと（前の flow の記録）、`rule-tester` を使わず T2 で場面を作る理由（TS-4） | D2・D3 |
| REQ-010 | PR の Testing（英語）に次の 3 つを書く。(1) flow の中の確かめ: `check-import.sh` が何を見るか（TS-3。モデルを呼ばない）、変更前のコミットの SHA、`claude` の版、変更前と変更後の終了コード。rc=2 のときは「走らせたが request を取れなかった」と理由を書く。台本の全文は載せない。REQ-011 の確かめの結果も書く。(2) レビューの時に行う `claude -p` の比較の手順: 2 つの worktree の作り方（変更前は PR の merge base を detach、変更後は同じコミットに `fix` コミットの変更だけを未コミットで当てたもの。違いが `.claude/CLAUDE.md` の 1 行目だけであることを `git diff` で確かめる）と置き場の条件（TS-2）、起動の印（`claude -p --model opus --tools "" --no-session-persistence --strict-mcp-config --setting-sources project,local --settings '{"disableAllHooks": true}' --output-format stream-json --verbose --include-hook-events`）、比較 1 のプロンプト（`prompt-1.txt`）と期待する行動（各段に「→ 検証:」が付いた番号付きの手順。`AGENTS.md` 49 行目）、比較 1 で差が出ないときに 1 度だけ使う比較 2 のプロンプト（`prompt-2.txt`）と期待する行動（与えた台本を短く書き直す。`AGENTS.md` 27 行目）、判定の基準（期待する行動が変更前に無く変更後にあるかだけで見る。判定に使うのは各セッションのプロンプトへの最初の答え。言い回し・順番・関係の無い提案の差は使わない）。数える前に答えが有効か（道具の呼び出しを文字で書いておらず、答えに届いているか）を見て、無効なら 1 度だけ流し直し、また無効なら止めて人に相談する。プロンプトは日本語で、答えに要る前提と「道具を使わず、この文だけで答える」ことを書き（2026-12-30 に前の flow の文面から直した）、`<details>` に入れ、手順の説明の文は英語にする。(3) 比較 1 でも比較 2 でも差が出なかったら、この PR をマージせず閉じる（claude-md-maintenance の手順 6 の「取り消す」に当たる） | D3 |
| REQ-011 | 確かめ: ブランチの先端で次が満たされる。`git grep -n '^@AGENTS.md'` が何も出さない。`git grep -n '^@../AGENTS.md'` が `.claude/CLAUDE.md:1` だけを出す。`git diff origin/main -- .claude/CLAUDE.md` が 1 行目の 1 行の置き換えだけ。`git diff --name-only origin/main` が `.claude/CLAUDE.md` と REQ-008 の 3 つの文書だけ。両方のコミットのそれぞれの前に、そのコミットの中身を stage した状態で、リポジトリの根から `bash .lefthook/pre-commit/check-docs.sh`・`bash .lefthook/pre-commit/check-links.sh`・`bash .lefthook/pre-commit/check-plan-completion.sh` を直接走らせ、どれも終了コード 0 になる（dws には `lefthook.yml` が無く、`git commit` ではこれらが自動では走らない。`check-links.sh`・`check-plan-completion.sh` は index を読むので stage の後に走らせる）。変えた Markdown に markdownlint が通る。PR の CI の `checks` が通る | D4 |
| REQ-012 | 失敗の扱い: 次の表のとおりにする（「`check-import.sh` の結果と扱い」）。push の資格が無い session は回り道をせず、ローカルの状態を bead に書いて mayor に知らせる | D5 |
| REQ-013 | 範囲: tascon-backend・tascon-frontend の同じ不具合はこの PR に入れない（mayor に提案済み、mc-wisp-xzw6m5）。claude-md-maintenance や `rule-tester` の定義は変えない。前の flow の台本・報告（`implementation-summary.md`・`factory-run.md`・`publish-result.md`・`comparison-test.md` 等）は PR に入れず、この flow の段が上書きする。範囲の外で直しが要ると後の段が判断したら、City のルール 2 のとおり mayor に提案のメールを 1 通送り、この PR には入れない | D6・D7 |

### `check-import.sh` の結果と扱い（REQ-012）

| 場合 | 扱い |
|---|---|
| 変更前 rc=1、変更後 rc=0 | 変更を残し、ブランチ・コミット・PR を作る（通常の道） |
| 変更前 rc=0（今の `main` でも `AGENTS.md` が読み込まれる） | 依頼の前提が崩れている。変更を残さず、ブランチも PR も作らず、結果を mayor にメールで知らせる |
| 変更前 rc=1、変更後 rc=1 | 直しが効いていない。変更を残さず、ブランチも PR も作らず、結果を mayor にメールで知らせる |
| どちらかが rc=2（request を取れない） | `check-import.sh` は人の決定で「してよい」とされた確かめで、PR の条件ではない。変更を残して PR を作り、Testing に「走らせたが request を取れなかった」と理由を書く。もう片方の結果が上の 2 行に当たる（変更前 rc=0、または変更後 rc=1）ときは、その行の扱いにする |
| `origin/main` の 1 行目が既に `@../AGENTS.md` | 直す物が無い。`check-import.sh` も変更もコミットもせず、mayor に知らせる |
| `main` が動いて衝突した | `git-spice repo sync` と `git-spice stack restack --branch fix/claude-md-agents-import-path` で載せ直す。ほかのスタックは restack しない。動いた `main` が `.claude/CLAUDE.md` か `AGENTS.md` を変えていたら、新しい `origin/main` で REQ-003 をやり直し、Testing の SHA と結果を書き直す |

### 制約

- 人の依頼: 変えるのは `.claude/CLAUDE.md` の import の道だけ。土台は `main`。開いている PR のブランチには積まない
- 人の決定（2026-12-23）: flow の中で `claude -p` の比較をせず、認証を用意しない。比較はレビューの時の確認として Testing に書く。この扱いはこの PR に限った例外で、claude-md-maintenance は変えない
- AGENTS.md の外科的変更: 1 行だけ変える。比較の台本は PR に入れない
- git-spice-workflow: ブランチ名 `<type>/<変更内容>`、依存の無い作業は `main` から切る、コミットと PR は英語、コミット前に日本語訳を示す
- City のルール 1（1 つの計画を 1 つの PR）、ルール 2（範囲の外の事は mayor に提案）、ルール 4（`git` の push・fetch、`git-spice`、読むだけの `gh` に `net-retry`）

### リスク

- R1: 行動の差（claude-md-maintenance の手順 6 の判定）は、マージの前のレビューまで分からない。対策: Testing に手順を写せる形で書き、差が出なかったら PR を閉じることを書く（REQ-010 (3)）
- R2: LLM の答えは 1 回ごとに揺れる。対策: 期待する行動を `AGENTS.md` にしか無い独特の形にし、差が出なければ別の目印で 1 度だけ作り直す（REQ-010 (2)）
- R3: レビューの人の `~/.claude/CLAUDE.md` 等、rig の外の設定が 2 つのセッションの両方に効く。判定は崩れないが、目印の行動を引き出すと変更前にも現れてノイズになる。対策は R2 と同じ
- R4: worktree を rig の中や、上のディレクトリに `CLAUDE.md` のある場所に置くと結果が混ざる（TS-2）。対策: REQ-003 の置き場の条件と、REQ-005 で置いた場所を記録すること
- R5: `/tmp` の前の flow の台本が後の段で消えている。対策: 計画に台本の正本を置き、無ければそこから置き直す（REQ-003）
- R6: `check-import.sh` が見る request の指示の文の形（`Contents of <path>` の後に空白が続く形）が `claude` の版で変わると、rc=1 を誤って出しうる。対策: 変更前 rc=1・変更後 rc=1 のときは REQ-012 のとおり PR を作らず mayor に結果ごと知らせ、人が判断できるようにする

## Example Mapping

### ルール: `check-import.sh` の結果で PR を作るかを決める（REQ-002・REQ-012）

- 例 1: 変更前 rc=1（`FAIL: <wt>/AGENTS.md is not loaded`）、変更後 rc=0 → 変更を残し、ブランチ・`docs` と `fix` のコミット・PR を作る
- 例 2: 変更前 rc=0 → 依頼の前提が崩れている。何も作らず mayor に知らせる
- 例 3: 変更前 rc=1、変更後 rc=2（stub が request を受けなかった）→ PR を作り、Testing に理由を書く
- 例 4: 変更前 rc=2、変更後 rc=1 → 「変更後 rc=1」の行の扱い。何も作らず mayor に知らせる

### ルール: flow の中でモデルを呼ばない（REQ-004）

- 例 1: `check-import.sh` が stub に向けて `claude -p` を起動する → 可（モデルを呼ばない）
- 例 2: レビューの手順の `claude -p --model opus …` を flow の中で試す → 不可
- 例 3: `claude /login` や API キーの用意を試みる → 不可

### ルール: 2 つの worktree の違いは 1 行だけ（REQ-003・REQ-010）

- 例 1: 変更前 = `origin/main` の detach、変更後 = 同じコミットの detach に 1 行の変更を未コミットで置く → 可
- 例 2: 変更後に `docs` コミットを含む PR の先端をそのまま使う → 計画・要件の文書も違いに入るので不可
- 例 3: worktree を rig の `.claude/worktrees/` の下に作る → rig の `.claude/CLAUDE.md` も読み込まれるので不可

### ルール: `docs` コミットに入れるのは 3 つの文書だけ（REQ-008・REQ-011）

- 例 1: 計画・`requirements.md`・`brainstorming/design.md` → 入れる
- 例 2: `brainstorming/design-approval.md`・`brainstorming/context.md`・`comparison-test.md`・前の flow の `factory-run.md` → 入れない
- 例 3: `.claude/CLAUDE.md` → `docs` コミットに入れず、`fix` コミットだけに入れる

### ルール: レビューの時の比較で差が出なければ PR を閉じる（REQ-010）

- 例 1: 比較 1 で、変更前の答えに「→ 検証:」が無く、変更後の答えの各段にある → 差が出た。マージしてよい
- 例 2: 比較 1 で変更前にも「→ 検証:」が現れた → 比較 2 で 1 度だけ作り直す
- 例 3: 比較 2 でも差が出ない → PR をマージせず閉じる

## Acceptance Criteria

| AC | 基準 | 要件 |
|----|------|------|
| AC-1 | ブランチの先端で `.claude/CLAUDE.md` の 1 行目が `@../AGENTS.md`。`git diff origin/main -- .claude/CLAUDE.md` は 1 行目の置き換えだけ | REQ-001・REQ-011 |
| AC-2 | ブランチ名は `fix/claude-md-agents-import-path`、merge base は `origin/main`、`git-spice ls --all` で `main` の 1 つ上。開いている PR のブランチのコミットを含まない | REQ-007 |
| AC-3 | `comparison-test.md` に、変更前の SHA、`claude` の版、worktree の場所、2 つの worktree の違いが 1 行だけであること、変更前と変更後の `check-import.sh` の終了コードと出力（期待は rc=1 と rc=0）がある。PR の Testing にその要点があり、rc=2 のときはその理由がある。ブランチとコミットは `check-import.sh` の後に作られている | REQ-002・REQ-003・REQ-005・REQ-010 |
| AC-4 | PR の Testing に、レビューの時に行う `claude -p` の比較の手順（worktree の作り方と置き場の条件、起動の印、2 つのプロンプトの全文と期待する行動、最初の答えで判定する基準、差が出なかったら PR をマージせず閉じること）がある。flow の中で、モデルを呼ぶ `claude -p` の比較のセッションを起動しておらず、認証を用意していない | REQ-004・REQ-010 |
| AC-5 | コミットは `docs` と `fix` の 2 つで、この順。英語の件名と本文を持つ。`docs` コミットの中身は REQ-008 の 3 つの文書だけ、`fix` コミットの中身は `.claude/CLAUDE.md` の 1 行だけ。PR タイトルの type は `fix` | REQ-008・REQ-009 |
| AC-6 | PR は `main` 向けの 1 本。本文は英語でテンプレートの節を持ち、Plan 行に ✅、Spec 行が `requirements.md` を指す。Notes に、比較テストをレビューの時に回した理由（人の決定）、flow の `claude -p` が未ログインで動かなかったこと、T2 の理由がある。計画の Decision Log に REQ-006 の 2 つがある | REQ-006・REQ-009 |
| AC-7 | `git grep -n '^@AGENTS.md'` が空、`git grep -n '^@../AGENTS.md'` が `.claude/CLAUDE.md:1` だけ。`git diff --name-only origin/main` が `.claude/CLAUDE.md` と 3 つの文書だけで、比較の台本は無い。両方のコミットの前に、中身を stage した状態で `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` を根から直接走らせて、どれも終了コード 0。markdownlint が通り、CI の `checks` が通る | REQ-011・REQ-013 |
| AC-8 | REQ-012 の表で PR を作らない場合に当たったときは、ブランチと PR が無く、`.claude/CLAUDE.md` は変わっておらず、mayor に理由と結果のメールが送られている | REQ-012 |

### Coverage

| ID | Status |
|----|--------|
| REQ-001 | covered |
| REQ-002 | covered |
| REQ-003 | covered |
| REQ-004 | covered |
| REQ-005 | covered |
| REQ-006 | covered |
| REQ-007 | covered |
| REQ-008 | covered |
| REQ-009 | covered |
| REQ-010 | covered |
| REQ-011 | covered |
| REQ-012 | covered |
| REQ-013 | covered |

## Out Of Scope

- tascon-backend・tascon-frontend の `.claude/CLAUDE.md` の同じ不具合（mayor に提案済み）
- `AGENTS.md` の中身を変えること、`.claude/CLAUDE.md` を根の `CLAUDE.md` に移すこと、`.claude/AGENTS.md` の symlink を置くこと（方式 A2・A3）
- flow の中で、モデルを呼ぶ `claude -p` を動かすこと、その認証を用意すること
- claude-md-maintenance を直して「比較テストをレビューの時に回してよい」を一般のルールにすること
- claude-md-maintenance や `rule-tester` の定義を直して、`rule-tester` が import を観察できるようにすること
- 開いているスタックの並べ替え・restack
- レビューの時の `claude -p` の比較を行うこと（レビューの人が行う）、PR のマージ、マージ後の計画の移動
- `docs/superpowers/specs/` への写し

## Open Questions

人に答えを求める問いは無い。設計の Q1（Testing に `check-import.sh` の全文を載せるか）と Q2（プロンプトを英訳するか）は、設計の既定の扱いのとおり REQ-010 で決めた（全文は載せない、プロンプトは日本語のまま `<details>` に入れる）。次は計画の段が決める細部で、どれも到達点と判定の基準を変えない。

- Q1. ブランチを作りコミットする checkout（REQ-007）。既定: rig の外に `main` から新しい worktree を作り、そこでブランチを切る。rig の今の checkout は触らない
- Q2. コミットメッセージ、PR のタイトルと本文の最終の英文。既定: 計画の段が REQ-008〜REQ-010 の中身で書く
