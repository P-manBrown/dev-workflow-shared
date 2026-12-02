# 要件: dev-workflow-shared 自身の計画と仕様を docs/design/ に置き、自身も共通ファイルの同期の対象にする

- 依頼: gc-enf8 の dev-workflow-shared の部分（部分 dws-uj3t4、build root dws-50hgu）
- 段: requirements.write-requirements-spec（bead dws-7ogz9）、iteration 2、attempt 2。iteration 1 は bead dws-8r8tv が書き、レビュー（dws-pee4s）の必須 2 件を反映の段（dws-ko87n）が直した。この attempt はその反映（TS-1・REQ-003 の名前の取り方、REQ-005・REQ-010 の「配る先のリポジトリ名を書かない」の行）を残し、`status` を承認の lane の判定の前の `draft` にした
- 元の設計: `docs/design/specs/dws-design-docs-and-self-sync/design-candidate.md`（方式 A＋A2。autonomous で承認済み。承認の要約は `.gc-artifacts/dws-design-docs-and-self-sync/brainstorming/approval-summary.md`）
- 見た物の版: main の先端 32d5c24
- 仕様の写しの置き場: `docs/superpowers/specs/` に写しを置かない。このリポジトリの仕様の置き場はこの依頼で `docs/design/specs/<slug>/` になり、この成果物がその置き場にある。この成果物が要件の正
- 用語: 「dws」は dev-workflow-shared、「写し」は `sync/sync.sh` が `files/all/` から書いたファイル、「土台」は main の origin の先端、「F1〜F14」「S1〜S5」「A1〜A7」は元の設計の確かめた文脈・設計の節・仮定

## Problem Statement

dws は共通のファイルの正本（`files/all/`）を持ち、同期のワークフロー（`sync.yml`）で `sync/targets.txt` の配る先に写す。dws 自身は配る先ではないので、dws の中の `.claude/rules/`・hook・`.github/pull_request_template.md` は共通の版と別に古くなる（F3。PR テンプレートは `.claude/plans/`・`.claude/specs/` を指したまま）。また dws 自身の計画と仕様は `.claude/plans/`・`.claude/specs/` にあり、ほかのリポジトリの置き場（`docs/design/`）と違う（F9）。

求める結果は次のとおり。

- dws 自身の計画は `docs/design/plans/active/<slug>.md`、仕様は `docs/design/specs/<slug>/`（`requirements.md` と `design-candidate.md`）に置かれ、dws の文書がその置き場を指す（依頼の 1）
- 同期のワークフローが dws 自身を常に配る先に含め、`files/all/` が変わるたびに dws の写しが同期の PR で揃う（依頼の 2）
- 進行中の build dws-y628・dws-4a44 のどちらが先にマージされても成り立つ（mayor の (6)）

## W6H

- Who（誰が）: 実装は Gas City の実装の段（superpowers.implementer）。レビューとマージは人。同期の GitHub App を dws に入れるのは人
- What（何を）: 同期のワークフローが自身を配る先に足す（方式 A）。最初の同期の出力をこのスタックでコミットする（方式 A2）。dws 自身の計画・仕様を `docs/design/` に移し、置き場を書いた文を直す
- When（いつ）: この build（dws-50hgu）の計画・実装の段。土台が動いたら restack の後と push の前ごとに確かめ直す。REQ-012 の受け入れの条件の後半（設計の受け入れの条件 9）だけは PR-1 のマージの後
- Where（どこで）: `sync/check-target-names.sh`・`sync/tests/test-target-names.sh`・`.github/workflows/sync.yml`・同期の写し（25 か所と `.claude/settings.json`）・`.claude/rules/shared-files-source.md`・`docs/decisions/`・`docs/tech-debt/active/`・`.claude/plans/`・`.claude/specs/`・`docs/design/`・`.claude/CLAUDE.md`・`.claude/skills/git-spice-workflow/SKILL.md`
- Why（なぜ）: dws の中の共通の決まり・hook・テンプレートが、ほかのリポジトリと同じ経路で共通の版に揃うようにし、dws の計画と仕様をほかのリポジトリと同じ置き場にする
- How（どうやって）: main から切る一直線のスタック（文書 → PR-1 → PR-2）。PR-1 は自身を配る先にし最初の同期を入れる。PR-2 は計画と仕様を移す。ルール・Skill・CLAUDE.md の変更は PR-1 で入る `rule-tester` で比較テストを行う
- How much（どれだけ）: PR は 2 本（文書のブランチを除く）。決定の記録 1 件、技術的負債の新しい記録 1 件と既存の記録 1 件の更新

## User Stories

- US-1: dws で作業する人として、dws の中の共通のルール・hook・PR テンプレートがほかのリポジトリと同じ版であってほしい。dws だけ古い決まりで作業せずに済むように
- US-2: 共通の版を変える人として、`files/all/` の変更がマージされたら dws にも同期の PR が来てほしい。dws の写しを手で揃えずに済むように
- US-3: dws の計画と仕様を読む人として、ほかのリポジトリと同じ `docs/design/plans/`・`docs/design/specs/<slug>/` で読みたい
- US-4: レビューする人として、自身への最初の同期で消える・置き換わる・登録される物を PR の差分で見たい

## Technical Stories

- TS-1: `sync.yml` の `targets` ジョブは、`sync/targets.txt` の空でない行に、ワークフローを動かしているリポジトリの名前を足した JSON の配列を matrix に出す。名前は決め打ちせず、`GITHUB_REPOSITORY`（式では `github.repository`）の `/` の後ろだけから取る。`github.event.repository` は `schedule` の実行の payload に無いので使わない
- TS-2: `sync/check-target-names.sh` は、配る先の名前を許す場所に、根の `.claude/shared-files.json`（写しの manifest。`delete` の `repos` に配る先の名前がある）を足す。許す場所の既存の項目（`.claude/specs`・`.claude/plans` を含む）は残す
- TS-3: 最初の同期は `bash sync/sync.sh <worktree> <worktree> dev-workflow-shared` で行い、出力を手を加えずに 1 つのコミットにする。このコミットは「その時の土台に対する `sync.sh` の出力」であり、土台が動いたら出力で置き換える
- TS-4: 比較テストは、テストする worktree で起動した headless の Claude が、dws の claude-md-maintenance の手順（PR-1 の最初の同期の後は写しの `.claude/rules/shared/claude-md-maintenance.md`）で、PR-1 で入った `rule-tester` を使って行う

## Behavior Requirements

各要件の詳しい中身は元の設計の S1〜S5 にある。ここに無い変更は入れない。

- REQ-001（スタックの形、S1）: main から切る別のスタックにし、dws-y628 のスタックの上には積まない。下から 文書のブランチ `docs/dws-design-docs-and-self-sync`（保存の段が作る）→ PR-1（自身を配る先にする）→ PR-2（計画と仕様を `docs/design/` に置く）の一直線。PR-2 の比較テストが PR-1 の `rule-tester` を使うので、この順を崩さない。ブランチの名前・type・コミットの分け方は計画の段が git-spice-workflow の Skill に従って決める。スタック・ブランチ・PR の操作は git-spice-workflow の Skill で行い、メインのチェックアウトのブランチは切り替えない
- REQ-002（名前の確かめ、S2 の 1）: TS-2 のとおり `sync/check-target-names.sh` を直す。`sync/tests/test-target-names.sh` に、根の `.claude/shared-files.json` に配る先の名前があっても通る試しを足し、そのほかの根のファイルに名前があると落ちることを今の試しのまま確かめる
- REQ-003（ワークフロー、S2 の 2）: TS-1 のとおり `sync.yml` の `targets` ジョブを直す。自身の名前は `GITHUB_REPOSITORY`（`github.repository`）から取り、`github.event.repository` を使わない（`push`・`schedule` のどちらで動いても同じ名前になる）。`sync/targets.txt` は変えず、自身の名前を書かない
- REQ-004（最初の同期、S2 の 3）: TS-3 のとおり最初の同期を PR-1 でコミットする。中身は 25 か所の写し、`.claude/rules/claude-md-maintenance.md` の削除（manifest の `delete` の `replaced_by` で `.claude/rules/shared/claude-md-maintenance.md` に置き換わる）、`.claude/settings.json`（hook の登録）。写しを手で直さない。このコミットを比較テストの対象にしない読み（設計の A3）を計画の Decision Log に書き、PR-1 の Testing に「写しは `sync.sh` の出力そのもの（AC の REQ-004）で、比較テストは dws の判断で書いた行に行った」と書く
- REQ-005（ルール、S2 の 4）: `.claude/rules/shared-files-source.md` の「配る先を増やす・減らすとき」に、dws 自身は同期のワークフローが常に配る先に入れること、`sync/targets.txt` には書かないことを足す。「配る先の一覧は`sync/targets.txt`だけ」の文と、「配る先のリポジトリ名を`sync/targets.txt`以外に書かない（…を除く）」の行の本文も、それと食い違わない形に直す（例: 後者の対象を`sync/targets.txt`に書いた名前に限る）。dws 自身の名前は AGENTS.md・`sync.yml`・PR-1 で入る写し（`shared-files.md`・`protect-shared-files.sh`。設計の F5）にあるので、後者を今のまま残さない。後者の括弧の中は REQ-010 で PR-2 が変える。ルールに理由・経緯を書かない
- REQ-006（決定と技術的負債、S2 の 5・S4）: `docs/decisions/` に、自身を同期の対象にする形（軸 1 の方式 A・B・C と軸 2 の方式 A2・A1 の比較と選択）を 1 件書く（PR-1）。`docs/tech-debt/active/manifest-delete-repos-after-first-sync.md` の Area と Proposed Resolution に、写しの `.claude/shared-files.json` の除外も同じ時に外すことを足す（PR-1）。`docs/tech-debt/active/` に「main の `.claude/plans`・`.claude/specs` に計画・仕様が無くなったら、`check-target-names.sh` のその除外と、それを確かめる試しの fixture を消す」を 1 件書く（PR-2）。どれも decisions・tech-debt の共通の決まりに従う
- REQ-007（GitHub App の導入、A7・失敗の扱い）: PR-1 の Notes に、マージの前に人が同期の GitHub App を dws に入れる必要があることを書く。導入の有無はこの rig から確かめられない（F14）ので、確かめた事にしない
- REQ-008（土台が動いたとき、S3）: restack の後と push の前に、PR-1 の先端で `sync.sh` を自身に走らせ、`result: no-changes` でなければ最初の同期のコミットを `sync.sh` の出力で作り直す。dws-4a44 が先にマージされて `git-spice-workflow` が manifest の `copy` に入ったときは、出力が手元の `git-spice-workflow` を共通の版で置き換え、PR-2 はそれを変えない。このスタックが先にマージされたときは、後の build の `files/all/` の変更をマージの後の同期のワークフローに任せる
- REQ-009（計画と仕様を移す、S4）: PR-2 で `git mv` により次を移す
  - `.claude/plans/active/hooks-authoring-autofix.md` → `docs/design/plans/active/hooks-authoring-autofix.md`（`active` のまま。完了の判定はしない）
  - `.claude/specs/hooks-authoring-autofix.md` → `docs/design/specs/hooks-authoring-autofix/design-candidate.md`
  - 計画の `Spec:` 行は `docs/design/specs/hooks-authoring-autofix/` を指し、計画の本文で spec の道を書いた 1 か所も新しい道にする。ほかの行・節は変えない
  - PR-2 を最後に restack した時、ほかの build のマージで dws の計画・仕様が `docs/design/` の形の外（`.claude/plans/**`・`.claude/specs/**`・`docs/design/specs/<slug>.md` の 1 ファイル）に増えていたら、同じ形で移す。1 ファイルの仕様は、中身が要件なら `requirements.md`、設計なら `design-candidate.md` にする。どちらか決められないとき、または同じ slug の物が `docs/design/` にすでにあるときは移さず、bead に書いて mayor に知らせる
- REQ-010（置き場を書いた文、S4）: PR-2 で次の道を直す。`.github/pull_request_template.md` は PR-1 の写しで `docs/design/` を指すので変えない
  - `.claude/CLAUDE.md` の実装の分担の行: `.claude/plans/` → `docs/design/plans/`
  - `.claude/skills/git-spice-workflow/SKILL.md` のブランチ作成ルールの 1 行: `.claude/plans/` → `docs/design/plans/`。REQ-008 のとおり共通の版に置き換わっていたら変えない
  - `.claude/rules/shared-files-source.md` の名前の例外の括弧: `.claude/specs/`・`.claude/plans/` → `docs/design/`。この行の本文は REQ-005 で PR-1 が直した形のままにする
  - `sync/check-target-names.sh` の `.claude/specs`・`.claude/plans` の除外は残す（dws-4a44 の計画がそこに文書を作るため。REQ-006 の技術的負債で扱う）
- REQ-011（比較テスト、S5）: `.claude/CLAUDE.md`・`.claude/rules/`・`.claude/skills/` を変えるコミットの前に、TS-4 のとおり claude-md-maintenance の比較テストを行う。対象は PR-1 の `shared-files-source.md`、PR-2 の `.claude/CLAUDE.md`・`shared-files-source.md`・`git-spice-workflow/SKILL.md`（変えるときだけ）。期待する行動とプロンプトは計画の段が手順 1 で決める。行動の差が出ない変更は手順 6 の「対象・範囲を分かりやすくするだけの書き換え」に当たるかを判定し、当たらなければ取り消す。取り消した結果、置き場の文が古いまま残るときは bead に書いて mayor に知らせる。比較テストを行えないときは、その変更を入れず mayor に知らせる。結果は各 PR の Testing に書く
- REQ-012（このリポジトリの確かめ）: スタックの先端で、push の前に土台の今の先端の上で、`bash sync/tests/run.sh`、`files/all/**/tests/run.sh`、追跡している全 `*.sh` の ShellCheck、全 Markdown の markdownlint、共通の `check-docs.sh` が通る。`sync.yml` の `targets` ジョブの式を `GITHUB_REPOSITORY` を与えて手元で走らせ、TS-1 の配列が出ることを確かめる
- REQ-013（満たせないとき）: 到達点を満たせないと分かったとき、比較テストが行えないときは、推測で別の形にせず、理由の事実を bead に記録して mayor にメールで知らせる。dws-4a44 の計画が `.claude/specs`・`.claude/plans` に文書を作る件（設計の A6）は、設計の段で mayor に知らせ済みで、この build からは直さない

## Example Mapping

### 規則: 同期の matrix は `sync/targets.txt` と自身の名前（REQ-002・REQ-003）

| 例 | 結果 |
|----|----|
| `sync/targets.txt` に 3 行、`GITHUB_REPOSITORY` が `<owner>/dev-workflow-shared` | matrix は 3 つの配る先と `dev-workflow-shared` の 4 つ |
| `sync/targets.txt` に空の行がある | 空の行は matrix に入らない |
| `schedule`（毎日の実行）で動く | `GITHUB_REPOSITORY` から取るので、matrix に `dev-workflow-shared` が入る（空の名前は入らない） |
| dws への同期で、写しの `.claude/shared-files.json` に配る先の名前がある | `check-target-names.sh` が通る |
| 根のほかのファイル（例: `README.md`）に配る先の名前がある | `check-target-names.sh` が落ちる（今のまま） |

### 規則: 写しは `sync.sh` の出力そのもの（REQ-004・REQ-008）

| 例 | 行うこと |
|----|----|
| PR-1 の先端で `sync.sh` を自身に走らせて `result: no-changes` | 何もしない |
| dws-y628 が先にマージされ、restack の後に差が出た | 最初の同期のコミットを、新しい出力で作り直す |
| dws-4a44 が先にマージされ、`git-spice-workflow` が `copy` に入った | 出力で手元の `git-spice-workflow` が共通の版になる。PR-2 はそれを変えない |
| 写しの中身に直したい所を見つけた | 写しを直さず、`files/all/` を変える別の依頼として扱う |

### 規則: 計画と仕様の置き場（REQ-009）

| 例 | 移す先 |
|----|----|
| `.claude/plans/active/hooks-authoring-autofix.md` | `docs/design/plans/active/hooks-authoring-autofix.md` |
| `.claude/specs/hooks-authoring-autofix.md`（中身は design candidate） | `docs/design/specs/hooks-authoring-autofix/design-candidate.md` |
| 土台に入った `docs/design/specs/<slug>.md`（中身は要件） | `docs/design/specs/<slug>/requirements.md` |
| 土台に入った `.claude/specs/<slug>.md` で、`docs/design/specs/<slug>/` がすでにある | 移さず、bead に書いて mayor に知らせる |

## Acceptance Criteria

| ID | 受け入れの条件 | Status |
|----|----|----|
| REQ-001 | スタックは main から切られ、下から 文書 → PR-1 → PR-2 の一直線で、dws-y628 のスタックの上に無い | covered |
| REQ-002 | `bash sync/tests/run.sh` が全件通り、足した試しが、根の `.claude/shared-files.json` の名前を許し、ほかの根のファイルの名前を落とすことを確かめている | covered |
| REQ-003 | `targets` ジョブの式を `GITHUB_REPOSITORY` を与えて手元で走らせると、`sync/targets.txt` の空でない行と自身の名前を並べた JSON の配列を出す。`sync.yml` が `github.event.repository` を使っていない。`sync/targets.txt` に自身の名前が無い | covered |
| REQ-004 | スタックの先端で `bash sync/sync.sh <先端の worktree> <同じ worktree> dev-workflow-shared` が `result: no-changes` を出す。計画の Decision Log と PR-1 の Testing に、写しのコミットを比較テストの対象にしない読みが書かれている | covered |
| REQ-005 | `shared-files-source.md` に、dws 自身は同期のワークフローが常に配る先に入れ `sync/targets.txt` に書かないことがあり、「配る先の一覧」の文とも「配る先のリポジトリ名を`sync/targets.txt`以外に書かない」の行とも食い違わない（AGENTS.md・`sync.yml`・写しにある dws 自身の名前を、その行が禁じているとは読めない） | covered |
| REQ-006 | `docs/decisions/` の決定 1 件、技術的負債の新しい記録 1 件と既存の記録 1 件の更新があり、共通の `check-docs.sh` が通る | covered |
| REQ-007 | PR-1 の Notes に、マージの前に人が同期の GitHub App を dws に入れる必要があることが書かれている | covered |
| REQ-008 | push の前ごとに、PR-1 の先端で `sync.sh` を自身に走らせて差が無いことを確かめている。PR-2 が写しを変えていない | covered |
| REQ-009 | `git ls-files .claude/plans .claude/specs` が空（REQ-009 の「移さなかった」場合を除く。その場合は理由が bead にある）。`docs/design/plans/active/hooks-authoring-autofix.md` と `docs/design/specs/hooks-authoring-autofix/design-candidate.md` があり、計画の `Spec:` 行がそのディレクトリを指す。土台に入った物も同じ形になっている | covered |
| REQ-010 | `.claude/CLAUDE.md`、手元の `git-spice-workflow`（または共通の版）、`shared-files-source.md`、`.github/pull_request_template.md` が置き場として `docs/design/` を指し、`.claude/plans`・`.claude/specs` を置き場として書いていない（`check-target-names.sh` の除外・その試し・settings の試しの fixture・技術的負債の記録を除く） | covered |
| REQ-011 | 変えたルール・Skill・CLAUDE.md の比較テストの結果が各 PR の Testing にある。行えなかった変更は PR に入っておらず、その事実が bead にあり mayor に知らされている | covered |
| REQ-012 | スタックの先端で、土台の今の先端の上で、`bash sync/tests/run.sh`・`files/all/**/tests/run.sh`・ShellCheck・markdownlint・`check-docs.sh` が通る。PR-1 のマージの後の同期の実行で、matrix に dws のジョブがあり成功する（マージの後に判定。前提は同期の GitHub App が dws に入っていること） | covered |
| REQ-013 | 到達点を満たせなかった事・比較テストを行えなかった事があれば、その事実が bead にあり mayor に知らされている | covered |

### 試しの期待

- 台本の試し: `bash sync/tests/run.sh` と `files/all/**/tests/run.sh` を各 PR の先端で通す。REQ-002 の試しは、変更の前に落ち、変更の後に通ることを確かめる
- ワークフロー: `targets` ジョブの式を手元で走らせる（REQ-003）。実際の matrix は PR-1 のマージの後に確かめる（REQ-012）
- 同期: スタックの先端で `sync.sh` を自身に走らせて `result: no-changes`（REQ-004）
- lint: ShellCheck・markdownlint・`check-docs.sh` を各 PR の先端で通す
- ルール・Skill・CLAUDE.md: REQ-011 の比較テスト

### 起こりうる誤り

- 同期の GitHub App が dws に入っていないと、PR-1 のマージの後の同期で dws のジョブが token の作成で落ちる。ほかの配る先のジョブは `fail-fast: false` で続く。REQ-007 のとおり人に知らせて防ぐ
- 土台が動くと写しが古くなる。REQ-008 の確かめで push の前に見つける
- REQ-002 が無いと、最初の同期のコミットと、マージの後の dws への同期の PR が CI で落ちる（F4）
- 写しのコミットを比較テストの対象にしない読み（設計の A3）は、claude-md-maintenance の文字どおりの読み（`.claude/rules/` の下のファイルを作成したら比較テスト）と食い違いうる。REQ-004 のとおり Decision Log と PR-1 の Testing に書き、レビューで人が確かめる

## Out Of Scope

- `files/all/` の中身を変えること
- dws に `lefthook.yml` を足して Git の hook を動かすこと
- 写しが正本と揃っていることを CI で確かめる仕組み（設計の方式 C）
- manifest の `delete` の `repos` を消すこと（既存の技術的負債 `manifest-delete-repos-after-first-sync.md` の範囲。REQ-006 は記録の更新だけ）
- 同期の GitHub App を dws に入れる操作そのもの（人の操作）
- dws-y628・dws-4a44 の文書や計画をこの build から直すこと（REQ-009 の「土台に入った物の移動」を除く）
- `hooks-authoring-autofix` の計画の完了の判定や、中身の節の書き直し
- 仕様のディレクトリの中の名前（`requirements.md`・`design-candidate.md`）をリポジトリのルールに書くこと（設計の A4）

## Open Questions

設計を止める問いは無い。次は答えを作らず、後の段と人が確かめる事として残す。

- OQ-1: 同期の GitHub App が dws に入っているか。この rig から確かめられない（F14）。PR-1 のマージの前に人が入れる（REQ-007）。PR の段で人に知らせる
- OQ-2: 写しのコミットを比較テストの対象にしない読み（設計の A3）が claude-md-maintenance の決まりに合うか。PR-1 のレビューで人が確かめる
- OQ-3: PR-2 を最後に restack する時に、土台に `docs/design/` の形の外の計画・仕様が増えているか（dws-y628・dws-4a44 のマージの順による）。実装の段が restack の時に確かめ、REQ-009 のとおり扱う

設計の判断の仮定 A1〜A7 は元の設計の「仮定」の節にある。この要件はそれらに従う。
