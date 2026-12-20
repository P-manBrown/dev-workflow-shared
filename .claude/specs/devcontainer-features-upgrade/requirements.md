---
schema: gc.build.requirements.v1
workflow:
  id: dws-dkj0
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
    - path: .claude/specs/devcontainer-features-upgrade/brainstorming/design.md
      hash: sha256:566126ef020138afc4974a203d79935678407d49038c2fff00223c4413af7872
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: .claude/specs/devcontainer-features-upgrade/brainstorming/design-approval.md
      hash: sha256:54c6b62b52c198d21c5f2ae9d680cba870347c6d20509a27d4bb544360b60a7e
    - path: beads/dws-0chh
      hash: bead:dws-0chh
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

# Requirements: dws の `.devcontainer-lock.json` を全ての features の最新の版に上げる

- Workflow root: dws-dkj0（superpowers-build）／入力の convoy: dws-c7qa／依頼: dws-0chh（human→mayor のメール mc-wisp-86tlx）
- 元の設計: `.claude/specs/devcontainer-features-upgrade/brainstorming/design.md`（iteration 1、autonomous で承認。判定は同じ所の `design-approval.md`）
- 書いた lane: dws-vowz（`requirements.write-requirements-spec`、written-spec loop の iteration 1、attempt 1）
- 写し: `docs/superpowers/specs/` には写さない。dws に `docs/superpowers/` は無く、実装は `main` から切った別のブランチで行うので、この lane が `main` の作業木に文書を足すのは安全でない。正本はこのファイル（`gc.build.requirements_path`）だけ

## Problem Statement

dws（dev-workflow-shared）の `.devcontainer-lock.json` は、作られた e53f331 から一度も上げられておらず、claude-mem の feature を 1.0.0 に固めている。Gas City の Rig のコンテナ（主のプロセスが root でない）では、claude-mem 1.0.0 の起動の台本が su で落ちる。1.1.0 で直っている。プロジェクトの環境と Gas City の環境をそろえるため、lockfile はプロジェクトの側で上げると人が決めた（2026-12-19）。

### 依頼の原文（dws-0chh）

> dev-workflow-shared の .devcontainer-lock.json を、全ての features の最新の版に上げる PR を 1 本作ってください（devcontainer CLI の upgrade で lockfile を作り直す形）。理由: lockfile が claude-mem の feature を 1.0.0 に固めており、Gas City の Rig のコンテナ（主のプロセスが root でない）では claude-mem の起動の台本が su で落ちる。1.1.0 で直っている。プロジェクトの環境と Gas City の環境をそろえるため、lockfile はプロジェクトで上げる（人の決定 2026-12-19）。今流れている仕事とは別の、main から切った PR にしてください。

### 制約

- C1: 方式は devcontainer CLI の `upgrade` で lockfile を作り直すこと（依頼の指定）
- C2: PR は 1 本。今流れている仕事とは別に、`main` から切る（依頼の指定）
- C3: AGENTS.md の「外科的変更」: Dev Container の振る舞いのために変えるのは `.devcontainer-lock.json` だけ。`.devcontainer.json`・`image`・`.devcontainer/` の下は変えない
- C4: 実装の lane の環境には Docker が無い。作り直した lock で実際にコンテナを build して確かめることは lane ではできない

### 仮定（文脈で決まり、人に問わなかった点）

- A1: 「全ての features の最新の版」は、`.devcontainer.json` で固定した major の中の最新と読む。2026-12-20 の時点では、どの feature も固定した major が ghcr.io の最新の major なので（design.md の F3）、どちらに読んでも結果は同じ。実装の日までに新しい major の tag が出ていたら、major を上げるのは `.devcontainer.json` を変える別の判断になるので、この PR では上げない（REQ-008）
- A2: City の規則 1（土台が merge されていない間は、きょうだいの作業をその上に積む）より、人の明示の指定（「今流れている仕事とは別の、main から切った PR」）が優先する。流れている仕事 `devcontainer-post-create-setup` は `.devcontainer.json` に Local Feature を 1 行足すだけで、Local Feature は lock に入らないので（design.md の F5）、積まなくてもファイルは重ならない

## W6H

| 問い | 答え |
|------|------|
| Who（誰が使うか） | dws の Dev Container で作業する人と、Gas City の Rig のコンテナで動く agent |
| Whom（誰のためか） | Rig のコンテナ（主のプロセスが root でない）で claude-mem を起動したい agent と、その環境をプロジェクトの環境とそろえたい人 |
| What（何を変えるか） | `.devcontainer-lock.json` を devcontainer CLI の `upgrade` で作り直し、全ての features を固定した major の中の最新にする（claude-mem は 1.1.0 以上） |
| When（いつ効くか） | 次にこの lock で Dev Container の像を build したとき（City がコンテナを作り直すときを含む） |
| Where（どこを変えるか） | リポジトリの根の `.devcontainer-lock.json` だけ。ほかに PR に入るのは、この作業の計画と spec の文書 |
| Why（なぜ） | claude-mem 1.0.0 の起動の台本が Rig のコンテナで su で落ちるのを、1.1.0 で直すため。ほかの features も古いまま固まっているので、依頼のとおり全てを一度に最新にする |
| How（どう作るか） | 方式 A: `main` から切ったブランチで、リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を flag 無しで 1 回走らせ、作り直した lockfile をコミットする |

## User Stories

- US-1: Gas City の Rig のコンテナで動く agent として、claude-mem が起動の台本で su に落ちずに起動してほしい。Rig のコンテナでも記憶の仕組みを使えるようにするため（REQ-002）
- US-2: dws の保守者として、lockfile の全ての features が最新の版に固定されていてほしい。プロジェクトの Dev Container と Gas City の環境が同じ版で動くようにするため（REQ-001・REQ-003）
- US-3: PR をレビューする人として、どの feature がどの版に上がったか、claude-mem 1.1.0 が要る理由、lane で確かめられなかったことを PR 本文で知りたい。実際の build を自分で確かめる所を見落とさないため（REQ-007）
- US-4: 流れている仕事 `devcontainer-post-create-setup` の作者として、この PR が自分のブランチと別に `main` から切られ、同じファイルに触れないでほしい。どちらが先に merge されても作り直しが要らないようにするため（REQ-004・REQ-005）

## Technical Stories

- TS-1: 実装者として、devcontainer CLI の版を 0.93.0 に固定して走らせたい。CLI の版で lock の書き方が変わる偶然を避け、設計で確かめた振る舞い（Docker 無しで動く、`.devcontainer.json` を変えない、終わりの改行を残す）と同じ結果を得るため（REQ-001）
- TS-2: 実装者として、作り直した lockfile を同じ CLI の `--dry-run` の出力と比べたい。作り直した後に registry に新しい版が出ていないことを確かめるため（REQ-001）
- TS-3: 実装者として、`.devcontainer.json` の feature の major と option を変えずに済ませたい。`upgrade --feature … --target-version …` は `.devcontainer.json` を書き換えるので使わない（REQ-004・REQ-008）

### 採る設計（design.md の「設計」1-4 の要約）

1. 作り直す手順:
   1. `main` から作業のブランチを切る（`build/devcontainer-git-spice-merge` などの上には積まない）
   2. リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を flag 無しで走らせる
   3. `git status` で、変わったのが `.devcontainer-lock.json` だけであることを確かめる
   4. 同じ CLI の `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` の出力と、作り直した lockfile が同じであることを確かめる。違っていたら（手順 2 と 4 の間に registry に新しい版が出た）、手順 2 からやり直す
2. 期待する差（2026-12-20 の時点。参考で、基準は REQ-001）:

   | feature | 今の lock | 上げた後 |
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
3. ブランチ・コミット・PR: コミットの type は `build`（例: `build: upgrade the dev container features to their latest versions`）。PR に入れるのは `.devcontainer-lock.json` と、この作業の計画と spec の文書だけ。PR 本文に REQ-007 の 3 点を書く
4. 確かめ: 下の「確かめ方」

## Behavior Requirements

| ID | 要求 |
|----|------|
| REQ-001 | `.devcontainer-lock.json` を、リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .`（flag 無し）を走らせて作り直す。コミットする lockfile の中身は、作り直した直後に同じ CLI で走らせた `upgrade --workspace-folder . --dry-run` の出力と同じ（終わりの改行を含め、CLI が書いたままで手で直さない） |
| REQ-002 | lock の `ghcr.io/P-manBrown/devcontainer-features/claude-mem:1` の `version` が 1.1.0 以上 |
| REQ-003 | lock の各 feature の `version` が、`.devcontainer.json` で固定したその feature の major の中の最新の版（2026-12-20 の時点では「採る設計 2」の表の「上げた後」の列） |
| REQ-004 | `.devcontainer.json` と `.devcontainer/` の下は変わらない。lockfile の差は feature の `version`・`resolved`・`integrity` の行だけで、feature の並びと字下げは変わらない。PR で変わるファイルは `.devcontainer-lock.json` と、この作業の計画と spec の文書（`.claude/plans/active/devcontainer-features-upgrade.md` と `.claude/specs/devcontainer-features-upgrade/` の下）だけ。`main` の作業木にある関係の無い未追跡のファイル（ほかの作業の spec・計画、`docs/design/`）は入れない |
| REQ-005 | ブランチは `main` から切り、流れている作業のブランチ（`build/devcontainer-git-spice-merge` など）の上に積まない。PR は 1 本 |
| REQ-006 | PR の CI（ShellCheck・markdownlint・sync のテスト）が通る |
| REQ-007 | コミットの type は `build`。PR 本文に (1) 上がった feature と版（前と後）の表、(2) claude-mem 1.1.0 以上が要る理由（Rig のコンテナで起動の台本が su で落ちる）、(3) lane では実際の build と Rig のコンテナでの claude-mem の起動を確かめられなかったので人に確かめてほしいこと、を書く |
| REQ-008 | 実装の日に、ある feature の固定した major より新しい major の tag が ghcr.io に出ていても、この PR では `.devcontainer.json` の major を上げない。その場合は PR 本文に書き、mayor に日本語のメールを 1 通送って知らせる。新しい major が出ていなければ、何もしない（メールも送らない） |

## Example Mapping

### 規則 1: lockfile は CLI が書いたままで、その時の dry-run と同じ（REQ-001・REQ-003）

- 例 1-1: 作り直した後、`diff <(npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run) .devcontainer-lock.json` → 差が無い
- 例 1-2: 2026-12-20 と同じ registry の状態で作り直す → 5 つの feature（common-utils・claude-code・claude-mem・git-spice・rtk）が「採る設計 2」の表のとおり上がり、bun・git・github-cli・codex は変わらない
- 例 1-3: 実装の日に git-spice の `1.1.2` が出ている → lock の git-spice は 1.1.2 になってよい（dry-run と同じなら基準を満たす）
- 例 1-4: 作り直した後、dry-run の前に registry に新しい版が出て、例 1-1 で差が出る → 手順 2 からやり直し、差が無くなってからコミットする

### 規則 2: claude-mem は 1.1.0 以上（REQ-002）

- 例 2-1: `jq -r '.features["ghcr.io/P-manBrown/devcontainer-features/claude-mem:1"].version' .devcontainer-lock.json` → `1.1.0`（またはそれより新しい 1 系の版）
- 例 2-2: 何かの理由で作り直した lock の claude-mem が 1.0.0 のまま → 基準を満たさない。PR を作らず原因を調べる

### 規則 3: 変わるのは lockfile の版の行と、この作業の文書だけ（REQ-004・REQ-005）

- 例 3-1: `git diff --name-only main...HEAD` → `.devcontainer-lock.json`、`.claude/plans/active/devcontainer-features-upgrade.md`、`.claude/specs/devcontainer-features-upgrade/` の下のファイルだけ
- 例 3-2: `git diff main...HEAD -- .devcontainer-lock.json` の `+`・`-` の行 → どれも `"version"`・`"resolved"`・`"integrity"` の行
- 例 3-3: `git diff main...HEAD -- .devcontainer.json .devcontainer/` → 何も出ない
- 例 3-4: `git merge-base HEAD main` → `main` の先端と同じ（`build/devcontainer-git-spice-merge` の commit を含まない）

### 規則 4: major は上げず、新しい major は知らせる（REQ-008）

- 例 4-1: 実装の日も、どの feature も固定した major が最新の major → `.devcontainer.json` は変えず、mayor へのメールも送らない
- 例 4-2: 実装の日に claude-code の `2` の tag が出ている → lock の claude-code は 1 系の最新のまま。PR 本文に「claude-code の major 2 が出ているが、この PR では上げない」と書き、mayor に同じことを日本語のメールで 1 通送る

### 問い

無し（下の Open Questions）。

## Acceptance Criteria

| AC | 基準 | 要求 |
|----|------|------|
| AC1 | `.devcontainer-lock.json` の中身が、作り直した直後の `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` の出力と同じ | REQ-001 |
| AC2 | lock の claude-mem（`ghcr.io/P-manBrown/devcontainer-features/claude-mem:1`）の `version` が 1.1.0 以上 | REQ-002 |
| AC3 | lock の各 feature の `version` が、その feature の固定した major の中の最新の版（2026-12-20 の時点では「採る設計 2」の表のとおり） | REQ-003 |
| AC4 | `.devcontainer.json` と `.devcontainer/` の下は変わらない。lockfile の差は `version`・`resolved`・`integrity` の行だけ。PR で変わるファイルは `.devcontainer-lock.json` と、この作業の計画と spec の文書だけ | REQ-004 |
| AC5 | ブランチは `main` から切られ、ほかの流れている作業のブランチの上に積まれていない。PR は 1 本 | REQ-005 |
| AC6 | PR の CI が通る | REQ-006 |
| AC7 | コミットの type が `build` で、PR 本文に版の表・claude-mem 1.1.0 が要る理由・人に頼む確かめが書かれている | REQ-007 |
| AC8 | `.devcontainer.json` の major が変わっていない。新しい major の tag が出ていた場合だけ、PR 本文に書かれ、mayor に日本語のメールが 1 通送られている | REQ-008 |

### 確かめ方（testing expectations）

lane の中で行う:

- 手順 3: `git status --short` で、作り直した後に変わったのが `.devcontainer-lock.json` だけであること
- 手順 4（AC1）: 例 1-1 の `diff` で差が無いこと
- AC2: 例 2-1 の `jq` で claude-mem の版を見る
- AC3: 例 1-2 のとおり、上がった feature と版を「採る設計 2」の表と比べる。違う版になった feature があれば、dry-run と同じであること（AC1）と、ghcr.io の tag の一覧でその版が固定した major の中の最新であることを確かめる
- AC4: 例 3-1・3-2・3-3 の `git diff` を見る
- AC5: 例 3-4 の `git merge-base` を見る
- AC8: ghcr.io の各 feature の tag の一覧（匿名の pull token で読める）で、固定した major より新しい数字だけの major の tag が無いことを見る
- markdownlint を PR に入れる Markdown（計画と spec の文書）にかける
- AC6: PR を作った後、CI の結果を見る

人に頼む（Docker のある所でしかできない。R1）。PR の Testing に、行った確かめと分けて書く:

- 作り直した lock で dws の Dev Container の像が build できること
- Gas City の Rig のコンテナ（主のプロセスが root でない）で、claude-mem が起動の台本で su に落ちずに起動すること

### Coverage

| ID | Status | 満たす所 |
|----|--------|----------|
| REQ-001 | covered | 採る設計 1、AC1 |
| REQ-002 | covered | 採る設計 2、AC2 |
| REQ-003 | covered | 採る設計 2、AC3 |
| REQ-004 | covered | 採る設計 1・3、AC4 |
| REQ-005 | covered | 制約 C2・仮定 A2、AC5 |
| REQ-006 | covered | 確かめ方、AC6 |
| REQ-007 | covered | 採る設計 3、AC7 |
| REQ-008 | covered | 仮定 A1、AC8 |

## Out Of Scope

- `.devcontainer.json` の feature の major（`:1`・`:2`・`:3`）や option を変えること（2026-12-20 の時点で新しい major は無い。出ていても REQ-008 のとおり上げない）
- `image`（`javascript-node:1-22-bookworm`）を上げること（依頼は features だけ）
- 流れている仕事 `devcontainer-post-create-setup` の変更（Local Feature `gh-git-credential`、`postCreateCommand.sh`）をこの PR に入れること、またはその上に積むこと
- Gas City の側（Rig のコンテナの設定、claude-mem の feature そのもの）を直すこと。起動の台本の修正は claude-mem 1.1.0 で済んでいる
- lock を自動で上げる仕組み（Dependabot・定期の workflow など）を作ること
- 配る先（tascon-backend・tascon-frontend・devcontainer-features）の lockfile を上げること
- lane の中で実際にコンテナを build して確かめること（Docker が無い。R1）

## Open Questions

無し。design.md の「残る問い・危険」も「人に聞くべき問いは無い」で、「最新」に major の更新を含めるかの解釈は、確かめた事実（新しい major の tag が無い）で結果が同じになり、問いにならない（仮定 A1・REQ-008）。

### 危うい点（問いではないが、実装と確かめで気にかけること）

- R1: 実装の lane の環境に Docker が無く、作り直した lock での実際の build と、Rig のコンテナでの claude-mem 1.1.0 の起動を lane では確かめられない。PR 本文に書き、人のレビューで確かめてもらう（REQ-007）
- R2: 実装の日に registry の版が 2026-12-20 から動いている恐れ。AC1 を「作り直した直後の dry-run と同じ」にしたので、設計の変更は要らない。新しい major が出た場合だけ REQ-008 の扱い
