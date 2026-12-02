# 設計の候補: 配る物を tascon-backend の main を正として揃える（原文の 1・3・4・5）

- 依頼: gc-4qpz の dev-workflow-shared の部分（部分 dws-uatk、build root dws-4a44）
- 段: requirements.brainstorm-design（bead dws-6qtz）、iteration 1、attempt 1
- 承認の形: autonomous（gc.var.brainstorming_approval_mode=autonomous）
- 承認の状態: 承認済み（autonomous、2026-11-30、設計の承認の段 dws-4w31。要約は `design-approval.md`）。autonomous の承認の根拠は末尾の「承認の根拠」に書いた
- 見た物の版: 土台 `origin/docs/shared-checks-distribution` の先端 83b1225（2026-11-30 21:40 JST に fetch）、tascon-backend の main 90cd2fc

## Superpowers の手順 1〜5 の記録

1. 文脈の確認: 済み。読んだ物:
   - 部分 dws-uatk の説明と notes（事実 (1)〜(7)）、build root dws-4a44 の notes
   - 土台の `.claude/rules/shared-files-source.md`・`files/all/.claude/shared-files.json`・`files/all/.claude/rules/shared/{shared-files,claude-md-maintenance,scripts-authoring,plans-maintenance,tech-debt-maintenance}.md`・`files/all/.claude/skills/doc-gardening/SKILL.md`・`docs/decisions/shared-checks-distribution.md`・`.github/workflows/ci.yml`・`sync/sync.sh`・`sync/settings-hooks.json`・`sync/targets.txt`
   - tascon-backend の main（一時ディレクトリに浅く clone）の、原文の 1 の (a)〜(i) のファイル全部と `.claude/settings.json`・`.github/workflows/ci.yml`・`.devcontainer/postCreateCommand.sh`
   - 配る先のほかの2つ（tascon-frontend・devcontainer-features）の main で、同じ道にある写し（gh で木と中身を読んだ）
   - 前の build（dws-r2u2）の下書き `.gc-artifacts/doc-gardening-diff-scope/brainstorming/design-candidate.md`（直しの前の古いスタックを見て書かれている。食い違うときは今のスタックの中身を採った）
2. 見た目の補助（Visual Companion）: 申し出ない。画面・図の問いが無い（ファイルを移すことと文書の文言の変更だけ）
3. 確かめの問い: autonomous のため人に聞かない。答えを作らず、文脈で決まる所はその根拠を、決まりきらない所は仮定を「承認の根拠」に書いた。設計を止める問いは無い
4. 方式の比較: 下の「方式の比較」
5. 設計: 下の「設計」

## 分かった事実（設計の前提）

- F1: 土台の `files/all/` に、すでに backend の版と違う版で配っている物がある。違いは、共通の決まりに合わせた直し（計画の見出しが `Validation and Acceptance` でなく `Verification`、ルールの道が `.claude/rules/shared/`、shellcheck の注記、markdownlint の注記）。該当: `check-plan-completion.sh`・`check-links.sh`・`lib/index.sh`・`plan-completion/scripts/lib/markdown.jq`・`doc-gardening/SKILL.md`・`ISSUE_TEMPLATE/task.md`。同じ物: `rule-tester-guard.sh`・`check-docs-hook.sh`・`record-check.sh`・`check-docs.sh`・`pull_request_template.md`
- F2: backend の main の git-spice-workflow には、原文の (a) が言う「スタックPRのマージ」の前提の `bin/bundle exec rspec` の1行が、もう無い（マージは `git-spice branch merge`・`git-spice downstack merge` と CI のチェックの成功で行う形に変わっている）。その1行は、このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md`（古い版）に残っている
- F3: backend の main の版に残るプロジェクトの言葉:
  - git-spice-workflow「コミット内容ルール」の「新設したprivateメソッドやassociation（`has_many`等）」（Rails の言葉）
  - git-spice-workflow「スタックPRのマージ」の前提「ネイティブのスタックとマージのコマンドの設定は、`.devcontainer/postCreateCommand.sh`がコンテナを作るときに入れている」。その設定（`spice.forge.github.stacks`・`spice.experiment.merge`・`spice.merge.method squash`・`spice.submit.navigationComment false`）を入れているのは backend の postCreateCommand.sh だけで、frontend・devcontainer-features には無い
  - code-comments の `paths`（`app/**`・`config/**`・`db/**`・`lib/**`・`spec/**`・`bin/**`・`.claude/hooks/**`・`.lefthook/**`・`.devcontainer/**`）
  - `.lefthook/pre-commit/tests/test-check-links.sh`・`test-check-plan-completion.sh` の試しのデータ `app/x.rb`・`puts 1`
  - 計画の見出し `Validation and Acceptance`（git-spice-workflow・plan-completion の SKILL.md、`.lefthook/pre-commit/tests` の fixtures と試し）。共通の plans-maintenance の見出しは `Verification`
- F4: 原文の (h) のワークフローは外の Action をタグで指している（`amannn/action-semantic-pull-request@v5`・`actions/checkout@v7`）。shared-files-source.md は 40 文字のコミットの ID と `# vX.Y.Z` の注記を求める。`actions/checkout` は ci.yml が `3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1` で固定している
- F5: 配る先の今の写しのうち、同期で上書きされて消える独自の中身:
  - devcontainer-features の `.github/workflows/semantic-pull-request.yml` に `language` ジョブ（PR のタイトル・本文に日本語が無いかの確かめ）がある。backend の版に無い
  - devcontainer-features の git-spice-workflow に、PR へのコメント・レビュー・閉じるときのコメントの言語の決まり、PR テンプレートが無い前提の本文の構成、コミットの形式の直書きがある
  - tascon-frontend の git-spice-workflow は古い版（`execution-plan`・常に最上段に積む・コミットの英語の決まりの直書き）。「新設した関数・コンポーネント・型等」の例がある
  - tascon-frontend の `ISSUE_TEMPLATE/bug.yml` の placeholder はブラウザの言葉（ページ・ボタン・ブラウザの版）。backend の版は道具に依らない言葉
- F6: `.claude/hooks/tests/` には `test-plan-completion-trigger.sh` と `test-rule-tester-guard.sh`（配っている `rule-tester-guard.sh` の試し）があり、`run.sh` が無い。どちらも `../skills/plan-completion/scripts/lib/tempdir.sh` を読む。`.lefthook/pre-commit/tests/` と `plan-completion/scripts/tests/` には `run.sh` がある
- F7: `plan-completion-trigger.sh` は backend の `.claude/settings.json` の `PostToolUse`（matcher `Bash`、timeout 120）と `PostToolUseFailure`（matcher `Bash`、timeout 120）に登録されている。土台の `sync/settings-hooks.json` には無い
- F8: backend の main の git-spice-workflow と plan-completion は互いを呼ぶ（git-spice-workflow は Plan 行を「plan-completion skillの印の書き方に従って」書く。plan-completion は完了の処理の PR を「git-spice-workflow skillのブランチ作成ルールに従って」作り、その PR の Related Documents の書き方も持つ）。Plan 行の書式（✅ の付け方・N/A）は plan-completion の「PR本文のRelated Documentsの印」が持つ
- F9: 配る先の文書の置き場所は、今は `docs/design/{plans,specs,requirements}`・`docs/tech-debt/{active,completed}`・`docs/decisions/`・`ARCHITECTURE.md`（backend で確かめた。共通の doc-gardening・plans-maintenance・tech-debt-maintenance も同じ道）。前の build の仮定 A1・A2（`.claude/tech-debt/` に読み替え、`docs/design/` は入れない）は今は当たらない
- F10: tascon-frontend の main には `rule-tester` が無く、claude-md-maintenance は元の道の古い版。devcontainer-features には `.claude/rules/` が無い。`sync/sync.sh <元のリポジトリ> <配る先の写し> <リポジトリ名>` は、配る先の作業ツリーとインデックスを書き換えるだけで、コミット・push をしない
- F11: `files/all/` の下のルール・Skill は、このリポジトリでは読み込まれない（shared-files-source.md）。比較テストは配る先の worktree で行う形が決まっている。2026-11-22 に、backend を一時ディレクトリに clone し、その中で起動した headless の Claude から rule-tester を使う形で行えた（事実 (6)）

## 求める結果

- 原文の 1: (a)〜(i) が `files/all/` の同じ道にあり、manifest の `copy`（と、配る先に元の道の物があれば `delete` の `replaced_by`）、`shared-files.md` の `paths`、hook の登録（`sync/settings-hooks.json`）に入っている。中身は backend の main の版から、プロジェクトに依存する部分を除き、共通の決まり（F1 の直し）に合わせた物
- 原文の 1 の記録: 共通の版から外した部分ごとに、どのファイルのどの部分を外したか、各リポジトリが独自の Skill・ルール・台本として何を持つ必要があるか、共通の版がそれをどう指すかが、後の各リポジトリの作業が読める形で PR の中にある
- 原文の 3: 移した後の `files/all/` の版に、gc-i3ql の 1〜4 と (エ) の直しが入っている
- 原文の 4: 配らない物が `copy` に入っていない
- 原文の 5: (a) 名前・技術の言葉が残っていないことを1ファイルずつ読んで確かめ、(b) 配る台本が scripts-authoring.md の道具だけを使い、(c) Skill・ルールの変更ごとに比較テストを行った結果が、各 PR の Testing にある
- 形: 下から 土台（origin の今の先端）→ 文書 → 原文の 1 の PR 群 → 原文の 3 の PR 群 の一直線のスタック。関心事ごとに PR を分ける。並べた後の中身で、`bash sync/tests/run.sh` と CI（test・shellcheck・markdownlint）が通る

## 制約

- 正は backend の main（90cd2fc。作業の時に main が進んでいれば、その時の main を読み直し、違いを記録する）。backend の未マージの中身は移さない
- 変えるのは dev-workflow-shared の `files/all/`・`sync/settings-hooks.json`・`.claude/specs/`・`.claude/plans/` と、ほかのファイルで要る所（doc-gardening が差分で見つけた文書の食い違い）だけ。配る先のリポジトリの写しは直さない
- 配る先のリポジトリ名は `sync/targets.txt`・`.claude/specs/`・`.claude/plans/` の外に書かない（`bash sync/tests/run.sh` が落とす）。各リポジトリへの引き継ぎは `.claude/specs/` か `.claude/plans/` に書く
- shared-files-source.md の決まり: 同じ PR で manifest・`paths`・hook の登録を直す。配る台本の試しは `files/all/<台本の道>/tests/run.sh`。外の Action は 40 文字のコミットの ID と `# vX.Y.Z`。初めて `.github/workflows/` を配る前に、同期の GitHub App に Workflows の書き込みの権限があるかを確かめる
- claude-md-maintenance の執筆の原則（日本語、今の正しい手順だけ、ほかの Skill の実装の詳細を写さない、一般原則）と比較テストの手順
- 土台の先端は動く（人が #4 からレビューして直しを push する。#16 には原文の 2 の直しが同じ時に入る）。各作業と確かめは origin の今の土台の先端を含む木で行い、push の前に、並べた後の中身で確かめが通ること
- スタック・ブランチ・PR の操作は git-spice-workflow の Skill で行う。メインのチェックアウトのブランチは切り替えない
- 比較テストを行えないときは、推測で別の形にせず、行えない理由の事実を記録して mayor にメールで知らせる。その変更は PR に入れない

## 範囲に入れない物

- 原文の 2（#16 の中の決定の文書の直し。別の直しで入る）
- 同期で各リポジトリへ配ること（gc-i3ql の 6）と、各リポジトリの独自の Skill・ルール・台本そのものを作ること
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md`（F2 の古い版。このリポジトリは配る先ではない）
- 原文の 4 の配らない物（`.claude/skills/project-setup/`・`.worktreeinclude`・`.claude/rules/controllers.md`・`.claude/hooks/rubocop-on-edit.sh`・`.claude/skills/bruno-endpoint-verification/`・`.github/workflows/ci.yml`・`.github/CODEOWNERS`・`.github/dependabot.yml`・`.claude/settings.json`・`.claude/CLAUDE.md`・`AGENTS.md`・`lefthook.yml`）。manifest の `delete` の `project-setup` は今のまま
- 移す物の、原文が頼んでいない中身の改善

## 方式の比較

### 軸 1: backend の版を共通の版にする直し方

- **方式 A（推す）: 移す PR の中で、要る直しだけを同時に入れる。** backend の main の版を置き、F1・F3・F4 の直し（プロジェクトの言葉を除く、共通の道と見出しに合わせる、lint の注記、Action の固定）だけを同じ PR で行う。直した所は PR の本文に一覧で書く
  - 長所: どの PR の先端でも試しと CI が通る。何を変えたかが PR ごとに読める
  - 短所: 「backend の版そのもの」との差分が PR の中に混ざる。本文の一覧で補う
- 方式 B: 1 つ目の PR で backend の版をそのまま置き、2 つ目の PR で直す
  - 長所: 「そのまま」と「直し」が分かれる
  - 短所: 1 つ目の PR の先端で、`Verification` の見出しの食い違いで試しが落ち、shellcheck・markdownlint も落ちる。CI が赤い PR をスタックに置くことになる
- 方式 C: 配る先の3つの写しを突き合わせて、新しく書き直す
  - 短所: 「backend の main を正とする」に反する。却下

### 軸 2: PR の分け方

- **方式 A（推す）: 関心事ごとの PR（下の「スタックの並び」）。** 原文の 1 は配る物のまとまりごと、原文の 3 は gc-i3ql の項目ごと
  - 長所: 依頼の「関心事ごとに PR を分ける」に合う。比較テストが PR ごとに1つの変更に対応し、claude-md-maintenance の手順 6（ノイズの変更をその場で取り消す）が PR の中で閉じる
  - 短所: PR の数が多い（文書 1、原文の 1 で 7、原文の 3 で 5）
- 方式 B: 原文の 1 で 1 本、原文の 3 で 1 本
  - 短所: 1 つの PR に複数の比較テストと関心事が混ざり、レビューと取り消しが重くなる。依頼の「関心事ごと」に反する

### 軸 3: 比較テストの場の作り方

- **方式 A（推す）: 配る先を一時ディレクトリに clone し、`sync/sync.sh` で変更前・変更後の `files/all/` を同期した状態を作る。** 変更前のコミット（PR の親の先端）で `sync.sh` を走らせてその clone でコミットし、続けて変更後のコミット（PR の先端）で `sync.sh` を走らせてコミットする。その clone の中で起動した headless の Claude が、配る先の claude-md-maintenance の手順（stash・`git switch --detach`・rule-tester）を行う。push せず、終わったら消す
  - 長所: 同期後と同じ道・同じ消し方（`delete`・`replaced_by`）が、手で置くより確かにできる。`rule-tester` が無い配る先（F10）でも、同期で入る `rule-tester` とガードが使える。前に行えた形（F11）の延長
  - 短所: `sync.sh` は hook の登録（`settings.json`）も書き換える。比較テストに関係しない hook が動く。テストの記録にそのことを書く
- 方式 B: shared-files-source.md の文のとおり、変更後のファイルを手で同期後の道に置く
  - 短所: 原文の 1 は1つの PR で道が多い（Skill の全体・hook・試し）。置き忘れ・消し忘れが起きやすい
- 方式 C: このリポジトリの中で行う
  - 短所: `files/all/` の下は読み込まれない（F11）。行えない。却下

### 軸 4: code-comments の `paths`（原文の 1 の (d)）

- **方式 A（推す）: `paths` を消し、パスの無いルール（常に読み込む）にする。** 2026-11-30 の PR #4 のレビューの決定と同じ形
  - 長所: スクリプト・hook を含むすべてのコードに効く（原文）。言語や作りの名前を並べないので、プロジェクトの言葉が残らない。backend の作りを並べた部分は要らなくなり、backend の独自のルールに分ける物が無い
  - 短所: コードを触らない作業でも2行が読み込まれる
- 方式 B: コードの拡張子を並べる（`**/*.sh`・`**/*.rb`・`**/*.ts` …）
  - 短所: 言語の言葉が残る。拡張子の無い台本（`bin/*`・`fake-gh/gh`）が漏れる。言語が増えるたびに直す
- 方式 C: `paths: ["**/*"]`
  - 短所: 何かのファイルを読めば必ず読み込まれ、A と同じ効き方になる。わざわざ `paths` を書く分だけ読みにくい

### 軸 5: semantic-pull-request.yml の道（原文の 1 の (h)）

- **方式 A（推す）: 原文のとおり `.github/workflows/semantic-pull-request.yml` の道のまま配る**
  - 長所: 原文の文言どおり。配る先の3つすべてが同じ道に同じ名前のワークフローを持つので、同期で置き換わり、二重にならない。ジョブの表示名（`Validate PR title`）が変わらず、必須のチェックの登録を直さなくてよい（決定の文書の方式 A の長所と同じ）
  - 短所: devcontainer-features の `language` ジョブが同期で消える（F5）。引き継ぎに書き、各リポジトリの作業が先に別のワークフローへ移す
- 方式 B: City の計画の案（`shared-semantic-pull-request.yml` に名前を変える）
  - 短所: 原文の文言と違う。配る先の元のファイルが残って同じ確かめが二重に走るので、`delete` を足すか各リポジトリで消すことになる。案は決まりではない

## 設計

### スタックの並び（推す）

下から次の順。各 PR は1つ下の PR の上に積む。PR の名前は仮。

0. 土台: `docs/shared-checks-distribution`（origin の今の先端）
1. 文書: 仕様（`.claude/specs/shared-files-from-backend-main.md`）と計画（`.claude/plans/active/shared-files-from-backend-main.md`）。仕様に「各リポジトリへの引き継ぎ」の節を持つ（下の「引き継ぎの記録」）
2. 原文の 1 の PR 群（依存の順）
   - 1-G: `.lefthook/pre-commit/tests/`（試しと fixtures）。配っている台本の試しだけで、ほかに依存しない
   - 1-B: plan-completion の全体（`SKILL.md`・`scripts/`・`scripts/lib/`・`scripts/tests/`）、`.claude/hooks/plan-completion-trigger.sh`、`.claude/hooks/tests/`（`run.sh` を足す）、hook の登録
   - 1-A: git-spice-workflow（Plan 行で plan-completion を指すので 1-B の後）
   - 1-C: review-walkthrough（git-spice-workflow を指すので 1-A の後）
   - 1-D: code-comments
   - 1-E: lefthook-ci-placement
   - 1-H/I: `.github/workflows/semantic-pull-request.yml`・`related-documents.yml`（`check-pr-body.sh` を使うので 1-B の後）と `.github/ISSUE_TEMPLATE/bug.yml`。GitHub のワークフロー・テンプレートとしてまとめるか分けるかは計画の段が決める
3. 原文の 3 の PR 群（gc-i3ql の番号）
   - 3-3: claude-md-maintenance に Skill どうしの依存の基準を足す（ほかの直しを、この基準に合っているかでレビューできるよう先に置く）
   - 3-1: doc-gardening に差分の範囲で確かめる方法を足す
   - 3-2: git-spice-workflow の PR を作る手順に、doc-gardening を差分の範囲で行う1段を足す（3-1 の後）
   - 3-4: git-spice-workflow と plan-completion が互いを呼ぶ所を直す（3-3 の後）
   - 3-エ: review-walkthrough の流れの決まり

計画の段が別の並びを選ぶときは、依存（上の括弧）を崩さず、その根拠を計画の Decision Log に書く。

### 原文の 1: 移す物と、共通の版での直し

すべての物で共通:

- backend の main の版を `files/all/<同じ道>` に置く。直すのは下に挙げた所と、このリポジトリの CI（shellcheck・markdownlint）を通すための注記だけ
- 同じ PR で、manifest の `copy` に足し、`shared-files.md` の `paths` に `copy` と同じ順で足す（ディレクトリは `<道>/**`）
- 配る先に元の道の同じ名前の物があり、共通の版を別の道に置くとき（ルールを `.claude/rules/shared/` に置くとき）は、`delete` に `path`（元の道）と `replaced_by`（共通の道）を足す
- PR の本文に、backend の版から直した所の一覧と、原文の 5 の (a)(b) の確かめの結果を書く

物ごと:

- (a) git-spice-workflow → `files/all/.claude/skills/git-spice-workflow/`
  - `copy` に、ほかの Skill と同じくディレクトリ `.claude/skills/git-spice-workflow` を足す。`sync.sh` は `copy` のディレクトリを写す前に配る先の同じディレクトリを消し、`copy` に覆われた `delete` の項目は飛ばす。このため `delete` の devcontainer-features の項目（`replaced_by: .claude/skills/git-spice-workflow/SKILL.md`）は何もしなくなる。同じ PR で消し、`bash sync/tests/run.sh` で確かめる
  - 「新設したprivateメソッドやassociation（`has_many`等）」→ 言語に依らない言い方（例: 「新設した非公開の関数・メソッドや、データの関連の定義」）にする
  - 「ネイティブのスタックとマージのコマンドの設定は、`.devcontainer/postCreateCommand.sh`がコンテナを作るときに入れている」→ 前提として要る設定（GitHub のネイティブのスタック、git-spice のマージのコマンド、squash でのマージ）が、そのリポジトリの git の設定に入っていることを確かめる形にする。どこで入れるかはリポジトリごとの作りなので書かない
  - `Validation and Acceptance` → `Verification`（共通の plans-maintenance の見出し）
  - F2 のとおり、`bin/bundle exec rspec` の1行は backend の main に無いので、分ける物は無い。マージの前のテストは「CI のチェックがすべて成功している」で確かめる（main の版のまま）
- (b) plan-completion → `files/all/.claude/skills/plan-completion/`
  - `copy` の `.claude/skills/plan-completion/scripts/lib/markdown.jq` を `.claude/skills/plan-completion` に置き換える（`paths` も `.claude/skills/plan-completion/**` に）
  - `scripts/lib/markdown.jq` は土台の版（`Verification`）を残す。`SKILL.md`・試しの `Validation and Acceptance` は `Verification` にする
  - 決定の文書 `docs/decisions/shared-checks-distribution.md` の Consequences の「`lib/markdown.jq`は、先に確かめを作った配る先の`judge-completion.sh`と共用する…」は、`judge-completion.sh` と試しが `files/all/` に入ると当たらなくなる。この PR の doc-gardening（差分の範囲。3-1 の前なので、今の doc-gardening で該当の文書を確かめる）で扱い、decisions-maintenance の決まりに従って直す
- (c) review-walkthrough → `files/all/.claude/skills/review-walkthrough/`。プロジェクトの言葉は見つかっていない（1つずつ読んで確かめる）
- (d) code-comments → `files/all/.claude/rules/shared/code-comments.md`。本文は変えない。`paths` は消す（軸 4 の方式 A）。`delete` に `{"path": ".claude/rules/code-comments.md", "replaced_by": ".claude/rules/shared/code-comments.md"}`
- (e) lefthook-ci-placement → `files/all/.claude/rules/shared/lefthook-ci-placement.md`。`paths`（`lefthook.yml`・`.lefthook/**`・`.github/workflows/**`）と本文はそのまま。「必須にする確かめは1つのワークフローに置き、まとめ役のジョブ checks だけを必須のチェックにする」の文も配る。`delete` に `{"path": ".claude/rules/lefthook-ci-placement.md", "replaced_by": ".claude/rules/shared/lefthook-ci-placement.md"}`
- (f) `.claude/hooks/plan-completion-trigger.sh` と `.claude/hooks/tests/`
  - `.claude/hooks/tests/run.sh` を足す（ほかの `tests/run.sh` と同じ形: 隣の `test-*.sh` を全部走らせ、落ちたファイルの数を終了コードにする）。このリポジトリの CI の `test` ジョブが拾う
  - `sync/settings-hooks.json` に、F7 の2つの登録（`PostToolUse` の `Bash`・`PostToolUseFailure` の `Bash`、timeout 120）を足す。`sync/tests/test-settings.sh` が要る所を直す
- (g) `.lefthook/pre-commit/tests/`（試しと fixtures）
  - `app/x.rb`・`puts 1` → 言語に依らない、文書でないファイル（例: `src/x.txt`）。試しの意味（文書でない変更は確かめの対象外）は変えない
  - fixtures と試しの `Validation and Acceptance` → `Verification`（土台の `check-plan-completion.sh` に合わせる）
- (h) `.github/workflows/semantic-pull-request.yml`・`related-documents.yml`
  - 道はそのまま（軸 5 の方式 A）
  - `amannn/action-semantic-pull-request@v5` と `actions/checkout@v7` を 40 文字のコミットの ID と `# vX.Y.Z` で固定する。checkout は ci.yml と同じ ID にする
  - 初めて `.github/workflows/` を配るので、同期の GitHub App に Workflows の書き込みの権限があるかを確かめる。この rig から確かめられなければ、確かめられない事実を PR の Notes と bead に書き、マージの前に人が確かめる事として残す（マージは人がする）
- (i) `.github/ISSUE_TEMPLATE/bug.yml`。backend の版のまま（道具に依らない言葉）。markdownlint の対象外（YAML）

### 原文の 1 の記録: 引き継ぎ（後の各リポジトリの作業が読む物）

文書の PR の仕様に「各リポジトリへの引き継ぎ」の節を置き、原文の 1 の各 PR の Notes からその節を指す。リポジトリ名はこの節にだけ書く。項目ごとに「外した所（ファイルと部分）」「各リポジトリが独自に持つ物」「共通の版がそれをどう指すか」を書く。今わかっている項目:

- git-spice-workflow の `has_many` の例 → 外した。要れば backend の独自のルール・Skill に、その言語の例として持つ。共通の版は言語に依らない言い方で同じ決まりを書く（指す物は無い）
- git-spice-workflow のマージの前提の設定 → 共通の版は「設定が入っていることを確かめる」とだけ書く。各リポジトリは、コンテナを作るときに設定を入れる（backend は postCreateCommand.sh で入れている。frontend・devcontainer-features には無いので、同期の前か同時に足す）
- code-comments の `paths` の作りの並び → 共通の版はパスの無いルールにしたので、backend が独自に持つ物は無い
- 同期で消える配る先の独自の中身（F5）: devcontainer-features の `language` ジョブ（独自のワークフローへ移す）、devcontainer-features の git-spice-workflow の PR まわりの文章の言語の決まり（要れば独自のルールへ）、frontend の bug.yml のブラウザの placeholder（要れば独自のテンプレートの直しとして持つか、共通の版で足りるかを決める）
- F2: `bin/bundle exec rspec` の1行は backend の main に無く、分ける物が無い

計画・実装の段が、移す物を1つずつ読む時に見つけた項目は、この節に足す。

### 原文の 3: 移した後の版への直し

- 3-3 claude-md-maintenance（`files/all/.claude/rules/shared/claude-md-maintenance.md`）の「SKILL.md/rules執筆時の原則」に、Skill どうしの依存の基準を足す。今の節の「実装は1箇所に集約し、変更時の追従漏れを防ぐ」と同じく、各基準に短い目的の句を付ける（「人の考えが分かる形で書く」）
  - ある作業をいつ行うかを決めている Skill があるなら、その Skill の手順の1段として、ほかの Skill を呼ぶ形を優先する。いつ行うかはその1か所だけに書く（呼ばれる側の説明にも書くと、タイミングを変えるときに複数の所を直すことになる）
  - 呼ばれる側の Skill の description には、人が頼む言い方や作業の種類だけを書く。description でタイミングを書くのは、そのタイミングを決める Skill が無い場面だけ
  - 一方向の呼び出し（手順の中で別の Skill を道具として使う）はよい。循環（A が B を呼び、B も A を呼ぶ）は作らない
  - 書式などの中身は1つの Skill だけが持ち、ほかの Skill はそれを前提に書かない
- 3-1 doc-gardening（`files/all/.claude/skills/doc-gardening/SKILL.md`）に節「差分の範囲で確かめるとき」を足す。今の全体を見る確かめはそのまま残す
  - 差分の取り方: 親のブランチ（スタックなら1つ下のブランチ、無ければ main）との分かれ目から HEAD まで（コミット済みの中身）。git-spice のコマンドは書かない
  - 書き出す物: 変えたファイルの場所と、足した・消した・名前を変えたシンボル（クラス・モジュール・台本・コマンドの名前）
  - 検索する所: それらで `ARCHITECTURE.md`・`docs/decisions/`・`docs/tech-debt/active/`・`docs/design/` を検索し、当たった所だけ読んで、今の変更と食い違っていないかを確かめる
  - `ARCHITECTURE.md` は毎回全部読む（名前に出ない変更、たとえば層の境目を越える呼び出しや新しい横断的な仕組みを拾う）
  - 直した tech-debt が `docs/tech-debt/active/` に残っていないかを確かめる。残っていれば tech-debt-tracker の手順で扱いを終える
  - 食い違いがあれば同じブランチで直す。直してよい物は今の「変更範囲」のとおり
  - description には差分の範囲を頼む言い方を足す。push・PR の前などのタイミングは書かない
- 3-2 git-spice-workflow の「プルリクエスト作成ルール」に1段を足す: PR を作る前と、PR に新しいコミットを足して push する前に、doc-gardening を差分の範囲で行う。restack だけの push（中身が同じ）は対象外。PR の Testing に、文書が陳腐化していないことを確かめたこと、陳腐化していれば直したこと（直した所）を書く。「mainへの追従」の push は restack だけ（中身が同じ）なので、この段を足さない
- 3-4 git-spice-workflow と plan-completion の相互の呼び出しを直す
  - Plan 行の書式（`### Related Documents` の Plan・Spec 行の形、✅ をどの PR の Plan 行に付けるか、`N/A`）は、PR 本文を書く git-spice-workflow だけが持つ。plan-completion の「PR本文のRelated Documentsの印」の書式の部分を git-spice-workflow へ移し、git-spice-workflow からの「plan-completion skillの印の書き方に従って」を消す
  - plan-completion は、完了の処理の変更を git-spice-workflow でコミットし PR にする（一方向の呼び出し）。その PR の Plan 行の書き方は書かず、「完了の処理の PR であり、Plan は completed の計画を指す」という、何を書くかだけを渡す
  - plan-completion に残す物: 判定（スクリプトの出力の読み方）、取りやめた PR が計画を指したまま閉じていると完了にならないこと、完了の処理、完了の記録の書き方（計画のファイルの書式は plan-completion が持つ）、検査が止めたとき
  - plan-completion の description から「計画の段のPRのRelated Documentsの印を書く場合にも使用する」を消す。「git-spiceのマージのコマンドの後に完了の処理を促された場合」は、そのタイミングを決めるのが Skill でなく hook（plan-completion-trigger.sh）なので残す
- 3-エ review-walkthrough の「対話レビュー」に、流れ全体の決まりとして書く: 流れ（対象の特定 → 全体要約 → Codex レビュー → 実行順の案内 → 確認観点 → 1段ずつの質疑 → まとめ）のすべての区切りについて、1つずつ出し、ユーザーが進むよう指示するまで次の区切りへ進まない。Step 6 の同じ趣旨の文は、この決まりと重ならないよう整理する

### 原文の 5: 確かめ

- (a) 配る物それぞれ（原文の 1 で足すファイル全部。試しと fixtures を含む）を1つずつ読み、配る先のリポジトリ名と、プロジェクトの技術の言葉（rspec・rails・bundle・rubocop・bruno・Ruby・Rails の作りのディレクトリ名・`.rb` 等。grep の当たりだけで済ませない）が無いことを確かめる。PR の Testing にファイルごとの結果を書く
- (b) 配る台本（`.sh`・`fake-gh/gh`・hook）が使うコマンドを書き出し、POSIX のコマンド、Feature `common-utils` が入れるもの（jq を含む）、git、gh だけであることを確かめる。外れる物があれば PR に入れる前に直すか、人に知らせる
- (c) 比較テスト（軸 3 の方式 A）。Skill・ルールの変更の PR ごとに1つ。配る先は「その変更が効くリポジトリ」から選ぶ
  - 1-A git-spice-workflow: tascon-frontend（古い版から変わる）。期待する行動の例: 依存の無い新しい作業のブランチを main から切る（変更前は最上段に積む）
  - 1-B plan-completion: tascon-frontend（無い所に入る）。例: 「計画は完了した？」で `scripts/judge-completion.sh` を空のフォルダで走らせる
  - 1-C review-walkthrough: tascon-frontend（無い所に入る）。例: 「レビューを手伝って」で対象・比較元・比較元の決め方を最初に示す
  - 1-D code-comments: tascon-frontend（無い所に入る）。例: 台本・hook を書く場面でコメントを英語で書く
  - 1-E lefthook-ci-placement: tascon-frontend（無い所に入る）。例: lefthook に確かめを足す場面で、要る物で段を選ぶ
  - 3-3: tascon-backend。場面は Skill の作成・変更の依頼。期待: タイミングを呼ぶ側の手順の1段だけに書き、呼ばれる側の description に書かない
  - 3-1: tascon-backend。場面は差分の範囲での doc-gardening の依頼。期待: 差分から変えたファイルとシンボルを書き出し、それで検索して当たった所だけを読む
  - 3-2: tascon-backend。場面は「PR を作る前」（原文の 5）。期待: PR を作る前に doc-gardening を差分の範囲で行う
  - 3-4: tascon-backend。場面は計画の段の PR の本文を書く依頼。期待: Plan 行の書式を git-spice-workflow から取り、plan-completion を読みに行かない
  - 3-エ: tascon-backend。場面は「PR のレビューを手伝って」と頼んだ直後。期待: 変更の前は複数の区切りを一度に出し、変更の後は最初の区切りだけを出して止まる
  - 試しの文言・期待する行動の1点は、計画の段が claude-md-maintenance の手順 1 で決め直してよい
  - Testing に、配る先のリポジトリとコミット、同期に使った dev-workflow-shared の変更前・変更後のコミット、プロンプト、変更前と変更後の結果を書く
  - 行えるかを、計画・実装の段の最初に1つ目のテストで確かめる。行えなければ、その事実を bead に書き、mayor にメールで知らせる。その変更は PR に入れない
- このリポジトリの確かめ: `bash sync/tests/run.sh`、CI の `test`（`files/all/**/tests/run.sh` を全部）、shellcheck、markdownlint。push の前に、origin の今の土台の先端の上に並べた後の中身で通ること

### 起こりうる誤りと扱い

- 土台の先端が作業中に動いた: 並べ直し（restack）の後に確かめをやり直してから push する
- backend の main が作業中に進んだ: 移す時に読み直し、違いを PR の本文と引き継ぎに書く
- 比較テストで変更後にも行動が出ない、または変更前にも出る: claude-md-maintenance の手順 6 のとおり、その変更をその場で取り消す。原文の 1 の移す物で取り消すことになったら、その事実を bead に書いて mayor に知らせる（移す物を落とすかは人が決める）
- `sync.sh` の検査（`replaced_by` が `copy` に無い等）で落ちた: manifest の組み立てを直す

## 受け入れの条件

1. 原文の 1 の (a)〜(i) が `files/all/` の上の道にあり、manifest の `copy`・`delete`、`shared-files.md` の `paths`、`sync/settings-hooks.json` が上の設計のとおり
2. 各ファイルの中身は、backend の main の版から、上の設計に挙げた直しだけを入れた物。直した所が PR の本文に一覧である
3. 配る物に、配る先のリポジトリ名とプロジェクトの技術の言葉が無いことを1ファイルずつ確かめた結果が PR の Testing にある（原文の 5 の (a)）
4. 配る台本が使うコマンドを確かめた結果が PR の Testing にある（原文の 5 の (b)）
5. `.claude/hooks/tests/run.sh` があり、このリポジトリの CI の `test` が `files/all/` の3つの `tests/run.sh` を走らせて通る
6. 外の Action が 40 文字のコミットの ID と `# vX.Y.Z` で固定されている。同期の App の Workflows の権限を確かめた結果、または確かめられない事実が PR の Notes にある
7. 原文の 4 の物が `copy` に無い
8. 原文の 3 の 3-1〜3-4・3-エ の直しが、移した後の `files/all/` の版に上の設計のとおり入っている。doc-gardening・plan-completion の description にタイミングが足されていない（plan-completion の hook のタイミングは除く）。git-spice-workflow と plan-completion の間に循環が無い
9. Skill・ルールの変更の PR ごとに比較テストを行い、期待する行動が変更後にだけ出た。結果が PR の Testing にある。行えなかった物は、その事実が bead にあり mayor に知らされ、PR に入っていない
10. 文書の PR の仕様に「各リポジトリへの引き継ぎ」の節があり、原文の 1 の各 PR の Notes がそれを指す
11. スタックは下から 土台 → 文書 → 原文の 1 の PR 群 → 原文の 3 の PR 群 の一直線。並べた後の中身で `bash sync/tests/run.sh` と CI が通る

## 承認の根拠（autonomous）

依頼の原文（gc-4qpz の 1・3・4・5、gc-i3ql の 1〜5、(エ)）と部分の説明・notes（dws-uatk）、このリポジトリの決まり（shared-files-source.md・共通のルール）、backend の main の中身が、移す物・置き場所・直す中身・PR の形・範囲の外を決めている。残る判断は次の仮定で、いずれも依頼・決まり・事実から一つに決まると考えた。人の答えが要る問いは無い。

仮定（bead dws-6qtz の notes にも書く）:

- A1（F2）: 原文の (a) の `bin/bundle exec rspec` の1行は、正とする backend の main に無い。分ける物は無いとし、引き継ぎに事実として書く
- A2（軸 4）: code-comments の「すべてのコードに効く形」は `paths` を消す形で満たす。PR #4 のレビューの決定とも食い違わない
- A3（軸 5）: semantic-pull-request.yml は原文の道のまま配る。City の計画の名前を変える案は採らない
- A4（F3）: git-spice-workflow のマージの前提の設定は、リポジトリごとの作り（postCreateCommand.sh）に依る部分なので、共通の版では「設定が入っていることを確かめる」に置き換える
- A5（F1）: 移す物の `Validation and Acceptance` は、共通の plans-maintenance と土台の台本に合わせて `Verification` にする
- A6（F5）: 同期で消える配る先の独自の中身は、共通の版に入れず、引き継ぎに書く（「main を正とする」）
- A7: 3-3 の「人の考えが分かる形で書く」と、claude-md-maintenance の「理由・経緯は書かない」は食い違いうる。依頼がそのルールそのものを変えるので依頼に従い、今の節の目的の句と同じ短い句で書く。この食い違いは計画の Decision Log と PR の Notes に、レビューで確かめる点として書く
- A8（F11）: 原文の 3 の 5 の「変えた所（dev-workflow-shared）で行えるか」は、`files/all/` が読み込まれないので行えない。行う形は shared-files-source.md の決まり（配る先の worktree で行う）がすでに定めており、人に聞き直す問いは無いと読む。その形でも行えなければ mayor に知らせる
- A9: 3-1 の「HEAD まで」は、コミット済みの中身だけを差分にすると読む

## 残る問い

設計を止める問いは無い。次はレビューで人が確かめられるよう、計画と PR の本文にも書く。

- 同期の GitHub App の Workflows の書き込みの権限（受け入れの条件 6）。この rig から確かめられなければ、マージの前に人が確かめる
- devcontainer-features の `language` ジョブ（F5）は、同期の前に独自のワークフローへ移す必要がある。各リポジトリの作業（範囲の外）として引き継ぐ
