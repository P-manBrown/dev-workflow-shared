# Design approval: dws の `.devcontainer-lock.json` を全ての features の最新の版に上げる

- Bead: dws-kp1b（step `requirements.confirm-design-approval`、iteration 1、attempt 1）
- Workflow root: dws-dkj0（superpowers-build）／依頼: dws-0chh
- Design candidate: `.claude/specs/devcontainer-features-upgrade/brainstorming/design.md`（dws-skvc が書いた）
- Approval mode: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）。interactive の人へのメールの gate は使わない
- Verdict: **done（approved）**

## autonomous の承認の基準と照らし合わせ

| 基準 | 結果 | 根拠 |
|---|---|---|
| 残る問いが無い | 満たす | 「残る問い・危険」は「人に聞くべき問いは無い」。R1（Docker が無く実際の build を確かめられない）と R2（registry の版が動く恐れ）は問いではなく危険で、扱い（PR の本文に書いて人のレビューで確かめる／AC1 を「その時の dry-run と同じ」にする）が決まっている |
| placeholder が無い | 満たす（1 か所を整えた） | 推しの方式 A の表の行に `@devcontainers/cli@<版>` があったが、「設計 1」が 0.93.0 に固定しているので、表の行を `@0.93.0` に合わせた（中身の変更ではない）。ほかの `<dir>`・`<id>`・`<major>` は、確かめた事実の中の一時のディレクトリの書き方と、採らなかった方式 C の一般の形で、決めるべき値ではない |
| 要求を作らずに進められる文脈がある | 満たす | 依頼が方式（devcontainer CLI の upgrade）・範囲（全ての features）・土台（main から切った 1 本の PR）を指定している。「最新」の解釈は F3（新しい major の tag が無い）で結果が同じ。方式 A が Docker 無しで動き `.devcontainer.json` を変えないことは F4 で実際に走らせて確かめてある。流れている仕事とファイルが重ならないことは F5 |

## 承認した設計の要点

- `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を flag 無しで 1 回走らせ、作り直した `.devcontainer-lock.json` をコミットする
- 2026-12-20 の時点で上がるのは 5 つ: common-utils 2.7.2、claude-code 1.0.3、claude-mem 1.1.0、git-spice 1.1.1、rtk 1.0.3。bun・git・github-cli・codex は変わらない
- ブランチは main から切り、流れている仕事の上に積まない。PR は 1 本。入るのは lockfile と、この作業の計画と spec の文書だけ。コミットの type は `build`
- 受け入れの基準は AC1〜AC6（中でも AC1: lock がその時の dry-run の出力と同じ、AC2: claude-mem が 1.1.0 以上、AC4: `.devcontainer.json` と `.devcontainer/` の下は変わらない）
- 実際の build と、Rig のコンテナでの claude-mem の起動は人のレビューで確かめてもらう（R1）

## 次の段への注意

- 実装の日に新しい major の tag が出ていたら、この PR では major を上げず、PR の本文と mayor へのメールで知らせる（設計の仮定 A1）
- main の作業ツリーにある関係の無い未追跡のファイル（ほかの作業の spec・計画、`docs/design/`）は PR に入れない（設計 3）
