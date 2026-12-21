# Design candidate: dws の `.devcontainer-lock.json` を全ての features の最新の版に上げる（やり直し）

- Bead: dws-n8dk（step `requirements.brainstorm-design`、iteration 1、attempt 1）
- Workflow root: dws-77k5（superpowers-build）／入力の convoy: dws-yj0n／依頼: dws-9kju（dws-0chh のやり直し。元は human→mayor のメール mc-wisp-86tlx）
- Approval mode: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）
- Approval status: **approved（autonomous。dws-8kf7、iteration 1、`design-approval.md`）**。承認の根拠は下の「autonomous の承認の根拠」

## Superpowers checklist 1-5 の記録

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | project context の確認 | done | 下の「確かめた文脈」F1〜F10 |
| 2 | Visual Companion | 不要と判断（提案しない） | 成果物は JSON の lockfile の 15 行の差と、計画・spec の文書だけ。見て分かる問いが無い |
| 3 | 確かめの問い（1 つずつ） | done（人に聞く問い無し） | 依頼が方式・範囲・土台を決め、mayor の NOTES がブランチ名と流れの守り方を決めている。「最新」の解釈は F3 で結果が同じ。残りの細部は repo の決まり（F7・F8）と前例（F9）で決まる |
| 4 | 2-3 の方式と推し | done | 下の「方式の比較」（A〜D） |
| 5 | 推す設計を節ごとに提示 | done | 下の「設計」1〜5 |

## 求められていること

依頼（dws-9kju の原文。dws-0chh と同じ）:

> dev-workflow-shared の .devcontainer-lock.json を、全ての features の最新の版に上げる PR を 1 本作ってください（devcontainer CLI の upgrade で lockfile を作り直す形）。理由: lockfile が claude-mem の feature を 1.0.0 に固めており、Gas City の Rig のコンテナ（主のプロセスが root でない）では claude-mem の起動の台本が su で落ちる。1.1.0 で直っている。プロジェクトの環境と Gas City の環境をそろえるため、lockfile はプロジェクトで上げる（人の決定 2026-12-19）。今流れている仕事とは別の、main から切った PR にしてください。

mayor の NOTES（dws-9kju、人の求めを mayor が確かめたもの）:

1. 段を飛ばさない。PR は dws の `git-spice-workflow` skill と PR template に従う
2. ブランチは main から切る。`chore/devcontainer-features-upgrade`（PR #30 のブランチ。GitHub に残っている）は使わず、別の名前にする
3. workflow root の bead（`gc.kind=workflow`）を渡されたら、実行も close もせず、bead の id と session の id を mayor にメールする

要するに:

1. `.devcontainer-lock.json` を `devcontainer upgrade` で作り直し、全ての features を最新の版にする（claude-mem は 1.1.0 以上）
2. main から切った新しい名前のブランチで、1 本の PR にする
3. PR は repo の決まり（skill・template・コミット規約）に合わせ、流れの全ての段（spec のレビュー、計画、コードのレビュー、publish）を通ってから出す

## 前の試み（root dws-dkj0、PR #30）との関係

AGENTS.md の「過去の記録を確かめる」に従い、前の試みを読んだ。

- 前の設計（af038d1 の `.claude/specs/devcontainer-features-upgrade/brainstorming/design.md`）の方式（CLI 0.93.0 の `upgrade` を flag 無しで 1 回、lockfile だけを変える）と事実（F2〜F5）は、今日もそのまま成り立つ（F4 で確かめ直した）。方式そのものは失敗していないので、この設計も同じ方式 A を推す
- PR #30 は人が merge せずに閉じた。理由は PR のコメントのとおり「flow の spec review・planning・code review・publish の段を飛ばし、この repo の PR template と決まりに従っていない」。設計の誤りではなく、流れと PR の形の誤り
- PR #30 で決まりに合っていなかった点と、この設計での扱い:

  | PR #30 | 決まり | この設計 |
  |---|---|---|
  | タイトル・ブランチの type が `chore` | COMMIT_CONVENTION: Dev Container Feature の版の変更は `build`。skill: ブランチの `<type>` は PR タイトルと同じ | PR タイトル・ブランチの type は `build`（設計 3） |
  | 本文が template の節（Summary・Changes・Testing・Related Issues・Related Documents・Notes）を持たない | skill: `.github/pull_request_template.md` を使う | template の節を全て書く（設計 4） |
  | 計画と spec が PR に入っていない（af038d1 には入っていたが PR の本文の Related Documents が無い） | template: Plan と Spec の行。前例 PR #10・#28 | 計画・spec・設計の文書を PR に入れ、Related Documents に書く（設計 3・4） |
  | 計画に `Validation and Acceptance` が無く、Testing に判定が無い | skill: 計画を仕上げる PR を作る前に `Validation and Acceptance` を 1 件ずつ判定し、Testing に書く | 計画に `Validation and Acceptance` を持たせ、判定を Testing に書く（設計 4・5） |
  | 段を飛ばした | NOTES 1 | この workflow の段を全て通る（この lane はその 1 段目） |

- 前の試みの残り物（ローカルのブランチ `chore/devcontainer-features-upgrade` とコミット af038d1、未追跡の `.claude/specs/devcontainer-features-upgrade/brainstorming/spec-*.md`）は、この作業では使わず、PR にも入れず、消しもしない（non-goals）

## 確かめた文脈

- F1: Dev Container の設定は根の `.devcontainer.json`、lockfile は根の `.devcontainer-lock.json`。main（32d5c24、origin/main と同じ）で、どちらも e53f331 からあとは変わっていない
- F2: features と版（2026-12-20 23:32Z に main の 2 つのファイルを一時のディレクトリへ写し、`npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder <dir> --dry-run` で確かめた）:

  | feature（`.devcontainer.json` の id） | main の lock | 今日の dry-run |
  |---|---|---|
  | `ghcr.io/devcontainers-extra/features/bun:1` | 1.1.0 | 1.1.0（変わらない） |
  | `ghcr.io/devcontainers/features/common-utils:2` | 2.7.1 | **2.7.2** |
  | `ghcr.io/devcontainers/features/git:1` | 1.3.8 | 1.3.8（変わらない） |
  | `ghcr.io/devcontainers/features/github-cli:1` | 1.1.3 | 1.1.3（変わらない） |
  | `ghcr.io/P-manBrown/devcontainer-features/claude-code:1` | 1.0.2 | **1.0.3** |
  | `ghcr.io/P-manBrown/devcontainer-features/claude-mem:1` | 1.0.0 | **1.1.0** |
  | `ghcr.io/P-manBrown/devcontainer-features/codex:3` | 3.0.1 | 3.0.1（変わらない） |
  | `ghcr.io/P-manBrown/devcontainer-features/git-spice:1` | 1.1.0 | **1.1.1** |
  | `ghcr.io/P-manBrown/devcontainer-features/rtk:1` | 1.0.2 | **1.0.3** |

- F3: ghcr.io の tag の一覧（2026-12-20、匿名の pull token）で、数字だけの major の tag は common-utils が `1`・`2`、codex が `1`・`2`・`3`、ほかは `1` だけ。どの feature も `.devcontainer.json` で固定した major が最新の major。だから「固定した major の中の最新」と「全体の最新」は同じで、`.devcontainer.json` を変える必要が無い
- F4: 今日の dry-run の出力は、前の試みの af038d1 の `.devcontainer-lock.json` とバイト単位で同じ（`diff` で差無し）。前の試みで確かめた CLI の振る舞い（Docker 無しで動く、flag 無しなら dry-run と同じ中身を lockfile に書き終わりの改行も残す、`.devcontainer.json` は変えない、差は 5 つの feature の `version`・`resolved`・`integrity` の 3 行ずつで diff の行は 30）は、この出力の一致から今日も同じと見てよい。npm の `@devcontainers/cli` の最新も 0.93.0。この環境に `docker` と `devcontainer` は無く、`npx` はある
- F5: open の PR で `.devcontainer-lock.json` に触れるものは無い（`gh pr list --state open` のファイルの一覧）。`.devcontainer.json` に触れるのは #28（`build/devcontainer-git-spice-merge`、#26 の上に積まれている）だけで、足すのは Local Feature（lock に入らない。前の試みで確かめた）。#26 は `.devcontainer/postCreateCommand.sh` だけ。だからこの PR はどの open の PR ともファイルが重ならず、どちらが先に merge されても lock を作り直す必要が無い
- F6: CI（`.github/workflows/ci.yml`・`sync.yml`）は ShellCheck・markdownlint・sync のテスト。JSON の lockfile を見る検査は無い。markdownlint は PR に入る計画と spec の文書にかかる
- F7: COMMIT_CONVENTION の表: 「外部依存（…Dev Container Feature…）の追加・削除・版の変更」は `build`。「開発環境の設定の変更（依存の版以外）」が `chore`。この作業は版の変更だけなので `build`
- F8: `git-spice-workflow` skill（main）の要点:
  - ブランチ名は `<type>/<変更内容>`、`<type>` は PR タイトルと同じ。ほかの作業に依存しなければ main から切り別のスタックにする。作る前に `git-spice ls --all` で確かめる。`git-spice branch create --no-commit` で作り、`git-spice commit create` でコミットする
  - コミットは原則 body 付きで、目的と理由を書く。コミットメッセージと PR のタイトル・本文は英語
  - 計画の最後の段のいちばん上の PR（Plan に ✅ を付ける PR）を作る前に、計画の `Validation and Acceptance` を 1 件ずつ判定し、判定したコミットの SHA と結果を Testing に書く。満たさない項目があれば PR を作らず報告する
  - PR は `.github/pull_request_template.md` を使う。Issue が無ければ `Related Issues: N/A`、特記が無ければ決まった Notes の文。Changes は最終の状態を書き、経緯を書かない
- F9: 前例: main に入っている計画と spec は `.claude/plans/active/<name>.md` と `.claude/specs/<name>.md`（PR #10）。同じ superpowers-build の流れの PR #28 は、計画・`requirements.md`・`design-candidate.md` を PR に入れ、ほかの流れの成果物（factory-run・review-report・brainstorming の下のメモなど）は入れていない。Related Documents は `- ✅ Plan: .claude/plans/active/<name>.md` と `- Spec: .claude/specs/<name>/requirements.md`
- F10: この流れの root の変数が場所を決めている: 計画 `.claude/plans/active/devcontainer-lockfile-upgrade.md`、spec（requirements）`.claude/specs/devcontainer-lockfile-upgrade/requirements.md`、この設計 `.claude/specs/devcontainer-lockfile-upgrade/brainstorming/design-candidate.md`。`build/devcontainer-lockfile-upgrade` という名前のブランチは、ローカルにも origin にも無い（`git-spice ls --all`・`git ls-remote`）
- F11: open の PR #31 は、dws 自身の計画と spec の置き場を `.claude/plans`・`.claude/specs` から `docs/design/` へ移し、PR template の Related Documents もそこを指すようにする。merge されていないので、main の今の置き場（F9・F10）がこの作業の決まり

## 制約

- C1: 方式は devcontainer CLI の `upgrade` で lockfile を作り直すこと（依頼の指定）
- C2: PR は 1 本。main から切る（依頼と NOTES 2）。ブランチ名は `chore/devcontainer-features-upgrade` 以外（NOTES 2）
- C3: 流れの段を飛ばさない。PR は `git-spice-workflow` skill・PR template・COMMIT_CONVENTION に従う（NOTES 1、PR #30 を閉じた理由）
- C4: AGENTS.md の「外科的変更」: 中身として変えるのは lockfile だけ。`.devcontainer.json`・`image`・`.devcontainer/` の下は変えない
- C5: この環境には Docker が無いので、作り直した lock で実際にコンテナを build して確かめることはできない

## しないこと（non-goals）

- `.devcontainer.json` の feature の major や option を変えること（F3）
- `image`（`javascript-node:1-22-bookworm`）を上げること（依頼は features だけ）
- open の PR（#26・#28・#31 など）の変更をこの PR に入れること、またはその上に積むこと
- Gas City の側（Rig のコンテナの設定、claude-mem の feature そのもの）を直すこと
- lock を自動で上げる仕組み（Dependabot・定期の workflow など）を作ること
- 前の試みの残り物（ローカル・リモートのブランチ `chore/devcontainer-features-upgrade`、af038d1、`.claude/specs/devcontainer-features-upgrade/` の下）を使う・PR に入れる・消すこと。片付けるかは人か mayor が決める
- PR #31 の `docs/design/` への移動を先取りすること（F11。merge された後の扱いは R3）

## 方式の比較

| 方式 | 中身 | 良い点 | 悪い点 |
|---|---|---|---|
| **A（推し）** | main から切った `build/devcontainer-lockfile-upgrade` で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を flag 無しで 1 回走らせ、作り直した lockfile を 1 つのコミットにする | 依頼の方式そのもの（C1）。全ての feature を一度に最新にする。`.devcontainer.json` を変えない。Docker が要らない（F4）。前の試みで中身が正しいことが分かっている | 作り直す日によって版が変わりうる（受け入れの基準を「その時の dry-run と同じ」にして吸収する） |
| B | 前の試みのコミット af038d1 の lockfile を新しいブランチへ cherry-pick する | 手間が最小。今日の中身と同じ（F4） | af038d1 は計画・spec の文書を別の名前（`devcontainer-features-upgrade`）で含み、type も `chore`。「段を飛ばさずやり直す」（NOTES 1）の趣旨に合わない。依頼の「CLI の upgrade で作り直す」を、この流れの中で行ったことにならない |
| C | claude-mem の項だけを手で 1.1.0 の digest に書き換える | 差が最小 | 依頼の「全ての features」「CLI の upgrade で作り直す」に反する。digest を手で写すので誤りやすい |
| D | `upgrade --feature <id> --target-version <major>` を feature ごとに走らせる | major も動かせる | `.devcontainer.json` を書き換える（C4 に反する）。F3 のとおり新しい major が無いので得が無い |

推しは A。依頼が方式を決めていて、F2〜F4 で A が依頼の結果（全ての feature が最新、claude-mem が 1.1.0）をそのまま出すことを確かめた。B は中身は同じだが、やり直しの理由（流れと決まりを守る）に反する。

## 設計

### 1. 作り直す手順

1. `git-spice ls --all` で依存する作業が無いことを確かめ（F5）、main から `git-spice branch create --no-commit build/devcontainer-lockfile-upgrade` でブランチを切る（土台は main。ほかのスタックの上には積まない。C2・F8）
2. リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を走らせる。CLI の版は 0.93.0 に固定する（CLI の版で lock の書き方が変わる偶然を避けるため。今日の npm の最新でもある）
3. `git diff --name-only` と `git status --short --untracked-files=no` で、変わった追跡中のファイルが `.devcontainer-lock.json` だけであることを確かめる（作業ツリーにはほかの作業の未追跡のファイルがあるので、`--untracked-files=no` で見る）
4. 同じ CLI の `upgrade --workspace-folder . --dry-run` の出力と、作り直した lockfile が同じであることを確かめる（作り直したあとに registry に新しい版が出ていないことの確かめ）

### 2. 期待する差（2026-12-20 の時点）

- 5 つの feature が上がる: common-utils 2.7.1→2.7.2、claude-code 1.0.2→1.0.3、**claude-mem 1.0.0→1.1.0**、git-spice 1.1.0→1.1.1、rtk 1.0.2→1.0.3
- bun・git・github-cli・codex は変わらない
- 実装の日に registry へ新しい版が出ていれば、その版になってよい（基準は手順 4 の dry-run と同じであること）。ただし claude-mem は 1.1.0 以上でなければならない

### 3. ブランチ・コミット・PR に入れるもの

- ブランチ名は `build/devcontainer-lockfile-upgrade`。PR タイトルの type も `build`（F7・F8）。例: `build: upgrade the dev container features to their latest versions`
- コミットは目的ごとに分ける（skill の「単一の決定・目的」）。lockfile の作り直しを 1 つのコミット（type `build`、body に features を最新の版にそろえる理由）にし、計画と spec の文書はそれとは別のコミット（type `docs`）にする。メッセージは英語で、body 付き
- PR に入れるファイル（F9 の PR #28 の前例に合わせる）:
  - `.devcontainer-lock.json`
  - `docs/design/plans/active/devcontainer-lockfile-upgrade.md`（計画）
  - `docs/design/specs/devcontainer-lockfile-upgrade/requirements.md`（spec）
  - `docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md`（この設計）
- 入れないもの: この流れのほかの成果物（`brainstorming/` の下のほかのメモ、factory-run・review-report・implementation-summary など）、作業ツリーにある関係の無い未追跡のファイル（ほかの作業の spec・計画、`docs/design/`、`.gc-artifacts/`、前の試みの `.claude/specs/devcontainer-features-upgrade/` の下）

### 4. PR の本文（template に従う）

`.github/pull_request_template.md` の節を全て、英語で、段落の中で無駄な改行をせずに書く。

- Summary: lockfile を devcontainer CLI の upgrade で作り直し、全ての features を最新の版にそろえること。理由は、lockfile を作ってから features を一度も上げておらず、プロジェクトの環境と Gas City の環境を最新の版でそろえるため
- Changes: 最終の状態だけ。上がった feature と版の表、`.devcontainer.json` は変えていないこと（新しい major が無い）、PR に入る計画と spec の文書
- Testing: 設計 5 の確かめの結果と、計画の `Validation and Acceptance` を 1 件ずつ判定した結果と、判定したコミットの SHA。実際のコンテナの build は、この環境では確かめられなかったこと（R1）
- Related Issues: `N/A`
- Related Documents: この PR が計画を仕上げるので `- ✅ Plan: docs/design/plans/active/devcontainer-lockfile-upgrade.md`、`- Spec: docs/design/specs/devcontainer-lockfile-upgrade/requirements.md`
- Notes: 人に確かめてほしいこと（R1）と、閉じた PR #30 のやり直しであること。特記が無ければ決まった文

### 5. 確かめ

- 設計 1 の手順 3・4（変わったファイルと dry-run との一致）
- `git diff main -- .devcontainer-lock.json` で、変わったのが feature の `version`・`resolved`・`integrity` の行だけであること
- `git log main..HEAD` が、この作業のコミットだけであること（ほかの作業のブランチのコミットを含まない）
- PR に入る Markdown に markdownlint をかけて問題が無いこと。PR の CI（ShellCheck・markdownlint・sync のテスト）が通ること
- 計画の `Validation and Acceptance` は、下の AC1〜AC8 を元に書く（計画の lane が書く）
- 実際のコンテナの build は、人に頼む（R1）

## 受け入れの基準

- AC1: `.devcontainer-lock.json` の中身が、作り直した直後の `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` の出力と同じ
- AC2: lock の claude-mem（`ghcr.io/P-manBrown/devcontainer-features/claude-mem:1`）の `version` が 1.1.0 以上
- AC3: lock の各 feature の `version` が、その feature の固定した major の中の最新の版（2026-12-20 の時点では「設計 2」のとおり）
- AC4: `.devcontainer.json` と `.devcontainer/` の下は変わらない。PR で変わるファイルは「設計 3」の 4 つだけ
- AC5: ブランチは main から切られ、名前は `build/devcontainer-lockfile-upgrade`（`chore/devcontainer-features-upgrade` ではない）。ほかの作業のブランチの上に積まれていない。PR は 1 本
- AC6: PR のタイトルは COMMIT_CONVENTION に従い type が `build`。コミットメッセージと PR のタイトル・本文は英語
- AC7: PR の本文が template の節を全て持ち、Related Documents に ✅ 付きの Plan 行と Spec 行があり、Testing に計画の `Validation and Acceptance` の判定の結果と判定したコミットの SHA がある
- AC8: PR の CI が通る

## 仮定

- A1: 「全ての features の最新の版」は、`.devcontainer.json` で固定した major の中の最新と読む。F3 のとおり今日はこれが全体の最新と同じなので、どちらに読んでも結果は変わらない。実装の日までに新しい major の tag が出ていたら、major を上げるのは `.devcontainer.json` を変える別の判断になるので、この PR では上げずに PR の本文と mayor への日本語のメールで知らせる
- A2: City の規則 1（土台が merge されていない間は、きょうだいの作業をその上に積む）より、人の明示の指定（「今流れている仕事とは別の、main から切った PR」、NOTES 2）が優先する。この作業はどの open の作業にも依存せず（F5）、skill も依存しない作業は main から切るとしている
- A3: PR に入れる文書の範囲（計画・requirements・design-candidate）は、同じ流れの前例 PR #28（F9）に合わせる。人の明示の指定は無いが、前例と template の Related Documents で決まる

## 残る問い・危険

- 人に聞くべき問いは無い
- R1: この環境には Docker が無いので（C5）、作り直した lock での実際の build は確かめられない。PR の Testing と Notes に書き、人のレビューで確かめてもらう
- R2: 実装の日に registry の版が今日から動いている恐れ。AC1 を「作り直した直後の dry-run と同じ」にしたので、設計の変更は要らない（A1 の新しい major の場合だけ別の扱い）
- R3: PR #31 が先に merge されると、dws の計画と spec の置き場が `docs/design/` に変わる（F11）。そうなったら、この PR の計画と spec の文書も新しい置き場へ移すかを、その時の決まりに合わせて実装か publish の段で判断する。lockfile の中身には関係しない。→ 2026-12-22: PR #31・#33 が先に merge されたので、`docs/design/` へ移した（計画の Decision Log）

## autonomous の承認の根拠

- 依頼が方式（devcontainer CLI の upgrade）・範囲（全ての features）・土台（main から切った 1 本の PR）を指定し、mayor の NOTES がブランチ名の制約と流れ・決まりの守り方を指定している
- 唯一の解釈の余地（「最新」に major の更新を含めるか）は、F3 の事実で結果が同じになり、問いにならない
- PR の形の細部（type `build`、ブランチ名、template の節、入れる文書）は、COMMIT_CONVENTION・skill・template・前例 PR #28 で決まる（F7〜F9）
- 推しの方式 A が依頼の結果をそのまま出すことを、今日、一時のディレクトリで dry-run を走らせて確かめた（F2・F4）。open の PR との衝突が無いことも確かめた（F5）
- 自分で作った答えは無い。仮定 A1〜A3 は、確かめた事実・人の指定・repo の決まりと前例から決まる
