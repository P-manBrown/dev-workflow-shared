---
schema: gc.build.plan.v1
workflow:
  id: dws-77k5
  formula: superpowers-build
methodology:
  pack: superpowers
  name: superpowers-writing-plans
producer:
  formula: superpowers-build
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/devcontainer-lockfile-upgrade/requirements.md
      hash: sha256:a34e53929285ef88c5c0b8befce2073283d351b85f4dd42fbced7f2b16aaa48f
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md
      hash: sha256:ac1520cd9ac1690799a8f14d46fd6d8fab8843186bc571abfe292b7dfefbef35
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

# dws の `.devcontainer-lock.json` を全ての features の最新の版に上げる（やり直し）実装計画

Spec: docs/design/specs/devcontainer-lockfile-upgrade/requirements.md

> **実装の lane へ:** 下の `### Task 1` は decompose で 1 つの実装の bead になる。Task は formula の prepare-worktree の手順が用意した item の worktree（source anchor の `work_dir`。`origin/main` の先端で detached）で行い、ブランチは作らない。ブランチの作成・計画と spec の文書のコミット・push・PR の作成は formula の publish の段の仕事で、Task には無い。各 Step は checkbox（`- [ ]`）で追う。provider の subagent は使わない。

**Goal:** `.devcontainer-lock.json` を devcontainer CLI 0.93.0 の `upgrade` で作り直し、全ての features を `.devcontainer.json` で固定した major の中の最新の版（claude-mem は 1.1.0 以上）に固定する。

**Architecture:** 変えるのは lockfile だけ。item の worktree の根で `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を flag 無しで 1 回走らせ、CLI が書いたままの lockfile を、同じ CLI の `--dry-run` の出力・ghcr.io の tag の一覧・`origin/main` との差で確かめ、type `build` のコミット 1 つにする。publish の段が `main` から `build/devcontainer-lockfile-upgrade` を切り、文書の `docs` のコミットの後にこのコミットを載せて PR を 1 本作る。

**Tech Stack:** devcontainer CLI 0.93.0（`npx` で走らせる。Docker は要らない）、jq、curl（ghcr.io の匿名の pull token）、git-spice 0.33、markdownlint-cli2

---

## Summary

dws（dev-workflow-shared）の `.devcontainer-lock.json` を全ての features の最新の版に上げる。依頼は dws-9kju（閉じた PR #30・root dws-dkj0 のやり直し）、workflow root は dws-77k5。設計は `docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md`（autonomous で承認）、要求は Spec の行の `requirements.md`（REQ-001〜REQ-008。番号は設計の AC1〜AC8 と同じ）。

- 実装の Task は 1 つ（Task 1: lockfile の作り直しと確かめと `build` のコミット）。source の変更はこのファイル 1 つだけで、ほかに分ける仕事が無いため
- ブランチは publish の段が `main` から `git-spice branch create --no-commit --target main build/devcontainer-lockfile-upgrade` で切る（root に `gc.var.base_branch` は無いので `main`。REQ-005）。PR に入るのは lockfile と、publish の段が入れる 3 つの文書だけ（REQ-004。design-candidate の置き場は Decision Log の 1 件目）
- lane には Docker が無いので、作り直した lock で実際に像を build することは確かめられない。PR の Testing と Notes で人に頼む（requirements の R1）
- 計画を書くとき（2026-12-21）に、`origin/main`（32d5c24）の一時の clone で手順を一通り試した。dry-run と作り直した lockfile は設計の表と同じで、前の試み af038d1 の lockfile ともバイト単位で同じだった。Task 1 の Expected はその結果

再開する人へ: 「Proposed Implementation」の Task 1 の、checkbox の付いていない最初の Step から再開する。決めたことは「Decision Log」にある。

## Current System

`origin/main`（32d5c24）の状態（この計画を書くときに一時の clone で確かめた）。

- `.devcontainer.json`（根）: `image` は `mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm`。features は 9 つで、それぞれ major を固定している（`bun:1`・`common-utils:2`・`git:1`・`github-cli:1`・`claude-code:1`・`claude-mem:1`・`codex:3`・`git-spice:1`・`rtk:1`）。コメントの無い JSON で、`jq` で読める
- `.devcontainer-lock.json`（根、49 行）: 作られた e53f331 から上げられていない。features は `version`・`resolved`・`integrity` の 3 行を持つ
- 2026-12-21 の時点の版（`npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` と ghcr.io の tag の一覧で確かめた）:

| feature（`.devcontainer.json` の id） | 今の lock（`main`） | 上げた後（dry-run） | ghcr.io の最新の major |
|---|---|---|---|
| `ghcr.io/devcontainers-extra/features/bun:1` | 1.1.0 | 1.1.0（変わらない） | 1 |
| `ghcr.io/devcontainers/features/common-utils:2` | 2.7.1 | 2.7.2 | 2 |
| `ghcr.io/devcontainers/features/git:1` | 1.3.8 | 1.3.8（変わらない） | 1 |
| `ghcr.io/devcontainers/features/github-cli:1` | 1.1.3 | 1.1.3（変わらない） | 1 |
| `ghcr.io/P-manBrown/devcontainer-features/claude-code:1` | 1.0.2 | 1.0.3 | 1 |
| `ghcr.io/P-manBrown/devcontainer-features/claude-mem:1` | 1.0.0 | 1.1.0 | 1 |
| `ghcr.io/P-manBrown/devcontainer-features/codex:3` | 3.0.1 | 3.0.1（変わらない） | 3 |
| `ghcr.io/P-manBrown/devcontainer-features/git-spice:1` | 1.1.0 | 1.1.1 | 1 |
| `ghcr.io/P-manBrown/devcontainer-features/rtk:1` | 1.0.2 | 1.0.3 | 1 |

- `upgrade`（flag 無し）は lockfile だけを書き換え、`.devcontainer.json` は変えない。変わる行は上がった 5 つの feature の `version`・`resolved`・`integrity` だけで、並び・字下げ・終わりの改行は変わらない（一時の clone で確かめた）
- git-spice は dws で初期化済み（trunk `main`）。`git-spice commit create` は detached HEAD でもコミットを作る（一時の clone で確かめた）
- CI（`.github/workflows/ci.yml`）: ShellCheck（`git ls-files '*.sh'`）・markdownlint-cli2（`**/*.{md,markdown}`、設定は根の `.markdownlint-cli2.jsonc`）・sync のテスト。`checks` の job が全部の成功を求める。この PR は `.sh` を変えない
- 今の rig の根の checkout（launcher）は前の試みのブランチ `chore/devcontainer-features-upgrade`（af038d1）にあり、ほかの作業の未追跡のファイルも多い。Task はそこでは作業しない（requirements の R4）
- open の PR（#23〜#28・#31）は `.devcontainer-lock.json` に触れない（設計の F5）

## Proposed Implementation

### 変えるファイルと役目

| ファイル | 変え方 | 役目 | 誰が |
|---|---|---|---|
| `.devcontainer-lock.json` | CLI が作り直す | 全ての features を固定した major の中の最新の版に固定する | Task 1 |
| `docs/design/plans/active/devcontainer-lockfile-upgrade.md` | 足す（この計画） | PR の Plan | publish の段 |
| `docs/design/specs/devcontainer-lockfile-upgrade/requirements.md` | 足す | PR の Spec | publish の段 |
| `docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md` | 足す（`brainstorming/design-candidate.md` の写し） | 設計 | publish の段 |

`.devcontainer.json`・`.devcontainer/` の下・`image` は変えない。`brainstorming/` の下のほかのメモと、この流れの報告（`implementation-summary.md`・`review-report.md`・`factory-run.md`・`decomposition.md` など）は PR に入れない。

### 段の順と依存

- Task 1 だけ。コミットは type `build` の 1 つ（lockfile だけを含む。REQ-006）
- Task 1 は item の worktree の detached HEAD（`origin/main` の先端）に `git-spice commit create` でコミットする。ブランチを作らない・push しない
- publish の段が、`main` から `build/devcontainer-lockfile-upgrade` を切り、3 つの文書を `docs` のコミット 1 つで入れ、その上に Task 1 のコミットを載せ、PR を 1 本作る（City の publish の手順。PR に書くことは下の「PR 本文に書くこと」）
- コミットメッセージは英語で body 付き（`git-spice-workflow` skill）。コミットの前に、下に添えた日本語訳を作業の記録に示す。hook を飛ばさない（`--no-verify` を付けない）

### 確かめに使う一時の台本（リポジトリに入れない）

Task 1 の Step 2 で、リポジトリの外の決まった所 `/tmp/dws-lockfile-upgrade-checks/check-lockfile.sh` に置く。Step を分けて別の session が走らせても同じ道で使えるよう、`mktemp` を使わない。無くなっていたら Step 2 の中身で作り直す。コミットしない。

### Task 1: lockfile を devcontainer CLI の `upgrade` で作り直す

**Files:**

- Modify: `.devcontainer-lock.json`（CLI が書く。手で編集しない）
- Test: `/tmp/dws-lockfile-upgrade-checks/check-lockfile.sh`（一時。コミットしない）

**Acceptance criteria:** AC1〜AC4（REQ-001〜REQ-004）。lockfile が作り直した直後の dry-run の出力とバイト単位で同じ。claude-mem が 1.1.0 以上。各 feature が固定した major の中の最新。`origin/main` からの差は lockfile の `version`・`resolved`・`integrity` の行だけ。新しい major の tag が出ていればそれを root に記録し、mayor に日本語のメールを 1 通送る（出ていなければ送らない）。lockfile だけを含む type `build` のコミットが 1 つできる。

- [ ] **Step 1: 作業する所を確かめる**

ブランチは作らない。source anchor の `work_dir`（formula の prepare-worktree の手順が用意した item の worktree）に入り、そこが `origin/main` の先端の detached HEAD で、変更が無いことを確かめる。launcher の checkout（rig の根。`chore/devcontainer-features-upgrade` にある）では作業しない。

```bash
cd "<source anchor の work_dir>"
"$GC_CITY/assets/bin/net-retry" git fetch origin main
git branch --show-current
git rev-parse HEAD origin/main
git status --short --untracked-files=no
```

Expected: `git branch --show-current` が何も出さない（detached）。`git rev-parse` の 2 行が同じ SHA（2026-12-21 の時点で 32d5c24c88ea10e968356836a546820f635f33ab。`main` が進んでいれば新しい SHA で、2 行が同じならよい）。`git status` が何も出さない。違えば編集もコミットもせず、prepare-worktree の食い違いとして bead に記録して止まる。

- [ ] **Step 2: 落ちる確かめを書く**

`/tmp/dws-lockfile-upgrade-checks/check-lockfile.sh` を次の中身で作る（`mkdir -p /tmp/dws-lockfile-upgrade-checks` の後）。AC1〜AC4 を 1 行ずつ `ok:` か `FAIL:` で出し、1 つでも `FAIL` なら `exit 1`。固定した major より新しい数字だけの major の tag があれば `NEWER_MAJOR:` の行を出す（それだけでは落とさない。REQ-003 の扱いは Step 6）。

```bash
#!/usr/bin/env bash
# Usage: bash check-lockfile.sh <worktree> <base ref>
# Checks the lockfile of <worktree> against AC1-AC4. Prints one line per check
# and exits 1 if any check fails. Needs network (npx, ghcr.io).
set -u
repo=$1
base=$2
fail=0
ok()  { echo "ok:   $*"; }
ng()  { echo "FAIL: $*"; fail=1; }
cd "$repo" || exit 2
lock=.devcontainer-lock.json

# AC2: claude-mem is 1.1.0 or newer.
mem=$(jq -r '.features["ghcr.io/P-manBrown/devcontainer-features/claude-mem:1"].version' "$lock")
if [ "$(printf '%s\n%s\n' 1.1.0 "$mem" | sort -V | head -1)" = 1.1.0 ]; then
    ok "claude-mem $mem >= 1.1.0"
else
    ng "claude-mem $mem < 1.1.0"
fi

# AC1: the lockfile is what the CLI writes now (dry-run), byte for byte.
dry=$(mktemp)
if npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run > "$dry" 2>/dev/null \
    && cmp -s "$dry" "$lock"; then
    ok "lockfile equals dry-run"
else
    ng "lockfile differs from dry-run (or dry-run failed)"
fi
rm -f "$dry"

# AC3: each feature is the newest version inside its pinned major on ghcr.io.
while read -r id; do
    ref=${id#ghcr.io/}
    name=$(printf '%s' "${ref%:*}" | tr '[:upper:]' '[:lower:]')
    pinned=${ref##*:}
    token=$(curl -fsS --retry 3 "https://ghcr.io/token?scope=repository:${name}:pull" | jq -r .token)
    tags=$(curl -fsS --retry 3 -H "Authorization: Bearer ${token}" "https://ghcr.io/v2/${name}/tags/list?n=1000" | jq -r '.tags[]')
    newest_major=$(printf '%s\n' "$tags" | grep -E '^[0-9]+$' | sort -n | tail -1)
    newest=$(printf '%s\n' "$tags" | grep -E "^${pinned}\.[0-9]+\.[0-9]+$" | sort -V | tail -1)
    locked=$(jq -r --arg id "$id" '.features[$id].version' "$lock")
    if [ -n "$newest" ] && [ "$locked" = "$newest" ]; then
        ok "$id locked=$locked newest_in_major=$newest"
    else
        ng "$id locked=$locked newest_in_major=$newest"
    fi
    if [ "$newest_major" != "$pinned" ]; then
        echo "NEWER_MAJOR: $id pinned=$pinned newest_major=$newest_major"
    fi
done < <(jq -r '.features | keys[]' .devcontainer.json)

# AC4: only the lockfile changed, and only its version/resolved/integrity lines.
others=$(git diff --name-only "$base" -- . ':(exclude).devcontainer-lock.json')
if [ -z "$others" ]; then ok "no tracked file but the lockfile changed"; else ng "other files changed: $others"; fi
odd=$(git diff "$base" -- "$lock" | grep -E '^[+-] ' | grep -vE '^[+-] +"(version|resolved|integrity)": ')
if [ -z "$odd" ]; then ok "lockfile diff is version/resolved/integrity lines only"; else ng "other lockfile lines changed: $odd"; fi

exit "$fail"
```

`git diff "$base"` は作業木（とその後のコミット）と `origin/main` を比べるので、コミットの前でも後でも同じ台本で確かめられる。

- [ ] **Step 3: 落ちることを確かめる**

```bash
bash /tmp/dws-lockfile-upgrade-checks/check-lockfile.sh "$PWD" origin/main; echo "rc=$?"
```

Expected（2026-12-21 の registry の状態で）: `rc=1`。`FAIL: claude-mem 1.0.0 < 1.1.0`・`FAIL: lockfile differs from dry-run (or dry-run failed)`、common-utils・claude-code・claude-mem・git-spice・rtk の 5 行が `FAIL`（`locked` が今の lock の版）。bun・git・github-cli・codex と AC4 の 2 行は `ok:`。`NEWER_MAJOR:` の行は無い。

`claude-mem` の行が `ok:` なら（`main` で誰かが先に上げた）、作り直す前提が崩れているので、編集もコミットもせず bead に記録して止まる。

- [ ] **Step 4: lockfile を作り直す**

item の worktree の根で、flag 無しで 1 回走らせる。`--feature`・`--target-version` は `.devcontainer.json` を書き換えるので使わない。出てきたファイルを手で直さない。

```bash
"$GC_CITY/assets/bin/net-retry" npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder .
git diff --name-only
git status --short --untracked-files=no
```

Expected: `upgrade` が 0 で終わる。`git diff --name-only` と `git status` に `.devcontainer-lock.json` だけが出る（`git status` は作業木の変更の印 `M` とこのファイル）。ほかのファイルが出たら、コミットせず原因を調べて bead に記録する。

- [ ] **Step 5: 通ることを確かめる**

```bash
bash /tmp/dws-lockfile-upgrade-checks/check-lockfile.sh "$PWD" origin/main; echo "rc=$?"
jq -r '.features | to_entries[] | "\(.key) \(.value.version)"' .devcontainer-lock.json
```

Expected: `rc=0`（全部の行が `ok:`）。`jq` の版が「Current System」の表の「上げた後」の列と同じ。

- 版が表と違う feature があっても、`rc=0`（dry-run と同じで、ghcr.io の固定した major の中の最新）なら基準を満たす（requirements の例 1-3）。その feature と版を Step 8 の記録に書く
- `FAIL: lockfile differs from dry-run` だけが出たら、Step 4 と Step 5 の間に registry に新しい版が出た。Step 4 からやり直す（requirements の例 1-4）
- `FAIL: claude-mem … < 1.1.0` が出たら、PR に進めない。コミットせず原因を調べて bead に記録する（requirements の例 2-2）

- [ ] **Step 6: 新しい major の tag を扱う（REQ-003）**

Step 5 の出力に `NEWER_MAJOR:` の行が無ければ、この Step は何もしない（メールも送らない）。

`NEWER_MAJOR:` の行があれば、`.devcontainer.json` は変えず（major は上げない）、次の 2 つを 1 回だけ行う。publish の段は root の `gc.build.new_major_tags` を見て PR の Notes に書く。

```bash
bd update dws-77k5 --set-metadata "gc.build.new_major_tags=<NEWER_MAJOR の行の id と newest_major を ; で並べた物。例: ghcr.io/P-manBrown/devcontainer-features/claude-code:1 -> 2>"
gc mail send mayor --dedup dws-77k5-new-major -s "dws の Dev Container の feature に新しい major が出ている（この PR では上げない）" -m "$(cat <<'EOF'
dev-workflow-shared（dws）の .devcontainer-lock.json を上げる作業（workflow root dws-77k5、依頼 dws-9kju）で、.devcontainer.json で固定した major より新しい major の tag が ghcr.io に出ていました。

- 新しい major が出ている feature: <NEWER_MAJOR の行を 1 行ずつ。例: ghcr.io/P-manBrown/devcontainer-features/claude-code:1 は 2 が出ている>
- この PR では major を上げません。lockfile は固定した major の中の最新に上げます（requirements の REQ-003）
- major を上げるのは .devcontainer.json を変える別の判断です。上げるかどうかの決めをお願いします
EOF
)"
```

Expected: `gc mail send` が 0 で終わり、`bd show dws-77k5 --json` の metadata に `gc.build.new_major_tags` が入る。`--dedup` があるので、やり直しで走らせても 2 通目は送られない。

- [ ] **Step 7: コミットする**

lockfile だけを名指しで足す（`-a` や `git add .` を使わない）。コミットの前に、下の日本語訳を作業の記録に示す。

```bash
git add .devcontainer-lock.json
git diff --cached --name-only
git-spice commit create -m "build: upgrade the dev container features to their latest versions" -m "Rebuild .devcontainer-lock.json with the upgrade command of the devcontainer CLI 0.93.0, so every feature is locked to the newest version inside the major that .devcontainer.json pins. The features had not been upgraded since the lockfile was created, and upgrading them here keeps the project and Gas City environments on the same, latest versions."
git log --oneline -2
git show --stat --format='%s' HEAD
git status --short --untracked-files=no
```

日本語訳:

> build: dev container の features を最新の版に上げる
>
> devcontainer CLI 0.93.0 の upgrade の命令で .devcontainer-lock.json を作り直し、全ての feature を .devcontainer.json が固定した major の中の最新の版に固定する。features は lockfile を作ってから上げていなかった。ここで上げて、プロジェクトの環境と Gas City の環境を同じ最新の版にそろえる。

Expected: `git diff --cached --name-only` が `.devcontainer-lock.json` だけ。`git log` の 1 行目が新しいコミット `build: upgrade the dev container features to their latest versions`、2 行目が `origin/main` の先端。`git show --stat` が `.devcontainer-lock.json` だけ（2026-12-21 の状態なら `1 file changed, 15 insertions(+), 15 deletions(-)`）。`git status` が何も出さない。hook が落ちたら `--no-verify` を付けず、原因を直してやり直す。

- [ ] **Step 8: 結果を記録する**

```bash
bash /tmp/dws-lockfile-upgrade-checks/check-lockfile.sh "$PWD" origin/main; echo "rc=$?"
git rev-parse HEAD
```

Expected: `rc=0`。item の記録（record-item-result の段の summary と bead の close の理由）に、次を書く。publish の段が PR の Changes と Testing に使う。

- コミットの SHA（`git rev-parse HEAD`）と、item の worktree の道
- 上がった feature と版の前と後（Step 5 の `jq` の出力と「Current System」の表の「今の lock」の列）
- Step 3（`rc=1`）と Step 5・Step 8（`rc=0`）の確かめの結果。`NEWER_MAJOR:` の有無と、あれば Step 6 で記録・送ったこと
- この lane では実際の像の build を確かめていないこと（Docker が無い）

### PR 本文に書くこと（publish の段へ）

この計画の Task ではない。publish の段が City の手順・`git-spice-workflow` skill・`.github/pull_request_template.md` に従って英語で書くときに入れる。

- ブランチ: `git-spice ls --all` で依存する作業が無いことを確かめ、`main` から `git-spice branch create --no-commit --target main build/devcontainer-lockfile-upgrade` で切る（`chore/devcontainer-features-upgrade` は使わない。ほかのスタックの上に積まない。REQ-005）。コミットは `docs` の 1 つ（3 つの文書）→ Task 1 の `build` の 1 つの順
- タイトル: `build: upgrade the dev container features to their latest versions`（COMMIT_CONVENTION で、Dev Container Feature の版の変更は `build`。`chore` にしない。REQ-006）
- Summary: lockfile を固定した major の中の最新に上げる目的と、features を最新の版にそろえる理由（lockfile を作ってから features を一度も上げておらず、プロジェクトの環境と Gas City の環境を最新の版でそろえるため）
- Changes: 上がった feature と版の前と後の表（Task 1 の Step 8 の記録）、`.devcontainer.json` と `.devcontainer/` を変えていないこと（major も option も同じ）、PR に入る 3 つの文書
- Testing: lane で行った確かめ（Task 1 の確かめの台本の結果）と、この計画の「Validation and Acceptance」を 1 件ずつ判定した結果と判定したコミットの SHA（ブランチの先端）。この環境では Docker が無く、実際の build を確かめていないこと
- Related Issues: `N/A`
- Related Documents: `- ✅ Plan: docs/design/plans/active/devcontainer-lockfile-upgrade.md` と `- Spec: docs/design/specs/devcontainer-lockfile-upgrade/requirements.md`（この PR で計画が終わるので Plan に ✅）
- Notes: 人に確かめてほしいこと（Docker のある所で、作り直した lock で dws の Dev Container の像が build できること）。閉じた PR #30 のやり直しであること（中身は同じ方式で、段と PR の形を決まりに合わせた）。root に `gc.build.new_major_tags` があれば、その feature に新しい major が出ているがこの PR では上げないこと
- 段落の中で無駄な改行をしない

## Non-Goals

- `.devcontainer.json` の feature の major（`:1`・`:2`・`:3`）や option を変えること。新しい major が出ていても上げない（REQ-003。Task 1 の Step 6 で知らせるだけ）
- `image`（`javascript-node:1-22-bookworm`）を上げること
- open の PR（#26・#28・#31 など）の変更を入れること、その上に積むこと
- PR #31 の `docs/design/` への置き場の移動を、merge される前に先取りすること（merge された後の扱いは requirements の R3）
- Gas City の側（Rig のコンテナの設定、claude-mem の feature そのもの）を直すこと
- lock を自動で上げる仕組み（Dependabot・定期の workflow など）を作ること
- 配る先（tascon-backend・tascon-frontend・devcontainer-features）の lockfile を上げること
- 前の試みの残り物（ブランチ `chore/devcontainer-features-upgrade`・af038d1・`.claude/specs/devcontainer-features-upgrade/` の下）を使う・PR に入れる・消すこと
- lane で実際にコンテナを build して確かめること（Docker が無い。R1）
- 確かめの台本 `check-lockfile.sh` をリポジトリに入れること（REQ-004 の 4 つのファイルの外）
- `docs/superpowers/specs/`・`docs/superpowers/plans/` に写しを作ること

## Verification

### Validation and Acceptance

`git-spice-workflow` skill の「プルリクエスト作成ルール」が判定する項目。publish の段が、PR を作る前に `build/devcontainer-lockfile-upgrade` を checkout した状態で 1 件ずつ判定し、判定したコミット（ブランチの先端の SHA）と結果を PR の Testing に書く。満たさない項目があれば PR を作らない。「PR を作った後に判定」と書いた項目は PR を作った後に見る。「人に頼む」と書いた所は lane では判定しない。

ブランチの全体の確かめ（ブランチの先端で。`check-lockfile.sh` は Task 1 の Step 2 の物。無ければ同じ中身で作り直す）:

```bash
"$GC_CITY/assets/bin/net-retry" git fetch origin main
git branch --show-current
git merge-base HEAD origin/main; git rev-parse origin/main
git log --format='%h %s' origin/main..HEAD
git diff --name-only origin/main...HEAD
git diff --name-only origin/main...HEAD | grep -vxE '\.devcontainer-lock\.json|docs/design/plans/active/devcontainer-lockfile-upgrade\.md|docs/design/specs/devcontainer-lockfile-upgrade/(requirements|design-candidate)\.md'; echo "other files rc=$?"
git diff origin/main...HEAD -- .devcontainer.json .devcontainer/ | wc -l
git diff --name-only origin/main HEAD^ -- .devcontainer-lock.json | wc -l
bash /tmp/dws-lockfile-upgrade-checks/check-lockfile.sh "$PWD" HEAD^; echo "lockfile check rc=$?"
"$GC_CITY/assets/bin/net-retry" npx --yes markdownlint-cli2 docs/design/plans/active/devcontainer-lockfile-upgrade.md docs/design/specs/devcontainer-lockfile-upgrade/requirements.md docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md
```

ブランチの先端は `build` のコミットで、その下（`HEAD^`）が文書だけの `docs` のコミット。`check-lockfile.sh` の AC4 の確かめは `HEAD^` と比べて `build` のコミットの差だけを見る。`docs` のコミットが lockfile に触れないこと（その上の `wc -l` が `0`）と合わせて、`origin/main` からの lockfile の差が `version`・`resolved`・`integrity` の行だけだと分かる。

Expected: `build/devcontainer-lockfile-upgrade`。`merge-base` と `origin/main` が同じ SHA。`git log` が 2 行（上が `build: upgrade the dev container features to their latest versions`、下が publish の段の `docs:` のコミット）。`other files rc=1`（何も出ない）。`.devcontainer.json` と `.devcontainer/` の差が `0`。`HEAD^` までの lockfile の差が `0`。`lockfile check rc=0`（全部の行が `ok:`）。markdownlint-cli2 が `Summary: 0 issues`（v0.25.0 の書き方。版で文言が違えば、指摘が 0 件で終了コードが 0）。

- [ ] AC1（REQ-001）: ブランチの lockfile が、そのときの `npx -y @devcontainers/cli@0.93.0 upgrade --workspace-folder . --dry-run` の出力とバイト単位で同じ。判定: `check-lockfile.sh` の `ok:   lockfile equals dry-run`
- [ ] AC2（REQ-002）: lock の claude-mem の `version` が 1.1.0 以上。判定: `check-lockfile.sh` の `ok:   claude-mem … >= 1.1.0`（`jq -r '.features["ghcr.io/P-manBrown/devcontainer-features/claude-mem:1"].version' .devcontainer-lock.json`）
- [ ] AC3（REQ-003）: 各 feature の `version` が固定した major の中の最新（2026-12-21 では「Current System」の表の「上げた後」の列）で、`.devcontainer.json` の major が変わっていない。判定: `check-lockfile.sh` の 9 つの feature の行が `ok:`、`.devcontainer.json` の差が `0`。`NEWER_MAJOR:` の行がある場合だけ、root の `gc.build.new_major_tags` があり、mayor へのメールが 1 通あり、PR の Notes に書かれている（Notes は PR を作った後に見る）。無ければメールも Notes の記述も無い
- [ ] AC4（REQ-004）: `.devcontainer.json` と `.devcontainer/` の下が変わらず、lockfile の差は `version`・`resolved`・`integrity` の行だけで、PR で変わるファイルは 4 つだけ。判定: 上の `other files rc=1`、`.devcontainer.json`・`.devcontainer/` の差が `0`、`check-lockfile.sh` の `ok:   lockfile diff is version/resolved/integrity lines only`
- [ ] AC5（REQ-005）: ブランチが `main` から切られ、名前が `build/devcontainer-lockfile-upgrade` で、ほかの作業のブランチの上に積まれていない。PR は 1 本。判定: `git branch --show-current`、`merge-base` が `origin/main` と同じ、`git log origin/main..HEAD` がこの作業の 2 つのコミットだけ（af038d1 や `build/devcontainer-git-spice-merge` のコミットを含まない）、`git-spice ls --all` でこのブランチが `main` の上に 1 段だけ
- [ ] AC6（REQ-006）: PR のタイトルの type が `build`。lockfile は lockfile だけを含む `build` のコミット 1 つ、文書は lockfile を含まない `docs` のコミット。メッセージは英語で body 付き。判定: `git log --format='%h %s%n%b' origin/main..HEAD` と `git show --stat --format= <各コミット>`。PR のタイトルは PR を作った後に見る
- [ ] AC7（REQ-007）: PR の本文が template の 6 つの節（`### Summary`・`### Changes`・`### Testing`・`### Related Issues (Optional)`・`### Related Documents`・`### Notes (Optional)`）を全て持ち、Related Documents に ✅ 付きの Plan 行と Spec 行、Testing にこの「Validation and Acceptance」の判定の結果と判定したコミットの SHA、Notes に人に頼む確かめと PR #30 のやり直しであることがある。判定: PR を作った後に `gh pr view <N> --json body` で見る
- [ ] AC8（REQ-008）: PR に入る 3 つの文書に markdownlint-cli2 をかけて `Summary: 0 issues`（v0.25.0 の書き方。版で文言が違えば、指摘が 0 件で終了コードが 0）。PR の CI の `checks` が成功する（PR を作った後に見る）

人に頼む（Docker のある所でしかできない。R1。PR の Testing と Notes に、行った確かめと分けて書く）:

- 作り直した lock で dws の Dev Container の像が build できること

### 要求との対応

| ID | Status | 満たす所 |
|---|---|---|
| REQ-001 | covered | Task 1（Step 4・5）、AC1 |
| REQ-002 | covered | Task 1（Step 3・5）、AC2 |
| REQ-003 | covered | Task 1（Step 5・6）、「PR 本文に書くこと」の Notes、AC3 |
| REQ-004 | covered | Task 1（Step 4・7）・ブランチの全体の確かめ、AC4 |
| REQ-005 | covered | publish の段（「PR 本文に書くこと」のブランチ）、AC5 |
| REQ-006 | covered | Task 1（Step 7）・publish の段の `docs` のコミットとタイトル、AC6 |
| REQ-007 | covered | 「PR 本文に書くこと」、AC7 |
| REQ-008 | covered | ブランチの全体の確かめの markdownlint・PR の CI、AC8 |

## Decision Log

- 2026-12-21（計画）: PR に入れる設計の文書の道は `.claude/specs/devcontainer-lockfile-upgrade/design-candidate.md`（`brainstorming/design-candidate.md` の写し）にした。REQ-004 は `brainstorming/design-candidate.md` と書いているが、PR を作る publish の段の City の手順は、設計（root の `gc.build.design_path`）を `<artifact_root>/design-candidate.md` に置いて 3 つのファイルのコミットにすると決めており、requirements の仮定 A3 が合わせるとした前例 PR #28 も `.claude/specs/devcontainer-post-create-setup/design-candidate.md` だった。REQ-004 の意図（PR に入る文書は計画・requirements・設計の 3 つだけ）は変わらない。AC4 の確かめの正規表現もこの道にした
- 2026-12-21（計画）: Task は lockfile の作り直し 1 つにした。source の変更は 1 ファイルで、確かめ・コミットまで 1 人の lane で続けて行う方が、Step の間で registry が動いたときのやり直し（例 1-4）も 1 か所で済むため
- 2026-12-21（計画）: Task はブランチを作らず、prepare-worktree の detached HEAD（`origin/main`）にコミットする。City の prepare-worktree は `gc.var.base_branch` が無ければ `origin/main` で detached の worktree を作り、City の publish の手順がブランチを切って文書のコミットの後に実装を載せるので、計画でブランチを作ると二重になるため。ブランチ名 `build/devcontainer-lockfile-upgrade` と `--target main` は「PR 本文に書くこと」で publish の段へ渡す。`git-spice commit create` が detached HEAD でも動くことは一時の clone で確かめた
- 2026-12-21（計画）: 「落ちる確かめ」は一時の台本 `check-lockfile.sh` にし、リポジトリに入れない。REQ-004 が変えてよいファイルを 4 つに限っているため。Step を別の session が走らせても使えるよう、置き場を `/tmp/dws-lockfile-upgrade-checks/` に決めた
- 2026-12-21（計画）: AC3 の「固定した major の中の最新」は、ghcr.io の tag の一覧のうち `<major>.<minor>.<patch>` の形の tag を `sort -V` で比べて決める。`1`・`1.1` のような動く tag と prerelease の tag は比べない。新しい major は数字だけの tag（`2` など）で見る（設計の F3 と同じ見方）
- 2026-12-21（計画）: 新しい major が出たときの記録とメールは Task 1 の Step 6 だけが行い、publish の段は root の `gc.build.new_major_tags` を見て Notes に書く。送る所を 1 つに決め、`gc mail send --dedup dws-77k5-new-major` でやり直しでも 2 通にしないため
- 2026-12-21（計画）: 計画を書くときに、`origin/main`（32d5c24）の一時の clone で、`upgrade --dry-run`・`upgrade`・`check-lockfile.sh`（作り直す前は `rc=1`、後は `rc=0`）・detached HEAD での `git-spice commit create` を試した。作り直した lockfile は dry-run と同じで、前の試み af038d1 の lockfile ともバイト単位で同じ、`NEWER_MAJOR:` の行は無かった。Task 1 の Expected はその結果
- 2026-12-21（計画）: この計画の code block の中の字下げは空白 4 つで書いた。計画は PR に入り、CI の markdownlint の MD010（hard tabs）が code block の中のタブも落とすため。台本はリポジトリに入らないので、字下げを直す要は無い
- 2026-12-22（PR のレビュー）: PR #31・#33 が先に merge され、計画と spec の置き場が `docs/design/` になったので、ブランチを新しい `main` に載せ直し、3 つの文書を `docs/design/plans/active/` と `docs/design/specs/devcontainer-lockfile-upgrade/` へ移した（requirements の R3）。古い置き場に残すと、#33 が空にした置き場が戻り、配る先の名前を `docs/design/` の外に書かない決まり（`.claude/rules/shared-files-source.md`）にも反するため。あわせて、REQ-004 と `trace` の設計の道を PR に入る `design-candidate.md` に合わせ、`trace` の hash を今の中身で書き直した。`design-approval.md` は PR に入れない流れの成果物なので、元の道のまま残した
- 2026-12-22（PR のレビュー）: この PR の理由を「features を最新の版にそろえる」に書き直し、人に頼む確かめから「Rig のコンテナで claude-mem が su で落ちずに起動すること」を、requirements から su の件だけの US-1 を外した。my-city の計画 container-user-and-skills（2026-12-22 に main に入った）で Rig のコンテナの主のプロセスがプロジェクトの利用者のまま（dws では root）になり、su で落ちる前提が無くなったため（本番の dws のコンテナは PID 1 が root で、claude-mem 1.0.0 のまま入っている）。依頼の原文は当時の記録なので直していない
