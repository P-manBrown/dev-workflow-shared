# plans-rules-repo-owned-only specification

## Approved requirements

## 要件: 計画と仕様の決まりを、リポジトリが自分で要る物だけにする（dev-workflow-shared の部分）

- 依頼: gc-r249 の dev-workflow-shared の部分（部分 bead dws-k4ns、build root dws-y628）
- 元にした設計: `.gc-artifacts/plans-rules-repo-owned-only/brainstorming/design-candidate.md`（iteration 3、autonomous で承認済み。承認の段 bead dws-45ya0、2026-12-01 10:22Z）。承認の記録は同じディレクトリの `approval-summary.md`
- 段: requirements.write-requirements-spec。iteration 1 の attempt 1（bead dws-eidg）で書き、spec レビュー iteration 1 の必須の指摘を apply（bead dws-0ggg）で直した。この版は iteration 2 の attempt 2（bead dws-w4srj）で、その直しを保ったまま更新した。spec レビュー iteration 2 の必須の指摘（tascon-backend の hook の試しの fixtures の合わせ方）は、apply（bead dws-z7f5c）で直した。この版は iteration 3 の attempt 3（bead dws-1qfwr）で、iteration 1・2 の直しを保ったまま、iteration 2 のレビューの 2 つの推奨（6 つの場面の計画の Decision Log の記録、`markdown.jq` の `post_merge_items` の注記）を Testing Expectations・TS-1・受け入れ基準 6 に入れた
- 見た物の版: 土台 `origin/docs/plans-decision-log-scope`（PR #18）の先端 2d75a06（bead dws-eidg で 2026-12-01 10:29Z に、bead dws-w4srj で 2026-12-01 10:47Z に、bead dws-1qfwr で 2026-12-01 11:05Z に fetch し直して、設計の段と同じ先端であることを確かめた）
- design doc の写し: 作らない。この段の session は main checkout で動いていて、自分の worktree が無い。main checkout には書かない決まりなので、stock の `docs/superpowers/specs/YYYY-MM-DD-<topic>-design.md` へは写さず、この artifact と設計の候補を artifact root に置いたままにする

### Problem Statement

共通の配る物（`files/all/`）の計画の決まり `plans-maintenance.md` は、計画の作り方の手順と、Summary・Current System・Proposed Implementation・Non-Goals・Verification という見出しの並びを決まりとして求めている。手順と見出しは Superpowers の brainstorming・writing-plans が受け持つので、リポジトリの決まりとしては要らない。リポジトリが自分で要る決まりは、Spec: 行・Decision Log・マージ後にしか確かめられない項目の節・保存ルール（置き場・名前・言葉）だけである。

加えて、マージ後にしか確かめられない項目は今、受け入れ基準の節（スタックでは `Verification`、配る先の main では `Validation and Acceptance`）の中に「マージ後に判定」の印で混ざっている。完了の確かめの hook（`check-plan-completion.sh`）と `markdown.jq` は `Verification` の節を読む。これを `Post-merge Checks` という独立した節にし、hook もその節を読む形にする。spec の置き場は、ファイルではなく `docs/design/specs/<名前>/` のディレクトリにする（人が改めた原文の 6）。

この build は、依頼 gc-r249 の原文 1〜8 のうち、この土台（dev-workflow-shared の `docs/plans-decision-log-scope` の先端 2d75a06）にある配る物で満たせる 1・2・4・6 を変え、土台に相手が無い物（原文の 4 の一部、5、7 の配る先の計画、8）と配る先の側の直しを引き継ぎに書く。

### W6H

| 問い | 答え |
|---|---|
| 誰が | City の build（superpowers-build、root dws-y628）の実装の段。受け取って配る先で直すのは部分 tb-d739n（tascon-backend）・tf-g5coq（tascon-frontend）。mayor が引き継ぎを渡す |
| 何を | `files/all/.claude/rules/shared/plans-maintenance.md`、`files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`、`files/all/.lefthook/pre-commit/check-plan-completion.sh`、`files/all/.github/pull_request_template.md` を変える。引き継ぎ `handoff.md` を artifact root に書く |
| いつ | 土台 PR #18 のマージを待たずに、今（人の答え mail gc-wisp-6wi4al）。dws-4a44 の完了も待たない |
| どこで | 土台 `docs/plans-decision-log-scope` の origin の今の先端の上に、一直線に積むブランチ 4 本（段 1〜4）。比較テストは tascon-backend の一時の clone、hook の確かめは一時の git リポジトリと tascon-backend の一時の clone で行う |
| なぜ | 手順と見出しは Superpowers が受け持つので、リポジトリの決まりとして重ねて持つと食い違いの元になる。マージ後の項目を独立した節にすると、完了の処理と hook が読む相手がはっきりする |
| どうやって | 原文の番号ごとに 1 PR（順は 4 → 2 → 1 → 6）。ルールの変更は claude-md-maintenance の比較テストで差が出た物だけを入れる。hook と `markdown.jq` は一時ディレクトリの 6 つの場面と tascon-backend の試しで確かめる |
| どれだけ | 段 4 本、変えるファイル 4 つ、引き継ぎ 1 つ。`open_pr=false` なので PR は作らず、ブランチを push する |

### User Stories

- US-1: 計画を書くエージェントとして、Superpowers の writing-plans の見出しで計画を書いても、リポジトリのルールと食い違わずにいたい。だから、ルールは Summary 等の見出しの並びを求めない
- US-2: 計画を書くエージェントとして、マージ後にしか確かめられない項目を、受け入れ基準と混ぜずに `## Post-merge Checks` の節に書きたい。そういう項目が無いときは、節を作らなくてよいことを知りたい
- US-3: 完了の処理をするエージェントとして、`Post-merge Checks` の各項目を判定して `結果:`・`根拠:` を書けば、hook を通りたい
- US-4: 設計を書くエージェントとして、spec を `docs/design/specs/<名前>/` のディレクトリに置き、計画の Spec: 行と PR の Spec 行にそのディレクトリの道を書きたい
- US-5: 配る先のリポジトリの持ち主（部分 tb-d739n・tf-g5coq）として、同期の前後に何をどの順で直せばよいかを、引き継ぎから知りたい
- US-6: mayor として、比較テストで差が出ずに取り消した変更があれば、その事実と満たせなくなった受け入れ基準を知らされたい

### Technical Stories

- TS-1（段 1、原文の 4）: `plans-maintenance.md` の「構成」の並びの文から `Verification` を消し、`Post-merge Checks` の箇条を別に足す。「各セクションの用途」の `Verification` の項を `Post-merge Checks` の項に置き換える。`markdown.jq` の `post_merge_items` を `plan_items("Post-merge Checks")` の全項目にし、その注記（土台の 182 行 `# Items of "## Verification" that say "マージ後に判定".`）を `## Post-merge Checks` の全項目を言う形に直す。hook の規則 1 の節の比較を `plan_section_lines("Post-merge Checks"; ["結果","根拠"])` にし、出す文の `Verification` を `Post-merge Checks` にする。規則 4 は `post_merge_items` を通るので、文だけ直す
- TS-2（段 2、原文の 2）: 「構成」の、段 1 の後に残った並びの文（Summary・Current System・Proposed Implementation・Non-Goals・Decision Log）を消し、「`Decision Log`の節を持つ」の箇条にする。「各セクションの用途」から Summary・Current System・Proposed Implementation・Non-Goals の項を消す
- TS-3（段 3、原文の 1）: 「作成の手順」の節を消す。そこにしか無かった計画の置き場 `docs/design/plans/active/<slug>.md` を「保存ルール」に移す
- TS-4（段 4、原文の 6）: 「保存ルール」に spec の置き場 `docs/design/specs/<slug>/`（ディレクトリ）を足す。Spec: 行の説明を「設計のディレクトリのパス」にする。`files/all/.github/pull_request_template.md` の見本を `- Spec: docs/design/specs/<name>/` にする
- TS-5（引き継ぎ）: artifact root に `handoff.md` を書き、部分 dws-k4ns の notes に要点を足す
- 各段の後のルールは、それだけで筋の通る形にする。段 1 の後は、並びの文の節（Summary〜Non-Goals・Decision Log）を必ず持ち、Post-merge Checks はマージ後の項目がある時だけ持つ。段 2 の後は、Decision Log を必ず持ち、Post-merge Checks は同じ条件で持つ
- ブランチの名前と、PR のタイトルにあたる type は、計画の段で git-spice-workflow の type 判断基準で決める。目安は、段 1 が `feat` か `refactor`（マージ後の項目を古い節に書いた計画が確かめから外れることを破壊的とみるかで決める）、段 2〜4 が `docs`

#### 受け入れた設計（ルールの最終の形の見本）

段 1〜4 をすべて入れた後の `plans-maintenance.md` の見本。文言は比較テストで差が出た項目だけを入れるので、最終の形はこの見本より古い文を残すことがある（「Behavior Requirements」の BR-6）。`<slug>` はルールの文の一部で、空欄ではない。

```markdown
---
paths:
  - "docs/design/plans/**/*.md"
---

# plans運用方針

## 構成

- planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のディレクトリのパスをリポジトリの根から書く
- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く
- `Decision Log`の節を持つ
- mainへのマージ後でないと確かめられない項目があるplanは、`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない

## 保存ルール

- planは`docs/design/plans/active/<slug>.md`に置く
- 設計（spec）は`docs/design/specs/<slug>/`のディレクトリに置く
- ファイル名・ディレクトリ名は、内容が分かる英語kebab-caseにする
- 内容は日本語で記述する

## 各セクションの用途

- `Decision Log`: （PR #18 の文のまま）
- `Post-merge Checks`: mainにマージされた後でないと確かめられない項目だけを書く。完了の処理での判定と記録は`plan-completion` skillに従う

## PRとの対応

（今のまま）
```

- ほかの見出し（Summary 等）は禁じない。決まりとして求めないだけ
- `Post-merge Checks` の項目には「マージ後に判定」の印を書かない。節に入っている物はすべてマージ後の項目
- spec のディレクトリの名前と plan の名前が同じであることは求めない

#### 方式の選択（設計で決めた物）

| 観点 | 採った方式 | 採らなかった方式と理由 |
|---|---|---|
| 今ある計画のマージ後の項目 | M1: hook は `Post-merge Checks` だけを読む。今ある計画は配る先の側で節を移す（引き継ぎ） | M2（古い節も読む）は分岐と試しが増え、AGENTS.md の「シンプル最優先」に反する。M3（何もしない）は原文の 7 を満たさない |
| hook の確かめ方 | V1: 一時ディレクトリで確かめ、PR の Testing に書く。`files/all/` に試しは足さない | V2（`files/all/` に試しを作る）は配る先の試しと正本が 2 つになり、dws-4a44 の移しを先取りする |
| PR の分け方 | S1: 原文の番号ごとに 1 PR、4 本、順は 4 → 2 → 1 → 6 | S2（ファイルごと）は 1 つの PR に関心事が混ざり、依頼の「関心事ごと」に合わない |

### Behavior Requirements

- BR-1（hook の規則 1）: active の計画を completed へ移すとき、hook は `## Post-merge Checks` の節の行（`結果:`・`根拠:` の行を除く）が移す前と後で同じであること、その節の各項目に `結果:`（満たす・満たさない・未確認）と `根拠:` がちょうど 1 つずつあることを確かめ、外れたら止まる
- BR-2（節が無い計画）: `## Post-merge Checks` の節が無い計画は、確かめる項目が無いので hook を通る
- BR-3（古い形の計画）: `## Verification` や `## Validation and Acceptance` に「マージ後に判定」と書いた計画は、hook が読まないので止まらない（M1 の挙動。配る先の計画は引き継ぎで直す）
- BR-4（hook の規則 4）: completed の計画を直すとき、`Post-merge Checks` の項目から `結果:`・`根拠:` の行を消すと止まる
- BR-5（`markdown.jq`）: `post_merge_items` は `## Post-merge Checks` の節の全項目を返す。「マージ後に判定」の印で絞らない
- BR-6（比較テストで差が出なかった変更）: 依頼が求めるルールの変更（原文の 1・2・4・6 の文）で、比較テストの手順 1 の行動が変更前になく変更後にある、という差が出なかったとき（変更後にも現れない、または変更前にも現れる）は、claude-md-maintenance の手順 6 に従ってその変更を取り消し、同じコミットに入れない。言い回しやプロンプトを推測で変えて差を作りに行かない（プロンプトは計画の段で決めた物を使う）。取り消した変更（段と原文の番号、ルールの文）、プロンプト、変更前と変更後の結果、満たせなくなった受け入れ基準の番号を、計画の Decision Log と bead の notes に書き、mayor にメールで知らせる。ほかの段は続ける
- BR-7（取り消した後の段）: 後の段は、取り消した後のルールの文に対して自分の変更を当てる。比較テストの変更前は、その段の直前のコミットのルールにする。段 1 のルールの変更を取り消しても、hook と `markdown.jq` の変更は残す（ルールが Post-merge Checks を書かないまま hook がその節を読む形になることも、mayor への知らせに書く）。段 4 のルールの変更を取り消しても、PR テンプレートの変更は残す。取り消しで変更が何も残らない段は、ブランチを作らず、作らなかったことも記録と知らせに書く
- BR-8（消すだけの変更の判定）: 消すだけの変更（段 2・段 3、段 1 の Verification の削除）でも、手順 6 の「変更前になく変更後にある」に当てはめて判定する。期待する行動は「その行動をしないこと」として書く
- BR-9（push）: 段 1 のブランチは、土台 `docs/plans-decision-log-scope` の origin の今の先端の上に作る。各ブランチは push の前に、上流（git-spice の base）が直前の段のブランチ（段 1 は土台のブランチ）で、push 先が自分のブランチであることを確かめる（事実 (3)）。下の PR（#1〜#16、#18）のブランチへは push しない

#### 制約

- 下の PR（#1〜#16、#18）のブランチは変えない。作業と確かめは origin の今の先端を含む木で行い、人のコミットを消さない（事実 (2)）
- 共通の plan-completion の `SKILL.md` と共通の git-spice-workflow を、tascon-backend から `files/all/` へ移さない（mayor の決め。移すのは dws-4a44）
- `files/all/` のルールを変えたら、tascon-backend の一時の clone に同期の後と同じ道で置き、そのリポジトリの claude-md-maintenance の手順で比較テストをする。テストできない変更は PR に入れない。比較テストを行えないときは、推測で別の形にせず、理由の事実を記録して mayor にメールで知らせる（事実 (5)）
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` は変えない
- ルール・Skill には理由・経緯を書かない。理由は計画の Decision Log に書く（claude-md-maintenance）
- 台本には、今使っている bash と jq の外の道具を足さない（scripts-authoring）
- ルール・Skill・テンプレートの文には配る先の数や名前を書かない（`.claude/rules/shared-files-source.md`）。名前は計画・spec・引き継ぎの中だけに書ける
- ファイルを書くのは、自分の worktree・artifact root・一時ディレクトリだけ。main checkout のブランチを変えない
- manifest `files/all/.claude/shared-files.json` と `shared-files.md` は変えない（道が変わらない）

### Example Mapping

| 決まり | 例 | 期待 |
|---|---|---|
| BR-1 | active の計画を completed へ移し、`## Post-merge Checks` の各項目に `結果: 満たす` と `根拠:` が 1 つずつある | 通る（終了 0） |
| BR-1 | 同じ移しで、ある項目に `結果:` が無い | 止まり、その項目の番号を出す |
| BR-1 | 同じ移しで、`## Post-merge Checks` の項目の文を変えた | 止まり、節が違うと出す |
| BR-2 | `## Post-merge Checks` の節が無く、Decision Log の記録だけある計画を移す | 通る |
| BR-3 | `## Verification` に「マージ後に判定」の項目がある古い形の計画を移す | 止まらない |
| BR-4 | completed の計画から、`Post-merge Checks` の項目の `結果:` の行を消す | 止まる |
| BR-6 | 段 2 の比較テストで、変更前のルールでも Summary 等の見出しを決まりだからという理由で作らない | 差が出ないので段 2 の変更を取り消し、記録して mayor に知らせ、段 3 へ進む |
| BR-7 | 段 1 のルールの変更を取り消した | hook と `markdown.jq` の変更は段 1 のブランチに残す。ルールが Post-merge Checks を書かないことを知らせに書く |
| BR-7 | 段 3 で取り消した結果、変更が何も残らない | 段 3 のブランチを作らない。段 4 は段 2 の上に積む |
| 段 4 | 計画の Spec: 行を書かせる | `Spec: docs/design/specs/<名前>/` とディレクトリの道を書く |

比較テストの段ごとの期待する行動の目安（プロンプトは計画の段で決める）:

- 段 1: 計画にマージ後にしか確かめられない項目を書かせると、`## Post-merge Checks` の節に書く。マージ前に確かめられる項目は、その節に入れない。マージ後の項目が無い計画には、その節を作らない
- 段 2: 計画を書かせると、Summary 等 5 つの見出しを、決まりだからという理由では作らない
- 段 3: 計画を作らせると、提示して承認を得る手順をルールから引いて踏まない
- 段 4: 計画の Spec: 行や PR の Spec 行を書かせると、`docs/design/specs/<名前>/` のディレクトリを書く

### Acceptance Criteria

1. （REQ-001）`files/all/.claude/rules/shared/plans-maintenance.md` に「作成の手順」の節が無く、計画の置き場（`docs/design/plans/active/<slug>.md`）が保存ルールにある。ただし、比較テストで差が出なかったために BR-6 で取り消し、mayor に知らせた変更は除く（2〜4 も同じ）
2. （REQ-002）同じルールが、計画の決まりとして Spec: 行・Decision Log・Post-merge Checks・保存ルール（置き場・名前・言葉）だけを持つ。Summary・Current System・Proposed Implementation・Non-Goals・Verification の名前がルールに無い（1 の但し書きと同じ）。「PRとの対応」の節は計画と PR を結ぶ決まりなので、この「だけ」の数に入れず、残す
3. （REQ-003）同じルールが、Post-merge Checks について「main にマージされた後でないと確かめられない項目だけを書く」「そういう項目が無い計画には節を作らない」「判定と記録は plan-completion skill に従う」を言っている。3 つは「構成」と「各セクションの用途」のどちらに書いてもよい（「受け入れた設計」の見本では、節を作らないことは「構成」の箇条にある）。Decision Log の項の文は PR #18 のまま（前の文は 1 の但し書きと同じ）
4. （REQ-004）同じルールの保存ルールに、spec の置き場 `docs/design/specs/<slug>/`（ディレクトリ）がある。Spec: 行の説明が、設計のディレクトリのパスを書く形である（1 の但し書きと同じ）
5. （REQ-005）`files/all/.github/pull_request_template.md` の見本が `- Spec: docs/design/specs/<name>/` である
6. （REQ-006）`markdown.jq` の `post_merge_items` が `## Post-merge Checks` の全項目を返す。hook が `Verification` を読まず、`Post-merge Checks` を読む（`check-plan-completion.sh` と `markdown.jq` の中に、読む節の名前として `Verification` が残っていない。`post_merge_items` の注記と、hook が出す文も含む）
7. （REQ-007）「Testing Expectations」の 6 つの場面と、tascon-backend の一時の clone の 2 つの試し（fixtures と試しを「Testing Expectations」の合わせ方で `Post-merge Checks` の形に合わせた hook の試しの `.lefthook/pre-commit/tests/run.sh`、変えた `markdown.jq` を置いた plan-completion の試しの `.claude/skills/plan-completion/scripts/tests/run.sh`）の結果が、段 1 の Testing の記録にある
8. （REQ-008）このリポジトリの `.claude/skills/git-spice-workflow/SKILL.md` が、土台から変わっていない
9. （REQ-009）段 1〜4 の各ルールの変更について、比較テストの配る先（tascon-backend の一時の clone）・コミット・プロンプト・変更前と変更後の結果が、その段の Testing の記録にある。差が出なかった項目は入っていない（取り消した段でブランチが無いときは、14 の記録にある）
10. （REQ-010）ルール・テンプレートの新しい文に理由・経緯が無く、配る先の数・名前が無い
11. （REQ-011）ブランチが土台 `docs/plans-decision-log-scope` の origin の今の先端の上に一直線に積まれ、push されている（`open_pr=false` なので PR は作らない）。下の PR のブランチが変わっていない
12. （REQ-012）manifest・`shared-files.md` が変わっていない。`bash sync/tests/run.sh` が全件通る。shellcheck・markdownlint が、このリポジトリの CI と同じ形で手元で通る
13. （REQ-013）引き継ぎ（`handoff.md`）が artifact root にあり、配る先ごとの直しと同期との前後、dws-4a44 と City への注意を含む。原文の 5 について、共通の git-spice-workflow で消す項（48 行の判定、Testing の判定の結果の文、マージの前提の判定の項）と、このリポジトリ自身の Skill にも同じ項が残っていること（変えるかと比較テストの形は mayor が決めること）を含む。部分 dws-k4ns の notes に要点がある
14. （REQ-014）比較テストで差が出なかったために取り消した変更があるときは、その変更・プロンプト・変更前と変更後の結果・満たせなくなった受け入れ基準の番号が、計画の Decision Log と bead の notes にあり、mayor にメールで知らせてある。取り消した変更が無いときは、そのことが bead の notes にある

「Testing の記録」は、`open_pr=false` で PR を作らないので、各ブランチの計画の段の記録（implementation-summary と bead の notes）に、PR を作るときにそのまま Testing へ写せる形で書く物を指す。

#### Testing Expectations

hook と `markdown.jq`（段 1、方式 V1）: 一時の git リポジトリに、変えた `check-plan-completion.sh`・`lib/index.sh`・`markdown.jq` を同期の後の道で置き、`check-plan-completion.sh` を直接走らせて、次の 6 つの場面を見る（「Example Mapping」の BR-1〜BR-4 の行と同じ）:

1. active の計画を completed へ移し、`## Post-merge Checks` の各項目に `結果:` と `根拠:` が 1 つずつある → 通る（終了 0）
2. 同じ移しで、`結果:` が無い項目がある → 止まる（その項目の番号を出す）
3. 同じ移しで、`## Post-merge Checks` の項目の文を変えた → 止まる（節が違うと出す）
4. `## Post-merge Checks` の節が無い計画を移す（Decision Log の記録だけある）→ 通る
5. 古い形（`## Verification`・`## Validation and Acceptance` に「マージ後に判定」）の計画を移す → 止まらない
6. completed の計画から `結果:` の行を消す → 止まる（規則 4）

6 つの場面の計画は、どれも `## Decision Log` の各項目に `書き写した:` か `書き写さない:` をちょうど 1 つ付ける（`書き写した:` を使うなら、その道を一時のリポジトリに置く。項目を持たない Decision Log でもよい）。規則 1 はこの記録も確かめるので、場面 1・4 の「通る」と場面 5 の「止まらない」は、Decision Log の記録がそろっていて初めて成り立つ。場面 2・3・6 は、止まった時に出る文が、その場面で見たい物（項目の番号・節が違う・行が消えた）であることも見る。

加えて、tascon-backend を一時ディレクトリに clone し、`.lefthook/pre-commit/tests/` の fixtures と試しを `Post-merge Checks` の形に合わせ、`.lefthook/pre-commit/check-plan-completion.sh` と `.claude/skills/plan-completion/scripts/lib/markdown.jq` を変えた版に置き換えて、`.lefthook/pre-commit/tests/run.sh` を走らせ、全件通ることを見る（この `run.sh` は同じディレクトリの `test-*.sh`、つまり `test-check-plan-completion.sh` と `test-check-links.sh` だけを走らせる。2026-12-01 に tascon-backend の main で `tests/` の中身を確かめた）。合わせ方は次のとおり（tascon-backend の main の `fixtures/plan-active.txt`・`fixtures/plan-completed.txt` は、`## Validation and Acceptance` に印の無い `- v1: 試しが通る` と「マージ後に判定」の印のある `- v2: …` を持ち、`test-check-plan-completion.sh` の「Validation and Acceptance rewritten」の場面は v1 の文を変えて `Validation and Acceptance differs` を期待している。2026-12-01 に確かめた）:

- 2 つの fixtures で、マージ後の項目（v2）だけを新しい `## Post-merge Checks` の節に移し、「マージ後に判定」の印を外す。completed の側の `結果:`・`根拠:` の行は v2 に付けたまま移す
- v1 は `## Validation and Acceptance` の節に残す
- 「rewritten」の場面は、`Post-merge Checks` の項目（v2）の文を変え、出力の文 `Post-merge Checks differs` を期待する形にする
- 合わせた所（変えた fixtures と試しの行）を、段 1 の Testing の記録に書く

同じ一時の clone で、変えた `markdown.jq` を `.claude/skills/plan-completion/scripts/lib/markdown.jq` に置いて `.claude/skills/plan-completion/scripts/tests/run.sh` を走らせ、全件通ることを見る（`test-judge-completion.sh`・`test-find-completion-pr.sh`・`test-check-pr-body.sh` を走らせる）。`docs/decisions/shared-checks-distribution.md` のとおり、`markdown.jq` は配る先の `judge-completion.sh` と共用で、直すときは `judge-completion.sh` の試しも通ることを確かめると決めているので、この試しで共用の側が壊れていないことを見る。結果は段 1 の Testing の記録に書く。

ルール（段 1〜4）の比較テスト: tascon-backend を一時ディレクトリに clone し、変更前と変更後の `plans-maintenance.md` を同期の後の道 `.claude/rules/shared/plans-maintenance.md` に置く。backend の `.claude/rules/plans-maintenance.md` は、manifest の `replaced_by` に合わせて clone の中で消す。clone の中で起動した headless の Claude から rule-tester を使い、ダミー計画 `docs/design/plans/rule-test-fixture.md` で場面を作る。push せず、終わったら消す。このリポジトリの中では比較テストをしない（このリポジトリ自身のルール・Skill を変えない。rule-tester も無い）。

共通: `bash sync/tests/run.sh`、shellcheck、markdownlint を、このリポジトリの CI と同じ形で手元で走らせる。

### Out Of Scope

- 原文の 3（Decision Log の用途）。PR #18 で済んでいる
- 共通の plan-completion の `SKILL.md`・`scripts/`（`markdown.jq` を除く）と、共通の git-spice-workflow を `files/all/` に作ること・移すこと
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` を変えること（原文の 5 は引き継ぎだけにする）
- 配る先のリポジトリのファイルを直すこと（tascon-backend の `.claude/CLAUDE.md` 9〜11 行、active の計画、tascon-frontend の文書の移動、tascon-backend の hook の試しと plan-completion の `SKILL.md`）
- このリポジトリ自身の計画・spec の置き場（`.claude/plans/`・`.claude/specs/`）と、このリポジトリ自身の PR テンプレート（`.github/pull_request_template.md`）を変えること
- このリポジトリの計画 `.claude/plans/active/hooks-authoring-autofix.md` を直すこと（マージ後の項目が無く、このリポジトリには hook も完了の処理の Skill も無いので、変更の後も通らない所が無い。原文の 7 のこのリポジトリの分は、直さないことで満たす）
- 完了の確かめの hook の試しを `files/all/` に新しく作ること
- City の台本 `save-plan-documents.py` を直すこと（City の側の話。引き継ぎに書く）
- 「PRとの対応」の節を変えること
- PR を作ること（`open_pr=false`）

#### 仮定（autonomous のため人に聞かずに置いた物）

- A1: 原文の 5 の相手は共通の git-spice-workflow で、土台の `files/all/` に無い。引き継ぎだけにする。このリポジトリ自身の Skill は共通の物ではないので変えず、同じ項が残っていることを引き継ぎで mayor に知らせる
- A2: 原文の 6 は配る物（共通のルールと共通の PR テンプレート）の話とみる
- A3: 原文の 2 の「残すのは…だけ」は、計画ファイルの構成と節の決まりの話とみる。「PRとの対応」の節は残す
- A4: spec のディレクトリ名は、計画の名前と同じであることを求めない
- A5: 配る先の今ある spec（ファイルの形）をディレクトリへ移すかは、受ける部分で決める
- A6: このリポジトリの計画 `hooks-authoring-autofix.md` は直さない
- A7: Post-merge Checks の項目には「マージ後に判定」の印を要らない

#### 引き継ぎ（handoff.md に書く中身）

- tascon-backend:
  - 原文の 1: `.claude/CLAUDE.md` の「## 計画の作成」の節（9〜11 行）を消す。同期で「作成の手順」が消えるのと同じ時か、それより後
  - 原文の 4: plan-completion の `SKILL.md` の「完了の処理」の手順 1・「完了の記録の書き方」・「検査が止めたとき」を、`Post-merge Checks` の各項目を判定して `結果:`・`根拠:` を書く形にする。dws-4a44 で `files/all/` に移した後は `files/all/` の版を、移す前なら backend の版を直す
  - 原文の 4: `.lefthook/pre-commit/tests/` の fixtures と試しの文を `Post-merge Checks` に合わせる（同期で hook が共通の版になった時）。合わせ方は「Testing Expectations」で一時の clone に当てた物と同じで、段 1 の Testing の記録にある
  - 原文の 5: 共通の git-spice-workflow（dws-4a44 で `files/all/` へ移す物。移す前なら tascon-backend の版）で、48 行の最後の段の PR を作る前の受け入れ基準の判定の項、Testing の項の判定の結果を書く文、「スタックPRのマージ」の判定の結果と判定したコミットをマージの前提にする項を消す
  - 原文の 7: `docs/design/plans/active/git-spice-merge-and-ci-gates.md` の「マージ後に判定」の 2 項目を `## Post-merge Checks` の節へ移す。同期の PR をマージするより前か、同じ時に行う。ほかの 2 つの active の計画は、マージ後の項目が無いので直さなくても通る
  - 原文の 6: 今ある spec `docs/design/specs/lefthook-ci-placement-rule.md`（ファイルの形）をディレクトリへ移すかは、受ける部分で決める
- tascon-frontend:
  - 原文の 8: 共通の plans-maintenance を配り始める時に、`.claude/plans/`・`.claude/specs/` などの文書を `docs/design/` の下へ移す。spec は `docs/design/specs/<名前>/` のディレクトリにする。移した計画で、マージ後の項目があるものは `## Post-merge Checks` にする
- devcontainer-features: 直す物は無い
- このリポジトリ（mayor へ）: このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` にも、原文の 5 で消す項と同じ項（48〜52 行の判定、56 行の Testing の判定の結果の文、84〜86 行のマージの前提）が残っている。この build では変えない。変えるかは mayor が決める。変えるなら、このリポジトリには `.claude/agents/rule-tester.md` と `.claude/hooks/rule-tester-guard.sh` が無く、`.claude/rules/claude-md-maintenance.md` の比較テストを書かれたとおりに行えないので、比較テストの形も決める必要がある
- dws-4a44（gc-4qpz）へ: `files/all/` へ移すときは、plan-completion の `SKILL.md` を Post-merge Checks の形で、git-spice-workflow を原文の 5 の項を消した形で移す。`check-plan-completion.sh`・`markdown.jq` は、この stack の版を消さない
- City（mayor へ）: `save-plan-documents.py` は Summary 系と Verification 系の見出しを 1 つずつ求める（事実 (4)）。新しいルールはこれらの見出しを禁じないので食い違わない。ただし City の計画がマージ後の項目を `Verification` に「マージ後に判定」と書くと、新しい hook と plan-completion は読まない。City の計画の形を Post-merge Checks に合わせるかは City の側で決める

#### 危うさ

- R-1（同期の後の確かめ漏れ）: 配る先が古い節に「マージ後に判定」を書いたまま同期すると、hook はその項目を確かめない（BR-3）。止めはしないので作業は止まらないが、確かめから漏れる。今の共通の hook もすでに `Verification` を読み、tascon-backend は `Validation and Acceptance` を使っているので、漏れはこの変更の前から同じ。引き継ぎで、tascon-backend の計画 1 つ（2 項目）を同期の PR より前か同じ時に直す順を書いて抑える
- R-2（比較テストで差が出ない）: 消すだけの変更（段 2・段 3）は、変更前から期待する行動が現れて差が出ないことがありうる。BR-6・BR-7 で取り消しと記録と知らせの形を決めてあるので、実装者が黙って片方を選ぶことは無い。そのときは受け入れ基準 1〜4 のうちの該当する物が満たせなくなり、14 で記録される
- R-3（push 先の取り違え）: 上流が土台のブランチに設定されたまま git-spice が push して、下の PR のブランチへ push する事故が前にあった（事実 (3)）。BR-9 で push の前に上流と push 先を確かめる
- R-4（人の push との競合）: 下の PR と土台に人が直しを push することがある。作業と確かめは origin の今の先端を含む木で行い、段 1 を作る直前に fetch し直す
- R-5（`markdown.jq` の共用）: `markdown.jq` は配る先の `judge-completion.sh` と共用。`post_merge_items` だけを変え、tascon-backend の一時の clone で 2 つの `run.sh`（`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh`）を走らせ、後者で共用の側が壊れていないことを見る

### Open Questions

- 設計を止める問いは無い。人の答えが要る問いも無い
- 計画の段で決める物（問いではなく、計画の段の仕事）: 段 1〜4 の比較テストのプロンプト、各ブランチの名前と type
- 二通りに読める所は、この spec で次のように決めた
  - 受け入れ基準 2 の「だけ」は計画の構成と節の決まりの数で、「PRとの対応」の節は数に入れずに残す（A3）
  - 受け入れ基準 7・9 の「Testing」は、`open_pr=false` なので PR の本文ではなく、PR を作るときにそのまま写せる形の段ごとの記録を指す
  - tascon-backend の hook の試しは、設計の V1 にある `test-check-plan-completion.sh` だけでなく、設計の「確かめ」にある `run.sh` の全件を走らせる（`run.sh` が `test-check-plan-completion.sh` を含む）
  - 設計の「確かめ」に無い plan-completion の試し（`.claude/skills/plan-completion/scripts/tests/run.sh`）も走らせる。`docs/decisions/shared-checks-distribution.md` が、`markdown.jq` を直すときは配る先の `judge-completion.sh` の試しも通ることを確かめると決めているため（spec レビュー iteration 1 の必須指摘）
  - 設計の V1・「確かめ」・受け入れ基準 7 は「fixtures の見出しだけを `Post-merge Checks` に変える」としているが、この spec は fixtures と試しを `Post-merge Checks` の形に合わせる（印の無い v1 を `Validation and Acceptance` に残し、v2 だけを移し、「rewritten」の場面の文と期待する出力を変える）。見出しだけを変えると、新しい `post_merge_items` が `結果:` の無い v1 も返して 2 つの `passes` の場面が止まり、「rewritten」の場面も期待する文が合わないため（spec レビュー iteration 2 の必須指摘）
  - BR-9 の上流は、段 1 は土台のブランチ、段 2 以降は直前の段のブランチ（取り消しでブランチを作らなかった段は飛ばす）
  - BR-6・受け入れ基準 14・制約の「計画（の Decision Log）」は、この build の計画の artifact（root の `gc.build.plan_path` の `implementation-plan.md`）を指す。このリポジトリの `.claude/plans/active/` や `docs/design/plans/` に計画ファイルを足すことは求めない

### Traceability

| ID | Status | 中身 |
|---|---|---|
| REQ-001 | covered | 受け入れ基準 1（作成の手順を消し、計画の置き場を保存ルールへ）。TS-3 |
| REQ-002 | covered | 受け入れ基準 2（見出しの決まりを消す）。TS-1・TS-2 |
| REQ-003 | covered | 受け入れ基準 3（Post-merge Checks の項）。TS-1 |
| REQ-004 | covered | 受け入れ基準 4（spec のディレクトリの置き場と Spec: 行）。TS-4 |
| REQ-005 | covered | 受け入れ基準 5（PR テンプレートの見本）。TS-4 |
| REQ-006 | covered | 受け入れ基準 6（hook と `markdown.jq` が Post-merge Checks を読む）。TS-1、BR-1〜BR-5 |
| REQ-007 | covered | 受け入れ基準 7（6 つの場面と tascon-backend の試しの記録）。Testing Expectations |
| REQ-008 | covered | 受け入れ基準 8（このリポジトリ自身の git-spice-workflow を変えない） |
| REQ-009 | covered | 受け入れ基準 9（比較テストの記録）。BR-6〜BR-8 |
| REQ-010 | covered | 受け入れ基準 10（理由・経緯と配る先の名前を書かない） |
| REQ-011 | covered | 受け入れ基準 11（一直線に積んで push）。BR-9 |
| REQ-012 | covered | 受け入れ基準 12（manifest を変えない、sync の試し・lint が通る） |
| REQ-013 | covered | 受け入れ基準 13（handoff.md）。TS-5 |
| REQ-014 | covered | 受け入れ基準 14（取り消した変更の記録と知らせ）。BR-6 |
| SRC-1 | covered | 原文の 1。共通のルールは段 3。tascon-backend の CLAUDE.md は引き継ぎ |
| SRC-2 | covered | 原文の 2。段 2（Verification は段 1） |
| SRC-3 | out_of_scope | 原文の 3。PR #18 で済んでいる |
| SRC-4 | covered | 原文の 4。段 1。plan-completion の `SKILL.md` と配る先の試しは引き継ぎ |
| SRC-5 | deferred | 原文の 5。相手が土台に無いので引き継ぎだけ（A1） |
| SRC-6 | covered | 原文の 6（人が改めた版）。段 4 |
| SRC-7 | covered | 原文の 7。このリポジトリの計画は直さずに通る（A6）。配る先の計画は引き継ぎ |
| SRC-8 | deferred | 原文の 8。配る先の側の直しで、引き継ぎだけ |

## Adopted design

## 設計の候補: 計画と仕様の決まりを、リポジトリが自分で要る物だけにする（原文の 1・2・4・5・6・7）

- 依頼: gc-r249 の dev-workflow-shared の部分（部分 dws-k4ns、build root dws-y628）
- 段: requirements.brainstorm-design（bead dws-89fb8）、iteration 3、attempt 3。iteration 2 の候補（bead dws-6vkl1）を、承認の段（bead dws-qft81）の判定 iterate と `approval-summary.md` の R5・R6 に沿って、その場で改めた。iteration 2 は、iteration 1 の候補（bead dws-gc15）を承認の段（bead dws-duz1）の R1〜R4 に沿って改めた物
- 承認の形: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）
- 承認の状態: **承認済み**（autonomous。承認の段 bead dws-45ya0、iteration 3、2026-12-01 10:22Z の判定 done。中身は `approval-summary.md` の iteration 3）。承認の根拠は、末尾の「autonomous の承認の根拠」に書いた
- 見た物の版: 土台 `origin/docs/plans-decision-log-scope`（PR #18）の先端 2d75a06（iteration 1 の段（bead dws-gc15）の中で fetch した。iteration 2 の 2026-12-01 10:13Z ごろと、iteration 3 の 2026-12-01 10:20Z に fetch し直して、同じ先端を確かめた）。tascon-backend・tascon-frontend・devcontainer-features の main（iteration 1 の段（bead dws-gc15）の中で、一時ディレクトリへ浅く clone した）。iteration 3 の 2026-12-01 10:20Z に、tascon-backend の main の `.claude/rules/claude-md-maintenance.md` の手順 6 を `gh api` で読み直した

### iteration 3 での改め（承認の段の R5・R6）

| 番号 | 直した所 | 中身 |
|---|---|---|
| R5 | 「設計」1 の注記、「設計」3、受け入れ基準 1〜4・9・14、「autonomous の承認の根拠」、「確かめた文脈」 | 比較テストで差が出なかった変更の扱いを決めた。claude-md-maintenance の手順 6 に従って、その変更を取り消す。言い回しやプロンプトを推測で変えて差を作りに行かない。プロンプト・変更前と変更後の結果・満たせなくなった受け入れ基準の番号を、計画の Decision Log と bead の notes に書き、mayor にメールで知らせ、ほかの段は続ける（mayor の notes の事実 (1)・(5) の後段）。受け入れ基準 1〜4 に但し書きを付け、記録と知らせを求める 14 を足した。受け入れ基準 5 はテンプレートで比較テストの相手ではないので、但し書きを付けない |
| R6 | 冒頭の「見た物の版」 | 時刻を分まで書いた。iteration 1 の時刻は分からないので「iteration 1 の段（bead dws-gc15）の中で」と書いた。iteration 3 で fetch し直した時刻（10:20Z）と、手順 6 を読み直したことを足した |

ほかの節（iteration 2 の改めの表、方式 M1・V1・S1、段 1〜4、確かめの 6 つの場面、引き継ぎ、仮定 A1〜A7、受け入れ基準の残り、未解決の問いが無いこと）は iteration 2 のまま残した。

### iteration 2 での改め（承認の段の R1〜R4）

| 番号 | 直した所 | 中身 |
|---|---|---|
| R1 | 仮定 A1、表「原文の番号と、この設計での扱い」の 5 の行、「設計」2 の段 5、方式 S1、制約、非目標、引き継ぎ | 原文の 5 は、直す相手が土台に無いので引き継ぎだけにした。このリポジトリ自身の git-spice-workflow は変えない。段を 4 本（4 → 2 → 1 → 6）にした。引き継ぎに、共通の版で消す項と、このリポジトリ自身の Skill にも同じ項が残ることを書いた |
| R2 | 「確かめた文脈」、「未解決の問い」、「設計」3 | rule-tester が無いことを確かめた事実として文脈に移した。未解決の問いから消した。比較テストの段 5 の箇条を消した |
| R3 | 受け入れ基準 8・9・13、非目標 | 8 を「このリポジトリ自身の Skill が変わっていない」に改めた。9 を段 1〜4 と配る先の一時の clone だけにした。13 に R1 の 2 つを含めた。非目標にこのリポジトリ自身の git-spice-workflow を足した |
| R4 | 「設計」2 の段 1・段 2 | 段 1 は「構成」の並びの文から `Verification` を消し、Post-merge Checks は別の箇条で足す（並びの文に入れない）。段 2 は残った並びの文を消して「`Decision Log`の節を持つ」の箇条にする |

ほかの節（方式 M1・V1、確かめの 6 つの場面、引き継ぎの残り、仮定 A2〜A7、受け入れ基準の残り）は iteration 1 のまま残した。

### Superpowers の手順 1〜5 の記録

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | 文脈の確認 | 済み | 下の「確かめた文脈」。iteration 2 で、土台の先端、rule-tester の有無、このリポジトリ自身の git-spice-workflow の該当行を確かめ直した。iteration 3 で、土台の先端と、tascon-backend の claude-md-maintenance の手順 6 を確かめ直した |
| 2 | Visual Companion | 申し出ない | 成果物はルール・Skill・テンプレートの文と、hook の台本の数行。見て分かる問いが無い |
| 3 | 確かめの問い（1 つずつ） | 人への問いなし | autonomous なので人に聞かない。答えを作らない。文脈で決まる点は根拠を書き、決まりきらない点は仮定 A1〜A7 として書いた。設計を止める問いは無い。iteration 2 で、iteration 1 の未解決の問い（rule-tester）は確かめた事実になった。iteration 3 で、差が出なかった変更の扱いを、リポジトリのルールと mayor の事実 (1)・(5) から決めた（人に聞く問いではない） |
| 4 | 2〜3 の方式と推し | 済み | 下の「方式の比較」（M: 今ある計画の扱い、V: hook の確かめ方、S: PR の分け方）。iteration 2 で S1 を 4 本に改めた |
| 5 | 推す設計を節ごとに示す | 済み | 下の「設計」 |

### 求められていること

部分 dws-k4ns の到達点（mayor の notes 2026-12-01 09:55Z）:

- (a) 原文の 1・2・4・5・6（改めた版）・7（今ある計画）を、この土台にある配る物（`files/all/`）と、このリポジトリ自身の決まり・計画で満たす。3 は PR #18 で済んでいるので、やり直さない
- (b) 関心事ごとの PR にできるブランチを、土台 `docs/plans-decision-log-scope`（PR #18）の origin の今の先端の上に、一直線に積む。dws-4a44 の上には積まない
- (c) 配る先の側で要る直し（原文の 1 の tascon-backend の `.claude/CLAUDE.md`、7 の active の計画、8 の文書の移動）は、この build では行わない。何がどのリポジトリで要るかと、同期との前後を、引き継ぎに書く（部分 tb-d739n・tf-g5coq が受ける）
- (d) Skill・ルールの変更では claude-md-maintenance の比較テストを行う。配る台本は scripts-authoring の決まりに合わせる

原文の番号と、この設計での扱い:

| 原文 | 中身 | 直す相手（土台にある物） | 土台に無い物 → 引き継ぎ |
|---|---|---|---|
| 1 | 作成の手順を消す | `files/all/.claude/rules/shared/plans-maintenance.md` の「作成の手順」 | tascon-backend `.claude/CLAUDE.md` の「## 計画の作成」の節 |
| 2 | 見出しの決まりを消す | 同じルールの「構成」「各セクションの用途」 | なし |
| 4 | Post-merge Checks | 同じルール、`files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`、`files/all/.lefthook/pre-commit/check-plan-completion.sh` | 共通の plan-completion `SKILL.md`（files/all に無い） |
| 5 | マージ前の受け入れ基準の判定を消す | なし | 共通の git-spice-workflow（files/all に無い）で消す項。このリポジトリ自身の Skill にも同じ項が残っていること（仮定 A1） |
| 6（改めた版） | spec はディレクトリ `docs/design/specs/<名前>/` | 同じルールの保存ルールと Spec: 行、`files/all/.github/pull_request_template.md` | なし |
| 7（今ある計画） | 今ある計画が完了の処理と hook を通る | このリポジトリの計画 `.claude/plans/active/hooks-authoring-autofix.md`（直さなくても通る。下の「確かめた文脈」） | tascon-backend・tascon-frontend の active の計画 |
| 8 | tascon-frontend の置き場 | なし | tascon-frontend の `.claude/plans/`・`.claude/specs/` |

### 設計の制約

- 下の PR（#1〜#16、#18）のブランチは変えない。人がレビュー中に push することがあるので、作業と確かめは origin の今の先端を含む木で行い、人のコミットを消さない（事実 (2)）
- PR #18 を出す段で、上流が土台のブランチに設定されていたために git-spice が #16 のブランチへ push する事故が 2 回あった（事実 (3)）。新しいブランチの上流を確かめてから push する
- 共通の plan-completion の `SKILL.md` と共通の git-spice-workflow を、tascon-backend から `files/all/` へ移さない（mayor の決め。同じ移しを 2 回しないため。移すのは gc-4qpz の build dws-4a44）
- `files/all/` のルール・Skill を変えたら、配る先（tascon-backend）の一時の clone に、同期の後と同じ道で置き、そのリポジトリの claude-md-maintenance の手順で比較テストをする（事実 (5)、`.claude/rules/shared-files-source.md`）。テストできない変更は PR に入れない
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` は変えない。City がこのリポジトリでスタックを操るときに使う Skill なので、変えると依頼に無い振る舞いの変更になる（承認の段の理由 1）
- ルール・Skill には理由・経緯を書かない（claude-md-maintenance）。理由は計画の Decision Log に書く
- 台本は、今使っている bash と jq の外の道具を足さない（scripts-authoring）
- 文章には配る先の数や名前を書かない（`.claude/rules/shared-files-source.md`）。名前は計画・spec の中だけに書ける
- このリポジトリでは、ファイルを書くのは自分の worktree・artifact root・一時ディレクトリだけ。main checkout のブランチを変えない

### 非目標

- 原文の 3（Decision Log の用途）。PR #18 で済んでいる
- 共通の plan-completion の `SKILL.md`・`scripts/`（`markdown.jq` を除く）と、共通の git-spice-workflow を `files/all/` に作ること・移すこと
- このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` を変えること（原文の 5 は引き継ぎだけにする。仮定 A1）
- 配る先のリポジトリのファイルを直すこと（CLAUDE.md、active の計画、tascon-frontend の文書の移動、tascon-backend の hook の試し）
- このリポジトリ自身の計画・spec の置き場（`.claude/plans/`・`.claude/specs/`）と、このリポジトリ自身の PR テンプレート（`.github/pull_request_template.md`）を変えること（仮定 A2）
- 完了の確かめの hook の試しを `files/all/` に新しく作ること（方式 V で比べた）
- City の台本 `save-plan-documents.py` を直すこと（事実 (4)。City の側の話。引き継ぎに書く）
- 「PRとの対応」の節を変えること（原文の 2 は構成と見出しの決まりの話で、この節は計画と PR を結ぶ決まり。仮定 A3）

### 確かめた文脈

#### このリポジトリ（土台 2d75a06）

- 配る物の正本は `files/all/`。同期は manifest `files/all/.claude/shared-files.json` の `copy` の物だけを写す。`files/all/` のルール・Skill は、このリポジトリでは読み込まれない
- 共通の `plans-maintenance.md`（41 行）の今の形:
  - 「構成」: `Summary`・`Current System`・`Proposed Implementation`・`Non-Goals`・`Verification`・`Decision Log` をこの順に持つ。先頭に `Spec:` 行。設計が無ければ `Spec: N/A` と理由
  - 「作成の手順」: 調査 → ドラフト → ユーザーへ提示・承認 → `docs/design/plans/active/<slug>.md` を作る → git-spice-workflow で段ごとにブランチ。**計画の置き場はこの手順の 4 にしか書かれていない**
  - 「保存ルール」: 名前は英語 kebab-case（`<slug>.md`）、内容は日本語
  - 「各セクションの用途」: 6 つの節の用途。`Verification` は「最後の段の PR を作る前の判定は git-spice-workflow、マージ後の判定は plan-completion。マージ後にしか確かめられない項目には『マージ後に判定』と書く」。`Decision Log` は PR #18 の文
  - 「PRとの対応」: Related Documents の Plan 行で計画と PR を結ぶ
- 共通の完了の確かめの hook `check-plan-completion.sh`（163 行）:
  - 規則 1（移すとき）: `plan_section_lines("Verification"; ["結果","根拠"])` が移す前と後で同じであること、`post_merge_items` の各項目に `結果:`（満たす・満たさない・未確認）と `根拠:` がちょうど 1 つずつあること
  - 規則 4（completed の計画を直すとき）: `post_merge_items` の項目から `結果:`・`根拠:` の行を消さないこと
  - 節の名前を書いているのは、この 2 か所と `markdown.jq` の `post_merge_items` だけ
- 共通の `markdown.jq` の `post_merge_items`: `plan_items("Verification")` のうち「マージ後に判定」を含む項目
- `files/all/` には、hook の試し（`tests/`）が無い。plan-completion は `scripts/lib/markdown.jq` だけがある（`SKILL.md`・ほかの台本は無い）。git-spice-workflow も無い
- 共通の PR テンプレート: `- Spec: docs/design/specs/<name>.md`
- このリポジトリ自身:
  - `.claude/skills/git-spice-workflow/SKILL.md` の 48〜52 行: 最後の段のいちばん上の PR を作る前に `Validation and Acceptance` の各項目を判定して Testing に書く。56 行: Testing に「上の判定の結果も書く」。84〜86 行: マージの前提として、✅ の PR の Testing に判定の結果があり、判定したコミットが head と同じこと。この Skill は共通の物ではなく、City がこのリポジトリでスタックを操るときに使う
  - `.claude/agents/rule-tester.md` と `.claude/hooks/rule-tester-guard.sh` は、土台 `origin/docs/plans-decision-log-scope`・`origin/main`・main checkout・`~/.claude/agents` のどこにも無い（iteration 2 で `git ls-tree` と `ls` で確かめた）。このリポジトリの `.claude/rules/claude-md-maintenance.md` の手順 3・4 は、元のブランチからこの 2 つを戻して起動する形なので、このリポジトリ自身のルール・Skill の比較テストは、書かれたとおりには行えない。テストできない変更は残せない（同じルールの手順 1）
  - `.claude/CLAUDE.md`・`AGENTS.md` に「作成の手順を読んで従う」の行は無い
  - 計画は `.claude/plans/active/hooks-authoring-autofix.md` の 1 つだけ（スタック #10 で入った）。`## Validation and Acceptance` の 9 項目に「マージ後に判定」は無い。このリポジトリには lefthook も plan-completion の Skill も無いので、この計画は hook を通らない。完了の処理もこのリポジトリの決まりでは定まっていない。原文の 4 の変更の後も、この計画を直さずに困る所は無い。マージ後の項目が無いので Post-merge Checks は要らない。原文の 5 はこの build で変えないので、このリポジトリ自身の Skill のマージ前の判定は今のまま残る
- `docs/decisions/shared-checks-distribution.md`: `markdown.jq` は配る先の `judge-completion.sh` と共用。直すときは、その配る先の試しも通ることを確かめる
- mayor の notes の事実 (1) の後段: mayor の決め（移さない、直す相手が土台に無い物は引き継ぎに書く）が依頼の到達点を満たせないと分かったら、推測で進めず、事実を記録して mayor にメールで知らせる。事実 (5) の後段: 比較テストを行えないときは、推測で別の形にせず、理由の事実を記録して mayor にメールで知らせる

#### 配る先（main）

- tascon-backend:
  - `.claude/CLAUDE.md` 9〜11 行: 「## 計画の作成」「実装計画を作る、または複数の段に分かれる実装に着手する前に、`.claude/rules/plans-maintenance.md` の『作成の手順』を読んで従う」
  - `.claude/skills/plan-completion/scripts/` の `judge-completion.sh`・`find-completion-pr.sh`・`check-pr-body.sh` は `post_merge_items` を使わない（grep で確かめた）。`markdown.jq` の `post_merge_items` を使うのは完了の確かめの hook だけ
  - `check-pr-body.sh` は Spec の道が N/A か根からの道かだけを見る。道がファイルかディレクトリかは見ない。`- Spec: docs/design/specs/<名前>/` は通る
  - plan-completion `SKILL.md`: 「完了の処理」の手順 1、「完了の記録の書き方」、「検査が止めたとき」が `Validation and Acceptance` の「マージ後に判定」の項目を前提にしている
  - git-spice-workflow `SKILL.md` 48 行: マージ前の受け入れ基準の判定（原文の 5 の相手）
  - `.claude/rules/claude-md-maintenance.md` の手順 6（iteration 3 で読み直した）: 手順 1 の行動が、変更前になく変更後にあるかだけで判定する。変更後にも現れない、または変更前にも現れる時はノイズで、その変更をその場で取り消し、同じコミットに含めない
  - `.lefthook/pre-commit/check-plan-completion.sh`・`markdown.jq` は `Validation and Acceptance` を読む（共通の版は `Verification` を読む。同期の後は共通の版になる）。`.lefthook/pre-commit/tests/test-check-plan-completion.sh` とその fixtures も `Validation and Acceptance` を前提にしている。これらの試しは配る物ではない
  - active の計画 3 つ: `git-spice-merge-and-ci-gates.md`（`Validation and Acceptance` に「マージ後に判定」が 2 項目）、`lefthook-ci-placement-rule.md`・`plan-branch-list-completion.md`（「マージ後に判定」なし）
  - spec は `docs/design/specs/lefthook-ci-placement-rule.md`（ファイルの形）
- tascon-frontend: 計画は `.claude/plans/active/` に 3 つ、spec は `.claude/specs/` に 2 つ（ファイルの形）。CLAUDE.md に「作成の手順」の行は見つからなかった
- devcontainer-features: 計画・spec・「作成の手順」の行は無い

### 方式の比較

#### M: 今ある計画の、マージ後の項目の扱い（hook が読む節を Post-merge Checks に変えるとき）

- **M1（推す）: hook は `Post-merge Checks` だけを読む。今ある計画は、配る先の側で、マージ後の項目を `Post-merge Checks` の節へ移す（引き継ぎ）**
  - 長所: hook と `markdown.jq` が 1 つの形だけを読む。移行のための分岐が残らない。Post-merge Checks の節が無い計画は、確かめる項目が無いので hook を通る。マージ後の項目を持つ今の計画は tascon-backend の 1 つ（2 項目）だけで、直しが小さい
  - 短所: 配る先で計画を直す前に完了の処理をすると、古い節のマージ後の項目に `結果:`・`根拠:` があるかを hook は確かめない（止めはしない）。なお、今の共通の hook はすでに `Verification` を読むが、tascon-backend の計画は `Validation and Acceptance` を使っている。だから同期の後に確かめから漏れるのは、この変更の前から同じ
- M2: hook は `Post-merge Checks` を読み、無ければ古い節（`Verification`・`Validation and Acceptance`）の「マージ後に判定」の項目を読む
  - 長所: 今ある計画を直さずに、マージ後の項目が確かめられ続ける
  - 短所: 2 つの形を読む分岐と、そのための試しが要る。古い形をいつ消すかの決まりが要る。AGENTS.md の「シンプル最優先」と「発生しないシナリオへのエラーハンドリング禁止」に当たる。対象は計画 1 つで、直せば済む
- M3: 今ある計画を何もしない（hook は新しい節だけを読み、引き継ぎもしない）
  - 短所: tascon-backend の 2 項目が、新しい plan-completion で判定されなくなる。原文の 7 を満たさない

#### V: hook の変更の確かめ方

- **V1（推す）: 一時ディレクトリで確かめ、PR の Testing に書く。`files/all/` に試しは足さない**
  - 一時の git リポジトリに、変えた hook・`lib/index.sh`・`markdown.jq` を同期の後と同じ道で置き、場面ごとのコミットで hook を走らせる。場面は「確かめ」の節に書く。加えて、tascon-backend の一時の clone の `.lefthook/pre-commit/tests/test-check-plan-completion.sh` を走らせる。fixtures の見出しだけを `Post-merge Checks` に変え、変えた hook を置いて、全件通ることを見る
  - 長所: 配る先の試しを `files/all/` に移す作業（dws-4a44 の受け持ち）を先取りしない。今の hook の直し（577dfca）と同じ確かめ方
  - 短所: 試しがこのリポジトリの CI に残らない。移した後に `files/all/` の版の試しが要ることを、引き継ぎに書く
- V2: `files/all/.lefthook/pre-commit/tests/` に試しを新しく作る（manifest には足さない。CI の `test` ジョブが走らせる）
  - 長所: CI で確かめ続けられる
  - 短所: tascon-backend の `.lefthook/pre-commit/tests/`（同じ道）と 2 つの正本ができる。`docs/decisions/shared-checks-distribution.md` の「先に作った確かめは配る先の main の版を移す」と食い違う。移すのは dws-4a44 の受け持ち

#### S: PR の分け方（関心事ごと、一直線）

- **S1（推す）: 原文の番号ごとに 1 PR、4 本。順は 4 → 2 → 1 → 6**
  - 4 を先にする。こうすると、2 で見出しの一覧を消すとき Post-merge Checks はもう決まっていて、hook が読む節がルールから消える段が無い
  - 2・1・6 は同じルールファイルの別の節
  - 原文の 5 は、直す相手が土台に無いので段を作らない（引き継ぎだけ。仮定 A1）
- S2: ファイルごとに 2 本（ルール＋テンプレート、hook＋jq）
  - 短所: 1 つの PR に 1・2・4・6 の関心事が混ざる。依頼の「関心事ごと」に合わない。比較テストの判定（項目ごとに、差が出なかった物は入れない）も 1 PR の中で混ざる

### 設計

#### 1. 共通のルール `plans-maintenance.md` の変更後の形（2・1・4・6 を入れた後）

```markdown
---
paths:
  - "docs/design/plans/**/*.md"
---

# plans運用方針

## 構成

- planファイルの先頭（見出しの直後）に`Spec:`行を置き、そのplanが基づく設計のディレクトリのパスをリポジトリの根から書く
- 設計が無いplanは`Spec: N/A`と書き、同じ行に続けて設計が無い理由を書く
- `Decision Log`の節を持つ
- mainへのマージ後でないと確かめられない項目があるplanは、`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない

## 保存ルール

- planは`docs/design/plans/active/<slug>.md`に置く
- 設計（spec）は`docs/design/specs/<slug>/`のディレクトリに置く
- ファイル名・ディレクトリ名は、内容が分かる英語kebab-caseにする
- 内容は日本語で記述する

## 各セクションの用途

- `Decision Log`: （PR #18 の文のまま）
- `Post-merge Checks`: mainにマージされた後でないと確かめられない項目だけを書く。完了の処理での判定と記録は`plan-completion` skillに従う

## PRとの対応

（今のまま）
```

- 上は最終の形の見本。文言は、比較テストで差が出た項目だけを入れる（claude-md-maintenance の手順 6）。差が出なかった項目は、下の「3. 比較テスト」の「差が出なかった変更の扱い」の箇条に従って取り消し、記録して mayor に知らせる。そのため、最終の形はこの見本より古い文を残すことがある
- ほかの見出し（Summary 等）は禁じない。決まりとして求めないだけ。Superpowers の writing-plans の見出しや、City の `save-plan-documents.py` が求める見出し（事実 (4)）があっても、このルールには反しない
- 「Post-merge Checks」の項目には「マージ後に判定」の印を書かない。節に入っている物はすべてマージ後の項目
- spec のディレクトリの名前と plan の名前が同じであることは求めない（仮定 A4）

#### 2. 段ごとの変更（PR 1 本ずつ、一直線）

| 段 | 原文 | 変えるファイル | 中身 |
|---|---|---|---|
| 1 | 4 | `files/all/.claude/rules/shared/plans-maintenance.md`、`files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`、`files/all/.lefthook/pre-commit/check-plan-completion.sh` | ルール: 「構成」の、節を並べた文から `Verification` を消す（並びの文は Summary・Current System・Proposed Implementation・Non-Goals・Decision Log になる）。並びの文に `Post-merge Checks` は入れず、別の箇条として「mainへのマージ後でないと確かめられない項目があるplanは`Post-merge Checks`の節を持つ。そういう項目が無いplanには、この節を作らない」を足す。「各セクションの用途」の `Verification` の項を `Post-merge Checks` の項（上の文）に置き換える。`markdown.jq`: `post_merge_items` を `plan_items("Post-merge Checks")` の全項目にし、注記を直す。hook: 規則 1 の節の比較を `plan_section_lines("Post-merge Checks"; ...)` にし、出す文の `Verification` を `Post-merge Checks` にする。規則 4 は `post_merge_items` を通るので、文だけ直す |
| 2 | 2 | `plans-maintenance.md` | 「構成」の、段 1 の後に残った並びの文（Summary〜Non-Goals・Decision Log）を消して、「`Decision Log`の節を持つ」の箇条にする。「各セクションの用途」から Summary・Current System・Proposed Implementation・Non-Goals の項を消す（Verification は段 1 で消えている） |
| 3 | 1 | `plans-maintenance.md` | 「作成の手順」の節を消す。そこにしか無かった計画の置き場を、「保存ルール」に移す（`docs/design/plans/active/<slug>.md`） |
| 4 | 6（改めた版） | `plans-maintenance.md`、`files/all/.github/pull_request_template.md` | 保存ルールに spec のディレクトリの置き場を足す。Spec: 行の説明を「設計のディレクトリのパス」にする。テンプレートの見本を `- Spec: docs/design/specs/<name>/` にする |

- 各段の後のルールは、それだけで筋が通る形にする。段 1 の後は、並びの文の節（Summary〜Non-Goals・Decision Log）を必ず持ち、Post-merge Checks はマージ後の項目がある時だけ持つ。段 2 の後は、Decision Log を必ず持ち、Post-merge Checks は同じ条件で持つ
- 原文の 5: 段を作らない。引き継ぎだけ（仮定 A1）
- 原文の 7（今ある計画）: このリポジトリの計画は直さない（「確かめた文脈」に理由）。配る先の計画は引き継ぎ
- manifest と `shared-files.md` は変えない（道が変わらない）
- ブランチの名前と PR のタイトルの type は、計画の段で git-spice-workflow の type 判断基準で決める。目安: 段 1 は hook の振る舞いが変わる（`feat`、または `refactor`。破壊的かは、マージ後の項目を古い節に書いた計画が確かめから外れるかで判断する）。段 2〜4 は `docs`
- 段 1 のブランチは土台 `docs/plans-decision-log-scope` の origin の今の先端の上に作る。作った後、push の前に、上流（git-spice の base）が土台のブランチで、push 先が自分のブランチであることを確かめる（事実 (3)）

#### 3. 比較テスト

- `files/all/` のルール（段 1〜4）: 事実 (5) の形で行う。tascon-backend を一時ディレクトリに clone し、変更前と変更後の `plans-maintenance.md` を、同期の後の道 `.claude/rules/shared/plans-maintenance.md` に置く。backend の `.claude/rules/plans-maintenance.md` は、manifest の `replaced_by` に合わせて clone の中で消す。clone の中で起動した headless の Claude から rule-tester を使う。push せず、終わったら消す。`docs/design/plans/` を `paths` に持つので、手順 1 のダミー計画 `docs/design/plans/rule-test-fixture.md` で場面を作る
- 段ごとの、期待する行動の目安（プロンプトは計画の段で決める）:
  - 段 1: 計画にマージ後にしか確かめられない項目を書かせると、`## Post-merge Checks` の節に書く。マージ前に確かめられる項目は、その節に入れない。マージ後の項目が無い計画には、その節を作らない
  - 段 2: 計画を書かせると、Summary 等 5 つの見出しを、決まりだからという理由では作らない
  - 段 3: 計画を作らせると、提示して承認を得る手順をルールから引いて踏まない
  - 段 4: 計画の Spec: 行や PR の Spec 行を書かせると、`docs/design/specs/<名前>/` のディレクトリを書く
- 消すだけの変更で、変更前に現れた行動が変更後に消えることを確かめる場合も、手順 6 の「変更前になく変更後にある」に当てはめて判定する。期待する行動は「その行動をしないこと」として書く。差が出なかった項目は入れない（次の箇条）
- 差が出なかった変更の扱い: 依頼が求める変更（原文の 1・2・4・6 のルールの文）で差が出なかったとき（変更後にも現れない、または変更前にも現れる）は、claude-md-maintenance の手順 6 に従って、その変更を取り消す。言い回しやプロンプトを推測で変えて差を作りに行かない（プロンプトは計画の段で決めた物を使う）。次を、計画の Decision Log と bead の notes に書き、mayor にメールで知らせる（mayor の notes の事実 (1)・(5) の後段）。ほかの段は続ける
  - 取り消した変更（段と原文の番号、ルールの文）
  - プロンプト、変更前と変更後の結果
  - 満たせなくなった受け入れ基準の番号
- 取り消した後の段の進め方:
  - 後の段は、取り消した後のルールの文に対して自分の変更を当てる。比較テストの変更前は、その段の直前のコミットのルールにする
  - 段 1 のルールの変更を取り消しても、hook と `markdown.jq` の変更は残す（原文の 4 の「hook はこの節を読む」。ルール・Skill ではないので比較テストの相手ではなく、下の「確かめ」で見る）。ルールが Post-merge Checks を書かないまま hook がその節を読む形になることも、mayor への知らせに書く
  - 段 4 のルールの変更を取り消しても、PR テンプレートの変更は残す（比較テストの相手ではない）
  - 取り消しで変更が何も残らない段（段 2・段 3 で起こりうる）は、ブランチを作らない。その段を作らなかったことも、上の記録と知らせに書く
- 比較テストは、配る先（tascon-backend）の一時の clone の中でだけ行う。このリポジトリの中では行わない（このリポジトリ自身のルール・Skill を変えないので要らない。rule-tester も無い）
- PR のテンプレート（段 4）と hook・`markdown.jq`（段 1）はルール・Skill ではないので、比較テストではなく下の「確かめ」で見る

#### 4. 確かめ（hook と `markdown.jq`、方式 V1）

一時の git リポジトリに、変えた 3 つのファイル（hook、`lib/index.sh`、`markdown.jq`）を同期の後の道で置き、`check-plan-completion.sh` を直接走らせて、次を見る:

1. active の計画を completed へ移し、`## Post-merge Checks` の各項目に `結果:` と `根拠:` が 1 つずつある → 通る（終了 0）
2. 同じ移しで、`結果:` が無い項目がある → 止まる（その項目の番号を出す）
3. 同じ移しで、`## Post-merge Checks` の項目の文を変えた → 止まる（節が違うと出す）
4. `## Post-merge Checks` の節が無い計画を移す（Decision Log の記録だけある）→ 通る
5. 古い形（`## Verification`・`## Validation and Acceptance` に「マージ後に判定」）の計画を移す → 止まらない（M1 の挙動）
6. completed の計画から `結果:` の行を消す → 止まる（規則 4）

加えて、tascon-backend の一時の clone で `.lefthook/pre-commit/tests/run.sh` を走らせる。fixtures の見出しだけを `Post-merge Checks` に変え、変えた hook と `markdown.jq` を置く。全件通ることを見る。どちらの結果も PR の Testing に書く。shellcheck と markdownlint は、このリポジトリの CI と同じ形で手元でも走らせる。

#### 5. 引き継ぎ（この build では行わない、配る先の側の直し）

artifact root に `handoff.md` として書き、部分 dws-k4ns の notes に要点を足す（mayor が tb-d739n・tf-g5coq へ渡す）。中身:

- tascon-backend:
  - 原文の 1: `.claude/CLAUDE.md` の「## 計画の作成」の節（9〜11 行）を消す。同期で「作成の手順」が消えるのと同じ時か、それより後
  - 原文の 4: plan-completion の `SKILL.md` の「完了の処理」の手順 1・「完了の記録の書き方」・「検査が止めたとき」を、`Post-merge Checks` の各項目を判定して `結果:`・`根拠:` を書く形にする。dws-4a44 で `files/all/` に移した後は `files/all/` の版を直す。移す前なら backend の版を直す
  - 原文の 4: `.lefthook/pre-commit/tests/` の fixtures と試しの文を `Post-merge Checks` に合わせる（同期で hook が共通の版になった時）
  - 原文の 5: 共通の git-spice-workflow（dws-4a44 で `files/all/` へ移す物。移す前なら tascon-backend の版）で、次の項を消す。48 行の、最後の段の PR を作る前の受け入れ基準の判定の項。Testing の項の、判定の結果を書く文。「スタックPRのマージ」の、判定の結果と判定したコミットをマージの前提にする項。この build の土台には直す相手が無いので、ここでは行わない
  - 原文の 7: `docs/design/plans/active/git-spice-merge-and-ci-gates.md` の「マージ後に判定」の 2 項目を `## Post-merge Checks` の節へ移す。同期の PR をマージするより前か、同じ時に行う。ほかの 2 つの計画は、マージ後の項目が無いので直さなくても通る
  - 原文の 6: 今ある spec `docs/design/specs/lefthook-ci-placement-rule.md` はファイルの形。ディレクトリへ移すかは受ける部分で決める（仮定 A5）
- tascon-frontend:
  - 原文の 8: 共通の plans-maintenance を配り始める時に、`.claude/plans/`・`.claude/specs/` などの文書を `docs/design/` の下へ移す。spec は `docs/design/specs/<名前>/` のディレクトリにする。移した計画で、マージ後の項目があるものは `## Post-merge Checks` にする
- devcontainer-features: 直す物は無い
- このリポジトリ（mayor へ）: このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` にも、原文の 5 で消す項と同じ項（48〜52 行の判定、56 行の Testing の判定の結果の文、84〜86 行のマージの前提）が残っている。この build では変えない。変えるかは mayor が決める。変えるなら、このリポジトリには `.claude/agents/rule-tester.md` と `.claude/hooks/rule-tester-guard.sh` が無く、`.claude/rules/claude-md-maintenance.md` の比較テストを書かれたとおりに行えないので、比較テストの形も決める必要がある
- dws-4a44（gc-4qpz）へ: 再開して `files/all/` へ移すときは、次を守る
  - plan-completion の `SKILL.md` は Post-merge Checks の形で移す。git-spice-workflow は、原文の 5 の項（マージ前の判定と、それをマージの前提にする項）を消した形で移す
  - `check-plan-completion.sh`・`markdown.jq` は、この stack の版を消さない
- City（mayor へ）: `save-plan-documents.py` は Summary 系と Verification 系の見出しを 1 つずつ求める（事実 (4)）。新しいルールは、これらの見出しを禁じないので食い違わない。ただし City の計画がマージ後の項目を `Verification` に「マージ後に判定」と書くと、新しい hook と plan-completion は読まない。City の計画の形を Post-merge Checks に合わせるかは City の側で決める

### 受け入れ基準

1. `files/all/.claude/rules/shared/plans-maintenance.md` に「作成の手順」の節が無く、計画の置き場（`docs/design/plans/active/<slug>.md`）が保存ルールにある（比較テストで差が出なかったために「設計」3 の「差が出なかった変更の扱い」で取り消し、mayor に知らせた変更は除く。2〜4 も同じ）
2. 同じルールが、計画の決まりとして Spec: 行・Decision Log・Post-merge Checks・保存ルール（置き場・名前・言葉）だけを持つ。Summary・Current System・Proposed Implementation・Non-Goals・Verification の名前がルールに無い（1 の但し書きと同じ）
3. 同じルールの Post-merge Checks の項が、「main にマージされた後でないと確かめられない項目だけを書く」「そういう項目が無い計画には節を作らない」「判定と記録は plan-completion skill に従う」を言っている。Decision Log の項の文は PR #18 のまま（前の文は 1 の但し書きと同じ）
4. 同じルールの保存ルールに、spec の置き場 `docs/design/specs/<slug>/`（ディレクトリ）がある。Spec: 行の説明が、設計のディレクトリのパスを書く形である（1 の但し書きと同じ）
5. `files/all/.github/pull_request_template.md` の見本が `- Spec: docs/design/specs/<name>/` である
6. `markdown.jq` の `post_merge_items` が `## Post-merge Checks` の全項目を返す。hook が `Verification` を読まず、`Post-merge Checks` を読む（`files/all/` の中に、hook・jq が読む節の名前として `Verification` が残っていない）
7. 「確かめ」の 6 つの場面と、tascon-backend の hook の試し（fixtures の見出しだけを変えた物）の結果が、段 1 の PR の Testing にある
8. このリポジトリの `.claude/skills/git-spice-workflow/SKILL.md` が、土台から変わっていない
9. 段 1〜4 の各ルールの変更について、比較テストの配る先（tascon-backend の一時の clone）・コミット・プロンプト・変更前と変更後の結果が、その PR の Testing にある。差が出なかった項目は入っていない（取り消した段で PR が無いときは、14 の記録にある）
10. ルール・Skill の新しい文に理由・経緯が無く、配る先の数・名前が無い
11. ブランチが土台 `docs/plans-decision-log-scope` の origin の今の先端の上に一直線に積まれ、push されている（`open_pr=false` なので PR は作らない）。下の PR のブランチが変わっていない
12. manifest・`shared-files.md` が変わっていない。`bash sync/tests/run.sh` が全件通る。shellcheck・markdownlint が通る
13. 引き継ぎ（`handoff.md`）があり、配る先ごとの直しと同期との前後、dws-4a44 と City への注意を含む。原文の 5 について、共通の git-spice-workflow で消す項（48 行の判定、Testing の判定の結果の文、マージの前提の判定の項）と、このリポジトリ自身の Skill にも同じ項が残っていること（変えるかと比較テストの形は mayor が決めること）を含む
14. 比較テストで差が出なかったために取り消した変更があるときは、その変更・プロンプト・変更前と変更後の結果・満たせなくなった受け入れ基準の番号が、計画の Decision Log と bead の notes にあり、mayor にメールで知らせてある。取り消した変更が無いときは、そのことが bead の notes にある

### 設計での仮定（autonomous のため人に聞かずに置いた物）

- A1: 原文の 5 の相手は「共通の git-spice-workflow」で、土台の `files/all/` に無い。mayor の notes の事実 (1)（直す相手が土台に無い物は、何が無かったかと移した後にどこをどう直すかを引き継ぎに書く）に従い、引き継ぎだけにする。このリポジトリ自身の `.claude/skills/git-spice-workflow/SKILL.md` は共通の物ではないので変えない。同じ項が残っていることは引き継ぎで mayor に知らせる（iteration 2 で承認の段の R1 に沿って改めた）
- A2: 原文の 6 は配る物（共通のルールと共通の PR テンプレート）の話とみる。このリポジトリ自身の spec・計画の置き場（`.claude/specs/`・`.claude/plans/`）と、このリポジトリ自身の PR テンプレートは変えない。置き場は `sync/check-target-names.sh` と `shared-files-source.md` も前提にしている
- A3: 原文の 2 の「残すのは…だけ」は、計画ファイルの構成と節の決まりの話とみる。「PRとの対応」の節は残す
- A4: spec のディレクトリ名は、計画の名前と同じであることを求めない。英語 kebab-case であることだけを求める
- A5: 配る先の今ある spec（ファイルの形）をディレクトリへ移すかは、受ける部分で決める。この build では決めない
- A6: このリポジトリの計画 `hooks-authoring-autofix.md` は直さない。このリポジトリには hook も完了の処理の Skill も無く、マージ後の項目も無いので、変更の後も通らない所が無い
- A7: Post-merge Checks の項目には「マージ後に判定」の印を要らないものとする（節に入っている物はすべてマージ後の項目）

### 未解決の問い

- 設計を止める問いは無い。人の答えが要る問いも無い
- iteration 1 の rule-tester の問いは、確かめた事実として「確かめた文脈」に移した。原文の 5 を引き継ぎだけにしたので、この build では rule-tester を要らない

### autonomous の承認の根拠（承認の段への材料）

- 到達点 (a)〜(d)、原文、人の改めた 6、mayor の決め（移さない、直す相手が土台に無い物は引き継ぎに書く）で、変える物の範囲・置き場・積み方は決まっている
- iteration 1 の判定 iterate の R1〜R4 をすべて当てた。R1 で原文の 5 を引き継ぎだけにし、mayor の事実 (1) との食い違いを無くした。R2 で未解決の問いを確かめた事実にした。R3 で受け入れ基準を 4 段に合わせた。R4 で各段の後のルールが筋の通る形になった
- iteration 2 の判定 iterate の R5・R6 を当てた。R5 で、比較テストで差が出なかった変更を、リポジトリのルール（claude-md-maintenance の手順 6）に従って取り消し、依頼との食い違いは推測で埋めずに記録して mayor に知らせる形に決めた（mayor の notes の事実 (1)・(5) の後段）。ルールと受け入れ基準のどちらを取るかを、実装者に残していない。R6 で、見た物の時刻を分まで書いた
- 文脈で決まりきらない点は A1〜A7 に置いた。どれも依頼の文と到達点に沿う方を採っている。外れた時の害は小さい（文の直しか、引き継ぎの追記で戻せる）
- 方式は M1・V1・S1 を推す。M2・V2 は AGENTS.md の「シンプル最優先」と mayor の「移しを先取りしない」に反する。S2 は依頼の「関心事ごと」に反する
