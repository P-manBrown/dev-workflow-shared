# Design candidate: dws の .claude/CLAUDE.md の @AGENTS.md を @../AGENTS.md に直す（claude-md-agents-import-path）

- 段: requirements.brainstorm-design（bead dws-kqe3x）、iteration 1、attempt 1
- 依頼: dws-yp4kj（input convoy dws-2obw9、build の根 dws-3mndb）
- 前の flow: 根 dws-zbndy（設計の bead dws-fxt61、承認 dws-rm34i）。比較テストができず、変更を残さず PR 無しで終わった（`publish-result.md`・`factory-run.md`）
- この版で直した理由: 人の決定（2026-12-23 16:14 JST、dws-yp4kj の notes）。前の設計の「比較テストができなければ変更を残さない」をこの決定で置き換えた
- 見た物の版: `origin/main` = `0ee4617`（2026-12-23 に fetch して確かめた）
- 承認の状態: **approved（autonomous。dws-icq5i、iteration 1、`design-approval.md`）**（根拠は「承認の状態」の節）

## Superpowers checklist の記録（項目 1〜5）

| 項目 | 状態 | 記録 |
|------|------|------|
| 1. project context を見た | 済 | 「確かめた文脈」の F1〜F13（F11〜F13 はこの版で足した） |
| 2. 視覚の質問があるか | 済（無い） | 決めることは 1 行の書き換え・ブランチの形・確かめのやり方・PR の Testing の書き方で、画面や図の比較は無い。Visual Companion は出さない（前の版と同じ） |
| 3. 1 度に 1 つの確認の質問 | 済（人への質問は無い） | 前の版で残っていた「比較テストができないときどうするか」は、人が決めた（F11）。ほかの答えは依頼・人の決定・City のルール・リポジトリのルールから決まる |
| 4. 2〜3 の方式と推奨 | 済 | 「方式の比較」の軸 A（直し方）・軸 T（比較テストの場面の作り方）は前の版のまま。この版で軸 V（flow の中の確かめと PR の Testing）を足した |
| 5. 推奨の設計を節に分けて示す | 済 | 「設計」の D1〜D7。D3・D5 を書き直し、D7 を足した |

## Requested outcome

人の依頼（2026-12-22、dws-yp4kj）: 「dws の .claude/CLAUDE.md の @AGENTS.md は .claude/AGENTS.md と解決され、直下の AGENTS.md が読み込まれていない（Claude Code の文書どおりで、実際に試して確かめ済み）。@../AGENTS.md に直す PR を、#31〜#33 とは別に dws の main の上に作って。」

人の決定（2026-12-23 16:14 JST、dws-yp4kj の notes）: 「dws-zbndy は (b) で進めて。PR は普段どおり作り、claude -p の比較テストは、レビューの時に行う確認として PR の Testing に書いて」

到達点: dws の `main` の上に 1 本のブランチ・1 本の PR を作り、`.claude/CLAUDE.md` の `@AGENTS.md` を `@../AGENTS.md` に直す。`claude -p` の比較テストは flow の中で行わず、レビューの時に行う確認として、手順ごと PR の Testing に書く。モデルを呼ばない確かめ（`check-import.sh`）は flow の中で行い、結果を Testing に書く。マージ後、リポジトリの根で始めた Claude Code のセッションに、根の `AGENTS.md` が読み込まれる。

## 確かめた文脈

前の版の F1〜F10 は、版の数字（F1・F3）を除いて今も正しい。F1・F3 は 2026-12-23 に確かめ直した。

- F1. `origin/main`（`0ee4617`）の `.claude/CLAUDE.md` は 6 行で、1 行目が `@AGENTS.md`。`AGENTS.md` はリポジトリの根にだけあり、`.claude/AGENTS.md` は無い。`^@AGENTS.md` の import はこの 1 か所だけ（`git grep`）。前の版の `e56673d` からの差は PR #32 だけで、`.claude/CLAUDE.md` と `AGENTS.md` は変わっていない
- F2. `.claude/CLAUDE.md` は共通ファイルではない（`files/all/` に無く、manifest `files/all/.claude/shared-files.json` の `copy` にも無い）。dws の中で直接直してよく、`files/all/` と同期は関係しない
- F3. #31・#32・#33 はマージ済み。開いている PR は #20・#21・#23〜#28・#35 で、どれも `.claude/CLAUDE.md` を変えない（`gh pr diff --name-only`）。`fix/claude-md-agents-import-path` のブランチは手元にも `origin` にも無い（前の flow は作らなかった）
- F4. claude-md-maintenance（`.claude/rules/shared/claude-md-maintenance.md`）は、`.claude/CLAUDE.md` を 1 行でも変えたら、コミットの前にその場で `rule-tester` で変更前後の比較テストをし、行動の差が出なければ変更を取り消すと決めている。手順 1 には「場面を作れないまま変更を残さない」、手順 5 には「テストの結果を PR の Testing に書く」とある
- F5. `rule-tester`（`.claude/agents/rule-tester.md`）は `omitClaudeMd: true` で、`AGENTS.md` を自分で Read する。import の道が正しいかどうかは `rule-tester` では観察できない
- F6. Claude Code はセッションの作業ディレクトリから上の各ディレクトリの `CLAUDE.md`・`.claude/CLAUDE.md` を読み込む。この環境の `claude` は 2.1.355
- F7. git-spice-workflow: ブランチ名は `<type>/<変更内容>`。依存の無い作業は `main` から切って別のスタックにする。コミットメッセージと PR は英語、コミット前に日本語訳を示す。COMMIT_CONVENTION の `fix` は「バグの修正」
- F8. PR #32 は、計画・要件・承認済みの設計を 1 つの `docs` コミットで PR に含め、PR 本文に Plan 行と Spec 行を書いた。`.github/pull_request_template.md` の節は Summary・Changes・Testing・Related Issues・Related Documents・Notes
- F9. City のルール 1（1 つの計画を 1 つの PR）、ルール 2（範囲の外の事は mayor に提案のメール 1 通。正しく終えられないときは PR 無しで終える）、ルール 4（`git` の push・fetch、`git-spice`、読むだけの `gh` に `net-retry` を付ける）
- F10. tascon-backend・tascon-frontend の `.claude/CLAUDE.md` にも同じ不具合がありうる。前の flow が mayor に提案のメールを送った（mc-wisp-xzw6m5）
- F11. 人の決定（2026-12-23 16:14 JST）と mayor の補足（dws-yp4kj の notes）: 比較テストができなくても変更を残し、PR を作る。flow の中で `claude -p` の認証を用意しようとしない。`claude -p` の比較テストは flow の中で行わず、レビューの時に行う確認として PR の Testing に手順ごと書く。モデルを呼ばない確かめ（`check-import.sh`）は flow の中で行い、結果を Testing に書いてよい。artifact_root と plan_path は前の flow と同じで、前の成果物が残っている
- F12. 前の flow の記録（`comparison-test.md`）: `check-import.sh`（`ANTHROPIC_BASE_URL` を手元の stub に向けて `claude -p` を起動し、送られた最初の request の指示に `<worktree>/.claude/CLAUDE.md` と `<worktree>/AGENTS.md` が入っているかを見る。rc 0 両方あり・1 無い・2 request を取れない）は、変更前 rc=1、変更後 rc=0 だった。`claude -p` は「Not logged in · Please run /login」で答えなかった。比較の印は `claude -p --model opus --tools "" --no-session-persistence --strict-mcp-config --settings '{"disableAllHooks": true}' --output-format stream-json --verbose --include-hook-events`、プロンプトは `prompt-1.txt`（各段に「→ 検証:」が付いた番号付きの手順を引き出す。`AGENTS.md` 49 行目）と `prompt-2.txt`（与えた台本を短く書き直させる。27 行目）
- F13. 前の flow の台本とプロンプトが `/tmp/dws-claude-md-import-test/bin/` に残っている（`check-import.sh`・`run-session.sh`・`judge-verify.sh`・`judge-rewrite.sh`・`prompt-0.txt`〜`prompt-2.txt`）。`/tmp` の物なので、次の段で消えていることもある。正本は前の計画（`docs/design/plans/active/claude-md-agents-import-path.md` の Task 1 Step 2）にある

## Constraints

- 変えるのは `.claude/CLAUDE.md` の 1 行目だけ。ほかの行・ほかのファイル（`AGENTS.md`、`rule-tester.md`、rules、skills、`files/all/`）は変えない。計画・要件・設計の文書を PR に含めるのは F8 の前例に従う
- 土台は `main`。開いている PR のブランチ（#20〜#28・#35）には積まない
- flow の中で `claude -p` の比較テストをしない。`claude -p` の認証を用意しようとしない（F11）
- 比較テストの台本は PR に入れない（1 行の変更の PR にする。手順は PR の Testing に書く）
- City のルール 1・2・4（F9）。コミットメッセージと PR のタイトル・本文は英語

## Non-goals

- tascon-backend・tascon-frontend の `.claude/CLAUDE.md` を直すこと（F10。mayor に提案済み）
- `AGENTS.md` の中身を変えること、`.claude/CLAUDE.md` を根の `CLAUDE.md` に移すこと
- flow の中で `claude -p` を動かすこと、その認証を用意すること（F11）
- claude-md-maintenance を直して「比較テストをレビューの時に回してよい」を一般のルールにすること。今回の扱いは人がこの PR について決めた例外で、ルールは変えない
- `rule-tester` が import を観察できないこと（F5）を、ルールや `rule-tester` の定義を直して解くこと
- 開いているスタックの並べ替え・restack

## 方式の比較

### 軸 A: 直し方（前の版のまま）

- **A1. 1 行目を `@../AGENTS.md` にする（推奨）**: 人の依頼そのもの。import の相対の道は import を書いたファイルから解決されるので、`.claude/CLAUDE.md` から見た `../AGENTS.md` は根の `AGENTS.md` を指す。worktree でも同じ。差分は 1 行
- A2. `.claude/CLAUDE.md` を根の `CLAUDE.md` に移す: 人の依頼と違う。claude-md-maintenance の `paths` や `rule-tester` の指示が `.claude/CLAUDE.md` を前提にしており、変える所が増える
- A3. `.claude/AGENTS.md` を根の `AGENTS.md` への symlink にする: 人の依頼と違う。正本が分かりにくく、symlink を扱えない環境がある

### 軸 T: 比較テストの場面の作り方（前の版のまま。この版では、レビューの人が行う手順の中身として使う）

期待する行動: リポジトリの根で始めたセッションで、ファイルを読まなくても `AGENTS.md` の方針が効く。

- T1. `rule-tester` だけで比較する: `rule-tester` は `AGENTS.md` を自分で Read する（F5）ので、import の道の正否で差が出ない。差が出なければ手順 6 で人の頼んだ変更を「ノイズ」として取り消すことになる
- **T2. ヘッドレスの `claude -p` で場面を作る（推奨）**: 変更前と変更後の 2 つの worktree を、rig の外・session の scratchpad の外の一時ディレクトリに置き、道具・hook・MCP を止めた `claude -p` に同じプロンプトを与える。本番でルールが効く場面（起動時の読み込み）そのものを作れる。claude-md-maintenance の手順 1 の「ダミーのファイル等で場面を作る」に沿う
- T3. 比較テストをしない: claude-md-maintenance の必須手順に反する。人の決定もレビューの時に行うことを求めている

### 軸 V: flow の中の確かめと PR の Testing（この版で足した）

- **V1. flow の中では `check-import.sh` だけを行い、`claude -p` の比較（T2）は手順ごと PR の Testing に書く（推奨）**
  - 利点: 人の決定（F11）の文そのもの。`check-import.sh` はモデルを呼ばず、認証が無くても動き、import の道の正否（`AGENTS.md` が指示に入るか）を直接見る。レビューの人は Testing の手順をそのまま写して比較できる
  - 欠点: 行動の差（claude-md-maintenance の手順 6 の判定）は、マージの前のレビューまで分からない。Testing に、差が出なかったときの扱いを書いて補う（D3）
- V2. V1 に加えて、flow の中でも `claude -p` を起動してみて、動けば比較する
  - 利点: 認証がたまたまあれば、レビューの前に結果が出る
  - 欠点: mayor の補足が「flow の中では行わず」と決めている。前の flow で未ログインと分かっており、試す意味が薄い
- V3. flow の中では何も確かめず、Testing に手順だけを書く
  - 利点: 手間が最も少ない
  - 欠点: 人の決定が許した確かめを捨てる。直しが import の道を本当に正すことを、PR を出す前に示せない

## 設計

### D1. 変更（前の版のまま）

`.claude/CLAUDE.md` の 1 行目 `@AGENTS.md` を `@../AGENTS.md` にする。ほかの行は変えない（A1）。

### D2. ブランチ・PR の形（前の版のまま）

- ブランチ `fix/claude-md-agents-import-path` を `main` から切る。ほかのスタックには積まない（`git-spice ls --all` で `main` の 1 つ上にあることを確かめる）
- type は `fix`（import が根の `AGENTS.md` を読み込まない不具合の修正）。ブランチ名と PR タイトルの type を揃える
- コミットは 2 つ: 計画・要件・承認済みの設計を入れる `docs` コミット（F8）と、D1 の `fix` コミット。どちらも英語で body 付き。コミットの前に日本語訳を bead の notes に書く。hook を飛ばさない
- PR は 1 本、土台は `main`。本文はテンプレートの節に従う。Related Documents に Plan 行（この PR で計画が終わるので ✅）と Spec 行を書く。push と PR の作成は `git-spice`（`net-retry` を付ける）

### D3. 比較テストの扱い（V1。この版で書き直した）

flow の中で行うこと:

- `origin/main` を detach した変更前の worktree と、同じコミットに D1 の 1 行だけを未コミットで置いた変更後の worktree を、rig の外・scratchpad の外の一時ディレクトリに置く（前の flow の `/tmp/dws-claude-md-import-test/` の形）
- それぞれで `check-import.sh` を走らせ、rc と出力を記録する。期待は変更前 rc=1（`AGENTS.md` が読み込まれない）、変更後 rc=0
- `claude -p` の比較のセッションは起動しない。認証を用意しない

PR の Testing に書くこと（英語）:

1. flow の中で行った確かめ: `check-import.sh` が何を見るか（stub の API に向けて送られる指示に `AGENTS.md` が入るか。モデルは呼ばない）、変更前のコミット、`claude` の版、変更前と変更後の rc
2. レビューの時に行う確認（`claude -p` の比較）の手順: 2 つの worktree の作り方と置き場の条件（rig の外、scratchpad の外、上のディレクトリに `CLAUDE.md`・`AGENTS.md`・`.claude/` が無い所）、F12 の印のままの `claude -p` の起動、比較 1 のプロンプト（`prompt-1.txt`）と期待する行動、差が出ないときに 1 度だけ使う比較 2 のプロンプト（`prompt-2.txt`）と期待する行動、判定の基準（claude-md-maintenance の手順 6: 期待する行動が変更前に無く変更後にあるかだけで見る）。プロンプトの全文は `<details>` に入れる
3. 比較 1 でも比較 2 でも差が出なかったときの扱い: この PR をマージせず閉じる（claude-md-maintenance の手順 6 の「取り消す」に当たる）

PR の Notes に書くこと: 比較テストをレビューの時に回したのは人の決定（2026-12-23）によること、flow の `claude -p` は未ログインで動かなかったこと、`rule-tester` を使わず T2 で場面を作る理由（F5）。

計画の Decision Log に書くこと: 人の決定で、claude-md-maintenance の「コミット前にその場で比較し、場面を作れないまま変更を残さない」を、この PR に限りレビューの時の確認に置き換えたこと。

### D4. ほかの確かめ（前の版のまま）

- `git grep -n '^@AGENTS.md'` が何も出さず、`git grep -n '^@../AGENTS.md'` が `.claude/CLAUDE.md:1` だけを出す
- `bash .lefthook/pre-commit/check-docs.sh`・`check-links.sh` と markdownlint が通る。CI の `checks` が通る
- `.claude/CLAUDE.md` の diff が 1 行の置き換えだけ

### D5. 失敗の扱い（この版で書き直した）

| 場合 | 扱い |
|---|---|
| `check-import.sh` が変更前 rc=1、変更後 rc=0 | 変更を残し、PR を作る（通常の道） |
| 変更前が rc=0（今の `main` でも `AGENTS.md` が読み込まれる） | 依頼の前提が崩れている。変更を残さず、PR を作らず、mayor にメールで知らせる |
| 変更前 rc=1 で、変更後が rc=1 | 直しが効いていない。変更を残さず、PR を作らず、mayor にメールで知らせる |
| どちらかが rc=2（request を取れない） | `check-import.sh` は人の決定で「してよい」とされた確かめで、PR の条件ではない。変更を残して PR を作り、Testing に「走らせたが request を取れなかった」と理由を書く |
| `main` の 1 行目が既に `@../AGENTS.md` | 直す物が無い。変更もコミットもせず、mayor に知らせる |
| `main` が動いて衝突した | `git-spice repo sync` と `git-spice stack restack --branch fix/claude-md-agents-import-path` で載せ直す（ほかのスタックは restack しない） |

### D6. 範囲の外の事（前の版のまま）

- tascon-backend・tascon-frontend の同じ不具合（F10）は mayor に提案済み。この PR に含めない
- `rule-tester` が import を観察できない事（F5）は、この PR では D3 の T2 で扱う

### D7. 前の flow の成果物の扱い（この版で足した）

- artifact_root と plan_path は前の flow と同じ（F11）。要件（`requirements.md`）と計画は、この設計に合わせて後の段が書き直す。前の要件の REQ-011（比較テストができなければ変更を残さない）は人の決定で置き換わる
- 前の flow の台本（F13）は、残っていれば使ってよい。無ければ計画の正本から置き直す。台本は PR に入れない
- 前の flow の報告（`implementation-summary.md`・`factory-run.md`・`publish-result.md`・`comparison-test.md` 等）は PR に入れない。この flow の段が上書きする

## Acceptance criteria

- AC1. ブランチの先端で、`.claude/CLAUDE.md` の 1 行目が `@../AGENTS.md`。`origin/main` からの `.claude/CLAUDE.md` の diff はこの 1 行の置き換えだけ
- AC2. ブランチは `fix/claude-md-agents-import-path`、merge base は `origin/main`、`git-spice ls --all` で `main` の 1 つ上。開いている PR のブランチを含まない
- AC3. flow の中で `check-import.sh` を変更前と変更後で走らせ、結果（期待は rc=1 と rc=0）が成果物と PR の Testing にある。rc=2 のときはその理由が Testing にある
- AC4. PR の Testing に、レビューの時に行う `claude -p` の比較の手順（worktree の作り方と置き場の条件、印、2 つのプロンプトの全文と期待する行動、判定の基準、差が出なかったら PR をマージせず閉じること）がある。flow の中で、モデルを呼ぶ `claude -p` の比較のセッションを起動していない（stub に向けて `claude -p` を起動する `check-import.sh` は AC3 のとおり行う）
- AC5. コミットは `docs`（計画・要件・設計）と `fix`（D1）の 2 つで、英語・body 付き。PR タイトルの type は `fix`
- AC6. PR は `main` 向けの 1 本で、テンプレートの節、✅ の付いた Plan 行、Spec 行を持ち、Notes に比較テストをレビューの時に回した理由がある
- AC7. `check-docs.sh`・`check-links.sh`・markdownlint が通り、CI の `checks` が通る
- AC8. 変更するファイルは `.claude/CLAUDE.md` と、計画・要件・設計の文書だけ。比較テストの台本は PR に無い

## 未解決の問い

人に答えを求める問いは無い。次は後の段で確かめる点で、既定の扱いを添える。

- Q1. PR の Testing に `check-import.sh` の台本の全文も載せるか。既定: 載せない。何を見る確かめかと結果だけを書く（人の決定は結果を書くことを許しており、台本を求めていない。レビューの人が行うのは `claude -p` の比較で、そちらは手順ごと書く）
- Q2. Testing の手順の英文と、`prompt-1.txt`・`prompt-2.txt` を英訳するか。既定: プロンプトは日本語のまま `<details>` に入れる（比較の場面の再現には、前の flow と同じ文面が要る）。手順の説明の文は英語にする

## 承認の状態

**approved（autonomous。dws-icq5i、iteration 1、`design-approval.md`）。** 承認の lane が AC4 の文言だけを D3 に合わせて明確にした（中身は変えていない）。autonomous で承認できる根拠:

- 変える物（`.claude/CLAUDE.md` の 1 行目）、変え方（`@../AGENTS.md`）、土台（`main`）は、人の依頼の文がそのまま決めている
- 比較テストを flow の中でせず PR の Testing に手順ごと書くこと、変更を残して PR を作ること、`check-import.sh` を flow の中で行ってよいことは、人の決定（2026-12-23）と mayor の補足が決めている
- 場面の作り方（T2）は claude-md-maintenance の手順 1 と `rule-tester` の定義（`omitClaudeMd: true`）から、差が出なかったときの扱い（PR を閉じる）は同じルールの手順 6 から決まる
- D5 の、`check-import.sh` が依頼の前提に反するときに PR を作らない扱いは、依頼の文の前提（「直下の AGENTS.md が読み込まれていない」）と City のルール 2 から決まる
- ブランチ名・type・コミットの分け方・PR の形は、git-spice-workflow・COMMIT_CONVENTION・City のルール 1・PR #32 の前例から決まる
- 人に答えを求める問いは残っていない（Q1・Q2 は既定の扱いで到達点を変えない）
