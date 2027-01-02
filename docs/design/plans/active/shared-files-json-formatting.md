---
schema: gc.build.plan.v1
workflow:
  id: dws-plf00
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
    - path: docs/design/specs/shared-files-json-formatting/requirements.md
      hash: sha256:dfcbcdfd7c4c9733f171c01b1f2b176937a3d82930c7d3d0f008b5d891623f76
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011]
    - path: docs/design/specs/shared-files-json-formatting/design.md
      hash: sha256:cb409cc6aae49f6e4b8d933330e1b33728dc5810453daa6bd8c3dd595f72f8e1
    - path: beads/dws-mhrmv
      hash: bead:dws-mhrmv
    - path: files/all/.claude/shared-files.json
      hash: git:2fbf37afa1c083dc4f5161cee6e930f6b55fa792
    - path: .github/workflows/ci.yml
      hash: git:2fbf37afa1c083dc4f5161cee6e930f6b55fa792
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
    - id: REQ-009
      status: covered
    - id: REQ-010
      status: covered
    - id: REQ-011
      status: covered
---

# 配る `.claude/shared-files.json` を配る先の biome が通す並べ方に直す 実装計画

Spec: docs/design/specs/shared-files-json-formatting/requirements.md

> **実装の lane へ:** 下の `### Task 1` は decompose で 1 つの実装の bead になる。Task は formula の prepare-worktree の手順が用意した item の worktree（source anchor の bead の metadata `work_dir`。`origin/main` の先端で detached）で行い、ブランチは作らない・push しない。ブランチの作成・文書のコミット・push・PR の作成は publish の段の仕事で、Task には無い（下の「publish の段へ」）。各 Step は checkbox（`- [ ]`）で追う。provider の subagent は使わない。

**Goal:** 正本 `files/all/.claude/shared-files.json` の `delete` の object を展開した並べ方にして、配る先（tascon-frontend）の biome 2.4.6 の整形の検査を通し、同じ崩れを `.github/workflows/ci.yml` の `biome` のジョブで merge の前に止める。

**Architecture:** 変えるのは 2 つのファイル。`ci.yml` に、sha256 で固定した biome 2.4.6 の単体の版で `files/all/` の下の JSON に `biome format --indent-style=space --indent-width=2` を当てる `biome` のジョブを足して `checks` の `needs` に入れ（type `ci` のコミット）、その後で manifest の `delete` の 12 件を 1 件 4 行に展開する（type `fix` のコミット）。中身（`jq -S .`）・項目の順・鍵の順・`copy` の行は変えない。確かめは rig の外の `/tmp/dws-shared-files-json-formatting/` で、`ci.yml` から取り出したジョブの台本を、npm の `@biomejs/biome@2.4.6` を呼ぶ shim で走らせる。

**Tech Stack:** GitHub Actions（bash の `run:`）、Biome 2.4.6（CI は GitHub release の `biome-linux-x64`、手元は `npm exec @biomejs/biome@2.4.6`）、jq、python3（PyYAML）、git-spice、markdownlint-cli2

---

## Summary

tascon-frontend の同期の PR #981 の CI で、`biome`（`yarn biome ci --error-on-warnings .`）が、dev-workflow-shared（dws）が配った `.claude/shared-files.json` で落ちている（`File content differs from formatting output`）。原因は正本 `files/all/.claude/shared-files.json` の `delete` が 1 行に 1 つの object を書いた形で、biome 2.4.6 がそれを書き直したがること。同期は正本をバイトのまま写すので、正本の並べ方を直す。依頼は dws-mhrmv、workflow root は dws-plf00（superpowers-build）。設計は `docs/design/specs/shared-files-json-formatting/design.md`（autonomous で承認）、要件は Spec の行の `requirements.md`（REQ-001〜REQ-011）。

- 直し方: `delete` の各 object を `{`・鍵ごとの行・`}` に展開し、`repos` の配列だけ 1 行に書く。中身・順・`copy` の行は変えない
- 崩れを防ぐ確かめ: `ci.yml` に `biome` のジョブを足し、`checks` の `needs` に入れる
- 実装の Task は 1 つ（Task 1）。中で 2 つのコミットを作る: 先に確かめのジョブ（`ci`）を足し、それが今の manifest で落ちることを見てコミットし、次に manifest を書き直し（`fix`）、同じ確かめが通ることを見てコミットする。落ちる確かめ→直し→通る確かめを 1 つの lane で続ける方が、REQ-003 の「直す前は exit 1、直した後は exit 0」を同じ台本で 1 か所に残せるため
- ブランチ `fix/shared-files-json-formatting`・`docs` のコミット・push・PR は publish の段が行う（「publish の段へ」）。PR に入るのは 2 つのファイルと 3 つの文書（要件・設計・この計画）だけ
- REQ-010 の mayor への提案 2 通（R1・R2）は、要件の段（brainstorming の lane）が既に送った（mc-wisp-4dxgyd・mc-wisp-97rmos）。送り直さない（Decision Log）
- 計画を書くとき（2027-01-02）に、`origin/main`（`2fbf37a`）の一時の worktree でこの計画の変更をそのまま当て、直す前は確かめのジョブの台本が rc=123（xargs の返す値。biome が exit 1）、直した後は rc=0 になり、`jq -S .` の中身も `bash sync/tests/run.sh` も変わらないことを確かめた（Decision Log）
- マージ後に、`Sync shared files` の走りで #981 が更新され、その `biome` が通ることを確かめる（Verification の「マージ後に判定」）

今の状態（2027-01-02）: 計画を書いた。Task 1 から始める。

再開する人へ: 上の「今の状態」から再開する。決めたことは「Decision Log」にある。

## Current System

`origin/main`（2027-01-02 の時点で `2fbf37afa1c083dc4f5161cee6e930f6b55fa792`）の状態。計画を書くときに fetch して確かめた。

- `files/all/.claude/shared-files.json` は 43 行（LF、終わりに改行 1 つ。blob `84fcc8464f69f2e0b99654150cb733d7f200ac93`）。`copy` は 3〜27 行目で 1 行に 1 つの文字列（25 件）。`delete` は 29 行目の `"delete": [` の行から 42 行目の `]` の行までで、30〜41 行目に 1 行に 1 つの object（12 件。4 件が `path`・`repos`、8 件が `path`・`replaced_by`）。43 行目が `}`
- `git ls-files -- ':(glob)files/all/**/*.json'` が出すのはこの manifest 1 つだけ
- 同期（`sync/sync.sh`）は `files/all/` の正本を manifest の `copy` に従って配る先へバイトのまま写す（manifest 自身も `copy` に入る）。`sync/sync.sh`・`sync/check-target-names.sh`・`sync/tests/` は manifest を jq で読むか `git grep` で名前を探すだけで、行の並びに頼らない（設計の F8）
- 根の `.claude/shared-files.json` は正本の写しで、同期の PR で受け取る（この PR では変えない）
- `.github/workflows/ci.yml` は 97 行。ジョブは `test`（14〜37 行目）・`shellcheck`（39〜66 行目。env に `SHELLCHECK_VERSION`・`SHELLCHECK_SHA256`、`$RUNNER_TEMP` に取って `sha256sum --check --strict`、`git ls-files -z` を一時のファイルに書いて `xargs -0 --no-run-if-empty`）・`markdownlint`（68〜80 行目）・`checks`（82〜97 行目。83 行目が `needs: [test, shellcheck, markdownlint]`、`if: always()` で全部の success を求める）。checkout は `actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1` と `persist-credentials: false`
- このリポジトリに `biome.json`・`.editorconfig` は無い。`lefthook.yml` も無いので、`.lefthook/pre-commit/` の `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` は `git commit` では自動で走らない
- tascon-frontend の biome は 2.4.6（`yarn.lock`）。`biome.json` は `formatter.useEditorconfig: true`（`lineWidth` は書かず既定の 80）、`.editorconfig` の `[*]` は `indent_style = space`・`indent_size = 2`・`end_of_line = lf`・`insert_final_newline = true`（設計の F4）
- biome 2.4.6 の GitHub release の `biome-linux-x64` の sha256 は `6bc192f1f0b3495443472d95bd4dbfc9372c17f7ac51256d635192ca525da59d`（計画を書くときに取って `sha256sum --check --strict` が OK）。Dev Container は aarch64 なのでこの版は手元では動かない（`rosetta error`）。手元の確かめは `npm exec --yes @biomejs/biome@2.4.6 --`（`--version` が `Version: 2.4.6`）で行う
- 開いているスタック #39〜#47 も 1 行の形の `delete` を 2 件足しており、同じ問題を直していない（設計の F10）
- `fix/shared-files-json-formatting` のブランチは `origin` に無い（`git ls-remote` で確かめた）
- COMMIT_CONVENTION（`.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md`）に type `ci`（CI の設定ファイルやスクリプトの変更）と `fix` がある

## Proposed Implementation

### 変えるファイルと役目

| ファイル | 変え方 | 役目 | 誰が |
|---|---|---|---|
| `.github/workflows/ci.yml` | `markdownlint` のジョブの後（81 行目の空行の後、`checks` の前）に `biome` のジョブ（28 行）を足し、83 行目の `needs` に `biome` を足す | 配る JSON を配る先と同じ判定で merge の前に確かめる | Task 1（`ci` のコミット） |
| `files/all/.claude/shared-files.json` | 30〜41 行目の 12 行を、1 件 4 行の 48 行に置き換える | 配る先の biome が手を加えない並べ方にする | Task 1（`fix` のコミット） |
| `docs/design/specs/shared-files-json-formatting/requirements.md` | 足す | PR の Spec | publish の段 |
| `docs/design/specs/shared-files-json-formatting/design.md` | 足す | 承認済みの設計 | publish の段 |
| `docs/design/plans/active/shared-files-json-formatting.md` | 足す（この計画） | PR の Plan | publish の段 |

ほかのファイル（根の `.claude/shared-files.json`、`sync/` の下、lefthook、`.claude/rules/shared-files-source.md`、配る先のリポジトリ、`ci.yml` のほかのジョブ）は変えない。`biome.json` を置かない（REQ-008）。factory の報告（`implementation-summary.md`・`review-report.md`・`factory-run.md`・`decomposition.md` 等）、要件・設計の段の作業用の置き場の下、確かめの一時の台本は PR に入れない。

足す `biome` のジョブ（字下げは空白。`jobs:` の下の 2 つ。最後の空行は `checks` の前の区切り）:

```yaml
  biome:
    runs-on: ubuntu-latest
    timeout-minutes: 5
    env:
      BIOME_VERSION: 2.4.6
      BIOME_SHA256: 6bc192f1f0b3495443472d95bd4dbfc9372c17f7ac51256d635192ca525da59d
    steps:
      - name: Check out the repository
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false

      - name: Install Biome
        run: |
          curl -fsSL -o "$RUNNER_TEMP/biome" "https://github.com/biomejs/biome/releases/download/%40biomejs/biome%40${BIOME_VERSION}/biome-linux-x64"
          echo "${BIOME_SHA256}  $RUNNER_TEMP/biome" | sha256sum --check --strict
          chmod +x "$RUNNER_TEMP/biome"

      - name: Check the format of the shared JSON files
        run: |
          biome="$RUNNER_TEMP/biome"
          "$biome" --version
          # List first so that a failing git ls-files fails the step
          # instead of looking like "no JSON files".
          list=$RUNNER_TEMP/biome.list
          git ls-files -z -- ':(glob)files/all/**/*.json' >"$list"
          xargs -0 --no-run-if-empty "$biome" format --indent-style=space --indent-width=2 <"$list"

```

`checks` の `needs` の行（83 行目）の後の形:

```yaml
    needs: [test, shellcheck, markdownlint, biome]
```

manifest の `delete` の後の形（29 行目の `"delete": [` の行から終わりまで。28 行目までは変えない。ファイルは 79 行、LF、終わりに改行 1 つ）:

```json
  "delete": [
    {
      "path": ".claude/skills/execution-plan",
      "repos": ["tascon-frontend"]
    },
    {
      "path": ".claude/hooks/plan-worktree-check.sh",
      "repos": ["tascon-frontend"]
    },
    {
      "path": ".claude/skills/gh-stack",
      "repos": ["tascon-backend", "tascon-frontend"]
    },
    {
      "path": ".claude/skills/project-setup",
      "repos": ["tascon-backend", "tascon-frontend"]
    },
    {
      "path": ".claude/rules/architecture-md-maintenance.md",
      "replaced_by": ".claude/rules/shared/architecture-md-maintenance.md"
    },
    {
      "path": ".claude/rules/claude-md-maintenance.md",
      "replaced_by": ".claude/rules/shared/claude-md-maintenance.md"
    },
    {
      "path": ".claude/rules/decisions-maintenance.md",
      "replaced_by": ".claude/rules/shared/decisions-maintenance.md"
    },
    {
      "path": ".claude/rules/gitkeep.md",
      "replaced_by": ".claude/rules/shared/gitkeep.md"
    },
    {
      "path": ".claude/rules/plans-maintenance.md",
      "replaced_by": ".claude/rules/shared/plans-maintenance.md"
    },
    {
      "path": ".claude/rules/tech-debt-maintenance.md",
      "replaced_by": ".claude/rules/shared/tech-debt-maintenance.md"
    },
    {
      "path": ".claude/rules/hooks-authoring.md",
      "replaced_by": ".claude/rules/shared/hooks-authoring.md"
    },
    {
      "path": ".claude/rules/scripts-authoring.md",
      "replaced_by": ".claude/rules/shared/scripts-authoring.md"
    }
  ]
}
```

`origin/main` の manifest からこの形にしたファイルの sha256 は `319515835c6913c9f9d6170d64cfcbeee608743c772c6bbda3e504b3dacc1b42`、blob は `68631a49cf4d2696d27d3cf6e1ea6f324b3ab7ff`（計画を書くときに確かめた。`main` の manifest が変わっていなければ同じになる）。

### 段の順と依存

- Task 1 だけ。置き場と台本（Step 1）→ 確かめのジョブを足す（Step 2）→ 今の manifest で落ちることを見る（Step 3）→ `ci` のコミット（Step 4）→ manifest の書き直し（Step 5）→ 通ることと中身が同じことを見る（Step 6）→ `fix` のコミット（Step 7）→ コミットの後の確かめ（Step 8）
- Step 3 で落ちなければ（rc=0）、前提が崩れているので、変更を残さず止まる（Step 3 の「違ったら」）
- Task 1 は item の worktree の detached HEAD に `git-spice commit create` でコミットする。ブランチを作らない・push しない
- publish の段が、`main` から `fix/shared-files-json-formatting` を切り、3 つの文書を `docs` のコミット 1 つで入れ、その上に Task 1 の `ci`・`fix` のコミットをこの順で載せ、PR を 1 本作る
- コミットメッセージは英語で body 付き（`git-spice-workflow` skill）。コミットの前に、この計画に添えた日本語訳を bead の notes に書く。hook を飛ばさない（`--no-verify` 等を付けない）
- 各コミットの前に、中身を stage した状態で根から `bash .lefthook/pre-commit/check-docs.sh`・`bash .lefthook/pre-commit/check-links.sh`・`bash .lefthook/pre-commit/check-plan-completion.sh` を走らせ、どれも rc=0 であることを確かめる（Task 1 の Step 4・7、publish の段の `docs` のコミット）

### 確かめに使う一時の置き場と台本（リポジトリに入れない）

rig の外の決まった所 `/tmp/dws-shared-files-json-formatting/`（以下 `X`）を使う。Task 1 と publish の段が別の session でも同じ道で使えるよう、`mktemp` で場所を決めない。

| 道 | 中身 |
|---|---|
| `$X/bin/run-biome-step.sh` | `ci.yml` から `biome` のジョブの確かめの台本を取り出して走らせる台本（Step 1 で置く。正本は下） |
| `$X/before.json` | `origin/main` の manifest（Step 1） |
| `$X/fe/` | tascon-frontend と同じ整形の設定を置いた一時のディレクトリ（Step 6） |
| `$X/out/` | 確かめの出力（Step 3・6・8） |

`$X/bin/run-biome-step.sh` の正本:

```bash
#!/usr/bin/env bash
# Usage: run-biome-step.sh <worktree>
# Takes the run: script of the "Check the format of the shared JSON files" step
# of the biome job from <worktree>/.github/workflows/ci.yml and runs it at the
# root of <worktree>. RUNNER_TEMP is a new empty folder whose "biome" is a shim
# for "npm exec @biomejs/biome@<BIOME_VERSION of the job>" (the release binary
# is linux-x64 only; the Dev Container may be aarch64).
# Exit: the exit code of the step script / 3 the step or the job was not found
set -u
wt=$1
script=$(python3 -c '
import sys, yaml
job = yaml.safe_load(open(sys.argv[1]))["jobs"].get("biome")
if not job: sys.exit(3)
runs = [s["run"] for s in job["steps"] if s.get("name") == "Check the format of the shared JSON files"]
if len(runs) != 1: sys.exit(3)
print(job["env"]["BIOME_VERSION"]); print(runs[0], end="")
' "$wt/.github/workflows/ci.yml") || { echo "no biome step in $wt" >&2; exit 3; }
version=$(printf '%s\n' "$script" | head -n 1)
run=$(printf '%s\n' "$script" | tail -n +2)
tmp=$(mktemp -d)
printf '#!/usr/bin/env bash\nexec npm exec --yes @biomejs/biome@%s -- "$@"\n' "$version" >"$tmp/biome"
chmod +x "$tmp/biome"
(cd "$wt" && RUNNER_TEMP=$tmp bash -eo pipefail -c "$run")
rc=$?
rm -rf "$tmp"
exit "$rc"
```

xargs は、呼んだ命令が 1〜125 で終わると 123 を返す。このため「落ちる」は rc=123、「通る」は rc=0 になる。GitHub Actions の `run:` も非 0 で step を落とすので、判定は同じ。

### Task 1: `ci.yml` に biome の確かめを足し、manifest の `delete` を展開する

**Files:**

- Modify: `.github/workflows/ci.yml:81-83`（`biome` のジョブを足し、`checks` の `needs` に `biome` を足す）
- Modify: `files/all/.claude/shared-files.json:30-41`（`delete` の 12 件を展開する）
- Test: `$X/bin/run-biome-step.sh`（リポジトリに入れない。`ci.yml` のジョブの台本そのものを走らせる）

作業の場所: item の worktree（以下 `W`。`origin/main` の先端で detached）。`X=/tmp/dws-shared-files-json-formatting`。`N="$GC_CITY/assets/bin/net-retry"`。

- [ ] **Step 1: worktree を確かめ、置き場と台本を用意する**

    ```bash
    cd "$W"
    git branch --show-current; git rev-parse HEAD origin/main; git status --short
    X=/tmp/dws-shared-files-json-formatting
    rm -rf "$X" && mkdir -p "$X/bin" "$X/out"
    # 上の「run-biome-step.sh の正本」を "$X/bin/run-biome-step.sh" に Write で書く
    chmod +x "$X/bin/run-biome-step.sh"
    git show HEAD:files/all/.claude/shared-files.json >"$X/before.json"
    git hash-object "$X/before.json"
    "$N" npm exec --yes @biomejs/biome@2.4.6 -- --version
    ```

    Expected: `git branch --show-current` が何も出さない（detached）。`rev-parse` の 2 行が同じ SHA（`2fbf37a…`、`main` が進んでいれば新しい SHA でよい）。`git status --short` が何も出さない。blob が `84fcc8464f69f2e0b99654150cb733d7f200ac93`（違えば manifest が動いているので、Step 5 の置き換えを「30〜41 行目」ではなく「`delete` の全件を同じ形に展開」と読み替え、新しい項目も 1 件 4 行にする。Decision Log に書く）。`Version: 2.4.6`

- [ ] **Step 2: `ci.yml` に `biome` のジョブを足す（落ちる確かめを書く）**

    `W/.github/workflows/ci.yml` の 81 行目（`markdownlint` のジョブの後の空行）の後、82 行目の `checks:` の行の前に、「変えるファイルと役目」の `biome` のジョブの 28 行（最後の空行を含む）を Edit で足す。続けて `checks` の `needs: [test, shellcheck, markdownlint]` の行を `needs: [test, shellcheck, markdownlint, biome]` に Edit で直す（字下げの空白 4 つはそのまま）。ほかの行は変えない

- [ ] **Step 3: 今の manifest で確かめが落ちることを見る（REQ-003 の前半・REQ-005）**

    ```bash
    cd "$W"
    python3 -c 'import yaml; d = yaml.safe_load(open(".github/workflows/ci.yml")); print(list(d["jobs"])); print(d["jobs"]["checks"]["needs"]); print(d["jobs"]["biome"]["env"])'
    git diff -U0 -- .github/workflows/ci.yml | grep '^@@'
    bash "$X/bin/run-biome-step.sh" "$W" >"$X/out/step-before.log" 2>&1; echo "step before rc=$?"
    head -n 12 "$X/out/step-before.log"
    grep -c '│ - ' "$X/out/step-before.log"
    ```

    Expected: ジョブが `['test', 'shellcheck', 'markdownlint', 'biome', 'checks']`、`needs` が `['test', 'shellcheck', 'markdownlint', 'biome']`、env が `{'BIOME_VERSION': '2.4.6', 'BIOME_SHA256': '6bc192f1f0b3495443472d95bd4dbfc9372c17f7ac51256d635192ca525da59d'}`。hunk が 2 つ（`@@ -81,0 +82,28 @@` と `@@ -83 +111 @@`）。`step before rc=123`。出力が `Version: 2.4.6` の後に `files/all/.claude/shared-files.json format` と `Formatter would have printed the following content:` を出し、先頭が `-` の行（消される行）が `delete` の 30〜41 行目の 12 行。違ったら（rc=0、rc=3、別のファイルの差）前提か台本が崩れているので、変更を残さず（`git restore .github/workflows/ci.yml`）、結果を notes に書き、mayor に wake mail で知らせて Task を fail で閉じる

- [ ] **Step 4: 日本語訳を notes に書いて `ci` のコミットを作る**

    コミットメッセージ（英語）:

    ```text
    ci: check the format of the shared JSON files with Biome

    The sync copies the files under files/all byte for byte, and the
    Biome check of tascon-frontend fails on the layout of the synced
    .claude/shared-files.json. Add a biome job that runs Biome 2.4.6,
    the version that target uses, pinned by its sha256, with the same
    indent settings on the JSON files under files/all, and make checks
    need it, so that a layout the targets reject fails here before it
    is synced.
    ```

    日本語訳（bead の notes に書く）: 「ci: 配る JSON の整形を Biome で確かめる／同期は files/all の下のファイルをバイトのまま写し、tascon-frontend の Biome の検査は写した .claude/shared-files.json の並べ方で落ちる。その配る先が使う版の Biome 2.4.6 を sha256 で固定して走らせ、同じ字下げの設定で files/all の下の JSON に当てる biome のジョブを足し、checks がそれを待つようにする。配る先が受け付けない並べ方を、同期の前にこのリポジトリで落とすため。」

    ```bash
    cd "$W"
    git add .github/workflows/ci.yml
    for c in check-docs check-links check-plan-completion; do bash ".lefthook/pre-commit/$c.sh"; echo "$c rc=$?"; done
    git-spice commit create -m "$(cat <<'EOF'
    ci: check the format of the shared JSON files with Biome
    ...（上のメッセージの全文）
    EOF
    )"
    git log -1 --format='%h %s'; git show --stat --format= HEAD
    ```

    Expected: 3 つの lefthook の台本が rc=0。`HEAD` が `ci: check the format of the shared JSON files with Biome` で、中身は `.github/workflows/ci.yml` だけ（29 行の追加・1 行の削除）

- [ ] **Step 5: manifest の `delete` を展開する（最小の直し）**

    `W/files/all/.claude/shared-files.json` の 30〜41 行目（`{"path": ".claude/skills/execution-plan", …},` の行から `{"path": ".claude/rules/scripts-authoring.md", …}` の行まで）を、「変えるファイルと役目」の `delete` の後の形の 2〜49 行目（最初の `{` の行から最後の `}` の行まで）に Edit で置き換える。1〜29 行目（`copy` と `"delete": [` の行）と、その後の `]`・`}` の 2 行は変えない。項目の順、鍵の順（`path` が先）、`repos` の名前の順を変えない。字下げは空白（object の `{` が 4 つ、鍵が 6 つ）、改行は LF、終わりに改行 1 つ

- [ ] **Step 6: 確かめが通り、中身が同じことを見る（REQ-001〜REQ-004）**

    ```bash
    cd "$W"
    bash "$X/bin/run-biome-step.sh" "$W" >"$X/out/step-after.log" 2>&1; echo "step after rc=$?"; cat "$X/out/step-after.log"
    diff <(jq -S . "$X/before.json") <(jq -S . files/all/.claude/shared-files.json) && echo "same content"
    q='[.copy, (.delete | map(to_entries | map(.key, (.value | tostring))))]'
    diff <(jq -c "$q" "$X/before.json") <(jq -c "$q" files/all/.claude/shared-files.json) && echo "same order"
    git diff -U0 -- files/all/.claude/shared-files.json | grep '^@@'
    git diff -U0 -- files/all/.claude/shared-files.json | grep '^-[^-]' | grep -vc '^-    {"path": '
    wc -l <files/all/.claude/shared-files.json; grep -c $'\r' files/all/.claude/shared-files.json; tail -c 2 files/all/.claude/shared-files.json | od -An -c
    sha256sum files/all/.claude/shared-files.json
    rm -rf "$X/fe" && mkdir -p "$X/fe/.claude"
    printf 'root = true\n\n[*]\nindent_style = space\nindent_size = 2\nend_of_line = lf\ninsert_final_newline = true\n' >"$X/fe/.editorconfig"
    printf '{\n  "formatter": { "useEditorconfig": true }\n}\n' >"$X/fe/biome.json"
    cp files/all/.claude/shared-files.json "$X/fe/.claude/shared-files.json"
    (cd "$X/fe" && "$N" npm exec --yes @biomejs/biome@2.4.6 -- ci --error-on-warnings . >"$X/out/fe-after.log" 2>&1; echo "fe ci after rc=$?")
    cp "$X/before.json" "$X/fe/.claude/shared-files.json"
    (cd "$X/fe" && "$N" npm exec --yes @biomejs/biome@2.4.6 -- ci --error-on-warnings . >"$X/out/fe-before.log" 2>&1; echo "fe ci before rc=$?")
    ```

    Expected: `step after rc=0`、出力が `Version: 2.4.6` と `Checked 1 file in … No fixes applied.`。`same content`・`same order`。hunk が 1 つ（`@@ -30,12 +30,48 @@`）で、消した行は 30〜41 行目の 1 行の object だけ（`grep -vc` が `0`。`copy` の行に差が無い）。79 行、CR が `0`、末尾が `}` と `\n`。sha256 が `319515835c6913c9f9d6170d64cfcbeee608743c772c6bbda3e504b3dacc1b42`（Step 1 の blob が違ったときは値が違ってよい）。`fe ci after rc=0`、`fe ci before rc=1`（配る先と同じ設定で、直す前は落ち、直した後は通る）。どれかが違えば Step 5 の置き換えを見直し、Step 6 をやり直す

- [ ] **Step 7: 日本語訳を notes に書いて `fix` のコミットを作る**

    コミットメッセージ（英語）:

    ```text
    fix: expand the delete entries of the shared files manifest

    Biome 2.4.6 in tascon-frontend rewrites the one-line objects of the
    delete list, so its CI fails on the synced .claude/shared-files.json
    (P-manBrown/tascon-frontend#981). Put each key of each delete entry
    on its own line and keep the short repos arrays on one line, which
    Biome leaves as they are. The content and the order of the entries
    and keys stay the same.
    ```

    日本語訳（bead の notes に書く）: 「fix: 配る manifest の delete の項目を展開する／tascon-frontend の Biome 2.4.6 は delete の一覧の 1 行の object を書き直すので、同期した .claude/shared-files.json でその CI が落ちる（P-manBrown/tascon-frontend#981）。delete の各項目の鍵を 1 行ずつに置き、短い repos の配列は 1 行のままにする。Biome はこの形に手を加えない。中身と、項目と鍵の順は変わらない。」

    ```bash
    cd "$W"
    git add files/all/.claude/shared-files.json
    for c in check-docs check-links check-plan-completion; do bash ".lefthook/pre-commit/$c.sh"; echo "$c rc=$?"; done
    git-spice commit create -m "$(cat <<'EOF'
    fix: expand the delete entries of the shared files manifest
    ...（上のメッセージの全文）
    EOF
    )"
    git log -1 --format='%h %s'; git show --stat --format= HEAD
    ```

    Expected: 3 つの lefthook の台本が rc=0。`HEAD` が `fix: expand the delete entries of the shared files manifest` で、中身は `files/all/.claude/shared-files.json` だけ（48 行の追加・12 行の削除）

- [ ] **Step 8: コミットの後の確かめ（REQ-007・REQ-008）**

    ```bash
    cd "$W"
    git status --short
    git log --format='%h %s' origin/main..HEAD
    git diff --name-only origin/main HEAD
    bash sync/tests/run.sh >"$X/out/sync-tests.log" 2>&1; echo "sync tests rc=$?"; tail -n 3 "$X/out/sync-tests.log"
    bash "$X/bin/run-biome-step.sh" "$W" >/dev/null 2>&1; echo "step at HEAD rc=$?"
    git rev-parse HEAD
    ```

    Expected: `git status --short` が何も出さない。`git log` が 2 行（上が `fix: expand the delete entries of the shared files manifest`、下が `ci: check the format of the shared JSON files with Biome`）。`git diff --name-only` が `.github/workflows/ci.yml` と `files/all/.claude/shared-files.json` の 2 行だけ。sync の試しが rc=0（`sync/tests/run.sh` はコミット済みの `HEAD` を読むのでコミットの後に走らせる）。`step at HEAD rc=0`。Step 1・3・6・8 の結果（`origin/main` の SHA、blob、rc、hunk、sha256、`HEAD` の SHA）を notes に書く。`$X` は publish の段が使うので消さない

### publish の段へ（PR に書くこと）

- ブランチ: `main`（`origin/main` の先端）から `fix/shared-files-json-formatting` を切る。コミットは下から `docs: add the requirements, design and plan for the shared files manifest format`（要件・設計・この計画の 3 つのファイルだけ）→ Task 1 の `ci` のコミット → Task 1 の `fix` のコミット。PR は `main` 向けの 1 本で、ほかのブランチ（開いているスタック #20〜#25・#38〜#52）の上に積まない（REQ-009）
- `docs` のコミットの日本語訳（bead の notes に書く）: 「docs: 配る manifest の整形の要件・設計・計画を足す」。body は「Add the requirements, the approved design and the implementation plan of the change that lays out files/all/.claude/shared-files.json the way Biome formats it and checks it in CI.」（訳: 「files/all/.claude/shared-files.json を Biome が整形する形に並べ、CI で確かめる変更の要件・承認済みの設計・実装計画を足す。」）
- `main` が Task 1 の後に動いて manifest か `ci.yml` が変わっていたら、Task 1 の Step 3〜8 の確かめをブランチの先端でやり直してから PR を作る。manifest に新しい `delete` の項目が入っていたら、それも 1 件 4 行に展開する
- PR を作る前に、ブランチの先端で Verification の「ブランチの全体の確かめ」と AC1〜AC3・AC5〜AC7 を判定し、判定した SHA と結果を Testing に書く。AC4 の CI と AC6 の PR の形は PR を作った後に判定する
- タイトル: `fix: lay out the shared files manifest the way Biome formats it`
- 本文の下書き（英語。`<...>` は判定の結果で埋める）:

    ```markdown
    ### Summary

    The Biome check of tascon-frontend (`yarn biome ci --error-on-warnings .`) fails on the `.claude/shared-files.json` that this repository syncs (P-manBrown/tascon-frontend#981), because Biome 2.4.6 rewrites the one-line objects of its `delete` list. The sync copies the file byte for byte, so this fixes the source `files/all/.claude/shared-files.json` instead of the target settings, and adds a CI job that checks the JSON files under `files/all` with the same Biome version and indent settings.

    ### Changes

    - `.github/workflows/ci.yml`: add a `biome` job that downloads the Biome 2.4.6 `biome-linux-x64` release, checks its sha256, and runs `biome format --indent-style=space --indent-width=2` on the JSON files under `files/all` that `git ls-files` lists. `checks` now needs it. The other jobs do not change
    - `files/all/.claude/shared-files.json`: put each key of each `delete` entry on its own line and keep the `repos` arrays on one line. The content (`jq -S .`), the order of the entries and keys, and the `copy` lines do not change
    - `docs/design/`: the requirements, the design and the plan of this change

    ### Testing

    Checked at `<branch tip SHA>` with Biome 2.4.6 from npm (`npm exec @biomejs/biome@2.4.6`; the release binary is linux-x64 only), running the script of the new CI step taken out of `ci.yml`:

    - Before the fix (the manifest of `main` at `<SHA>`): the step fails (xargs exit 123, Biome exit 1) and shows the 12 `delete` lines
    - After the fix: the step passes (exit 0)
    - `jq -S .` of the manifest is the same before and after, and so are the order of the entries and keys; `git diff` changes only the 12 `delete` lines
    - With the formatter settings of tascon-frontend (`.editorconfig` with `indent_style = space`, `indent_size = 2`, and `biome.json` with `formatter.useEditorconfig: true`), `biome ci --error-on-warnings .` exits 1 before and 0 after
    - `bash sync/tests/run.sh`: exit 0
    - Validation and Acceptance of the plan: <result per item>
    - CI `biome` and `checks`: <result>

    ### Related Issues (Optional)

    - P-manBrown/tascon-frontend#981

    ### Related Documents

    - ✅ Plan: docs/design/plans/active/shared-files-json-formatting.md
    - Spec: docs/design/specs/shared-files-json-formatting/requirements.md

    ### Notes (Optional)

    - After the merge, the `Sync shared files` run rebuilds `sync/dev-workflow-shared` of tascon-frontend and updates #981; its `biome` check is to pass then
    - The copy `.claude/shared-files.json` at the root of this repository gets the same layout through its own sync PR
    - The open stack #39-#47 adds two one-line `delete` entries; when it is rebased on this change, those entries need the same layout, or the new `biome` job fails on them
    ```

## Non-Goals

- 配る先（tascon-frontend ほか）の `biome.json`・`.editorconfig`・無視の設定を変えること（依頼）
- #981 を手で直すこと・#981 のブランチ（`sync/dev-workflow-shared`）に push すること（merge の後に `sync.yml` が更新する）
- 根の `.claude/shared-files.json` をこの PR で直すこと（同期の PR で受け取る）
- `sync/sync.sh` が書く配る先の `.claude/settings.json` の並べ方を変えること（R2。mayor に提案済み）
- 開いているスタック #39〜#47 の manifest をこの PR で書き直すこと（R1。mayor に提案済み）
- manifest の中身（`copy`・`delete` の項目）を変えること、`copy` の並べ方を変えること
- `biome.json` をこのリポジトリに置くこと、lefthook に整形を足すこと、`.claude/rules/shared-files-source.md` に手順を書き足すこと
- `files/all/` の JSON 以外（Markdown・台本）の整形、根の JSON を CI で確かめること
- 同期の台本で manifest を書き直す方式（B）、配る先ごとに整形の道具を走らせる方式（C）
- 確かめの一時の台本と factory の報告をリポジトリに入れること
- PR のマージ、マージ後の計画の移動（plan-completion の処理）

## Verification

### Validation and Acceptance

`git-spice-workflow` skill の「プルリクエスト作成ルール」が判定する項目。publish の段が、PR を作る前に `fix/shared-files-json-formatting` を checkout した状態で 1 件ずつ判定し、判定したコミット（ブランチの先端の SHA）と結果を PR の Testing に書く。満たさない項目があれば PR を作らない。「PR を作った後に判定」と書いた項目は PR を作った後に、「マージ後に判定」と書いた項目はマージの後に判定する。

ブランチの全体の確かめ（ブランチの先端で。`$X` の台本は Task 1 の物。無ければ Task 1 の Step 1 で置き直す）:

```bash
N="$GC_CITY/assets/bin/net-retry"
X=/tmp/dws-shared-files-json-formatting
"$N" git fetch origin main
git branch --show-current
git merge-base HEAD origin/main; git rev-parse origin/main
git log --format='%h %s' origin/main..HEAD
git diff --name-only origin/main...HEAD
git diff -U0 origin/main...HEAD -- files/all/.claude/shared-files.json .github/workflows/ci.yml | grep '^@@'
git show origin/main:files/all/.claude/shared-files.json >"$X/v-before.json"
diff <(jq -S . "$X/v-before.json") <(jq -S . files/all/.claude/shared-files.json) && echo "same content"
q='[.copy, (.delete | map(to_entries | map(.key, (.value | tostring))))]'
diff <(jq -c "$q" "$X/v-before.json") <(jq -c "$q" files/all/.claude/shared-files.json) && echo "same order"
rm -rf "$X/v-main" && git worktree add -q --detach "$X/v-main" origin/main
cp .github/workflows/ci.yml "$X/v-main/.github/workflows/ci.yml"
bash "$X/bin/run-biome-step.sh" "$X/v-main" >/dev/null 2>&1; echo "step on main manifest rc=$?"
git worktree remove --force "$X/v-main"
bash "$X/bin/run-biome-step.sh" "$PWD" >/dev/null 2>&1; echo "step on branch rc=$?"
cp files/all/.claude/shared-files.json "$X/fe/.claude/shared-files.json"
(cd "$X/fe" && "$N" npm exec --yes @biomejs/biome@2.4.6 -- ci --error-on-warnings . >/dev/null 2>&1; echo "fe ci rc=$?")
python3 -c 'import yaml; d = yaml.safe_load(open(".github/workflows/ci.yml")); print(d["jobs"]["checks"]["needs"]); print(d["jobs"]["biome"]["env"])'
bash sync/tests/run.sh >/dev/null 2>&1; echo "sync tests rc=$?"
"$N" npx --yes markdownlint-cli2 docs/design/specs/shared-files-json-formatting/requirements.md docs/design/specs/shared-files-json-formatting/design.md docs/design/plans/active/shared-files-json-formatting.md
```

Expected: `fix/shared-files-json-formatting`。`merge-base` と `origin/main` が同じ SHA。`git log` が 3 行（上から `fix:`・`ci:`・`docs:`）。`git diff --name-only` が `.github/workflows/ci.yml`・`files/all/.claude/shared-files.json`・3 つの文書の 5 行だけ。hunk が manifest に 1 つ（`@@ -30,12 +30,48 @@`）、`ci.yml` に 2 つ。`same content`・`same order`。`step on main manifest rc=123`、`step on branch rc=0`、`fe ci rc=0`。`needs` に `biome`、env に `BIOME_VERSION: 2.4.6` と `BIOME_SHA256: 6bc192f1…da59d`。sync の試しが rc=0。markdownlint の指摘が 0 件。

- [ ] AC1（REQ-001・REQ-002）: manifest の中身が `main` と同じ（`same content`）で、項目・鍵・`repos` の名前の順も同じ（`same order`）。差は `delete` の 12 行の置き換えだけ（hunk 1 つ）。`delete` の各 object が `{`・鍵ごとの行・`}` の形で、`repos` が 1 行、LF、終わりに改行 1 つ。判定: 上の確かめと Task 1 の Step 6
- [ ] AC2（REQ-003）: biome 2.4.6 の `biome format --indent-style=space --indent-width=2`（CI のジョブの台本）が、直した後の manifest に exit 0、`main` の manifest に落ちる（rc=123、biome は exit 1）で `delete` の行の差を出す。判定: 上の `step on main manifest`・`step on branch` と Task 1 の Step 3・6 の出力
- [ ] AC3（REQ-004）: tascon-frontend と同じ整形の設定を置いた一時のディレクトリで、直した後の manifest に `biome ci --error-on-warnings` が exit 0。判定: 上の `fe ci rc=0` と Task 1 の Step 6
- [ ] AC4（REQ-005・REQ-006）: `ci.yml` に「変えるファイルと役目」のとおりの `biome` のジョブがあり、`checks` の `needs` が `[test, shellcheck, markdownlint, biome]`。ほかのジョブは変わっていない（`ci.yml` の hunk が 2 つだけ）。PR を作った後に判定: PR の先端で `biome`・`test`・`shellcheck`・`markdownlint`・`checks` が success（`"$GC_CITY/assets/bin/net-retry" gh pr checks <PR> --repo P-manBrown/dev-workflow-shared`）。`biome` のジョブの記録に `biome-linux-x64: OK`（sha256 の確かめ）と `Version: 2.4.6` がある
- [ ] AC5（REQ-007）: `bash sync/tests/run.sh` が rc=0。判定: 上の確かめと Task 1 の Step 8
- [ ] AC6（REQ-008・REQ-009）: `git diff --name-only origin/main...HEAD` が 5 つのファイルだけ（根の `.claude/shared-files.json`・`sync/`・lefthook・`.claude/rules/shared-files-source.md` は出ない。`biome.json` は無い）。merge base が `origin/main`、コミットは `docs`・`ci`・`fix` の 3 つでこの順、英語の件名と body を持ち、各コミットの前に日本語訳が bead の notes にあり、3 つの lefthook の台本を stage した状態で走らせて rc=0 だった。PR を作った後に判定: PR は `main` 向けの 1 本で、タイトルが `fix: lay out the shared files manifest the way Biome formats it`、本文は英語で template の 6 つの節を持ち、Related Documents が `- ✅ Plan: docs/design/plans/active/shared-files-json-formatting.md` と `- Spec: docs/design/specs/shared-files-json-formatting/requirements.md`（`gh pr view <PR> --json title,baseRefName,body`）
- [ ] AC7（REQ-010）: R1（スタック #39〜#47 の manifest の載せ直し）と R2（`sync/sync.sh` の `jq --indent 2` の settings.json）の提案が、mayor に plain mail（件名に `[wake]` 無し）で 1 通ずつ送られている。要件の段が送った mc-wisp-4dxgyd（R1）と mc-wisp-97rmos（R2）で満たす。判定: `gc mail peek mc-wisp-4dxgyd`・`gc mail peek mc-wisp-97rmos` で件名・宛先・rig（dev-workflow-shared）・`tech-debt-tracker` skill での記録の依頼を見る。PR の差に提案の中身が入っていない
- [ ] AC8（REQ-011）: マージ後に判定。マージのコミットでの `Sync shared files` の走りの tascon-frontend の行列のジョブが success。tascon-frontend #981（閉じられていれば次の同期の PR）の本文の `Source commit:` がマージ後の `main` のコミットで、その PR の最新の CI の `biome` が success（`"$GC_CITY/assets/bin/net-retry" gh pr checks 981 --repo P-manBrown/tascon-frontend`）

### 要件との対応

| ID | Status | 満たす所 |
|---|---|---|
| REQ-001 | covered | 「変えるファイルと役目」の `delete` の後の形、Task 1（Step 5・6 の `same content`・`same order`・hunk）、AC1 |
| REQ-002 | covered | 「変えるファイルと役目」の `delete` の後の形、Task 1（Step 5・6）、AC1 |
| REQ-003 | covered | 「確かめに使う一時の置き場と台本」、Task 1（Step 3・6）、AC2 |
| REQ-004 | covered | Task 1（Step 6 の `fe ci`）、AC3 |
| REQ-005 | covered | 「変えるファイルと役目」の `biome` のジョブと `needs`、Task 1（Step 2・3）、AC4 |
| REQ-006 | covered | AC4（PR を作った後に判定） |
| REQ-007 | covered | Task 1（Step 8）、ブランチの全体の確かめ、AC5 |
| REQ-008 | covered | 「変えるファイルと役目」、Non-Goals、Task 1（Step 8 の `git diff --name-only`）、AC6 |
| REQ-009 | covered | 「段の順と依存」、Task 1（Step 4・7）、「publish の段へ」、AC6 |
| REQ-010 | covered | 要件の段が送った mc-wisp-4dxgyd・mc-wisp-97rmos（Decision Log）、AC7 |
| REQ-011 | covered | AC8（マージ後に判定）、「publish の段へ」の Notes |

## Decision Log

- 2027-01-02（計画）: 実装の Task は 1 つにし、その中で `ci` と `fix` の 2 つのコミットを作る。item の flow（落ちる確かめを書く→落ちることを見る→直す→通ることを見る）に、「確かめのジョブを足して今の manifest で落ちることを見る→manifest を直して通ることを見る」がそのまま合い、要件の REQ-009 のコミットの順（`ci` が先、`fix` が後）も 1 つの worktree の中で守れるため。Task を 2 つに分けると別の item の worktree になり、2 つのコミットが 1 本に並ばない
- 2027-01-02（計画）: `ci` のコミットだけの状態では `biome` のジョブが落ちるが、そのまま残す。PR の CI は先端で判定され、「確かめが今の manifest で落ちる」ことをコミットの並びでも示せるため（設計 3 の見込みのとおり）
- 2027-01-02（計画）: 手元の確かめは、`ci.yml` から取り出したジョブの台本を、`$RUNNER_TEMP/biome` を `npm exec --yes @biomejs/biome@<BIOME_VERSION>` の shim にして走らせる（`run-biome-step.sh`）。Dev Container が aarch64 で `biome-linux-x64` が動かず（計画を書くときに `rosetta error` で確かめた）、それでも CI の台本そのもの（`git ls-files` の glob、`xargs` の引数）を確かめたいため。単体の版と npm の版は同じ release（要件の仮定 A2）。sha256 は計画を書くときに単体の版を取って確かめた
- 2027-01-02（計画）: 確かめの置き場を rig の外の `/tmp/dws-shared-files-json-formatting/` に決めた。Task 1 と publish の段が別の session で同じ台本と入力を使えるようにするため
- 2027-01-02（計画）: `biome` のジョブは `markdownlint` の後、`checks` の前に置き、step 名は `Install Biome` と `Check the format of the shared JSON files` にした。`shellcheck` のジョブ（`Install ShellCheck`・`Run ShellCheck`）と同じ並びにし、何を確かめるかを名前で分かるようにするため。一時のファイルの注記も既存の 2 つのジョブと同じ文にした
- 2027-01-02（計画）: REQ-010 の 2 通の提案は、要件の段（brainstorming の lane、`superpowers__brainstorming-mc-wisp-u1u2wa`）が既に mayor に plain mail で送っていた（mc-wisp-4dxgyd: スタック #39〜#47 の manifest の `delete` を展開した形に直す、mc-wisp-97rmos: `sync.sh` が書く配る先の settings.json が biome で落ちうる。計画を書くときに `gc mail inbox mayor` で確かめた）。同じ提案を 2 度送らないため、この計画も Task も送り直さず、AC7 はその 2 通で判定する
- 2027-01-02（計画）: PR のタイトルは `fix: lay out the shared files manifest the way Biome formats it`、ブランチは `fix/shared-files-json-formatting` にした。PR は配る先の CI の失敗を直すので type は `fix`（設計 3）、ブランチ名は workflow の道の slug に合わせた
- 2027-01-02（計画）: 計画を書くときに、session の scratchpad に `origin/main`（`2fbf37a`）を detach した一時の worktree を作り、この計画の `biome` のジョブと `needs` の変更、`delete` の後の形をそのまま当てて確かめた。`run-biome-step.sh` は直す前の manifest で rc=123（biome の出力は `delete` の 12 行の差）、直した後で rc=0、ジョブが無い `ci.yml` で rc=3。`jq -S .` と項目・鍵の順は同じ、manifest の hunk は `@@ -30,12 +30,48 @@`、`ci.yml` の hunk は `@@ -81,0 +82,28 @@` と `@@ -83 +111 @@`。tascon-frontend と同じ設定の一時のディレクトリで `biome ci --error-on-warnings .` は直す前が exit 1、直した後が exit 0。一時のコミットの上で `bash sync/tests/run.sh` は rc=0。リポジトリのファイルは変えていない
- 2027-01-02（計画）: この計画の code block の中の字下げは空白で書いた。計画は PR に入り、CI の markdownlint の MD010（hard tabs）が code block の中のタブも落とすため
