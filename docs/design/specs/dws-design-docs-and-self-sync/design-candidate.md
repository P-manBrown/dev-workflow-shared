# Design candidate: dev-workflow-shared 自身の計画と仕様を docs/design/ に置き、自身も共通ファイルの同期の対象にする

- Bead: dws-kw56e（step `requirements.brainstorm-design`、iteration 1、attempt 1）
- Workflow root: dws-50hgu（superpowers-build）／依頼の部分: dws-uj3t4（依頼 gc-enf8、後で行う項目 (ax)）
- Approval mode: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）
- Approval status: **approved**（承認の lane dws-mrnii、iteration 1、autonomous、2026-12-02。`.gc-artifacts/dws-design-docs-and-self-sync/brainstorming/approval-summary.md`）

## Superpowers checklist 1-5 の記録

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | project context の確認 | done | 「確かめた文脈」。同期の台本・ワークフロー・名前の確かめ・保護の hook・CI・手元の計画と仕様・進行中の build（dws-y628・dws-4a44）を読み、一時の clone で dws 自身への同期を試した |
| 2 | Visual Companion | 不要（申し出ない） | 画面・図の比較で決める問いが無い。すべて文で決まる |
| 3 | 問い（1 つずつ） | 人に問う事は無い | 依頼・mayor の notes・リポジトリの決まりから決まる。判断は「仮定」に記録 |
| 4 | 方式の比較（2〜3 案） | done | 「方式の比較」。軸 1（自身を同期の対象にする形）で 3 案、軸 2（最初の同期の入れ方）で 2 案 |
| 5 | 設計を節ごとに示す | done | 「設計」の S1〜S5 |

## 求められていること

依頼 gc-enf8 の原文（人のメール、2026-12-02）:

1. dev-workflow-shared 自身の計画と仕様の置き場を docs/design/ にする（計画 `docs/design/plans/active/<slug>.md`、仕様 `docs/design/specs/<slug>/` に `requirements.md` と `design-candidate.md`）
2. dev-workflow-shared 自身も、共通のファイルの同期の対象にする

mayor の決定（部分 dws-uj3t4 の notes）:

- 土台は main。main から切る別のスタックにし、未マージの build dws-y628 のスタックの上には積まない
- 仕上がりは 1 本の一直線のスタックで、下から main → 文書 → 関心事ごとの PR
- 進行中の dws-y628・dws-4a44 は `files/all/` を変える。dws 自身を同期の対象にした後は dws の中の写しにも関わるので、どちらが先にマージされても成り立つ形にする
- 到達点を満たせないと分かったとき、比較テストが行えないときは、推測で別の形にせず、理由の事実を記録して mayor にメールで知らせる

## 確かめた文脈

- F1: 同期は `.github/workflows/sync.yml`。main への push と毎日の schedule で動き、`targets` ジョブが `sync/targets.txt` の行から matrix を組み、配る先ごとに GitHub App の token を作って `sync/sync.sh source target <名前>` を走らせ、差があれば配る先に `sync/dev-workflow-shared` ブランチの PR を出す。差が無ければ開いている同期の PR を閉じる
- F2: `sync/sync.sh` は source の HEAD の木から読み、target の作業ツリーと index を書く。一時の clone で source と target を同じ dws にして走らせると、25 か所を写し（`copied:`）、`.claude/rules/claude-md-maintenance.md` を消して `.claude/rules/shared/claude-md-maintenance.md` に置き換え（manifest の `delete` の `replaced_by`）、`.claude/settings.json` を作って hook を 4 つの event に登録した。コミットして 2 回目を走らせると `result: no-changes`
- F3: `.github/pull_request_template.md` の写しは、dws の今の版と Related Documents の 2 行だけが違う（dws は `.claude/plans/`・`.claude/specs/`、共通の版は `docs/design/`）。`.github/COMMIT_CONVENTION` と `claude-md-maintenance.md` は dws の今の版と同じ中身
- F4: `sync/check-target-names.sh` は `sync/targets.txt` の名前が許す場所の外に無いことを HEAD で確かめる。許す場所は `sync/targets.txt`・`.claude/specs`・`.claude/plans`・`docs/design`・`.devcontainer.json`・`.devcontainer-lock.json`・`files/all/.claude/shared-files.json`。F2 の同期をコミットした clone では、写しの `.claude/shared-files.json`（manifest の `delete` の `repos` に配る先の名前がある）で落ちた
- F5: dws の名前（dev-workflow-shared）は AGENTS.md・sync.yml・共通の写しの文（`shared-files.md`・`protect-shared-files.sh`）など多くの所に書かれている。`sync/targets.txt` に足すと F4 の確かめがそれらで落ちる
- F6: `.claude/rules/shared-files-source.md` は「配る先の一覧は`sync/targets.txt`だけ」「配る先のリポジトリ名を`sync/targets.txt`以外に書かない（`.claude/specs/`・`.claude/plans/`を除く）」と書く。配る先を増やすときは同期の GitHub App をそのリポジトリに入れる
- F7: 保護の hook `protect-shared-files.sh` は、リポジトリの根の `.claude/shared-files.json` の `copy` に当たる道への Edit・Write を止める。dws では `files/all/...` は根からの道が `files/all/` で始まるので当たらず、正本の編集は止まらない
- F8: dws の CI（`ci.yml`）は `bash sync/tests/run.sh`・`files/all/**/tests/run.sh`・追跡している全 `*.sh` の ShellCheck・全 Markdown の markdownlint を `checks` にまとめる。写しは `files/all/` と同じ中身なので、`files/all/` が通れば写しも通る。共通の `check-docs.sh` は dws の今の木で exit 0
- F9: dws 自身の計画と仕様の今の置き場は `.claude/plans/active/hooks-authoring-autofix.md`（`Spec: .claude/specs/hooks-authoring-autofix.md`）と `.claude/specs/hooks-authoring-autofix.md`（中身は design candidate）だけ。`.claude/plans`・`.claude/specs` を書いている所は、`.claude/CLAUDE.md`（実装の分担の行）、`.claude/skills/git-spice-workflow/SKILL.md`（ブランチ作成ルールの 1 行）、`shared-files-source.md`（F6）、`.github/pull_request_template.md`（F3）、`sync/check-target-names.sh` とその試し、`sync/tests` の settings の試しの fixture（`plansDirectory`、同期と関係しない値）
- F10: dws には `.claude/agents/rule-tester.md` が無い。手元の `claude-md-maintenance.md` は比較テストで `rule-tester` を使う手順を定めている。F2 の同期で `rule-tester.md` と `rule-tester-guard.sh` が dws に入る
- F11: 進行中の build dws-y628（未マージ、4 本）は `files/all/` の plans-maintenance・markdown.jq・check-plan-completion.sh・PR テンプレートを変え、spec を `docs/design/specs/<slug>/` のディレクトリにする。その文書は `docs/design/plans/active/plans-rules-repo-owned-only.md` と `docs/design/specs/plans-rules-repo-owned-only.md`（1 ファイル）
- F12: 進行中の build dws-4a44（実装はまだ）は `files/all/` に `git-spice-workflow` などの Skill・ルール・hook を足す。計画の Task 1 は `.claude/specs/shared-files-from-backend-main.md` と `.claude/plans/active/shared-files-from-backend-main.md` を作り、確かめの C3 は配る先の名前がそこにあっても `test-target-names.sh` が通ることを前提にしている。dws 自身の古い `git-spice-workflow` は直さない（範囲の外）と決めている
- F13: 過去の記録: `docs/decisions/shared-checks-distribution.md` は配る経路を「`files/all/` を manifest の `copy` に従って配る先の同じ道へ写す」1 つに決め、2 つ目の経路を足す案（呼び出せるワークフロー）を採らなかった。dws-4a44 の設計は「このリポジトリは配る先ではない」を前提にしている（この依頼で変わる前提）。dws 自身を配る先にする案を試して失敗した記録は無い
- F14: GitHub App が dws に入っているかは、App の資格情報が無いのでこの段では確かめられない

## 制約

- 同期の正本は `files/all/` だけ。写しは同期で受け取り、受け取った側では直さない（`shared-files-source.md`・`shared-files.md`）
- `.claude/CLAUDE.md`・`.claude/rules/`・`.claude/skills/` を 1 行でも変えたら、コミット前に claude-md-maintenance の比較テストを行う。行えないときはその変更を入れず mayor に知らせる
- ルール・Skill に理由・経緯を書かない。理由は計画の Decision Log と decisions に書く
- 配る先のリポジトリ名を許す場所の外に書かない。文章には「配る先」と書く
- 外科的変更。依頼に直接結び付かない行は変えない
- dws-y628・dws-4a44 のどちらが先にマージされても成り立つこと

## やらないこと（Non-goals）

- `files/all/` の中身を変えること（共通の版の決まり・台本は変えない）
- dws に `lefthook.yml` を足して Git の hook を動かすこと（写しの `.lefthook/` は Claude Code の hook `check-docs-hook.sh` からだけ使われる）
- 写しが正本と揃っていることを CI で確かめる仕組み（方式 C）
- manifest の `delete` の `repos` を消すこと（既存の技術的負債 `manifest-delete-repos-after-first-sync.md` の範囲）
- 同期の GitHub App を dws に入れる操作そのもの（人の操作）
- dws-y628・dws-4a44 の文書や計画を、この build から直すこと（S4 の「土台に入った物の移動」を除く）
- `hooks-authoring-autofix` の計画の完了の判定や、中身の節の書き直し

## 方式の比較

### 軸 1: dws 自身を同期の対象にする形

#### 方式 A（推す）: 同期のワークフローが、自身のリポジトリを常に配る先に足す

`sync.yml` の `targets` ジョブが、`sync/targets.txt` の行に、ワークフローを動かしているリポジトリの名前（`GITHUB_REPOSITORY`（式では `github.repository`）の `/` の後ろ）を足して matrix を組む。`sync/targets.txt` には自身を書かない。

- 長所:
  - 今の経路（F1）と同じ。同期の PR・差が無いときの扱い・失敗の扱いがほかの配る先と同じになる
  - 名前を書かないので F4・F5 の確かめと衝突しない
  - `files/all/` が変わるたびに、どの build が先にマージされても次の同期が dws の写しを揃える（mayor の「どちらが先でも」を経路が満たす）
- 短所:
  - 同期の GitHub App を dws に入れる人の操作が要る（F6・F14）。入っていないと dws の matrix のジョブが token の作成で落ちる
  - 「配る先の一覧は `sync/targets.txt` だけ」の文を変える
  - `files/all/` を変える PR のマージの後、dws にもう 1 本の同期の PR が来る

#### 方式 B: `sync/targets.txt` に dws を書き、名前の確かめが自身の名前を除く

- 長所: ワークフローを変えない。一覧が 1 か所のまま
- 短所: 自身の名前は F5 のとおり多くの所にあり、名前の確かめに「自身の名前だけ別」の扱いを足す。自身の名前をどう知るか（決め打ちか remote から読むか）の決めが増える。「名前を一覧の外に書かない」決まりの例外が名前の確かめの中に隠れる

#### 方式 C: 正本を変える PR の中で写しも揃え、CI で一致を確かめる

`files/all/` を変える PR が、同じ PR で `sync.sh` を自身に走らせた結果も含め、CI が「自身に `sync.sh` を走らせて差が無い」ことを確かめる。

- 長所: App が要らない。写しが遅れない。PR が 1 本で済む
- 短所: 同期のワークフローの対象ではないので、依頼の「同期の対象にする」の読みから外れる。`files/all/` を変える PR とスタックのすべてが写しも持ち、差分が倍になり、restack のたびに写しを作り直す。F13 の「配る経路は 1 つ」に対して、2 つ目の受け取り方を作る

**選択: 方式 A。** 依頼の「同期の対象」は `shared-files-source.md` が定める「同期のワークフローが同期の PR で写す」相手のことと読むのが自然で、A だけがそれをそのまま満たす。B は名前の決まりに隠れた例外を作り、C は依頼の読みから外れ、F13 で採らなかった「2 つ目の経路」に近い。

### 軸 2: 最初の同期をどう入れるか

#### 方式 A2（推す）: このスタックの中で、自身への最初の同期の結果をコミットする

PR-1 の中で `bash sync/sync.sh <worktree> <worktree> dev-workflow-shared` を走らせ、その出力をそのままコミットする。

- 長所:
  - `rule-tester` が dws に入り（F10）、PR-1 の上の段と PR-2 で、claude-md-maintenance の比較テストを手順どおりに dws の中で行える
  - マージの時点で PR テンプレートが `docs/design/` を指し、到達点 1 が App の導入の時期に左右されない
  - 自身を同期したときの中身（消える・置き換わる・hook が登録される）をレビューで見られる
- 短所:
  - 差分が大きい（25 か所と `settings.json`）
  - 土台が動く（dws-y628・dws-4a44 が先にマージされる）と写しが古くなるので、restack のたびに作り直す

#### 方式 A1: このスタックでは写さず、マージの後の同期のワークフローに任せる

- 長所: 差分が小さい。restack で作り直す物が無い
- 短所: dws に `rule-tester` が無いまま、このスタックで `.claude/CLAUDE.md`・手元の Skill・ルールを変えることになり、比較テストを手順どおりに行えない。App が入るまで PR テンプレートが古い置き場を指したまま

**選択: 方式 A2。** 比較テストを行えることがこの build の条件（mayor の notes・claude-md-maintenance）であり、A1 ではそれが満たせない。

## 設計（方式 A + A2）

### S1. スタックの形

main から切る別のスタック。下から:

1. 文書のブランチ `docs/dws-design-docs-and-self-sync`（保存の段が作る。計画・`requirements.md`・この `design-candidate.md`）
2. PR-1: dws 自身を同期の対象にする（S2）。タイトルの例 `feat: sync the shared files into this repository itself`
3. PR-2: dws 自身の計画と仕様を `docs/design/` に置く（S4）。タイトルの例 `docs: keep this repository's plans and specs under docs/design`

PR-2 の比較テストが PR-1 の `rule-tester` を使うので、この順にする。ブランチの名前・type・コミットの分け方は計画の段が git-spice-workflow に従って決める。

### S2. PR-1: 自身を配る先にする

コミットの単位（計画の段が細かく決める）:

1. 名前の確かめ: `sync/check-target-names.sh` の許す場所に、写しの `.claude/shared-files.json` を足す。`sync/tests/test-target-names.sh` に「根の `.claude/shared-files.json` に名前があっても通る」と「そのほかの根のファイルでは落ちる（今の試しのまま）」を確かめる試しを足す。既存の `.claude/specs`・`.claude/plans` の除外は残す（F12。S4 の技術的負債で扱う）
2. ワークフロー: `sync.yml` の `targets` ジョブで、`sync/targets.txt` の空でない行に自身のリポジトリの名前を足した JSON の配列を出す。名前は決め打ちせず、`GITHUB_REPOSITORY`（式では `github.repository`）の `/` の後ろから取る。`github.event.repository` は `schedule` の実行の payload に無いので使わない。`sync/targets.txt` は変えない
3. 最初の同期: `bash sync/sync.sh <worktree> <worktree> dev-workflow-shared` の出力（写し・`.claude/rules/claude-md-maintenance.md` の削除・`.claude/settings.json`）を手を加えずにコミットする
4. ルール: `shared-files-source.md` の「配る先を増やす・減らすとき」に、このリポジトリ自身は同期のワークフローが常に配る先に入れること、`sync/targets.txt` には書かないことを足す。「配る先の一覧は`sync/targets.txt`だけ」の文と、「配る先のリポジトリ名を`sync/targets.txt`以外に書かない（…を除く）」の行の本文は、それと食い違わない形に直す（例: 後者の対象を`sync/targets.txt`に書いた名前に限る。dws 自身の名前は AGENTS.md・`sync.yml`・写しにあるため）。後者の括弧の中は S4 で変える。claude-md-maintenance の比較テストを 3 の後で行う（S5）
5. 記録: `docs/decisions/` に、自身を同期の対象にする形（軸 1・軸 2 の比較と選択）を 1 件書く。`docs/tech-debt/active/manifest-delete-repos-after-first-sync.md` の Area と Proposed Resolution に、写しの `.claude/shared-files.json` の除外も同じ時に外すことを足す

PR-1 の Notes に、マージの前に人が同期の GitHub App を dws に入れる必要があること（F6・F14）を書く。

### S3. 土台が動いたときの扱い（どちらが先にマージされても）

- 写し: PR-1 の 3 のコミットは「その時の土台に対する `sync.sh` の出力」であることだけが決まり。restack の後と push の前に、PR-1 の先端で `sync.sh` を自身に走らせ、`result: no-changes` でなければ 3 のコミットを作り直す（直すのではなく、出力で置き換える）
- dws-4a44 が先にマージされ、`git-spice-workflow` が manifest の `copy` に入ったとき: 3 の出力が手元の `git-spice-workflow` を共通の版で置き換える。PR-2 は手元の `git-spice-workflow` を変えない（写しを直すことになるため）
- dws-y628 が先にマージされたとき: 写しの plans-maintenance などは 3 の作り直しで揃う
- このスタックが先にマージされたとき: 後の build の `files/all/` の変更は、マージの後の同期のワークフローが dws への同期の PR で届ける（方式 A）

### S4. PR-2: 計画と仕様を docs/design/ に置く

- 移す: `.claude/plans/active/hooks-authoring-autofix.md` → `docs/design/plans/active/hooks-authoring-autofix.md`、`.claude/specs/hooks-authoring-autofix.md` → `docs/design/specs/hooks-authoring-autofix/design-candidate.md`（中身が design candidate なので）。`git mv` で移し、計画の `Spec:` 行は `docs/design/specs/hooks-authoring-autofix/`（ディレクトリ）を指す。計画の本文で spec の道を書いた 1 か所も新しい道にする。ほかの行・節は変えない
- 土台に入った物: PR-2 を最後に restack した時、ほかの build のマージで dws の計画・仕様が `docs/design/` の形の外（`.claude/plans/**`、`.claude/specs/**`、`docs/design/specs/<slug>.md` の 1 ファイル）に増えていたら、同じ形で移す。仕様の 1 ファイルは中身が要件なら `requirements.md`、設計なら `design-candidate.md` にする。どちらか決められないとき、または同じ slug の物が `docs/design/` にすでにあるときは移さず、bead に書いて mayor に知らせる
- 文の道を直す:
  - `.claude/CLAUDE.md` の実装の分担の行: `.claude/plans/` → `docs/design/plans/`
  - `.claude/skills/git-spice-workflow/SKILL.md` のブランチ作成ルールの 1 行: `.claude/plans/` → `docs/design/plans/`（S3 のとおり、共通の版に置き換わっていたら変えない）
  - `shared-files-source.md` の名前の例外の括弧: `.claude/specs/`・`.claude/plans/` → `docs/design/`
- `sync/check-target-names.sh` の `.claude/specs`・`.claude/plans` の除外は残す。dws-4a44 の計画がそこに配る先の名前を書く文書を作るため（F12）。`docs/tech-debt/active/` に、「main の `.claude/plans`・`.claude/specs` に計画・仕様が無くなったら、その除外と、それを確かめる試しの fixture を消す」を 1 件記録する
- `.github/pull_request_template.md` は PR-1 の写しで `docs/design/` を指すので、PR-2 では変えない

### S5. 比較テスト（claude-md-maintenance）

- 対象: PR-1 の `shared-files-source.md`、PR-2 の `.claude/CLAUDE.md`・`shared-files-source.md`・`git-spice-workflow/SKILL.md`（変えるときだけ）
- 手順は dws の claude-md-maintenance（PR-1 の 3 の後は写しの `.claude/rules/shared/claude-md-maintenance.md`）のとおり。`rule-tester` は PR-1 の 3 で dws に入った物を使う。Claude Code が `.claude/agents` を読むのはセッションを始めたディレクトリなので、テストする worktree で起動した headless の Claude に行わせる
- 期待する行動とプロンプトは計画の段が手順 1 で決める。行動の差が出ない変更は、手順 6 の「対象・範囲を分かりやすくするだけの書き換え」に当たるかを判定し、当たらなければ取り消す。取り消した結果、到達点 1 の文が古いまま残るときは、それを bead に書いて mayor に知らせる
- 比較テストを行えないときは、その変更を入れず mayor に知らせる

### 失敗の扱い

- 同期の App が dws に入っていない: マージの後の同期の実行で dws のジョブが token の作成で落ちる。ほかの配る先のジョブは `fail-fast: false` で続く。PR-1 の Notes と、マージの前の人への知らせ（PR の段）で防ぐ
- 写しの古さ: S3 の確かめで push の前に見つける
- 名前の確かめ: S2 の 1 が無いと、PR-1 の 3 と、マージの後の dws への同期の PR が CI で落ちる（F4 で確かめた）

## 受け入れの条件

スタックの先端（push の前、origin の今の土台の上）で:

1. `bash sync/tests/run.sh` が全件通る。追加した試しが、根の `.claude/shared-files.json` の名前を許し、ほかの根のファイルの名前を落とすことを確かめている
2. `files/all/**/tests/run.sh`、追跡している全 `*.sh` の ShellCheck、全 Markdown の markdownlint が通る
3. `bash sync/sync.sh <先端の worktree> <同じ worktree> dev-workflow-shared` が `result: no-changes` を出す
4. `sync.yml` の `targets` ジョブの式を、`GITHUB_REPOSITORY` を与えて手元で走らせると、`sync/targets.txt` の空でない行と自身の名前を並べた JSON の配列を出す。`sync.yml` が `github.event.repository` を使っていない。`sync/targets.txt` に自身の名前が無い。`shared-files-source.md` の「配る先の一覧」の文と「配る先のリポジトリ名を書かない」の行が、dws 自身を同期のワークフローが常に配る先に入れ `sync/targets.txt` に書かないことと食い違わない
5. `git ls-files .claude/plans .claude/specs` が空。`docs/design/plans/active/hooks-authoring-autofix.md` と `docs/design/specs/hooks-authoring-autofix/design-candidate.md` があり、計画の `Spec:` 行がそのディレクトリを指す。S4 の「土台に入った物」も同じ形になっているか、移さなかった理由が bead にある
6. `.claude/CLAUDE.md`、手元の `git-spice-workflow`（または共通の版）、`shared-files-source.md`、`.github/pull_request_template.md` が計画・仕様の置き場として `docs/design/` を指し、`.claude/plans`・`.claude/specs` を置き場として書いていない（`check-target-names.sh` の除外・その試し・settings の試しの fixture・技術的負債の記録を除く）
7. 変えたルール・Skill・CLAUDE.md の比較テストの結果が、各 PR の Testing にある
8. `docs/decisions/` の決定 1 件と、技術的負債の記録（新しい 1 件と既存 1 件の更新）があり、共通の `check-docs.sh` が通る

マージの後に判定:

- 9: PR-1 のマージの後の同期の実行で、matrix に dws のジョブがあり、成功する（差が無ければ `result: no-changes` で同期の PR を出さない）。前提として同期の GitHub App が dws に入っている

## 仮定（autonomous のため人に問わず、ここに記録）

- A1: 依頼 2 の「同期の対象」は、`shared-files-source.md` が定める同期のワークフローの配る先のことと読む（方式 C を採らない根拠）
- A2: このスタックで `sync.sh` の出力をコミットするのは、同期の PR と同じ中身を先に入れることで、受け取った側で写しを直すこと（共通の決まりで禁止）には当たらないと読む。中身は `sync.sh` の出力そのもので、受け入れの条件 3 で確かめる
- A3: 写しのコミット（PR-1 の 3）は、claude-md-maintenance の比較テストの対象ではないと読む。ほかの配る先の同期の PR と同じく、共通の版の変更は正本を変えた時に配る先で比較テストされている。dws 自身の判断で書いた行が無い
- A4: 仕様のディレクトリの中の名前（`requirements.md`・`design-candidate.md`）は依頼の原文の形で、build の保存の段がこの形で書く。リポジトリのルールには書かない（共通の版の決まりは dws-y628 が `docs/design/specs/<slug>/` を定める）
- A5: 既存の `hooks-authoring-autofix` の計画は `active` のまま移す。完了の判定は plan-completion の役目で、この依頼の範囲の外
- A6: 進行中の dws-4a44 の計画が `.claude/specs`・`.claude/plans` に文書を作ること（F12）は、この build からは直さず、mayor に知らせる（この段で `gc mail send mayor`）
- A7: 同期の App の導入は人の操作で、PR-1 の Notes とマージの前の知らせで扱う。導入の有無は確かめられない（F14）ので、受け入れの条件 9 は「マージの後に判定」とする

## 自律の承認の根拠

依頼の原文（gc-enf8 の 1・2）、mayor の決定（dws-uj3t4 の notes の (1)〜(7)）、リポジトリの決まり（`shared-files-source.md`・claude-md-maintenance・decisions・tech-debt の共通の決まり）と、一時の clone での試し（F2・F4）が、変える物・方式・スタックの形・確かめを決めている。方式の選択（A・A2）は、依頼の読み（A1）と比較テストの条件から一つに決まり、人の好みで分かれる問いは残っていない。人の操作（App の導入）は設計の可否ではなく、マージの前の前提として扱える。

## 未解決の問い

- 人の答えが要る問いは無い
- 人の操作が要る事: 同期の GitHub App を dev-workflow-shared に入れる（PR-1 のマージの前。PR の段で人に知らせる）
- mayor への引き継ぎ: dws-4a44 の計画が `.claude/specs`・`.claude/plans` に文書を作る（A6）

## 履歴

- 2026-12-02 iteration 1: 初版（dws-kw56e）
- 2026-12-02 iteration 1: approved（autonomous、dws-mrnii）
