# Design candidate: 配る plan-completion の確かめが配る先の試しで落ちるのを、試しも配って直す

- Bead: dws-dugg2（step `requirements.brainstorm-design`、iteration 1、attempt 1）
- Workflow root: dws-lb6in（superpowers-build）／依頼の部分: dws-c0d5w（説明の (2) だけ。(1) は dws-ur7tt）
- Approval mode: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）
- Approval status: **承認済み**（autonomous、bead dws-uctmn、2027-01-02）

## Superpowers checklist 1-5 の記録

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | project context の確認 | done | 「確かめた文脈」F1〜F10。tascon-backend #861 の CI の記録、main と開いているスタックの版、同期の台本を読み、一時の clone で落ちる事と直った事を確かめた |
| 2 | Visual Companion | 不要（申し出ない） | 画面・図で決める問いが無い。すべて文で決まる |
| 3 | 問い（1 つずつ） | 人に問う事は無い | 依頼・mayor の notes・決定の文書・リポジトリの決まりから決まる。判断は「仮定」に記録 |
| 4 | 方式の比較（2〜3 案） | done | 「方式の比較」の A〜D |
| 5 | 設計を節ごとに示す | done | 「設計」の S1〜S4 |

## 求められていること

依頼（人のメール mc-wisp-4i1tbv、2027-01-02）の (2): tascon-backend の同期の PR #861 の CI `checks` が、plan-completion の試しの `FAIL post-merge item without 根拠: exit / reason` で落ちる。配る物（配る台本・試し）が配る先の CI を通るように dev-workflow-shared で直し、#861 を更新する。プロジェクト側（配る先）の設定では直さない。

mayor の補足（dws-c0d5w の notes）:

- (2) だけを行う。(1)（同期の PR の本文の Related Documents）は別の bead dws-ur7tt
- 土台は main。直しが main に入ると `.github/workflows/sync.yml` が動き、#861 が更新される
- 開いているスタック（#20〜#25・#38〜#52。#41 `feat/shared-plan-completion` を含む）が同じ plan-completion のファイルを変えている。それがすでに同じ問題を直していないか、main の版と配る先の版の食い違いが原因でないかを確かめる

## 確かめた文脈

- F1（落ちている試し）: #861 の CI（run 46827237514、job `checks`）で落ちたのは、tascon-backend が自分で持つ `.lefthook/pre-commit/tests/test-check-plan-completion.sh`。8 件が FAIL: `post-merge item without 根拠`・`post-merge item with an unknown 結果`・`Validation and Acceptance rewritten`・`completed plan loses a 根拠 line` の各 `exit`／`reason`。同じ job の `.claude/skills/plan-completion/scripts/tests/run.sh`（`test-judge-completion.sh` を含む）は `0 test file(s) failed`。#861 のコミットは 2026-12-02 の 1 つだけで、その後の CI の実行は Related Documents だけ
- F2（原因）: 食い違い。tascon-backend の main（`90cd2fc`）は計画の節を `## Validation and Acceptance` と呼ぶ（ルール `.claude/rules/plans-maintenance.md`、`plan-completion` の SKILL.md、計画、試しの fixtures `plan-active.txt`・`plan-completed.txt`、試しの期待の文 `Validation and Acceptance differs`）。dws の main の配る版は最初から（#7、`4b3c250`）`## Verification` を読む（`files/all/.lefthook/pre-commit/check-plan-completion.sh` の 98〜100 行、`files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq` の `post_merge_items`、配るルール `plans-maintenance.md`）。同期で台本と `markdown.jq` だけが `Verification` になり、配っていない試しの fixtures は `Validation and Acceptance` のまま残るので、「マージ後に判定」の項目が読まれず、止まるはずの場面で終了 0 になる
- F3（main は試しを配っていない）: main の manifest `files/all/.claude/shared-files.json` の `copy` は `.lefthook/pre-commit/check-plan-completion.sh`・`check-links.sh`・`check-docs.sh`・`lib/index.sh` と `.claude/skills/plan-completion/scripts/lib/markdown.jq` を配るが、`.lefthook/pre-commit/tests/` は配らない。決定の文書 `docs/decisions/shared-checks-distribution.md` と `.claude/rules/shared-files-source.md` は「配る台本の試しは`files/all/<台本の道>/tests/run.sh`に置く」と決めている。main はこの決まりをこの台本でまだ満たしていない
- F4（スタックはすでに直している）: 開いているスタックの #39 `test/shared-pre-commit-tests` のコミット `038529f`（「test: share the tests of the pre-commit checks」）が、tascon-backend の main の試しを `files/all/.lefthook/pre-commit/tests/` に置き、節を `Verification` にし、試しからプロジェクトの言葉（`put app/x.rb 'puts 1'`）を除き、manifest の `copy` に `".lefthook/pre-commit/tests"`、`shared-files.md` の `paths` に `".lefthook/pre-commit/tests/**"` を足す（9 ファイル、+417/−1）。その上の `1f0da33` が、#21 `feat/plan-post-merge-checks`（節を `Post-merge Checks` に変える）に合わせて fixtures と期待の文を直す。スタックの計画 `docs/design/plans/active/shared-files-from-backend-main.md`（#38 のブランチ）の Task 2 は、この食い違い（「土台の `check-plan-completion.sh` は `Verification` を読み、fixtures は `Validation and Acceptance`」）を見越して書かれている。スタックが全部 main に入れば #861 の試しは通るはずだが、スタックは #20 から #52 まで未マージで、#39 は #20・#21・#23・#24・#25・#38 の上にある
- F5（`038529f` は main にそのまま当たる）: origin/main（`2fbf37a`）を detach した一時の worktree に `git cherry-pick -n 038529f` を当てると衝突なく当たり、`bash files/all/.lefthook/pre-commit/tests/run.sh` は `0 test file(s) failed`、`bash sync/tests/run.sh` は全件 ok
- F6（#861 で直ることの確かめ）: tascon-backend の main（`90cd2fc`）の一時の clone で、`sync/sync.sh` を origin/main から走らせると F1 と同じ 8 件が FAIL、`1 test file(s) failed`（再現）。F5 の版（コミットして HEAD にした物）から走らせると、`.lefthook/pre-commit/tests/` の 5 ファイル（fixtures 2 つ・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`）が上書きされ、`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh` はどちらも `0 test file(s) failed`。同期の終了コードは 0
- F7（同期の経路）: `sync.yml` は main への push で、`sync/targets.txt` の配る先（tascon-backend・tascon-frontend・devcontainer-features）とこのリポジトリ自身に `sync/dev-workflow-shared` ブランチの PR を出す／更新する。`sync/sync.sh` は source の HEAD の木から読む
- F8（dws の CI）: `.github/workflows/ci.yml` の `test` ジョブは `git ls-files -z -- ':(glob)files/all/**/tests/run.sh'` で見つけた `run.sh` を全部走らせる。`files/all/.lefthook/pre-commit/tests/run.sh` を足せば、ワークフローを直さずに拾われる
- F9（tascon-backend に残る古い節）: tascon-backend の `docs/design/plans/active/git-spice-merge-and-ci-gates.md` は `## Validation and Acceptance` に「マージ後に判定」の項目を 2 つ持つ。同期後の `check-plan-completion.sh` は `Verification` を読むので、この計画を completed に移すときその 2 項目を確かめない。これは main の版を配った時点からの状態で、試しを配っても配らなくても変わらない。スタックの計画 `plans-rules-repo-owned-only` は、古い節の項目が確かめから外れることを引き継ぎ（R-1）で扱うと書いている
- F10（他の配る先）: tascon-frontend・devcontainer-features は `.lefthook/pre-commit/tests/` を持たない（試しを配ると新しく足される）。それぞれの main の一時の clone に F5 の版から `sync/sync.sh` を走らせると、どちらも終了 0 で、足された `.lefthook/pre-commit/tests/run.sh` は `0 test file(s) failed`

## 制約

- 直すのは dws の `files/all/`（と manifest・`shared-files.md`）だけ。配る先のファイル・設定は直さない（依頼）
- 土台は main。スタックの上には積まない（mayor）
- 共通ファイルを足すときは、manifest・`shared-files.md` の `paths` を同じ PR で直し、`bash sync/tests/run.sh` を全件通す（`.claude/rules/shared-files-source.md`）
- 配る台本の試しは `files/all/<台本の道>/tests/run.sh`（決定の文書・同じルール）
- コーディング方針の「シンプル最優先」「外科的変更」: 要る最小限だけを変える

## やらないこと（Non-goals）

- (1) 同期の PR の本文の Related Documents（dws-ur7tt）
- 計画の節の名前を変える（`Verification` → `Post-merge Checks` はスタックの #21 の仕事）
- plan-completion の SKILL.md・`judge-completion.sh` などを配る（スタックの #41 の仕事。#861 の CI はこれで落ちていない。F1）
- tascon-backend に残る `Validation and Acceptance` の計画・SKILL.md の扱い（F9。配る先の側の事で、スタックの引き継ぎで扱う）
- `check-links.sh` の試しの中身を変える（同じ `tests/` のディレクトリに入るので一緒に配るが、中身は `038529f` のまま）
- 開いているスタックを直す・積み直す（範囲の外。S4 の影響を mayor に知らせる）

## 方式の比較

### 方式 A（推す）: 試しも配る。スタックの `038529f` の中身を main の上に置く

`files/all/.lefthook/pre-commit/tests/`（`run.sh`・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/` の 3 つ）を足し、manifest の `copy` と `shared-files.md` の `paths` に足す。中身は `038529f` と同じ（節は main の台本と同じ `Verification`）。同期で配る先の試しが配る台本と同じ版に上書きされる。

- 長所:
  - 原因（配る台本とその試しが別の版になる事）を取り除く。決定の文書と `shared-files-source.md` の「配る台本の試しは `files/all/<台本の道>/tests/run.sh`」に合う。以後、台本を直すときは dws の CI（F8）が試しも走らせる
  - 中身はすでにスタックで作られ、main に衝突なく当たり、dws と tascon-backend の両方で試しが通ることを確かめた（F5・F6）
  - スタックと同じ中身なので、スタックを main の上に積み直すと `038529f` の追加は同じ中身になる（下の S4）
- 短所:
  - スタックの #21（節を `Post-merge Checks` にする）を main の上に積み直すと、#21 の先端で main から来た試し（`Verification`）が落ちる。`1f0da33` の直しを #21 に下ろす必要が出る（S4）
  - tascon-frontend・devcontainer-features にも試しのファイルが足される（配る台本はすでに配っているので、その試しが足されるだけ）

### 方式 B: main の配る台本・`markdown.jq`・ルールの節の名前を `Validation and Acceptance` に戻す

- 長所: tascon-backend の今の試し・計画・SKILL.md と揃い、F9 の古い節の項目も確かめられる
- 短所: dws の決めた節の名前（#7 から `Verification`）を戻す。dws 自身・他の配る先の計画の名前とずれる。スタックの #21 と同じ行を変えるので衝突する。試しを配っていない状態は残り、次に台本を直すと同じ事が起きる。比較テストの要るルールの変更になる

### 方式 C: 配る台本・`markdown.jq` が `Verification` と `Validation and Acceptance` の両方を読む

- 長所: tascon-backend の今の試しがそのまま通り、F9 の古い節の項目も確かめられる
- 短所: スタックの #21 が `Post-merge Checks` に変えるので、じきに要らなくなる互換のコードを足す（「シンプル最優先」の投機的な実装）。#21 と同じ行を変えるので衝突する。試しを配っていない状態は残る

### 方式 D: 何もせず、スタックのマージを待つ

- 長所: 新しい変更が無く、スタックとの衝突も無い
- 短所: #20〜#41 がマージされるまで #861 の CI は落ちたまま。依頼（dws で直して #861 を更新する）を満たさない

方式 A を推す。原因を決まりどおりに取り除く最小の変更で、中身と結果を確かめてある。B・C は原因（試しを配らない事）を残し、スタックと同じ行で衝突する。D は依頼を満たさない。

## 設計（方式 A）

### S1. 変えるファイル（1 つの PR、土台は main）

- 足す: `files/all/.lefthook/pre-commit/tests/` の 7 ファイル（`run.sh`・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/decision.txt`・`fixtures/plan-active.txt`・`fixtures/plan-completed.txt`）。中身はスタックのコミット `038529f` の版と同じ。その中身は tascon-backend の main の試しから、節を `Verification` にし、プロジェクトの言葉を除いた物
- 直す: `files/all/.claude/shared-files.json` の `copy` の最後に `".lefthook/pre-commit/tests"`、`files/all/.claude/rules/shared/shared-files.md` の `paths` の最後に `".lefthook/pre-commit/tests/**"`（`copy` と同じ順）
- 変えない: 配る台本 `check-plan-completion.sh`・`markdown.jq`・ルール `plans-maintenance.md`・CI のワークフロー
- このリポジトリ自身の根の写し（`.lefthook/pre-commit/tests/`）は、マージ後の自身への同期の PR が足す（F7）。この PR では写さない

### S2. 試しを先に落とす順（TDD）

1. main の上で、tascon-backend の main の一時の clone に `sync/sync.sh` を走らせ、`.lefthook/pre-commit/tests/run.sh` が F1 の 8 件で落ちることを確かめる（再現。F6）
2. `files/all/.lefthook/pre-commit/tests/` を足し、dws で `bash files/all/.lefthook/pre-commit/tests/run.sh` が通ることを確かめる
3. manifest・`paths` を直してコミットし、`bash sync/tests/run.sh` が全件通ることを確かめる（テストは HEAD を読む）
4. その HEAD から tascon-backend の一時の clone に `sync/sync.sh` を走らせ、`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh` が `0 test file(s) failed` になることを確かめる
5. tascon-frontend・devcontainer-features の一時の clone でも同期が終了 0 で、足された `.lefthook/pre-commit/tests/run.sh` が通ることを確かめる
6. ShellCheck v0.11.0（CI と同じ版）を追跡している `*.sh` に、markdownlint を変えた Markdown に走らせ、指摘 0 件を確かめる

### S3. #861 の更新

- マージ後に `sync.yml` が動き、#861（`sync/dev-workflow-shared`）に試しの上書きが足される（F7）。#861 の CI `checks` が通ることはマージ後でないと確かめられない
- #861 の Related Documents の確かめ（(1)）は dws-ur7tt の仕事で、この PR では直らない

### S4. 開いているスタックへの影響

- この PR が main に入った後、スタックを main の上に積み直すと:
  - #39 の `038529f` の追加は、main に入った物と同じ中身なので、中身の無いコミットになるか、衝突なく落ちる
  - #21 は `check-plan-completion.sh` と `markdown.jq` を `Post-merge Checks` にするが、main から来た試しの fixtures は `Verification` の「マージ後に判定」のまま。#21〜#38 の先端で dws の CI の `test` が落ちる。`1f0da33`（fixtures と期待の文を `Post-merge Checks` に合わせる）を #21 に下ろすと直る
- スタックを直すのはこの依頼の範囲の外。この影響を mayor に知らせる（City の規則 2）

### 失敗の扱い

- S2 の 4・5 で試しが落ちる、または同期が止まる時は、推測で中身を変えず、落ちた試しと出力を記録して mayor に知らせる
- `038529f` が実装の時の main に当たらない（main が動いた）時は、main の版の台本に合わせて同じ直し（節を `Verification`、プロジェクトの言葉を除く）を当て直し、S2 で確かめる

## 受け入れの条件

- AC-1: main の上の 1 つの PR が、`files/all/.lefthook/pre-commit/tests/` の 7 ファイルを足し、manifest の `copy` と `shared-files.md` の `paths` に同じ順で足す。他の配る物は変えない
- AC-2: dws で `bash files/all/.lefthook/pre-commit/tests/run.sh` と `bash sync/tests/run.sh` が通り、CI の `checks` が通る
- AC-3: その版から tascon-backend の main の一時の clone へ同期すると、`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh` がどちらも `0 test file(s) failed`。同じ手順を直す前の main から行うと F1 の 8 件が FAIL（再現が先にある）
- AC-4: tascon-frontend・devcontainer-features への同期が終了 0 で、足された試しが通る
- AC-5（マージ後に判定）: マージ後の同期で更新された #861 の CI `checks` が通る

## 仮定（autonomous のため人に問わず、ここに記録）

- A1: 依頼の「配る物（配るスクリプト・試し）が配り先の CI を通るように」は、配る先が自分で持つ試しを、配る版で上書きしてよいことを含む。決定の文書が「確かめの正本は `files/all/` の版だけ」「移した後は `files/all/` だけを直す」と決めているため
- A2: `shared-files.md` の `paths` の 1 行の追加は、ルールの振る舞いの変更ではなく manifest と揃える機械的な変更とみなし、比較テストをしない。スタックの計画の Task 2 も「比較テスト なし（台本の試しだけ）」としている
- A3: PR の type は `test`（配る台本の試しを足すだけ）。スタックの #39 と同じ

## 自律の承認の根拠

依頼・mayor の notes・決定の文書・`shared-files-source.md` から、方式 A の中身と手順が決まる。中身はすでにスタックで作られ、main で衝突なく当たり、再現と直りを一時の clone で確かめた（F5・F6）。人の答えが要る問いは無い。

## 未解決の問い

- （解決）Q1: tascon-frontend・devcontainer-features への同期と試しの結果は F10 のとおり通った。実装の lane でも S2 の 5 として確かめ直す
- Q2: スタック（#21）への影響（S4）をどう扱うかは mayor・スタックの持ち主が決める。この PR の成否には関わらない

## 履歴

- iteration 1（2027-01-02）: 初版
