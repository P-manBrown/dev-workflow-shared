# Design candidate: dws の `.devcontainer-lock.json` を全ての features の最新の版に上げる

- Bead: dws-skvc（step `requirements.brainstorm-design`、iteration 1、attempt 1）
- Workflow root: dws-dkj0（superpowers-build）／入力の convoy: dws-c7qa／依頼: dws-0chh（human→mayor のメール mc-wisp-86tlx）
- Approval mode: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）
- Approval status: **approved（autonomous。dws-kp1b、iteration 1、`design-approval.md`）**。承認の根拠は下の「autonomous の承認の根拠」

## Superpowers checklist 1-5 の記録

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | project context の確認 | done | 下の「確かめた文脈」 |
| 2 | Visual Companion | 不要と判断 | 成果物は JSON の lockfile の 15 行の差だけ。見て分かる問いが無いので提案しない |
| 3 | 確かめの問い（1 つずつ） | done（問い無し） | 依頼が方式（devcontainer CLI の upgrade）・範囲（全ての features）・土台（main）を決めている。「最新」の解釈（major を上げるか）は、全ての feature で固定した major より新しい major の tag が無いことを確かめたので問いにならない（下の F3） |
| 4 | 2-3 の方式と推し | done | 下の「方式の比較」（A/B/C/D） |
| 5 | 推す設計を節ごとに提示 | done | 下の「設計」1-4 |

## 求められていること

依頼（dws-0chh の原文）:

> dev-workflow-shared の .devcontainer-lock.json を、全ての features の最新の版に上げる PR を 1 本作ってください（devcontainer CLI の upgrade で lockfile を作り直す形）。理由: lockfile が claude-mem の feature を 1.0.0 に固めており、Gas City の Rig のコンテナ（主のプロセスが root でない）では claude-mem の起動の台本が su で落ちる。1.1.0 で直っている。プロジェクトの環境と Gas City の環境をそろえるため、lockfile はプロジェクトで上げる（人の決定 2026-12-19）。今流れている仕事とは別の、main から切った PR にしてください。

要するに:

1. `.devcontainer-lock.json` を `devcontainer upgrade` で作り直し、全ての features を最新の版にする
2. 中でも claude-mem の feature を 1.1.0 以上にする（Rig のコンテナで起動の台本が su で落ちるのを直す）
3. 1 本の PR にする。今流れている仕事（`build/devcontainer-git-spice-merge` など）とは別に、main から切る

## 確かめた文脈

- F1: dws の Dev Container の設定は根の `.devcontainer.json`（`.devcontainer/devcontainer.json` ではない）。lockfile は根の `.devcontainer-lock.json`。`git log` ではどちらも e53f331（chore: add the dev container and code owners）からあとは変わっていない
- F2: `.devcontainer.json` の features と、今の lock の版:

  | feature（`.devcontainer.json` の id） | 今の lock | 2026-12-20 の `upgrade --dry-run` |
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

- F3: ghcr.io の tag の一覧（2026-12-20、匿名の pull token で読んだ）で、数字だけの major の tag は common-utils が `1`・`2`、codex が `1`・`2`・`3`、ほかは `1` だけ。どの feature も `.devcontainer.json` で固定した major が最新の major。だから「固定した major の中の最新」と「全体の最新」は同じで、`.devcontainer.json` の major を変える必要が無い
- F4: devcontainer CLI（`@devcontainers/cli` 0.93.0 を `npx -y` で取った）の `upgrade` は Docker 無しで動く（この環境には `docker` も `devcontainer` も無い）。一時のディレクトリに `.devcontainer.json` と `.devcontainer-lock.json` を写して試した:
  - `upgrade --workspace-folder <dir> --dry-run` は新しい lock を stdout に出す（上の表の右の列）
  - `upgrade --workspace-folder <dir>`（dry-run 無し）は、dry-run の出力と同じ中身を lockfile に書き、終わりの改行も残す。`.devcontainer.json` は変えない
  - 今の lock との差は 5 つの feature の `version`・`resolved`・`integrity` の 3 行ずつ（diff の行で 30）。lockfile の形（2 空白の字下げ、feature の並び）は変わらない
- F5: 流れている仕事 `devcontainer-post-create-setup`（ブランチ `build/devcontainer-git-spice-merge`、main の上には積まれていない）は `.devcontainer.json` に Local Feature `./.devcontainer/gh-git-credential` を 1 行足す。その要求 REQ-005 / AC5 は「`.devcontainer-lock.json` は変わらない」。そのブランチの `.devcontainer.json` で `upgrade --dry-run` を試しても、lock に `gh-git-credential` は出ない（Local Feature は lock に入らない）。だからこの PR とその PR は同じファイルに触れず、どちらが先に merge されても lock を作り直す必要が無い
- F6: CI（`.github/workflows/ci.yml`・`sync.yml`）は ShellCheck・markdownlint・sync のテスト。JSON の lockfile を見る検査は無い
- F7: dws の決まり（`git-spice-workflow` skill）: 他の作業に依存しない作業は main から切って別のスタックにする。`chore` を何でもの受け皿にせず、技術的な性質に合う type を使う。dws の PR には、その作業の計画と spec の文書も入れる（devcontainer-post-create-setup の REQ-005 が PR #10 に倣ってそうしている）
- F8: AGENTS.md の「既存の仕組みを変える前に過去の記録を確かめる」: lockfile を上げた過去の記録は dws に無い（`git log -- .devcontainer-lock.json` は e53f331 だけ）。過去に試して捨てた方式も無い

## 制約

- C1: 方式は devcontainer CLI の `upgrade` で lockfile を作り直すこと（依頼の指定）
- C2: PR は 1 本。今流れている仕事とは別に、main から切る（依頼の指定。F5 のとおりファイルも重ならない）
- C3: AGENTS.md の「外科的変更」: 変えるのは lockfile だけ。`.devcontainer.json`・`image`・`.devcontainer/` の下は変えない
- C4: この環境には Docker が無いので、作り直した lock で実際にコンテナを build して確かめることはできない

## しないこと（non-goals）

- `.devcontainer.json` の feature の major（`:1`・`:2`・`:3`）や option を変えること（F3 のとおり新しい major が無い）
- `image`（`javascript-node:1-22-bookworm`）を上げること（依頼は features だけ）
- 流れている仕事 `devcontainer-post-create-setup` の変更（Local Feature、`postCreateCommand.sh`）をこの PR に入れること、またはその上に積むこと
- Gas City の側（Rig のコンテナの設定、claude-mem の feature そのもの）を直すこと。claude-mem の起動の台本の修正は 1.1.0 で済んでいる（依頼の前提）
- lock を自動で上げる仕組み（Dependabot・定期の workflow など）を作ること（依頼に無い）

## 方式の比較

| 方式 | 中身 | 良い点 | 悪い点 |
|---|---|---|---|
| **A（推し）** | `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .`（版は「設計 1」のとおり固定） を flag 無しで 1 回走らせ、作り直した `.devcontainer-lock.json` だけをコミットする | 依頼の方式そのもの（C1）。全ての feature を一度に最新にする。`.devcontainer.json` を変えない（F4）。Docker が要らない（F4） | 作り直す日によって版が変わりうる（受け入れの基準を「その時の dry-run と同じ」にして吸収する） |
| B | claude-mem の項だけを手で 1.1.0 の digest に書き換える | 差が最小 | 依頼の「全ての features」「CLI の upgrade で作り直す」に反する。digest を手で写すので誤りやすい |
| C | `upgrade --feature <id> --target-version <major>` を feature ごとに走らせる | major も動かせる | `.devcontainer.json` を書き換える（C3 に反する）。F3 のとおり新しい major が無いので得が無い |
| D | lock を消して `devcontainer build`／`up` で作り直させる | 実際の build も同時に確かめられる | Docker が要る（C4）。build の副作用が大きい |

推しは A。依頼が方式を決めていて、F3・F4 で A が依頼の結果（全ての feature が最新、claude-mem が 1.1.0）をそのまま出すことを確かめた。

## 設計

### 1. 作り直す手順

1. main から作業のブランチを切る（土台は main。`build/devcontainer-git-spice-merge` などの上には積まない。C2・F5・F7）
2. リポジトリの根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を走らせる。版は F4 で確かめた 0.93.0 に固定する（CLI の版で lock の書き方が変わる偶然を避けるため。実装の時にもっと新しい CLI があっても、依頼は lock の中身なので 0.93.0 で足りる）
3. 変わったのが `.devcontainer-lock.json` だけであることを `git status` で確かめる（`.devcontainer.json` は変わらない。F4）
4. 同じ CLI の `upgrade --workspace-folder . --dry-run` の出力と、作り直した lockfile が同じであることを確かめる（作り直したあとに registry に新しい版が出ていないことの確かめ）

### 2. 期待する差（2026-12-20 の時点）

- 5 つの feature が上がる: common-utils 2.7.1→2.7.2、claude-code 1.0.2→1.0.3、**claude-mem 1.0.0→1.1.0**、git-spice 1.1.0→1.1.1、rtk 1.0.2→1.0.3
- bun・git・github-cli・codex は変わらない
- 実装の日に registry へ新しい版が出ていれば、その版になってよい（基準は手順 4 の dry-run と同じであること）。ただし claude-mem は 1.1.0 以上でなければならない

### 3. ブランチ・コミット・PR

- コミットの type は `build`（Dev Container の外の依存の版の固定を変える。F7 の「`chore` を受け皿にしない」）。例: `build: upgrade the dev container features to their latest versions`
- PR に入れるのは `.devcontainer-lock.json` と、この作業の計画と spec の文書（`.claude/plans/active/devcontainer-features-upgrade.md` と `.claude/specs/devcontainer-features-upgrade/` の下）だけ。main の作業ツリーにある関係の無い未追跡のファイル（ほかの作業の spec・計画、`docs/design/`）は入れない
- PR の本文に、上がった feature と版の表、claude-mem 1.1.0 が要る理由（Rig のコンテナで起動の台本が su で落ちる）、実際の build はこの環境ではできなかったこと（下の R1）を書く

### 4. 確かめ

- 手順 3・4 の確かめ（変わったファイルと dry-run との一致）
- `git diff main -- .devcontainer-lock.json` で、変わったのが feature の `version`・`resolved`・`integrity` の行だけであること
- CI（ShellCheck・markdownlint・sync のテスト）が PR で通ること。markdownlint は PR に入る計画と spec の文書にかかる
- 実際のコンテナの build と、Rig のコンテナでの claude-mem の起動は、人に頼む（R1）

## 受け入れの基準

- AC1: `.devcontainer-lock.json` の中身が、PR を作る時の `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` の出力と同じ
- AC2: lock の claude-mem（`ghcr.io/P-manBrown/devcontainer-features/claude-mem:1`）の `version` が 1.1.0 以上
- AC3: lock の各 feature の `version` が、その feature の固定した major の中の最新の版（2026-12-20 の時点では「設計 2」の表のとおり）
- AC4: `.devcontainer.json` と `.devcontainer/` の下は変わらない。PR で変わるファイルは `.devcontainer-lock.json` と、この作業の計画と spec の文書だけ
- AC5: ブランチは main から切られ、ほかの流れている作業のブランチの上に積まれていない。PR は 1 本
- AC6: PR の CI が通る

## 仮定

- A1: 「全ての features の最新の版」は、`.devcontainer.json` で固定した major の中の最新と読む。F3 のとおり、2026-12-20 の時点ではこれが全体の最新と同じなので、どちらに読んでも結果は変わらない。実装の日までに新しい major の tag が出ていたら、major を上げるのは `.devcontainer.json` を変える別の判断になるので、この PR では上げずに PR の本文と mayor へのメールで知らせる
- A2: City の規則 1（土台が merge されていない間は、きょうだいの作業をその上に積む）より、人の明示の指定（「今流れている仕事とは別の、main から切った PR」）が優先する。F5 のとおりファイルも重ならないので、積まなくても衝突しない

## 残る問い・危険

- 人に聞くべき問いは無い
- R1: この環境には Docker が無いので（C4）、作り直した lock での実際の build と、Gas City の Rig のコンテナでの claude-mem 1.1.0 の起動は確かめられない。PR の本文に書き、人のレビューで確かめてもらう
- R2: 実装の日に registry の版が 2026-12-20 から動いている恐れ。AC1 を「その時の dry-run と同じ」にしたので、設計の変更は要らない（A1 の新しい major の場合だけ別の扱い）

## autonomous の承認の根拠

- 依頼が方式（devcontainer CLI の upgrade）・範囲（全ての features）・土台（main から切った 1 本の PR）をすべて指定している
- 唯一の解釈の余地（「最新」に major の更新を含めるか）は、F3 の事実で結果が同じになり、問いにならない
- 推しの方式 A が依頼の結果をそのまま出すことを、F4 で一時のディレクトリで実際に走らせて確かめた（Docker 無しで動く、`.devcontainer.json` を変えない、claude-mem が 1.1.0 になる）
- 流れている仕事との衝突が無いことを F5 で確かめた
- 自分で作った答えは無い。仮定 A1・A2 は、どちらも確かめた事実と人の指定から決まる
