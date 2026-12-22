---
schema: gc.build.requirements.v1
workflow:
  id: dws-77k5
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
    - path: docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md
      hash: sha256:ac1520cd9ac1690799a8f14d46fd6d8fab8843186bc571abfe292b7dfefbef35
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: .claude/specs/devcontainer-lockfile-upgrade/brainstorming/design-approval.md
      hash: sha256:65f2d3f27f33c60760e197b568e54f9cd1c1eafb9dc5ab759176c2c6fe82fbb3
    - path: beads/dws-9kju
      hash: bead:dws-9kju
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
---

# Requirements: dws の `.devcontainer-lock.json` を全ての features の最新の版に上げる（やり直し）

- Workflow root: dws-77k5（superpowers-build）／入力の convoy: dws-yj0n／依頼: dws-9kju（dws-0chh のやり直し。元は human→mayor のメール mc-wisp-86tlx）
- 元の設計: `docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md`（dws-n8dk が書き、dws-8kf7 が autonomous で承認。判定は同じ所の `design-approval.md`）
- 書いた lane: dws-ga13（`requirements.write-requirements-spec`、written-spec loop の iteration 1、attempt 1）
- 写し: `docs/superpowers/specs/` には写さない。dws に `docs/superpowers/` は無く、PR に入るファイルは REQ-004 の 4 つに限るので、写しを作るとそれに反する。また今の作業木は前の試みのブランチ `chore/devcontainer-features-upgrade`（af038d1）にあり、この lane がそこへ文書を足すのは安全でない。正本はこのファイル（`gc.build.requirements_path`）だけ
- 要求の番号: REQ-001〜REQ-008 は、設計の受け入れの基準 AC1〜AC8 を同じ番号のまま写したもの（design-approval.md の「次の段への注意」）

## Problem Statement

dws（dev-workflow-shared）の `.devcontainer-lock.json` は、作られた e53f331 から一度も上げられておらず、features を古い版に固めている（claude-mem は 1.0.0）。全ての features を最新の版にそろえる。プロジェクトの環境と Gas City の環境をそろえるため、lockfile はプロジェクトの側で上げると人が決めた（2026-12-19）。

前の試み（root dws-dkj0、PR #30）は、lockfile の中身は正しかったが、流れの段（spec のレビュー・計画・コードのレビュー・publish）を飛ばし、PR template と repo の決まりに従っていなかったので、人が merge せずに閉じた。この作業はそのやり直しで、中身の方式は同じまま、流れと PR の形を決まりに合わせる。

### 依頼の原文（dws-9kju。dws-0chh と同じ）

> dev-workflow-shared の .devcontainer-lock.json を、全ての features の最新の版に上げる PR を 1 本作ってください（devcontainer CLI の upgrade で lockfile を作り直す形）。理由: lockfile が claude-mem の feature を 1.0.0 に固めており、Gas City の Rig のコンテナ（主のプロセスが root でない）では claude-mem の起動の台本が su で落ちる。1.1.0 で直っている。プロジェクトの環境と Gas City の環境をそろえるため、lockfile はプロジェクトで上げる（人の決定 2026-12-19）。今流れている仕事とは別の、main から切った PR にしてください。

### mayor の NOTES（dws-9kju。人の求めを mayor が確かめたもの）

1. 段を飛ばさない。PR は dws の `git-spice-workflow` skill と PR template に従う
2. ブランチは main から切る。`chore/devcontainer-features-upgrade`（PR #30 のブランチ。GitHub に残っている）は使わず、別の名前にする
3. workflow root の bead（`gc.kind=workflow`）を渡されたら、実行も close もせず、bead の id と session の id を mayor にメールする

### 制約

- C1: 方式は devcontainer CLI の `upgrade` で lockfile を作り直すこと（依頼の指定）
- C2: PR は 1 本。`main` から切る（依頼と NOTES 2）。ブランチ名は `chore/devcontainer-features-upgrade` 以外（NOTES 2）
- C3: 流れの段を飛ばさない。PR は `git-spice-workflow` skill・`.github/pull_request_template.md`・COMMIT_CONVENTION に従う（NOTES 1、PR #30 を閉じた理由）
- C4: AGENTS.md の「外科的変更」: 中身として変えるのは lockfile だけ。`.devcontainer.json`・`image`・`.devcontainer/` の下は変えない
- C5: この環境には Docker が無いので、作り直した lock で実際にコンテナを build して確かめることはできない

### 仮定（文脈で決まり、人に問わなかった点）

- A1: 「全ての features の最新の版」は、`.devcontainer.json` で固定した major の中の最新と読む。2026-12-20 の時点では、どの feature も固定した major が ghcr.io の最新の major なので（設計の F3）、どちらに読んでも結果は同じ。実装の日までに新しい major の tag が出ていたら、major を上げるのは `.devcontainer.json` を変える別の判断になるので、この PR では上げず、PR の本文と mayor への日本語のメールで知らせる（REQ-003）
- A2: City の規則 1（土台が merge されていない間は、きょうだいの作業をその上に積む）より、人の明示の指定（「今流れている仕事とは別の、main から切った PR」、NOTES 2）が優先する。この作業はどの open の作業にも依存せず、ファイルも重ならない（設計の F5）。skill も、依存しない作業は `main` から切るとしている
- A3: PR に入れる文書の範囲（計画・requirements・design-candidate）は、同じ流れの前例 PR #28 に合わせる（設計の F9）。人の明示の指定は無いが、前例と template の Related Documents で決まる

## W6H

| 問い | 答え |
|------|------|
| Who（誰が使うか） | dws の Dev Container で作業する人と、Gas City の Rig のコンテナで動く agent |
| Whom（誰のためか） | Rig のコンテナで動く agent と、その環境をプロジェクトの環境とそろえたい人。PR をレビューする人 |
| What（何を変えるか） | `.devcontainer-lock.json` を devcontainer CLI の `upgrade` で作り直し、全ての features を固定した major の中の最新にする（claude-mem は 1.1.0 以上）。あわせて、この作業の計画・spec・設計の文書を PR に入れる |
| When（いつ効くか） | 次にこの lock で Dev Container の像を build したとき（City がコンテナを作り直すときを含む） |
| Where（どこを変えるか） | リポジトリの根の `.devcontainer-lock.json`。ほかに PR に入るのは `docs/design/plans/active/devcontainer-lockfile-upgrade.md`、`docs/design/specs/devcontainer-lockfile-upgrade/requirements.md`、`docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md` |
| Why（なぜ） | features が lockfile を作ったときの古い版に固まっているので、依頼のとおり全てを一度に最新の版にそろえるため。PR #30 を閉じた理由（段を飛ばし、決まりに従っていない）を解くため、PR の形を決まりに合わせる |
| How（どう作るか） | 方式 A: `main` から `git-spice branch create --no-commit build/devcontainer-lockfile-upgrade` で切ったブランチで、リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を flag 無しで 1 回走らせ、lockfile（`build`）と文書（`docs`）を別のコミットにし、template に従った PR を 1 本作る |

## User Stories

- US-2: dws の保守者として、lockfile の全ての features が最新の版に固定されていてほしい。プロジェクトの Dev Container と Gas City の環境が同じ版で動くようにするため（REQ-001・REQ-003）
- US-3: PR をレビューする人として、PR が template の節を全て持ち、どの feature がどの版に上がったか、features を最新の版にそろえる理由、計画の `Validation and Acceptance` の判定、この環境で確かめられなかったことを本文で知りたい。実際の build を自分で確かめる所を見落とさず、PR #30 と同じ形の誤りが無いと分かるようにするため（REQ-006・REQ-007）
- US-4: open の PR（#26・#28・#31）の作者として、この PR が自分のブランチと別に `main` から切られ、同じファイルに触れないでほしい。どちらが先に merge されても作り直しが要らないようにするため（REQ-004・REQ-005）

## Technical Stories

- TS-1: 実装者として、devcontainer CLI の版を 0.93.0 に固定して走らせたい。CLI の版で lock の書き方が変わる偶然を避け、設計で確かめた振る舞い（Docker 無しで動く、`.devcontainer.json` を変えない、終わりの改行を残す）と同じ結果を得るため（REQ-001）
- TS-2: 実装者として、作り直した lockfile を同じ CLI の `--dry-run` の出力と比べたい。作り直した後に registry に新しい版が出ていないことを確かめるため（REQ-001）
- TS-3: 実装者として、`.devcontainer.json` の feature の major と option を変えずに済ませたい。`upgrade --feature … --target-version …` は `.devcontainer.json` を書き換えるので使わない（REQ-003・REQ-004）
- TS-4: 実装者として、作業木にあるほかの作業と前の試みの未追跡のファイルを PR に入れたくない。変わったファイルは `git diff --name-only` と `git status --short --untracked-files=no` で確かめ、コミットにはファイルを名指しで足す（REQ-004）

### 採る設計（design-candidate.md の「設計」1〜5 の要約）

1. 作り直す手順:
   1. `git-spice ls --all` で依存する作業が無いことを確かめ、`main` から `git-spice branch create --no-commit build/devcontainer-lockfile-upgrade` でブランチを切る。今の作業木は前の試みのブランチ `chore/devcontainer-features-upgrade`（af038d1）にあるので、先に `main` へ移ってから切る。ほかのスタックの上には積まない
   2. リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を flag 無しで走らせる
   3. `git diff --name-only` と `git status --short --untracked-files=no` で、変わった追跡中のファイルが `.devcontainer-lock.json` だけであることを確かめる
   4. 同じ CLI の `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` の出力と、作り直した lockfile が同じであることを確かめる。違っていたら（手順 2 と 4 の間に registry に新しい版が出た）、手順 2 からやり直す
2. 期待する差（2026-12-20 の時点。参考で、基準は REQ-001・REQ-003）:

   | feature（`.devcontainer.json` の id） | 今の lock（`main`） | 上げた後 |
   |---|---|---|
   | `ghcr.io/devcontainers-extra/features/bun:1` | 1.1.0 | 1.1.0（変わらない） |
   | `ghcr.io/devcontainers/features/common-utils:2` | 2.7.1 | 2.7.2 |
   | `ghcr.io/devcontainers/features/git:1` | 1.3.8 | 1.3.8（変わらない） |
   | `ghcr.io/devcontainers/features/github-cli:1` | 1.1.3 | 1.1.3（変わらない） |
   | `ghcr.io/P-manBrown/devcontainer-features/claude-code:1` | 1.0.2 | 1.0.3 |
   | `ghcr.io/P-manBrown/devcontainer-features/claude-mem:1` | 1.0.0 | 1.1.0 |
   | `ghcr.io/P-manBrown/devcontainer-features/codex:3` | 3.0.1 | 3.0.1（変わらない） |
   | `ghcr.io/P-manBrown/devcontainer-features/git-spice:1` | 1.1.0 | 1.1.1 |
   | `ghcr.io/P-manBrown/devcontainer-features/rtk:1` | 1.0.2 | 1.0.3 |

   実装の日に registry へ固定した major の中の新しい版が出ていれば、その版になってよい
3. ブランチ・コミット・PR に入れるもの:
   - ブランチ名は `build/devcontainer-lockfile-upgrade`。PR タイトルの type も `build`（例: `build: upgrade the dev container features to their latest versions`）
   - コミットは目的ごとに分ける。lockfile の作り直しはちょうど 1 つの type `build` のコミット（body に features を最新の版にそろえる理由。lockfile 以外のファイルを含めない）。計画と spec・設計の文書は、それとは別の type `docs` のコミット（1 つ以上。lockfile を含めない）。メッセージは英語で、body 付き
   - PR に入れるファイルは REQ-004 の 4 つだけ。この流れのほかの成果物（`brainstorming/` の下のほかのメモ、factory-run・review-report・implementation-summary など）と、作業木にある関係の無い未追跡のファイル（ほかの作業の spec・計画、`docs/design/`、`.gc-artifacts/`、`.claude/specs/devcontainer-features-upgrade/` の下）は入れない
4. PR の本文: `.github/pull_request_template.md` の節（Summary・Changes・Testing・Related Issues・Related Documents・Notes）を全て、英語で、段落の中で無駄な改行をせずに書く（REQ-007）
5. 確かめ: 下の「確かめ方」

## Behavior Requirements

| ID | 要求 |
|----|------|
| REQ-001 | `.devcontainer-lock.json` を、リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .`（flag 無し）を走らせて作り直す。コミットする lockfile の中身は、作り直した直後に同じ CLI で走らせた `upgrade --workspace-folder . --dry-run` の出力と同じ（終わりの改行を含め、CLI が書いたままで手で直さない） |
| REQ-002 | lock の `ghcr.io/P-manBrown/devcontainer-features/claude-mem:1` の `version` が 1.1.0 以上 |
| REQ-003 | lock の各 feature の `version` が、`.devcontainer.json` で固定したその feature の major の中の最新の版（2026-12-20 の時点では「採る設計 2」の表の「上げた後」の列）。実装の日に、ある feature の固定した major より新しい数字だけの major の tag が ghcr.io に出ていても、この PR では major を上げない。その場合だけ、PR の本文（Notes）に書き、mayor に日本語のメールを 1 通送る。新しい major が無ければメールは送らない |
| REQ-004 | `.devcontainer.json` と `.devcontainer/` の下は変わらない。lockfile の差は feature の `version`・`resolved`・`integrity` の行だけで、feature の並びと字下げは変わらない。PR で変わるファイルは次の 4 つだけ: `.devcontainer-lock.json`、`docs/design/plans/active/devcontainer-lockfile-upgrade.md`、`docs/design/specs/devcontainer-lockfile-upgrade/requirements.md`、`docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md` |
| REQ-005 | ブランチは `main` から `git-spice branch create --no-commit` で切り、名前は `build/devcontainer-lockfile-upgrade`（`chore/devcontainer-features-upgrade` ではない）。ほかの作業のブランチ（`build/devcontainer-git-spice-merge` など）の上に積まない。`main..HEAD` のコミットはこの作業のものだけ。PR は 1 本 |
| REQ-006 | PR のタイトルは COMMIT_CONVENTION に従い type が `build`。lockfile の作り直しはちょうど 1 つの type `build` のコミットで、lockfile だけを含む。文書（計画・requirements・design-candidate）は別の type `docs` のコミット（1 つ以上）で、lockfile を含まない。コミットメッセージ（body 付き）と PR のタイトル・本文は英語 |
| REQ-007 | PR の本文が `.github/pull_request_template.md` の節を全て持つ。Summary に目的と features を最新の版にそろえる理由。Changes に最終の状態（上がった feature と版の前と後の表、`.devcontainer.json` を変えていないこと、PR に入る文書）。Testing に、行った確かめの結果、計画の `Validation and Acceptance` を 1 件ずつ判定した結果と判定したコミットの SHA、この環境では実際の build を確かめられなかったこと。Related Issues は `N/A`。Related Documents は `- ✅ Plan: docs/design/plans/active/devcontainer-lockfile-upgrade.md` と `- Spec: docs/design/specs/devcontainer-lockfile-upgrade/requirements.md`。Notes に人に確かめてほしいこと（R1）と、閉じた PR #30 のやり直しであること |
| REQ-008 | PR の CI（ShellCheck・markdownlint・sync のテスト）が通る |

## Example Mapping

### 規則 1: lockfile は CLI が書いたままで、その時の dry-run と同じ（REQ-001・REQ-003）

- 例 1-1: 作り直した後、`diff <(npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run) .devcontainer-lock.json` → 差が無い
- 例 1-2: 2026-12-20 と同じ registry の状態で作り直す → 5 つの feature（common-utils・claude-code・claude-mem・git-spice・rtk）が「採る設計 2」の表のとおり上がり、bun・git・github-cli・codex は変わらない
- 例 1-3: 実装の日に git-spice の `1.1.2` が出ている → lock の git-spice は 1.1.2 になってよい（dry-run と同じなら基準を満たす）
- 例 1-4: 作り直した後、dry-run の前に registry に新しい版が出て、例 1-1 で差が出る → 手順 2 からやり直し、差が無くなってからコミットする

### 規則 2: claude-mem は 1.1.0 以上（REQ-002）

- 例 2-1: `jq -r '.features["ghcr.io/P-manBrown/devcontainer-features/claude-mem:1"].version' .devcontainer-lock.json` → `1.1.0`（またはそれより新しい 1 系の版）
- 例 2-2: 何かの理由で作り直した lock の claude-mem が 1.0.0 のまま → 基準を満たさない。PR を作らず原因を調べて報告する

### 規則 3: major は上げず、新しい major は知らせる（REQ-003）

- 例 3-1: 実装の日も、どの feature も固定した major が最新の major → `.devcontainer.json` は変えず、mayor へのメールも送らない
- 例 3-2: 実装の日に claude-code の `2` の tag が出ている → lock の claude-code は 1 系の最新のまま。PR の Notes に「claude-code の major 2 が出ているが、この PR では上げない」と書き、mayor に同じことを日本語のメールで 1 通送る

### 規則 4: 変わるのは lockfile の版の行と、決めた 4 つのファイルだけ（REQ-004・REQ-005）

- 例 4-1: `git diff --name-only main...HEAD` → REQ-004 の 4 つのファイルだけ（`brainstorming/` の下のほかのメモ、factory-run.md などは出ない）
- 例 4-2: `git diff main...HEAD -- .devcontainer-lock.json` の `+`・`-` の行 → どれも `"version"`・`"resolved"`・`"integrity"` の行
- 例 4-3: `git diff main...HEAD -- .devcontainer.json .devcontainer/` → 何も出ない
- 例 4-4: `git merge-base HEAD main` → `main` の先端と同じ。`git log --oneline main..HEAD` → この作業のコミットだけ（af038d1 や `build/devcontainer-git-spice-merge` のコミットを含まない）
- 例 4-5: `git branch --show-current` → `build/devcontainer-lockfile-upgrade`

### 規則 5: PR の形は決まりに従う（REQ-006・REQ-007）

- 例 5-1: PR のタイトル `build: upgrade the dev container features to their latest versions` → 満たす。`chore: …` → 満たさない（PR #30 と同じ誤り）
- 例 5-2: `git log --format='%s%n%b' main..HEAD` → lockfile のコミットの件名が `build:` で始まり、文書のコミットの件名が `docs:` で始まり、どちらも英語の body がある
- 例 5-3: PR の本文 → `### Summary`・`### Changes`・`### Testing`・`### Related Issues (Optional)`・`### Related Documents`・`### Notes (Optional)` の節が全てあり、Related Documents の Plan の行にだけ ✅ がある
- 例 5-4: 計画の `Validation and Acceptance` に満たさない項目がある → PR を作らず報告する（skill の決まり）

### 問い

無し（下の Open Questions）。

## Acceptance Criteria

| AC | 基準 | 要求 |
|----|------|------|
| AC1 | `.devcontainer-lock.json` の中身が、作り直した直後の `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` の出力と同じ | REQ-001 |
| AC2 | lock の claude-mem（`ghcr.io/P-manBrown/devcontainer-features/claude-mem:1`）の `version` が 1.1.0 以上 | REQ-002 |
| AC3 | lock の各 feature の `version` が、その feature の固定した major の中の最新の版（2026-12-20 の時点では「採る設計 2」の表のとおり）。`.devcontainer.json` の major は変わっていない。新しい major の tag が出ていた場合だけ、PR の Notes に書かれ、mayor に日本語のメールが 1 通送られている | REQ-003 |
| AC4 | `.devcontainer.json` と `.devcontainer/` の下は変わらない。lockfile の差は `version`・`resolved`・`integrity` の行だけ。PR で変わるファイルは REQ-004 の 4 つだけ | REQ-004 |
| AC5 | ブランチは `main` から切られ、名前は `build/devcontainer-lockfile-upgrade`（`chore/devcontainer-features-upgrade` ではない）。ほかの作業のブランチの上に積まれていない。PR は 1 本 | REQ-005 |
| AC6 | PR のタイトルは COMMIT_CONVENTION に従い type が `build`。コミットの type は lockfile が `build`、文書が `docs`。コミットメッセージと PR のタイトル・本文は英語 | REQ-006 |
| AC7 | PR の本文が template の節を全て持ち、Related Documents に ✅ 付きの Plan 行と Spec 行があり、Testing に計画の `Validation and Acceptance` の判定の結果と判定したコミットの SHA がある | REQ-007 |
| AC8 | PR の CI が通る | REQ-008 |

計画の `Validation and Acceptance` は、この AC1〜AC8 を元に書く（計画の lane が書く）。

### 確かめ方（testing expectations）

実装の lane の中で行う:

- 手順 3: `git diff --name-only` と `git status --short --untracked-files=no` で、作り直した後に変わった追跡中のファイルが `.devcontainer-lock.json` だけであること
- AC1: 例 1-1 の `diff` で差が無いこと
- AC2: 例 2-1 の `jq` で claude-mem の版を見る
- AC3: 例 1-2 のとおり、上がった feature と版を「採る設計 2」の表と比べる。違う版になった feature があれば、dry-run と同じであること（AC1）と、ghcr.io の tag の一覧でその版が固定した major の中の最新であることを確かめる。ghcr.io の各 feature の tag の一覧（匿名の pull token で読める）で、固定した major より新しい数字だけの major の tag が無いことを見る
- AC4: 例 4-1・4-2・4-3 の `git diff` を見る
- AC5: 例 4-4・4-5 の `git merge-base`・`git log`・`git branch` を見る
- AC6: 例 5-2 の `git log` と、PR のタイトルを見る
- AC7: PR を作る前に計画の `Validation and Acceptance` を 1 件ずつ判定し、作った後に例 5-3 のとおり PR の本文の節を見る
- AC8: PR に入れる Markdown（計画・requirements・design-candidate）に、repo の `.markdownlint-cli2.jsonc` で markdownlint をかけて問題が無いこと。PR を作った後、CI の結果を見る

人に頼む（Docker のある所でしかできない。R1）。PR の Testing と Notes に、行った確かめと分けて書く:

- 作り直した lock で dws の Dev Container の像が build できること

### Coverage

| ID | Status | 満たす所 |
|----|--------|----------|
| REQ-001 | covered | 採る設計 1、AC1 |
| REQ-002 | covered | 採る設計 2、AC2 |
| REQ-003 | covered | 採る設計 2・仮定 A1、AC3 |
| REQ-004 | covered | 採る設計 1・3・仮定 A3、AC4 |
| REQ-005 | covered | 採る設計 1・制約 C2・仮定 A2、AC5 |
| REQ-006 | covered | 採る設計 3、AC6 |
| REQ-007 | covered | 採る設計 4、AC7 |
| REQ-008 | covered | 確かめ方、AC8 |

## Out Of Scope

- `.devcontainer.json` の feature の major（`:1`・`:2`・`:3`）や option を変えること（2026-12-20 の時点で新しい major は無い。出ていても REQ-003 のとおり上げない）
- `image`（`javascript-node:1-22-bookworm`）を上げること（依頼は features だけ）
- open の PR（#26・#28・#31 など）の変更をこの PR に入れること、またはその上に積むこと
- PR #31 の `docs/design/` への置き場の移動を、merge される前に先取りすること（merge された後の扱いは R3）
- Gas City の側（Rig のコンテナの設定、claude-mem の feature そのもの）を直すこと
- lock を自動で上げる仕組み（Dependabot・定期の workflow など）を作ること
- 配る先（tascon-backend・tascon-frontend・devcontainer-features）の lockfile を上げること
- 前の試みの残り物（ローカル・リモートのブランチ `chore/devcontainer-features-upgrade`、af038d1、`.claude/specs/devcontainer-features-upgrade/` の下）を使う・PR に入れる・消すこと。片付けるかは人か mayor が決める
- この流れの中で実際にコンテナを build して確かめること（Docker が無い。R1）
- `docs/superpowers/specs/` に spec の写しを作ること（REQ-004 の 4 つのファイルの外になる）

## Open Questions

無し。design-candidate.md の「残る問い・危険」も「人に聞くべき問いは無い」で、design-approval.md も autonomous の基準（残る問いが無い）を満たすと判定している。「最新」に major の更新を含めるかの解釈は、確かめた事実（新しい major の tag が無い）で結果が同じになり、問いにならない（仮定 A1・REQ-003）。

### 危うい点（問いではないが、実装と確かめで気にかけること）

- R1: この環境に Docker が無く、作り直した lock での実際の build を流れの中では確かめられない。PR の Testing と Notes に書き、人のレビューで確かめてもらう（REQ-007）
- R2: 実装の日に registry の版が 2026-12-20 から動いている恐れ。AC1 を「作り直した直後の dry-run と同じ」にしたので、設計の変更は要らない。新しい major が出た場合だけ REQ-003 の扱い
- R3: PR #31 が先に merge されると、dws の計画と spec の置き場が `docs/design/` に変わる。そうなったら、この PR の計画と spec の文書も新しい置き場へ移すかを、その時の決まりに合わせて実装か publish の段で判断する。lockfile の中身には関係しない。→ 2026-12-22: PR #31・#33 が先に merge されたので、`docs/design/` へ移した（計画の Decision Log）
- R4: 今の作業木は前の試みのブランチ `chore/devcontainer-features-upgrade`（af038d1）にあり、ほかの作業の未追跡のファイルも多い。ブランチを切る前に `main` へ移ること（今の HEAD から切ると af038d1 を含んでしまう）と、コミットにはファイルを名指しで足すことを、実装で守る（REQ-004・REQ-005）
