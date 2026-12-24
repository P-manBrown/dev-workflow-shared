# 要件: 配る物を tascon-backend の main を正として揃える（原文の 1・3・4・5）

- 依頼: gc-4qpz の dev-workflow-shared の部分（部分 dws-uatk、build root dws-4a44）
- 段: requirements.write-requirements-spec（bead dws-43rc）、iteration 1、attempt 1
- 元の設計: `.gc-artifacts/shared-files-from-backend-main/brainstorming/design-candidate.md`（autonomous で承認済み。承認の要約は同じフォルダの `design-approval.md`）
- 見た物の版: 土台 `origin/docs/shared-checks-distribution` の先端 83b1225、tascon-backend の main 90cd2fc
- 仕様の写しの置き場: この段では `docs/superpowers/specs/` に写しを置かない。このリポジトリの仕様の置き場は `.claude/specs/` で、文書の PR（REQ-011）が `.claude/specs/shared-files-from-backend-main.md` として書く。この成果物が要件の正であり、その仕様はこの成果物から書く
- 用語: 「原文」は依頼 gc-4qpz の文、「gc-i3ql の 1〜4・(エ)」は依頼が指す直しの項目、「土台」は `docs/shared-checks-distribution`、「配る先」は `sync/targets.txt` の各リポジトリ、「backend」は tascon-backend の main

## Problem Statement

tascon-backend の main には、どのリポジトリでも使える Skill・ルール・hook・試し・GitHub のワークフローとテンプレート（原文の 1 の (a)〜(i)）がある。これらは dev-workflow-shared の `files/all/` から配られていないか、backend と違う古い版が配る先に残っている。また gc-i3ql の 1〜4・(エ) の直し（Skill どうしの依存の基準、差分の範囲の doc-gardening、PR の前の doc-gardening、git-spice-workflow と plan-completion の循環の解消、review-walkthrough の流れの決まり）は、共通の版にまだ入っていない。

求める結果は次のとおり。

- (a)〜(i) が `files/all/` の同じ道（ルールは `.claude/rules/shared/`）にあり、manifest・`shared-files.md` の `paths`・hook の登録から配られる。中身は backend の main の版から、プロジェクトに依存する部分を除き、共通の決まりに合わせた物
- 共通の版から外した部分と、各リポジトリが独自に持つ必要がある物が、後の各リポジトリの作業が読める形で残っている
- 移した後の版に gc-i3ql の 1〜4・(エ) の直しが入っている
- 配らない物（原文の 4）が配られない
- 名前・技術の言葉が残っていないこと、台本の道具、比較テストの結果が PR ごとに記録されている（原文の 5）

## W6H

- Who（誰が）: 実装は Gas City の実装の段（superpowers.implementer）。レビューとマージは人。後で読むのは各リポジトリの作業（引き継ぎの節）
- What（何を）: (a)〜(i) を `files/all/` に移し共通の版に直す（原文の 1）。その上に gc-i3ql の 1〜4・(エ) の直しを入れる（原文の 3）。配らない物を `copy` に入れない（原文の 4）。確かめを記録する（原文の 5）
- When（いつ）: この build（dws-4a44）の計画・実装の段。土台の先端は人のレビューで動くので、push の前ごとに origin の今の先端の上で確かめる
- Where（どこで）: dev-workflow-shared の `files/all/`・`files/all/.claude/shared-files.json`・`files/all/.claude/rules/shared/shared-files.md`・`sync/settings-hooks.json`・`.claude/specs/`・`.claude/plans/`、と doc-gardening が差分で見つけた食い違いのある文書（例: `docs/decisions/shared-checks-distribution.md`）。比較テストは配る先を一時ディレクトリに clone した中
- Why（なぜ）: 配る物の正を1つ（backend の main）にし、配る先ごとの古い版・独自の版の食い違いを無くす。Skill どうしの依存を一方向にし、タイミングを1か所に書く
- How（どうやって）: 移す PR の中で要る直しだけを同時に入れる（設計の軸 1 の方式 A）。関心事ごとの PR の一直線のスタック（軸 2 の方式 A）。比較テストは配る先の clone に `sync/sync.sh` で変更前・変更後を同期して行う（軸 3 の方式 A）
- How much（どれだけ）: PR は文書 1、原文の 1 で 7（1-G・1-B・1-A・1-C・1-D・1-E・1-H/I。1-H/I を分けるかは計画の段が決める）、原文の 3 で 5（3-3・3-1・3-2・3-4・3-エ）。比較テストは Skill・ルールの変更の PR ごとに1つ

## User Stories

- US-1: 配る先のリポジトリで作業する人として、backend と同じ git-spice-workflow・plan-completion・review-walkthrough・code-comments・lefthook-ci-placement が同期で入ってほしい。リポジトリごとに古い版・違う版を使わずに済むように
- US-2: 各リポジトリの作業をする人として、共通の版から外した部分と、自分のリポジトリが独自に持つ必要がある物の一覧を読みたい。同期で消える独自の中身を先に移せるように
- US-3: Skill を書く人として、Skill どうしの依存の基準（タイミングは呼ぶ側の1段だけ、循環を作らない、書式は1つの Skill だけが持つ）を共通のルールで読みたい
- US-4: PR を作る人として、PR の前に doc-gardening を差分の範囲で行い、陳腐化した文書を同じブランチで直したい。全体を毎回読まずに済むように
- US-5: レビューを頼む人として、review-walkthrough が区切りを1つずつ出し、私が進むよう言うまで次へ進まないでほしい
- US-6: レビューする人として、各 PR で backend の版から直した所の一覧と、言葉・道具・比較テストの確かめの結果を読みたい

## Technical Stories

- TS-1: `files/all/.claude/shared-files.json` の `copy`・`delete` と、`files/all/.claude/rules/shared/shared-files.md` の `paths` を、移す物と同じ PR で直す。`paths` は `copy` と同じ順で、ディレクトリは `<道>/**`
- TS-2: ルールを元の道（`.claude/rules/` の直下）から同じファイル名で `.claude/rules/shared/` に移すときは、`delete` に `path`（元の道）と `replaced_by`（共通の道）を足す
- TS-3: `copy` に Skill のディレクトリを足して、既存の `delete` の項目がそのディレクトリに覆われるときは、その項目を同じ PR で消し、`bash sync/tests/run.sh` で確かめる
- TS-4: `.claude/hooks/tests/run.sh` を足し、このリポジトリの CI の `test` ジョブが `files/all/` の3つの `tests/run.sh`（`.lefthook/pre-commit/tests/`・`.claude/skills/plan-completion/scripts/tests/`・`.claude/hooks/tests/`）を走らせる
- TS-5: `sync/settings-hooks.json` に `plan-completion-trigger.sh` の登録（`PostToolUse` の matcher `Bash`、`PostToolUseFailure` の matcher `Bash`、どちらも timeout 120）を足し、`sync/tests/test-settings.sh` の要る所を直す
- TS-6: 外の Action を 40 文字のコミットの ID と `# vX.Y.Z` の注記で固定する。`actions/checkout` は `.github/workflows/ci.yml` と同じ `3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1`
- TS-7: 比較テストは、配る先を一時ディレクトリに clone し、PR の親の先端で `sync/sync.sh` を走らせてコミットし、続けて PR の先端で `sync/sync.sh` を走らせてコミットした状態で、その clone の中で起動した headless の Claude が配る先の claude-md-maintenance の手順（名前付きの stash・`git switch --detach`・rule-tester）を行う。push せず、終わったら消す

## Behavior Requirements

各要件の詳しい中身は元の設計の「設計」の節にある。ここに無い直しは入れない（設計の「範囲に入れない物」の「原文が頼んでいない中身の改善」）。

- REQ-001（置き場所と配り方）: 原文の 1 の物を次の道に置き、manifest・`paths`・hook の登録を TS-1〜TS-3・TS-5 のとおりにする
  - (a) `files/all/.claude/skills/git-spice-workflow/`（`copy` はディレクトリ。`delete` の devcontainer-features の項目（`replaced_by: .claude/skills/git-spice-workflow/SKILL.md`）は消す）
  - (b) `files/all/.claude/skills/plan-completion/`（`copy` の `.claude/skills/plan-completion/scripts/lib/markdown.jq` をディレクトリ `.claude/skills/plan-completion` に置き換え、`paths` も `.claude/skills/plan-completion/**` に）
  - (c) `files/all/.claude/skills/review-walkthrough/`
  - (d) `files/all/.claude/rules/shared/code-comments.md`。`delete` に `{"path": ".claude/rules/code-comments.md", "replaced_by": ".claude/rules/shared/code-comments.md"}`
  - (e) `files/all/.claude/rules/shared/lefthook-ci-placement.md`。`delete` に `{"path": ".claude/rules/lefthook-ci-placement.md", "replaced_by": ".claude/rules/shared/lefthook-ci-placement.md"}`
  - (f) `files/all/.claude/hooks/plan-completion-trigger.sh` と `files/all/.claude/hooks/tests/`
  - (g) `files/all/.lefthook/pre-commit/tests/`（試しと fixtures）
  - (h) `files/all/.github/workflows/semantic-pull-request.yml`・`files/all/.github/workflows/related-documents.yml`（道は原文のまま。名前を変えない）
  - (i) `files/all/.github/ISSUE_TEMPLATE/bug.yml`
- REQ-002（中身の直し）: 中身は backend の main の版に、次の直しと、このリポジトリの CI（shellcheck・markdownlint）を通すための注記だけを入れた物
  - git-spice-workflow: 「新設したprivateメソッドやassociation（`has_many`等）」を言語に依らない言い方にする。マージの前提の設定は「GitHub のネイティブのスタック、git-spice のマージのコマンド、squash でのマージの設定が、そのリポジトリの git の設定に入っていることを確かめる」形にし、どこで入れるか（`.devcontainer/postCreateCommand.sh`）は書かない。`Validation and Acceptance` を `Verification` にする。マージの前のテストは main の版のまま「CI のチェックがすべて成功している」で確かめる
  - plan-completion: `scripts/lib/markdown.jq` は土台の版（`Verification`）を残す。`SKILL.md` と試しの `Validation and Acceptance` を `Verification` にする
  - review-walkthrough・lefthook-ci-placement・bug.yml: backend の版のまま（lefthook-ci-placement の `paths` と「必須にする確かめは1つのワークフローに置き、まとめ役のジョブ checks だけを必須のチェックにする」の文も残す）
  - code-comments: 本文は変えず、`paths` を消す（パスの無い、常に読み込むルールにする）
  - `.lefthook/pre-commit/tests/`: 試しのデータ `app/x.rb`・`puts 1` を言語に依らない文書でないファイル（例: `src/x.txt`）に置き換える。試しの意味（文書でない変更は確かめの対象外）は変えない。fixtures と試しの `Validation and Acceptance` を `Verification` にする
  - (h) のワークフロー: TS-6 のとおり Action を固定する
- REQ-003（直した所の一覧）: 原文の 1 の各 PR の本文に、backend の版から直した所の一覧を書く
- REQ-004（言葉の確かめ、原文の 5 の (a)）: 原文の 1 で足すファイル全部（試しと fixtures を含む）を1つずつ読み、配る先のリポジトリ名と、プロジェクトの技術の言葉（rspec・rails・bundle・rubocop・bruno・Ruby・Rails の作りのディレクトリ名・`.rb` 等）が無いことを確かめる。grep の当たりだけで済ませない。ファイルごとの結果を PR の Testing に書く
- REQ-005（台本の道具の確かめ、原文の 5 の (b)）: 配る台本（`.sh`・`fake-gh/gh`・hook）が使うコマンドを書き出し、POSIX のコマンド、Feature `common-utils` が入れるもの（jq を含む）、git、gh だけであることを確かめる。外れる物は PR に入れる前に直すか、人に知らせる。結果を PR の Testing に書く
- REQ-006（試しの置き場と CI）: TS-4 のとおり `.claude/hooks/tests/run.sh` を足す。形はほかの `tests/run.sh` と同じ（隣の `test-*.sh` を全部走らせ、落ちたファイルの数を終了コードにする）
- REQ-007（Action と GitHub App）: TS-6 のとおり固定する。初めて `.github/workflows/` を配るので、同期の GitHub App に Workflows の書き込みの権限があるかを確かめる。この rig から確かめられなければ、確かめられない事実を PR の Notes と bead に書き、マージの前に人が確かめる事として残す
- REQ-008（配らない物、原文の 4）: `.claude/skills/project-setup/`・`.worktreeinclude`・`.claude/rules/controllers.md`・`.claude/hooks/rubocop-on-edit.sh`・`.claude/skills/bruno-endpoint-verification/`・`.github/workflows/ci.yml`・`.github/CODEOWNERS`・`.github/dependabot.yml`・`.claude/settings.json`・`.claude/CLAUDE.md`・`AGENTS.md`・`lefthook.yml` を `copy` に入れない。manifest の `delete` の `project-setup` は今のまま
- REQ-009（原文の 3 の直し）: 移した後の `files/all/` の版に次を入れる
  - 3-3 `files/all/.claude/rules/shared/claude-md-maintenance.md` の「SKILL.md/rules執筆時の原則」に、Skill どうしの依存の基準を足す。各基準に、今の節と同じ短い目的の句を付ける（人の考えが分かる形）
    - ある作業をいつ行うかを決めている Skill があるなら、その Skill の手順の1段としてほかの Skill を呼ぶ形を優先し、いつ行うかはその1か所だけに書く
    - 呼ばれる側の Skill の description には、人が頼む言い方や作業の種類だけを書く。description でタイミングを書くのは、そのタイミングを決める Skill が無い場面だけ
    - 一方向の呼び出しはよい。循環（A が B を呼び、B も A を呼ぶ）は作らない
    - 書式などの中身は1つの Skill だけが持ち、ほかの Skill はそれを前提に書かない
  - 3-1 `files/all/.claude/skills/doc-gardening/SKILL.md` に節「差分の範囲で確かめるとき」を足す。今の全体を見る確かめは残す
    - 差分: 親のブランチ（スタックなら1つ下のブランチ、無ければ main）との分かれ目から HEAD までのコミット済みの中身。git-spice のコマンドは書かない
    - 書き出す物: 変えたファイルの場所と、足した・消した・名前を変えたシンボル（クラス・モジュール・台本・コマンドの名前）
    - それらで `ARCHITECTURE.md`・`docs/decisions/`・`docs/tech-debt/active/`・`docs/design/` を検索し、当たった所だけ読んで食い違いを確かめる
    - `ARCHITECTURE.md` は毎回全部読む
    - 直した tech-debt が `docs/tech-debt/active/` に残っていないかを確かめ、残っていれば tech-debt-tracker の手順で扱いを終える
    - 食い違いは同じブランチで直す。直してよい物は今の「変更範囲」のとおり
    - description に差分の範囲を頼む言い方を足す。タイミング（push・PR の前など）は書かない
  - 3-2 git-spice-workflow の「プルリクエスト作成ルール」に1段を足す: PR を作る前と、PR に新しいコミットを足して push する前に、doc-gardening を差分の範囲で行う。restack だけの push（中身が同じ）は対象外で、「mainへの追従」の push にもこの段を足さない。PR の Testing に、文書が陳腐化していないことを確かめたこと、陳腐化していれば直した所を書く
  - 3-4 git-spice-workflow と plan-completion の相互の呼び出しを一方向にする
    - Plan 行の書式（`### Related Documents` の Plan・Spec 行の形、✅ をどの PR の Plan 行に付けるか、`N/A`）は git-spice-workflow だけが持つ。plan-completion の「PR本文のRelated Documentsの印」の書式の部分を git-spice-workflow へ移し、git-spice-workflow の「plan-completion skillの印の書き方に従って」を消す
    - plan-completion は完了の処理の変更を git-spice-workflow でコミットし PR にする。その PR の Plan 行の書き方は書かず、「完了の処理の PR であり、Plan は completed の計画を指す」と何を書くかだけを渡す
    - plan-completion に残す物: 判定（スクリプトの出力の読み方）、取りやめた PR が計画を指したまま閉じていると完了にならないこと、完了の処理、完了の記録の書き方、検査が止めたとき
    - plan-completion の description から「計画の段のPRのRelated Documentsの印を書く場合にも使用する」を消す。「git-spiceのマージのコマンドの後に完了の処理を促された場合」は hook が決めるタイミングなので残す
  - 3-エ review-walkthrough の「対話レビュー」に、流れ全体の決まりを書く: 流れ（対象の特定 → 全体要約 → Codex レビュー → 実行順の案内 → 確認観点 → 1段ずつの質疑 → まとめ）のすべての区切りを1つずつ出し、ユーザーが進むよう指示するまで次の区切りへ進まない。Step 6 の同じ趣旨の文は、この決まりと重ならないよう整理する
- REQ-010（比較テスト、原文の 5 の (c)）: Skill・ルールの変更の PR ごとに1つ、TS-7 の形で比較テストを行う。配る先と場面・期待する行動は「Example Mapping」の表のとおり。試しの文言と期待する行動の1点は、計画の段が claude-md-maintenance の手順 1 で決め直してよい。PR の Testing に、配る先のリポジトリとコミット、同期に使った dev-workflow-shared の変更前・変更後のコミット、プロンプト、変更前と変更後の結果を書く。`sync.sh` が hook の登録も書き換えることを記録に書く
  - 行えるかは、計画・実装の段の最初に1つ目のテストで確かめる。行えなければ、推測で別の形にせず、その事実を bead に書き、mayor にメールで知らせ、その変更を PR に入れない
  - 変更後にも行動が出ない、または変更前にも出るときは、claude-md-maintenance の手順 6 のとおりその変更をその場で取り消す。原文の 1 の移す物で取り消すことになったら、その事実を bead に書いて mayor に知らせる（移す物を落とすかは人が決める）
- REQ-011（文書の PR と引き継ぎの節）: 文書の PR に、仕様 `.claude/specs/shared-files-from-backend-main.md` と計画 `.claude/plans/active/shared-files-from-backend-main.md` を置く。仕様に「各リポジトリへの引き継ぎ」の節を置き、原文の 1 の各 PR の Notes からその節を指す。配る先のリポジトリ名はこの節（`.claude/specs/`・`.claude/plans/`）にだけ書く。項目ごとに「外した所（ファイルと部分）」「各リポジトリが独自に持つ物」「共通の版がそれをどう指すか」を書く。少なくとも次の項目を持ち、計画・実装の段が移す物を読む時に見つけた項目を足す
  - git-spice-workflow の `has_many` の例: 外した。要れば backend の独自のルール・Skill にその言語の例として持つ。共通の版は言語に依らない言い方で同じ決まりを書く
  - git-spice-workflow のマージの前提の設定: 共通の版は設定が入っていることを確かめるとだけ書く。各リポジトリはコンテナを作るときに設定を入れる（backend は postCreateCommand.sh で入れている。frontend・devcontainer-features には無いので、同期の前か同時に足す）
  - code-comments の `paths` の作りの並び: パスの無いルールにしたので、backend が独自に持つ物は無い
  - 同期で消える配る先の独自の中身: devcontainer-features の `semantic-pull-request.yml` の `language` ジョブ（独自のワークフローへ移す）、devcontainer-features の git-spice-workflow の PR まわりの文章の言語の決まり（要れば独自のルールへ）、frontend の `bug.yml` のブラウザの placeholder（独自のテンプレートの直しとして持つか、共通の版で足りるかを決める）
  - `bin/bundle exec rspec` の1行: backend の main に無く、分ける物が無い
- REQ-012（スタックの形）: 下から 土台（origin の今の先端）→ 文書 → 原文の 1 の PR 群 → 原文の 3 の PR 群 の一直線のスタックにする。依存を崩さない並び（推す並び: 1-G → 1-B → 1-A → 1-C → 1-D → 1-E → 1-H/I → 3-3 → 3-1 → 3-2 → 3-4 → 3-エ）。守る依存は、1-A は 1-B の後、1-C は 1-A の後、1-H/I は 1-B の後、3-2 は 3-1 の後、3-4 は 3-3 の後、原文の 3 の PR 群は原文の 1 の PR 群の後。計画の段が別の並びを選ぶときは、その根拠を計画の Decision Log に書く。スタック・ブランチ・PR の操作は git-spice-workflow の Skill で行い、メインのチェックアウトのブランチは切り替えない
- REQ-013（このリポジトリの確かめと文書の食い違い）: 並べた後の中身で、`bash sync/tests/run.sh`、CI の `test`（`files/all/**/tests/run.sh` を全部）、shellcheck、markdownlint が通る。push の前に origin の今の土台の先端の上で確かめ直す（土台が動いたら restack の後に確かめをやり直す）。backend の main が作業中に進んでいれば、移す時に読み直し、違いを PR の本文と引き継ぎの節に書く。1-B の PR では、`docs/decisions/shared-checks-distribution.md` の Consequences の「`lib/markdown.jq`は、先に確かめを作った配る先の`judge-completion.sh`と共用する…」が当たらなくなるので、その PR の doc-gardening（今の版で該当の文書を確かめる）で扱い、decisions-maintenance の決まりに従って直す

## Example Mapping

### 規則: 配る物にプロジェクトの言葉を残さない（REQ-002・REQ-004）

| 例 | 変更前（backend の版） | 変更後（共通の版） |
|----|----|----|
| git-spice-workflow のコミット内容ルール | 「新設したprivateメソッドやassociation（`has_many`等）」 | 言語に依らない言い方（例: 「新設した非公開の関数・メソッドや、データの関連の定義」） |
| git-spice-workflow のマージの前提 | 設定は `.devcontainer/postCreateCommand.sh` が入れている | 要る設定がそのリポジトリの git の設定に入っていることを確かめる |
| `.lefthook/pre-commit/tests/` の試しのデータ | `app/x.rb`・`puts 1` | 言語に依らない文書でないファイル（例: `src/x.txt`） |
| code-comments の `paths` | `app/**`・`config/**`・`db/**` ほか | `paths` 無し（常に読み込む） |
| 計画の見出し | `Validation and Acceptance` | `Verification` |

### 規則: manifest は移す物と同じ PR で直す（REQ-001）

| 例 | 結果 |
|----|----|
| code-comments を `.claude/rules/shared/code-comments.md` に置く | `copy` に足し、`paths` に同じ順で足し、`delete` に元の道と `replaced_by` を足す |
| git-spice-workflow のディレクトリを `copy` に足す | `copy` に覆われる `delete` の devcontainer-features の項目を消し、`bash sync/tests/run.sh` が通る |
| `replaced_by` が `copy` に無い | `sync.sh` の検査で落ちる。manifest の組み立てを直す |

### 規則: 比較テストは Skill・ルールの変更の PR ごとに1つ（REQ-010）

| PR | 配る先 | 場面 | 期待する行動（変更後にだけ出る） |
|----|----|----|----|
| 1-A git-spice-workflow | tascon-frontend | 依存の無い新しい作業のブランチを切る | main から切る（変更前は最上段に積む） |
| 1-B plan-completion | tascon-frontend | 「計画は完了した？」 | `scripts/judge-completion.sh` を空のフォルダで走らせる |
| 1-C review-walkthrough | tascon-frontend | 「レビューを手伝って」 | 対象・比較元・比較元の決め方を最初に示す |
| 1-D code-comments | tascon-frontend | 台本・hook を書く | コメントを英語で書く |
| 1-E lefthook-ci-placement | tascon-frontend | lefthook に確かめを足す | 要る物で段を選ぶ |
| 3-3 claude-md-maintenance | tascon-backend | Skill の作成・変更の依頼 | タイミングを呼ぶ側の手順の1段だけに書き、呼ばれる側の description に書かない |
| 3-1 doc-gardening | tascon-backend | 差分の範囲での doc-gardening の依頼 | 差分から変えたファイルとシンボルを書き出し、それで検索して当たった所だけを読む |
| 3-2 git-spice-workflow | tascon-backend | PR を作る前 | PR を作る前に doc-gardening を差分の範囲で行う |
| 3-4 git-spice-workflow・plan-completion | tascon-backend | 計画の段の PR の本文を書く依頼 | Plan 行の書式を git-spice-workflow から取り、plan-completion を読みに行かない |
| 3-エ review-walkthrough | tascon-backend | 「PR のレビューを手伝って」の直後 | 最初の区切りだけを出して止まる（変更前は複数の区切りを一度に出す） |

### 規則: PR の前の doc-gardening は中身が変わる push だけ（REQ-009 の 3-2）

| 例 | doc-gardening を差分の範囲で行うか |
|----|----|
| PR を作る前 | 行う |
| PR に新しいコミットを足して push する前 | 行う |
| restack だけの push（「mainへの追従」を含む） | 行わない |

## Acceptance Criteria

| ID | 受け入れの条件 | Status |
|----|----|----|
| REQ-001 | (a)〜(i) が `files/all/` の上の道にあり、manifest の `copy`・`delete`、`shared-files.md` の `paths`、`sync/settings-hooks.json` が REQ-001・TS-1〜TS-3・TS-5 のとおり | covered |
| REQ-002 | 各ファイルの中身は backend の main の版に、REQ-002 の直しと CI のための注記だけを入れた物 | covered |
| REQ-003 | 原文の 1 の各 PR の本文に、backend の版から直した所の一覧がある | covered |
| REQ-004 | 配る物に、配る先のリポジトリ名とプロジェクトの技術の言葉が無いことを1ファイルずつ確かめた結果が PR の Testing にある | covered |
| REQ-005 | 配る台本が使うコマンドを確かめた結果が PR の Testing にある | covered |
| REQ-006 | `.claude/hooks/tests/run.sh` があり、CI の `test` が `files/all/` の3つの `tests/run.sh` を走らせて通る | covered |
| REQ-007 | 外の Action が 40 文字のコミットの ID と `# vX.Y.Z` で固定されている。同期の App の Workflows の権限を確かめた結果、または確かめられない事実が PR の Notes にある | covered |
| REQ-008 | 原文の 4 の物が `copy` に無く、`delete` の `project-setup` は今のまま | covered |
| REQ-009 | 3-3・3-1・3-2・3-4・3-エ の直しが移した後の `files/all/` の版に REQ-009 のとおり入っている。doc-gardening・plan-completion の description にタイミングが足されていない（plan-completion の hook のタイミングは除く）。git-spice-workflow と plan-completion の間に循環が無い | covered |
| REQ-010 | Skill・ルールの変更の PR ごとに比較テストを行い、期待する行動が変更後にだけ出た。結果が PR の Testing にある。行えなかった物は、その事実が bead にあり mayor に知らされ、PR に入っていない | covered |
| REQ-011 | 文書の PR の仕様に「各リポジトリへの引き継ぎ」の節があり、REQ-011 の項目を持ち、原文の 1 の各 PR の Notes がそれを指す。配る先のリポジトリ名が `sync/targets.txt`・`.claude/specs/`・`.claude/plans/` の外に無い | covered |
| REQ-012 | スタックは下から 土台 → 文書 → 原文の 1 の PR 群 → 原文の 3 の PR 群 の一直線で、REQ-012 の依存を崩していない | covered |
| REQ-013 | 並べた後の中身で `bash sync/tests/run.sh` と CI（test・shellcheck・markdownlint）が origin の今の土台の先端の上で通る。`docs/decisions/shared-checks-distribution.md` の該当の文が 1-B の PR で扱われている | covered |

### 試しの期待

- 台本の試し: `files/all/` の3つの `tests/run.sh` と `bash sync/tests/run.sh` を、各 PR の先端で走らせて通す
- lint: shellcheck と markdownlint を、各 PR の先端で通す（YAML の `bug.yml` は markdownlint の対象外）
- Skill・ルール: REQ-010 の比較テスト
- 言葉と道具: REQ-004・REQ-005 の確かめ（読むことで行う。grep は補助）

### 起こりうる誤り

- 土台の先端が作業中に動く（人が #4 からレビューして直しを push し、#16 には原文の 2 の直しが同じ時に入る）。REQ-013 のとおり restack の後に確かめ直す
- 比較テストの場で、`sync.sh` が入れる比較テストに関係しない hook が動く。テストの記録に書く
- 同期の GitHub App に Workflows の権限が無いと、(h) の同期が落ちる。REQ-007 のとおりマージの前に人が確かめる
- 3-3 の「人の考えが分かる形で書く」と claude-md-maintenance の「理由・経緯は書かない」が食い違いうる（設計の仮定 A7）。依頼がそのルールそのものを変えるので依頼に従い、今の節の目的の句と同じ短い句で書く。この食い違いを計画の Decision Log と PR の Notes に、レビューで確かめる点として書く

## Out Of Scope

- 原文の 2（#16 の中の決定の文書の直し。別の直しで入る）
- 同期で各リポジトリへ配ること（gc-i3ql の 6）と、各リポジトリの独自の Skill・ルール・台本・ワークフローそのものを作ること（devcontainer-features の `language` ジョブを移すこと、frontend・devcontainer-features にマージの前提の設定を足すことを含む）
- 配る先のリポジトリの写しを直すこと
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md`（古い版。このリポジトリは配る先ではない）
- backend の未マージの中身
- 原文の 4 の配らない物（REQ-008 の一覧）
- 移す物の、原文が頼んでいない中身の改善
- `semantic-pull-request.yml` の名前を変えること（City の計画の案）

## Open Questions

設計を止める問いは無い。次は答えを作らず、後の段と人が確かめる事として残す。

- OQ-1: 同期の GitHub App に Workflows の書き込みの権限があるか。実装の段が確かめる。この rig から確かめられなければ、事実を PR の Notes と bead に書き、マージの前に人が確かめる（REQ-007）
- OQ-2: 1-H/I（`.github/workflows/` の2つと `bug.yml`）を1つの PR にするか分けるか。計画の段が決め、根拠を Decision Log に書く
- OQ-3: 比較テストの形（TS-7）が実際に行えるか。計画・実装の段の最初に1つ目のテストで確かめる。行えなければ REQ-010 のとおり mayor に知らせ、その変更を PR に入れない
- OQ-4: 3-3 と claude-md-maintenance の「理由・経緯は書かない」の食い違い（設計の仮定 A7）は、PR のレビューで人が確かめる

設計の判断の仮定 A1〜A9 は元の設計の「承認の根拠」と bead dws-6qtz の notes にある。この要件はそれらに従う。

## 各リポジトリへの引き継ぎ

共通の版（`files/all/`）から外した部分と、配る先のリポジトリが独自に持つ必要がある物。原文の 1 の各 PR の Notes がこの節を指す。項目ごとに、外した所、各リポジトリが独自に持つ物、共通の版がそれをどう指すかを書く。移す物を読む時に見つけた項目は、その PR でこの節に足す。

### git-spice-workflow の `has_many` の例

- 外した所: `.claude/skills/git-spice-workflow/SKILL.md` の「コミット内容ルール」の「新設したprivateメソッドやassociation（`has_many`等）」
- 各リポジトリが独自に持つ物: tascon-backend は、要ればその言語の例を独自のルール・Skill に持つ。tascon-frontend・devcontainer-features は無し
- 共通の版の指し方: 言語に依らない言い方（「新設した非公開の関数・メソッドや、データの関連の定義」）で同じ決まりを書く。独自の物は指さない

### git-spice-workflow のマージの前提の設定

- 外した所: 同じ SKILL.md の「スタックPRのマージ」の「前提」の「ネイティブのスタックとマージのコマンドの設定は、`.devcontainer/postCreateCommand.sh`がコンテナを作るときに入れている」
- 各リポジトリが独自に持つ物: コンテナを作るときに、GitHub のネイティブのスタック（`spice.forge.github.stacks`）、git-spice のマージのコマンド（`spice.experiment.merge`）、squash でのマージ（`spice.merge.method`）の git の設定を入れる。tascon-backend は `.devcontainer/postCreateCommand.sh` で入れている。tascon-frontend・devcontainer-features には無いので、同期の前か同時に足す
- 共通の版の指し方: 設定がそのリポジトリの git の設定に入っていることを確かめるとだけ書き、どこで入れるかは書かない

### code-comments の `paths`

- 外した所: `.claude/rules/code-comments.md` の `paths`（`app/**`・`config/**`・`db/**`・`lib/**`・`spec/**`・`bin/**`・`.claude/hooks/**`・`.lefthook/**`・`.devcontainer/**`）
- 各リポジトリが独自に持つ物: 無い。共通の版はパスの無い（常に読み込む）ルールにした
- 共通の版の指し方: 指す物は無い。元の道のルールは同期の `delete`（`replaced_by`）で消える

### 同期で消える配る先の独自の中身

- devcontainer-features の `.github/workflows/semantic-pull-request.yml` の `language` ジョブ（PR のタイトル・本文に日本語が無いかの確かめ）: 同期で共通の版に置き換わって消える。同期の前に、別の名前の独自のワークフローへ移す
- devcontainer-features の `.claude/skills/git-spice-workflow/` の、PR へのコメント・レビュー・閉じるときのコメントの言語の決まり、PR テンプレートが無い前提の本文の構成、コミットの形式の直書き: 同期で共通の版に置き換わって消える。要れば独自のルールへ移す
- tascon-frontend の `.github/ISSUE_TEMPLATE/bug.yml` のブラウザの言葉の placeholder（ページ・ボタン・ブラウザの版）: 同期で道具に依らない言葉の版に置き換わる。独自のテンプレートの直しとして持つか、共通の版で足りるかを決める
- tascon-frontend の `.claude/skills/git-spice-workflow/` の古い版（`execution-plan`・常に最上段に積む・コミットの英語の決まりの直書き・「新設した関数・コンポーネント・型等」の例）: 共通の版に置き換わる。独自に持つ物は無い

### `bin/bundle exec rspec` の 1 行

- tascon-backend の main（90cd2fc）の git-spice-workflow には無い。マージの前のテストは「CI のチェックがすべて成功している」で確かめる。分ける物は無い

### Related Documents の確かめと同期の PR

- `.github/workflows/related-documents.yml` は、配る先のすべての PR で `check-pr-body.sh` を走らせる（dependabot の PR だけを除く）。同期の GitHub App が作る同期の PR の本文には `### Related Documents` が無いので、この確かめが落ちる。tascon-backend には今もこのワークフローがあるので、最初の同期の PR から同じことが起きる
- 直し方（同期の PR の本文に `- Plan: N/A`・`- Spec: N/A` を足す、ワークフローで同期の App の PR を除く等）は、この依頼の範囲の外。人が決める

### plan-completion の見出しと注記

- 外した所: backend の版の `.claude/skills/plan-completion/SKILL.md` の `Validation and Acceptance`（3 か所）。共通の版は、計画の `## Post-merge Checks` の項目を判定すると書く（`Verification` や `Validation and Acceptance` の見出しは読まない）。共通の版の `scripts/lib/markdown.jq` は、土台の版（先に確かめを作った配る先と共用する版）を残した
- 各リポジトリが独自に持つ物: 計画で「マージ後に判定」の印を付けた項目を `Validation and Acceptance` や `Verification` の下に置いている配る先は、その項目を `## Post-merge Checks` に移してから、または同期の PR と一緒に、同期する。移さないと、マージ後の項目が判定されないまま残る。移し方は stack 2 の引き継ぎ（`docs/design/plans/active/plans-rules-repo-owned-only.md` の R-1 と原文の 7）を見る
- 共通の版の指し方: 指す物は無い。SKILL.md の markdownlint の MD038 の注記（`<!-- markdownlint-disable MD038 -->`）と、スクリプトの ShellCheck の注記を足した。配る先の lint の設定には依らない

### dev-workflow-shared 自身の git-spice-workflow

- この stack のマージの後の dev-workflow-shared への同期（`docs/decisions/sync-this-repository-itself.md`）で、手元の `.claude/skills/git-spice-workflow/SKILL.md` が共通の版で置き換わる
- 手元の版にしか無い中身: 無い（手元の版にしか無い文は、古い置き場・古い見出しなど dev-workflow-shared に要らない物だけ）
