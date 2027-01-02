---
schema: gc.build.plan.v1
workflow:
  id: dws-lb6in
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
    - path: docs/design/specs/plan-completion-tests-in-targets/requirements.md
      hash: sha256:084de609645923e6917aa4d5fe3181ab63afd2c4857149926c100a8e87f3fe79
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011]
    - path: docs/design/specs/plan-completion-tests-in-targets/design-candidate.md
      hash: sha256:7e6f171fb5f43e9244f5f40b6c5e323d85e84389685e99574b15ad4c0aef86d7
    - path: beads/dws-c0d5w
      hash: bead:dws-c0d5w
    - path: files/all/.lefthook/pre-commit/tests
      hash: git:038529fb56d53bc0c44dd60f23cfe44d2f362fad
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

# 配る plan-completion の確かめの試しも配る 実装計画

Spec: docs/design/specs/plan-completion-tests-in-targets/requirements.md

> **実装の lane へ:** 下の `### Task 1` は decompose で 1 つの実装の bead になる。Task は formula の prepare-worktree の手順が用意した item の worktree（`origin/main` の先端で detached）で行い、ブランチは作らない・push しない。ブランチの作成・文書のコミット・push・PR の作成は publish の段の仕事で、Task には無い（下の「publish の段へ」）。各 Step は checkbox（`- [ ]`）で追う。

**Goal:** 配る台本 `check-plan-completion.sh`・`check-links.sh` の試し `files/all/.lefthook/pre-commit/tests/` の 7 ファイル（中身はコミット `038529f` と同じ）を main に足して同期で配り、配る先（まず tascon-backend の同期の PR #861）の CI `checks` で、配る台本と同じ版の試しが走って通るようにする。

**Architecture:** 足すのは `files/all/.lefthook/pre-commit/tests/` の 7 ファイルで、manifest `files/all/.claude/shared-files.json` の `copy` の最後と `files/all/.claude/rules/shared/shared-files.md` の `paths` の最後に 1 つずつ足す。中身は `git cherry-pick -n 038529f` で取る（9 ファイル・+417/−1）。配る台本・`markdown.jq`・ルール・CI のワークフローは変えない。直す前の main と直した HEAD から、配る先の main の一時の clone へ `sync/sync.sh` を走らせて、試しが落ちる事と通る事を比べる。

**Tech Stack:** bash、git、jq、`sync/sync.sh`、`gh`、ShellCheck v0.11.0、markdownlint-cli2、git-spice

---

## Summary

tascon-backend の同期の PR #861 の CI `checks` が、tascon-backend が自分で持つ `.lefthook/pre-commit/tests/test-check-plan-completion.sh` の 8 件（`FAIL post-merge item without 根拠: exit / reason` など）で落ちている。原因は版の食い違い: 同期で配る `check-plan-completion.sh` と `markdown.jq` は計画の `## Verification` を読むが、配っていない試しの fixtures は tascon-backend の古い節 `## Validation and Acceptance` のままで、「マージ後に判定」の項目が読まれない。依頼は dws-c0d5w（人のメール mc-wisp-4i1tbv の (2)）、workflow root は dws-lb6in（superpowers-build）。要件は Spec の行の `requirements.md`（REQ-001〜REQ-011）、承認した設計は `docs/design/specs/plan-completion-tests-in-targets/design-candidate.md`（方式 A）。

- 直し方: 開いているスタックの #39 のコミット `038529f`（「test: share the tests of the pre-commit checks」）の中身を、main の上にそのまま置く。試しは節を `Verification` にし、プロジェクトの言葉を除いた版
- 実装の Task は 1 つ（Task 1: 直す前の再現 → 中身を当てる → dws の試し → コミット → 同期の試し → 3 つの配る先での確かめ → lint → mayor への知らせ）。変更はまとまった 1 つのコミットで、再現と確かめを同じ lane で続けて行う方が、証拠（REQ-005〜REQ-007）を 1 か所に残せるため
- ブランチ `test/plan-completion-tests-in-targets`・`docs` のコミット・PR は publish の段が行う（「publish の段へ」）。PR に入るのは REQ-001・REQ-002 の 9 ファイルと、この flow の 3 つの文書（要件・設計・この計画）だけ
- 計画を書くとき（2027-01-02）に、`origin/main`（`2fbf37a`）を detach した一時の worktree で `git cherry-pick -n 038529f` が衝突なく当たり、`bash files/all/.lefthook/pre-commit/tests/run.sh` が `0 test file(s) failed` になることを確かめた（Decision Log）
- マージ後に、`sync.yml` の同期で #861 に試しの上書きが足され、#861 の CI `checks` が通ることを確かめる（Verification の「マージ後に判定」）

今の状態（2027-01-02）: 計画を書いた。Task 1 から始める。

再開する人へ: 上の「今の状態」から再開する。決めたことは「Decision Log」にある。

## Current System

`origin/main`（2027-01-02 の時点で `2fbf37afa1c083dc4f5161cee6e930f6b55fa792`）の状態。計画を書くときに fetch して確かめた。

- `files/all/.lefthook/pre-commit/` には `check-docs.sh`（100755）・`check-links.sh`・`check-plan-completion.sh`・`lib/index.sh`（どれも 100644）があり、`tests/` は無い
- manifest `files/all/.claude/shared-files.json` の `copy` は 1 行に 1 つの文字列で、最後は `".github/COMMIT_CONVENTION"`（後ろに `,` が無い）。その後に `delete` の配列が続く
- `files/all/.claude/rules/shared/shared-files.md` の front matter の `paths` の最後は `".github/COMMIT_CONVENTION/**"`（27 行目）で、その次の行が `---`
- `check-plan-completion.sh` と `files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq`（`post_merge_items`）は `## Verification` の中の「マージ後に判定」の項目を読む。根の `.lefthook/pre-commit/check-plan-completion.sh` は `files/all/` の版と同じ中身
- `038529f`（`038529fb56d53bc0c44dd60f23cfe44d2f362fad`）は #39 `test/shared-pre-commit-tests` のコミットで、#20・#21・#23・#24・#25・#38 の上にある。9 ファイル・+417/−1: `files/all/.lefthook/pre-commit/tests/` の 7 ファイル（`run.sh`・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/decision.txt`・`fixtures/plan-active.txt`・`fixtures/plan-completed.txt`。どれも 100644）を足し、manifest の `copy` の最後に `".lefthook/pre-commit/tests"`（+2/−1）、`shared-files.md` の `paths` の最後に `".lefthook/pre-commit/tests/**"`（+1）を足す
- `tests/run.sh` は隣の `test-*.sh` を `bash` で走らせ、最後に `<n> test file(s) failed` を出し、終了コードは落ちたファイルの数。`helpers.sh` の `check` は通れば `ok   <name>`、落ちれば `FAIL <name>` と `expected:`・`actual:` の行を出す
- `sync/sync.sh <source> <target> <name>` は source の HEAD の木から読み、target の作業木と index を書き換える（コミットしない）。manifest の `copy` の項目ごとに `copied: <path>` を出し、最後に `result: changed` か `result: no-changes`。ディレクトリの項目は中のファイルを 1 つずつ写し、mode も写す
- `sync/targets.txt` は tascon-backend・tascon-frontend・devcontainer-features。`.github/workflows/sync.yml` は main への push で、これらとこのリポジトリ自身に `sync/dev-workflow-shared` ブランチの PR を出す／更新する
- `.github/workflows/ci.yml` の `test` ジョブは `bash sync/tests/run.sh` と、`git ls-files -z -- ':(glob)files/all/**/tests/run.sh'` で見つけた `run.sh` を全部 `bash` で走らせる。`shellcheck` ジョブは ShellCheck v0.11.0（sha256 `8c3be12b05d5c177a04c29e3c78ce89ac86f1595681cab149b65b97c4e227198`）を `git ls-files -z -- '*.sh'` に走らせる。`markdownlint` ジョブは markdownlint-cli2 で `.markdownlint-cli2.jsonc` に従う。`checks` が 3 つの成功を求める
- `bash sync/tests/run.sh` は `ok - ...` の行を出し（2027-01-02 の main で 121 行）、落ちた物は `not ok - ...`。試しはコミット済みの HEAD を読む
- `.claude/rules/shared-files-source.md`: 共通ファイルを足すときは manifest と `shared-files.md` の `paths` を同じ PR で直し、`bash sync/tests/run.sh` を全件通す。配る台本の試しは `files/all/<台本の道>/tests/run.sh` に置く。`sync/targets.txt` のリポジトリ名を `docs/design/` 以外のファイルに書かない
- 手元に ShellCheck は無い（CI と同じ版を一時の置き場に取って使う）。`lefthook.yml` は無いので `git commit` で pre-commit の台本は自動で走らない
- tascon-backend の main（設計のときは `90cd2fc`）は `.lefthook/pre-commit/tests/` を自分で持ち、fixtures は `## Validation and Acceptance`。tascon-frontend・devcontainer-features は `.lefthook/pre-commit/tests/` を持たない（設計の F2・F10）
- 設計のときに、直す前の main から tascon-backend の main の一時の clone へ同期すると F1 の 8 件が FAIL、`038529f` を当てた HEAD からだと 2 つの `run.sh` が `0 test file(s) failed` になることを確かめてある（設計の F6）

## Proposed Implementation

### 変えるファイルと役目

| ファイル | 変え方 | 役目 | 誰が |
|---|---|---|---|
| `files/all/.lefthook/pre-commit/tests/run.sh` | 足す（`038529f` と同じ） | 隣の `test-*.sh` を全部走らせ、落ちた数を終了コードにする | Task 1 |
| `files/all/.lefthook/pre-commit/tests/helpers.sh` | 足す（同じ） | 試しの共通の関数（`check`・`stops`・`passes` 等） | Task 1 |
| `files/all/.lefthook/pre-commit/tests/test-check-links.sh` | 足す（同じ） | `check-links.sh` の試し | Task 1 |
| `files/all/.lefthook/pre-commit/tests/test-check-plan-completion.sh` | 足す（同じ） | `check-plan-completion.sh` の試し | Task 1 |
| `files/all/.lefthook/pre-commit/tests/fixtures/decision.txt`・`plan-active.txt`・`plan-completed.txt` | 足す（同じ。計画の fixtures の節は `## Verification`） | 試しが使う決定・計画の文書 | Task 1 |
| `files/all/.claude/shared-files.json` | `copy` の最後の `".github/COMMIT_CONVENTION"` に `,` を付け、次の行に `".lefthook/pre-commit/tests"` を足す | 試しを同期で配る | Task 1 |
| `files/all/.claude/rules/shared/shared-files.md` | `paths` の最後に `".lefthook/pre-commit/tests/**"` を足す | 配る先で試しを共通ファイルとして扱う | Task 1 |
| `docs/design/specs/plan-completion-tests-in-targets/requirements.md`・`design-candidate.md` | 足す | PR の Spec と設計 | publish の段 |
| `docs/design/plans/active/plan-completion-tests-in-targets.md` | 足す（この計画） | PR の Plan | publish の段 |

ほかのファイル（配る台本 `check-plan-completion.sh`・`check-links.sh`・`markdown.jq`、ルール `plans-maintenance.md`、`.github/workflows/` の下、根の `.lefthook/pre-commit/tests/`、配る先のリポジトリ）は変えない（REQ-003）。factory の報告（`implementation-summary.md`・`review-report.md`・`factory-run.md` 等）と一時の clone は PR に入れない。

### 段の順と依存

- Task 1 だけ。再現（Step 1・2）→ 中身を当てる（Step 3）→ dws の試し（Step 4）→ コミット（Step 5）→ 同期の試し（Step 6）→ 配る先での確かめ（Step 7・8）→ lint と差の確かめ（Step 9・10）→ mayor への知らせ（Step 11）。Step 2 の再現が期待と違えば変更を残さず止まる
- 同期の試しと配る先での確かめはコミットした HEAD を読むので、コミット（Step 5）の後に行う（`sync/sync.sh`・`sync/tests/run.sh` は source の HEAD の木を読む）
- Task 1 は item の worktree の detached HEAD に `git-spice commit create` でコミットする。ブランチを作らない・push しない
- コミットメッセージは英語で body 付き（`git-spice-workflow` skill）。コミットの前に、日本語訳を bead の notes に書く。hook を飛ばさない（`--no-verify` 等を付けない）
- 確かめで試しが落ちる、または同期が止まった時は、推測で中身を変えず、落ちた試しと出力を notes に記録し、mayor に wake mail で知らせて Task を fail で閉じる（REQ-010 の (2)）

### 確かめに使う一時の置き場（リポジトリに入れない）

各 lane は自分の session の scratchpad の下の `plan-completion-tests-in-targets/`（以下 `X`）を使う。配る先の clone は `X` の中に作り、配る先のリポジトリに push しない。

| 道 | 中身 |
|---|---|
| `$X/<repo>-main` | 配る先の main の clone（Step 1）。同期は必ずこれの写しに行う |
| `$X/tb-before` | 直す前の main から同期した tascon-backend の写し（Step 2） |
| `$X/<repo>-after` | 直した HEAD から同期した写し（Step 7・8） |
| `$X/shellcheck-v0.11.0/shellcheck` | CI と同じ版の ShellCheck（Step 9） |
| `$X/out/` | 同期と試しの出力 |

### Task 1: 配る台本の試しを `files/all/` に足して、配る先で確かめる

**Files:**

- Create: `files/all/.lefthook/pre-commit/tests/run.sh`・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`・`fixtures/decision.txt`・`fixtures/plan-active.txt`・`fixtures/plan-completed.txt`（中身は `038529f`）
- Modify: `files/all/.claude/shared-files.json`（`copy` の最後）、`files/all/.claude/rules/shared/shared-files.md`（`paths` の最後、27 行目の後）
- Test: `files/all/.lefthook/pre-commit/tests/run.sh`、`sync/tests/run.sh`、配る先の一時の clone での `.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh`

**Acceptance:** Verification の AC1〜AC5 を、この Task の中で満たす（AC1・AC2 の CI の結果は PR の後に publish の段が見る）。

作業の場所: item の worktree（以下 `W`）。各 Step の前に次を設定する（`S` は自分の session の scratchpad の絶対の道）:

```bash
W=$(git rev-parse --show-toplevel)
X="$S/plan-completion-tests-in-targets"
N="$GC_CITY/assets/bin/net-retry"
```

- [ ] **Step 1: 置き場を作り、配る先の main を clone する**

    ```bash
    git -C "$W" status --short
    "$N" git -C "$W" fetch origin main
    git -C "$W" rev-parse HEAD origin/main
    rm -rf "$X" && mkdir -p "$X/out"
    for r in tascon-backend tascon-frontend devcontainer-features; do
        "$N" gh repo clone "P-manBrown/$r" "$X/$r-main" -- --quiet
        echo "$r $(git -C "$X/$r-main" rev-parse HEAD)"
    done
    ```

    Expected: `git status` は何も出ない。`HEAD` と `origin/main` が同じ SHA（計画のときは `2fbf37a…`）。3 つの clone の SHA を notes に書く。`HEAD` が `origin/main` と違えば（worktree を用意した後に main が動いた時）、両方の SHA を notes に書き、`HEAD` を「直す前の main」として続ける（main の動きは publish の段が扱う）。`git status` に何か出たら、worktree が用意の手順どおりでないので、notes に書いて mayor に wake mail で知らせ、Task を fail で閉じる

- [ ] **Step 2: 直す前の main から同期して、落ちることを見る（REQ-005 の再現）**

    ```bash
    cp -a "$X/tascon-backend-main" "$X/tb-before"
    bash "$W/sync/sync.sh" "$W" "$X/tb-before" tascon-backend >"$X/out/tb-before.sync" 2>&1
    echo "sync rc=$?"; tail -n 1 "$X/out/tb-before.sync"
    (cd "$X/tb-before" && bash .lefthook/pre-commit/tests/run.sh) >"$X/out/tb-before.tests" 2>&1
    echo "tests rc=$?"
    grep '^FAIL' "$X/out/tb-before.tests"
    tail -n 1 "$X/out/tb-before.tests"
    ```

    Expected: `sync rc=0`。`tests rc=1`。`FAIL` の行がちょうど次の 8 行（F1 と同じ）:

    ```text
    FAIL post-merge item without 根拠: exit
    FAIL post-merge item without 根拠: reason
    FAIL post-merge item with an unknown 結果: exit
    FAIL post-merge item with an unknown 結果: reason
    FAIL Validation and Acceptance rewritten: exit
    FAIL Validation and Acceptance rewritten: reason
    FAIL completed plan loses a 根拠 line: exit
    FAIL completed plan loses a 根拠 line: reason
    ```

    最後の行が `1 test file(s) failed`。違ったら（通る、別の試しが落ちる、同期が止まる）前提が崩れているので、変更を残さず、出力を notes に書き、mayor に wake mail で知らせて Task を fail で閉じる。結果（rc と FAIL の行）を notes に書く

- [ ] **Step 3: `038529f` の中身を当てる（REQ-001・REQ-002）**

    ```bash
    cd "$W"
    git cherry-pick -n 038529f
    echo "cherry-pick rc=$?"
    git status --short
    ```

    Expected: `cherry-pick rc=0`。`git status` が次の 9 行（どれも index に入った状態）:

    ```text
    M  files/all/.claude/rules/shared/shared-files.md
    M  files/all/.claude/shared-files.json
    A  files/all/.lefthook/pre-commit/tests/fixtures/decision.txt
    A  files/all/.lefthook/pre-commit/tests/fixtures/plan-active.txt
    A  files/all/.lefthook/pre-commit/tests/fixtures/plan-completed.txt
    A  files/all/.lefthook/pre-commit/tests/helpers.sh
    A  files/all/.lefthook/pre-commit/tests/run.sh
    A  files/all/.lefthook/pre-commit/tests/test-check-links.sh
    A  files/all/.lefthook/pre-commit/tests/test-check-plan-completion.sh
    ```

    衝突したら（main が動いて manifest か `shared-files.md` の最後の行が変わった時）: `git reset -q --hard HEAD`（Step 1 で作業木が空なのを確かめてある）の後、`git checkout 038529f -- files/all/.lefthook/pre-commit/tests` で 7 ファイルを取り、manifest の `copy` の最後の文字列の後ろに `,` を付けて次の行に前の行と同じ字下げ（空白 4 つ）で `".lefthook/pre-commit/tests"` を、`shared-files.md` の `paths` の最後の行の次に前の行と同じ字下げ（空白 2 つ）で `- ".lefthook/pre-commit/tests/**"` を Edit で足し、`git add` する。main と `038529f` の差と、当て方を Decision Log に書く

- [ ] **Step 4: dws で試しを走らせ、中身を確かめる（REQ-001・REQ-002・REQ-004）**

    ```bash
    cd "$W"
    bash files/all/.lefthook/pre-commit/tests/run.sh >"$X/out/dws-tests.log" 2>&1
    echo "dws tests rc=$?"; grep -c '^FAIL' "$X/out/dws-tests.log"; tail -n 1 "$X/out/dws-tests.log"
    git diff --cached 038529f -- files/all/.lefthook/pre-commit/tests/ | wc -l
    git ls-files -s files/all/.lefthook/pre-commit/tests/ | awk '{print $1}' | sort | uniq -c
    git ls-tree -r 038529f -- files/all/.lefthook/pre-commit/tests/ | awk '{print $1}' | sort | uniq -c
    grep -rn 'Validation and Acceptance' files/all/.lefthook/pre-commit/tests/fixtures/
    grep -n '^## Verification$' files/all/.lefthook/pre-commit/tests/fixtures/plan-active.txt files/all/.lefthook/pre-commit/tests/fixtures/plan-completed.txt
    jq -r '.copy[-1]' files/all/.claude/shared-files.json
    sed -n '/^paths:/,/^---$/p' files/all/.claude/rules/shared/shared-files.md | tail -n 2
    git diff --cached --numstat origin/main -- files/all/.claude/shared-files.json files/all/.claude/rules/shared/shared-files.md
    ```

    Expected: `dws tests rc=0`、`FAIL` が `0`、最後の行が `0 test file(s) failed`。`038529f` との差が `0` 行。mode は 2 つとも `7 100644`。`grep -rn 'Validation and Acceptance'` は何も出ない。`## Verification` が 2 つの fixtures に 1 行ずつ。`.copy[-1]` が `.lefthook/pre-commit/tests`。`paths` の最後が（空白 2 つの字下げの）`- ".lefthook/pre-commit/tests/**"` と `---`。numstat が `2 1 files/all/.claude/shared-files.json` と `1 0 files/all/.claude/rules/shared/shared-files.md`。Step 3 で衝突した時は、`038529f` との差の行が manifest・`shared-files.md` に無いこと（`tests/` の差は 0 行のまま）を見る

- [ ] **Step 5: 日本語訳を notes に書いてコミットする**

    コミットメッセージ（英語。`038529f` と同じ）:

    ```text
    test: share the tests of the pre-commit checks

    Distribute the tests of check-links.sh and check-plan-completion.sh from
    the main of tascon-backend, so every target runs the same tests as the
    shared scripts. The plan heading is Verification, as the shared scripts
    read it, and the non-document file of the tests no longer names a
    language.
    ```

    日本語訳（bead の notes に書く）: 「test: pre-commit の確かめの試しを共通にする／tascon-backend の main から check-links.sh と check-plan-completion.sh の試しを配り、どの配る先も共通の台本と同じ試しを走らせるようにする。共通の台本が読むとおり計画の見出しは Verification にし、試しの文書でないファイルはもう言語の名前を書かない。」

    ```bash
    cd "$W"
    for c in check-docs check-links check-plan-completion; do bash ".lefthook/pre-commit/$c.sh"; echo "$c rc=$?"; done
    git-spice commit create -m "$(cat <<'EOF'
    test: share the tests of the pre-commit checks

    Distribute the tests of check-links.sh and check-plan-completion.sh from
    the main of tascon-backend, so every target runs the same tests as the
    shared scripts. The plan heading is Verification, as the shared scripts
    read it, and the non-document file of the tests no longer names a
    language.
    EOF
    )"
    git log -1 --format='%h %s'
    git show --stat --format= HEAD | tail -n 1
    ```

    Expected: 3 つの台本が rc=0。`HEAD` の件名が `test: share the tests of the pre-commit checks`。`9 files changed, 417 insertions(+), 1 deletion(-)`（Step 3 で衝突した時は、manifest・`shared-files.md` の行の数が同じ +3/−1 であること）。`HEAD` の SHA を notes に書く

- [ ] **Step 6: 同期の試しを走らせる（REQ-004）**

    ```bash
    cd "$W"
    bash sync/tests/run.sh >"$X/out/sync-tests.log" 2>&1
    echo "sync tests rc=$?"; grep -c '^not ok' "$X/out/sync-tests.log"; grep -c '^ok' "$X/out/sync-tests.log"
    ```

    Expected: `sync tests rc=0`、`not ok` が `0`。`ok` の数を notes に書く（計画のときの main で 121）

- [ ] **Step 7: 直した HEAD から tascon-backend へ同期して、通ることを見る（REQ-006）**

    ```bash
    cp -a "$X/tascon-backend-main" "$X/tascon-backend-after"
    bash "$W/sync/sync.sh" "$W" "$X/tascon-backend-after" tascon-backend >"$X/out/tb-after.sync" 2>&1
    echo "sync rc=$?"; grep -x 'copied: .lefthook/pre-commit/tests' "$X/out/tb-after.sync"; tail -n 1 "$X/out/tb-after.sync"
    git -C "$X/tascon-backend-after" status --short -- .lefthook/pre-commit/tests
    (cd "$X/tascon-backend-after" && bash .lefthook/pre-commit/tests/run.sh) >"$X/out/tb-after.lefthook.log" 2>&1
    echo "lefthook tests rc=$?"; tail -n 1 "$X/out/tb-after.lefthook.log"
    (cd "$X/tascon-backend-after" && bash .claude/skills/plan-completion/scripts/tests/run.sh) >"$X/out/tb-after.plan-completion.log" 2>&1
    echo "plan-completion tests rc=$?"; tail -n 1 "$X/out/tb-after.plan-completion.log"
    ```

    Expected: `sync rc=0`、`copied: .lefthook/pre-commit/tests` の行があり、最後が `result: changed`。`git status` で `.lefthook/pre-commit/tests/` の下の 5 ファイル（`fixtures/plan-active.txt`・`fixtures/plan-completed.txt`・`helpers.sh`・`test-check-links.sh`・`test-check-plan-completion.sh`）が `M`（設計の F6。数が違えば、その道と差を notes に書く）。2 つの `run.sh` が `rc=0` で、どちらのログも最後が `0 test file(s) failed`。落ちたら、推測で中身を変えず、ログを notes に書き、mayor に wake mail で知らせて Task を fail で閉じる（REQ-010 の (2)）

- [ ] **Step 8: 直した HEAD から tascon-frontend・devcontainer-features へ同期する（REQ-007）**

    ```bash
    for r in tascon-frontend devcontainer-features; do
        cp -a "$X/$r-main" "$X/$r-after"
        bash "$W/sync/sync.sh" "$W" "$X/$r-after" "$r" >"$X/out/$r.sync" 2>&1
        echo "$r sync rc=$?"; tail -n 1 "$X/out/$r.sync"
        git -C "$X/$r-after" status --short -- .lefthook/pre-commit/tests | awk '{print $1}' | sort | uniq -c
        (cd "$X/$r-after" && bash .lefthook/pre-commit/tests/run.sh) >"$X/out/$r.tests" 2>&1
        echo "$r tests rc=$?"; tail -n 1 "$X/out/$r.tests"
    done
    ```

    Expected: 2 つとも `sync rc=0`、最後が `result: changed`、`.lefthook/pre-commit/tests/` の下が `7 A`（新しく足される）、`tests rc=0`、最後が `0 test file(s) failed`。落ちた、または同期が止まったら Step 7 と同じく扱う

- [ ] **Step 9: ShellCheck と markdownlint を走らせる（REQ-008）**

    ```bash
    cd "$X"
    a=shellcheck-v0.11.0.linux.x86_64.tar.xz
    "$N" curl -fsSL -o "$a" "https://github.com/koalaman/shellcheck/releases/download/v0.11.0/$a"
    echo "8c3be12b05d5c177a04c29e3c78ce89ac86f1595681cab149b65b97c4e227198  $a" | sha256sum --check --strict
    tar -xJf "$a"
    cd "$W"
    git ls-files -z -- '*.sh' | xargs -0 "$X/shellcheck-v0.11.0/shellcheck"; echo "shellcheck rc=$?"
    "$N" npx --yes markdownlint-cli2 files/all/.claude/rules/shared/shared-files.md; echo "markdownlint rc=$?"
    ```

    Expected: `sha256sum` が `OK`。`shellcheck rc=0` で指摘の出力が無い。`markdownlint rc=0` で `0 error(s)`。手元が x86_64 でなく取った ShellCheck が動かない時は、その旨を notes に書き、CI の `shellcheck` ジョブの結果で判定する（publish の段の AC2）

- [ ] **Step 10: 差とコミットの形を確かめる（REQ-003・REQ-009）**

    ```bash
    cd "$W"
    git merge-base HEAD origin/main; git rev-parse origin/main
    git log --format='%h %s' origin/main..HEAD
    git diff --name-only origin/main...HEAD
    git diff --name-only origin/main...HEAD -- files/all/.lefthook/pre-commit/check-plan-completion.sh files/all/.lefthook/pre-commit/check-links.sh files/all/.claude/skills/plan-completion/scripts/lib/markdown.jq files/all/.claude/rules/shared/plans-maintenance.md .github/ .lefthook/ | wc -l
    git status --short
    ```

    Expected: `merge-base` と `origin/main` が同じ SHA。`git log` が 1 行（`test: share the tests of the pre-commit checks`）。`git diff --name-only` が Step 3 の 9 つの道だけ。変えないファイルの差が `0`。`git status` が何も出ない

- [ ] **Step 11: スタックへの影響を mayor に plain mail で知らせる（REQ-010 の (1)）**

    bead の notes に送った記録が無い時だけ、1 通送る（件名に `[wake]` を付けない）:

    ```bash
    gc mail send mayor -s "[my-city] 提案: スタック #21 に 1f0da33 を下ろす (plan-completion-tests-in-targets)" -m "$(cat <<'EOF'
    dev-workflow-shared の提案（dev-workflow-shared の tech-debt-tracker skill で記録してほしい）。

    何か: build dws-lb6in（plan-completion-tests-in-targets）の PR が main に入ると、files/all/.lefthook/pre-commit/tests/（038529f と同じ中身、計画の節は Verification）が main に入る。その後に開いているスタック（#20〜#25・#38〜#52）を main の上に積み直すと:
    - #39 の 038529f の追加は main と同じ中身なので、中身の無いコミットになるか衝突なく落ちる
    - #21 feat/plan-post-merge-checks は check-plan-completion.sh と markdown.jq を Post-merge Checks にするが、main から来た試しの fixtures は Verification のまま。#21〜#38 の先端で dws の CI の test が落ちる
    - 1f0da33（fixtures と期待の文を Post-merge Checks に合わせる）を #21 に下ろすと直る

    どの rig か: dev-workflow-shared。スタックを直すのはこの build の範囲の外。
    EOF
    )"
    ```

    Expected: 送れた。送った日時と件名を notes に書く。`$X` は publish の段が使わないので消してよい（publish の段は自分の `X` で確かめ直す）

### publish の段へ（PR に書くこと）

- ブランチ: `main`（`origin/main` の先端）から `test/plan-completion-tests-in-targets` を切る（スタックの `test/shared-pre-commit-tests` とは別の名前）。コミットは下から `docs: add the requirements, design and plan for sharing the pre-commit tests`（要件・設計・この計画の 3 つのファイルだけ）→ Task 1 の `test` のコミット。PR は `main` 向けの 1 本（REQ-009）
- `main` が Task 1 の後に動いていたら、Task 1 の Step 3〜10 をブランチの先端でやり直してから PR を作る（要件の R1・R2。別の build shared-files-json-formatting が同じ manifest を変える）
- PR を作る前に、ブランチの先端で Verification の「ブランチの全体の確かめ」と AC1〜AC5 を判定し、判定した SHA と結果を Testing に書く。CI の結果（AC1 の一部・AC2 の CI）は PR を作った後に判定する
- タイトル: `test: share the tests of the pre-commit checks`
- 本文の下書き（英語。`<...>` は判定の結果で埋める）:

    ```markdown
    ### Summary

    The sync PR of P-manBrown/tascon-backend#861 fails `checks` in the plan-completion tests (`FAIL post-merge item without 根拠: exit / reason` and 7 more), because the synced `check-plan-completion.sh` and `markdown.jq` read the plan heading `## Verification` while the target keeps its own older tests whose fixtures use `## Validation and Acceptance`. This distributes the tests of the shared pre-commit scripts from `files/all/`, so every target runs the tests that match the shared scripts.

    ### Changes

    - `files/all/.lefthook/pre-commit/tests/`: the tests of `check-links.sh` and `check-plan-completion.sh` (`run.sh`, `helpers.sh`, two test files and three fixtures). The plan fixtures use `## Verification`, as the shared scripts read it. The content is the same as 038529f of the open stack
    - `files/all/.claude/shared-files.json`: copy `.lefthook/pre-commit/tests` to the targets
    - `files/all/.claude/rules/shared/shared-files.md`: add `.lefthook/pre-commit/tests/**` to `paths`, in the same order as the manifest
    - `docs/design/`: the requirements, design and plan of this change

    ### Testing

    Checked at `<branch tip SHA>`:

    - `bash files/all/.lefthook/pre-commit/tests/run.sh`: `0 test file(s) failed`. `git diff 038529f -- files/all/.lefthook/pre-commit/tests/` is empty
    - `bash sync/tests/run.sh`: exit 0, <n> ok
    - Before the fix (`main` at `<SHA>`), syncing into a temporary clone of tascon-backend `main` (`<SHA>`) makes `.lefthook/pre-commit/tests/run.sh` fail the 8 checks of #861 (`1 test file(s) failed`)
    - After the fix, syncing into a fresh clone of it overwrites 5 files under `.lefthook/pre-commit/tests/`, and both `.lefthook/pre-commit/tests/run.sh` and `.claude/skills/plan-completion/scripts/tests/run.sh` give `0 test file(s) failed`
    - Syncing into temporary clones of tascon-frontend (`<SHA>`) and devcontainer-features (`<SHA>`) exits 0 and adds the tests, which give `0 test file(s) failed`
    - ShellCheck v0.11.0 on the tracked `*.sh` and markdownlint on the changed Markdown: no findings
    - Validation and Acceptance of the plan: <result per item>
    - CI `checks`: <result>

    ### Related Issues (Optional)

    - P-manBrown/tascon-backend#861

    ### Related Documents

    - ✅ Plan: docs/design/plans/active/plan-completion-tests-in-targets.md
    - Spec: docs/design/specs/plan-completion-tests-in-targets/requirements.md

    ### Notes (Optional)

    - After the merge, the `Sync shared files` run updates #861 with the shared tests. The Related Documents failure of #861 is a separate fix
    - The copy of the tests at the root of this repository (`.lefthook/pre-commit/tests/`) comes with the sync PR into this repository after the merge
    - Restacking the open stack on this: 038529f of #39 becomes empty, and #21 needs 1f0da33 (fixtures for `Post-merge Checks`) or its `test` job fails
    ```

## Non-Goals

- 依頼の (1)（同期の PR の本文の Related Documents）。dws-ur7tt で扱う
- 計画の節の名前を変えること（`Verification` → `Post-merge Checks` はスタックの #21 の仕事）
- plan-completion の SKILL.md・`judge-completion.sh` などを配ること（スタックの #41 の仕事。#861 の CI はこれで落ちていない）
- tascon-backend に残る `## Validation and Acceptance` の計画・SKILL.md の扱い（設計の F9。配る先の側の事で、スタックの引き継ぎで扱う）
- `check-links.sh` の試しの中身を変えること（同じ `tests/` に入るので一緒に配るが、中身は `038529f` のまま）
- 配る台本・`markdown.jq`・ルール `plans-maintenance.md`・CI のワークフローを変えること
- 開いているスタックを直す・積み直すこと（S4 の影響を mayor に知らせるだけ）
- 配る先のファイル・設定を直すこと、配る先のブランチ（#861 の `sync/dev-workflow-shared` を含む）に push すること
- 根の `.lefthook/pre-commit/tests/` をこの PR で写すこと（マージ後の自身への同期の PR が足す）
- 方式 B（節の名前を `Validation and Acceptance` に戻す）・C（両方の節を読む）・D（スタックのマージを待つ）
- 一時の clone と factory の報告をリポジトリに入れること、PR のマージ、マージ後の計画の移動（plan-completion の処理）

## Verification

### Validation and Acceptance

`git-spice-workflow` skill の「プルリクエスト作成ルール」が判定する項目。publish の段が、PR を作る前に `test/plan-completion-tests-in-targets` を checkout した状態で 1 件ずつ判定し、判定したコミット（ブランチの先端の SHA）と結果を PR の Testing に書く。満たさない項目があれば PR を作らない。「PR を作った後に判定」と書いた部分は PR を作った後に、「マージ後に判定」と書いた項目はマージの後に判定する。

ブランチの全体の確かめ（ブランチの先端で。`S` は自分の session の scratchpad の絶対の道）:

```bash
N="$GC_CITY/assets/bin/net-retry"; X="$S/plan-completion-tests-in-targets"
"$N" git fetch origin main
git branch --show-current
git merge-base HEAD origin/main; git rev-parse origin/main
git log --format='%h %s' origin/main..HEAD
git diff --name-only origin/main...HEAD
git diff 038529f -- files/all/.lefthook/pre-commit/tests/ | wc -l
git ls-files -s files/all/.lefthook/pre-commit/tests/ | awk '{print $1}' | sort | uniq -c
jq -r '.copy[-1]' files/all/.claude/shared-files.json
sed -n '/^paths:/,/^---$/p' files/all/.claude/rules/shared/shared-files.md | tail -n 2
bash files/all/.lefthook/pre-commit/tests/run.sh | tail -n 1
bash sync/tests/run.sh >/dev/null 2>&1; echo "sync tests rc=$?"
"$N" npx --yes markdownlint-cli2 files/all/.claude/rules/shared/shared-files.md docs/design/specs/plan-completion-tests-in-targets/requirements.md docs/design/specs/plan-completion-tests-in-targets/design-candidate.md docs/design/plans/active/plan-completion-tests-in-targets.md
```

Expected: `test/plan-completion-tests-in-targets`。`merge-base` と `origin/main` が同じ SHA。`git log` が 2 行（上が `test: share the tests of the pre-commit checks`、下が `docs:` のコミット）。`git diff --name-only` が Task 1 の 9 つの道と 3 つの文書の 12 行だけ。`038529f` との差が `0` 行。mode が `7 100644`。`.copy[-1]` が `.lefthook/pre-commit/tests`、`paths` の最後が（空白 2 つの字下げの）`- ".lefthook/pre-commit/tests/**"`。試しの最後の行が `0 test file(s) failed`、`sync tests rc=0`、markdownlint の指摘が 0 件。配る先での確かめ（AC3・AC4）は、`main` が Task 1 の後に動いていなければ Task 1 の Step 2・7・8 の notes を根拠にし、動いていれば Task 1 の Step 1・2・7・8 を `W` をブランチの根にして走らせ直す。

- [ ] AC1（REQ-001・REQ-002・REQ-003・REQ-009）: `main` の上の 1 つの PR が、`files/all/.lefthook/pre-commit/tests/` の 7 ファイル（中身と mode は `038529f` と同じ）を足し、manifest の `copy` の最後に `".lefthook/pre-commit/tests"`、`shared-files.md` の `paths` の最後に `".lefthook/pre-commit/tests/**"` を足す。ほかの配る物・CI のワークフロー・根の写しは変えない。コミットは `docs` と `test` の 2 つでこの順、英語の件名と body を持ち、各コミットの前に日本語訳が bead の notes にある。判定: 上の確かめの `git log`・`git diff --name-only`・`038529f` との差・mode・`.copy[-1]`・`paths`、Task 1 と publish の段の bead の notes。PR が `main` 向けの 1 本であることは PR を作った後に判定: `"$N" gh pr view <PR> --repo P-manBrown/dev-workflow-shared --json baseRefName,title`
- [ ] AC2（REQ-004・REQ-008）: dws で `bash files/all/.lefthook/pre-commit/tests/run.sh` が `0 test file(s) failed`、`bash sync/tests/run.sh` が全件 ok。ShellCheck v0.11.0 と markdownlint の指摘が 0 件。判定: 上の確かめと Task 1 の Step 9 の notes。PR の CI の `test`（足した `run.sh` を走らせた行 `# files/all/.lefthook/pre-commit/tests/run.sh` を含む）・`shellcheck`・`markdownlint`・`checks` が success であることは PR を作った後に判定: `"$N" gh pr checks <PR> --repo P-manBrown/dev-workflow-shared`
- [ ] AC3（REQ-005・REQ-006）: 直す前の `main` から tascon-backend の `main` の一時の clone へ同期すると、`.lefthook/pre-commit/tests/run.sh` が F1 の 8 件で FAIL し `1 test file(s) failed`。直した HEAD から新しい写しへ同期すると、同期が終了 0 で、`.lefthook/pre-commit/tests/run.sh` と `.claude/skills/plan-completion/scripts/tests/run.sh` がどちらも `0 test file(s) failed`。判定: Task 1 の Step 2・7 の notes（使った SHA を Testing に書く）
- [ ] AC4（REQ-007）: 直した HEAD から tascon-frontend・devcontainer-features の `main` の一時の clone へ同期すると、どちらも終了 0 で、足された `.lefthook/pre-commit/tests/run.sh` が `0 test file(s) failed`。判定: Task 1 の Step 8 の notes
- [ ] AC5（REQ-010）: S4 のスタックへの影響が mayor に plain mail で 1 通送られている。確かめで試しが落ちた、または同期が止まった場合は、その出力が wake mail で送られ、中身を推測で変えていない。判定: Task 1 の Step 11 の notes（と、落ちた時の Step 2・7・8 の notes）
- [ ] AC6（REQ-011）: マージのコミットでの `Sync shared files` の走りで tascon-backend の行列のジョブが success になり、更新された #861（`sync/dev-workflow-shared`）の `.lefthook/pre-commit/tests/` が配る版になり、#861 の CI `checks` の最新の結論が success。マージ後に判定: `"$GC_CITY/assets/bin/net-retry" gh pr checks 861 --repo P-manBrown/tascon-backend`

### 要件との対応

| ID | Status | 満たす所 |
|---|---|---|
| REQ-001 | covered | 「変えるファイルと役目」、Task 1（Step 3・4）、AC1 |
| REQ-002 | covered | 「変えるファイルと役目」、Task 1（Step 3・4）、AC1 |
| REQ-003 | covered | 「変えるファイルと役目」、Non-Goals、Task 1（Step 10）、AC1 |
| REQ-004 | covered | Task 1（Step 4・6）、ブランチの全体の確かめ、AC2 |
| REQ-005 | covered | Task 1（Step 1・2）、AC3 |
| REQ-006 | covered | Task 1（Step 7）、AC3 |
| REQ-007 | covered | Task 1（Step 8）、AC4 |
| REQ-008 | covered | Task 1（Step 9）、ブランチの全体の確かめ、AC2 |
| REQ-009 | covered | Task 1（Step 5・10）、「publish の段へ」、AC1 |
| REQ-010 | covered | 「段の順と依存」、Task 1（Step 2・7・8 の落ちた時、Step 11）、AC5 |
| REQ-011 | covered | AC6（マージ後に判定）、「publish の段へ」の Notes |

## Decision Log

- 2027-01-02（計画）: 中身は `git cherry-pick -n 038529f` で取り、コミットメッセージも `038529f` と同じにした。要件の TS-1 のとおり、スタックを積み直したとき `038529f` の追加が同じ中身になり、レビューする人が 2 つを同じ物と見分けられるため
- 2027-01-02（計画）: 実装の Task は 1 つにし、ブランチ・`docs` のコミット・push・PR は publish の段に任せた。City の決まり（publish の段がある flow では、実装はコミットだけ）と、build の文書は publish の段が PR に入れる決まりのため。変更は 1 つのコミットにまとまり、再現・確かめを同じ lane で続けて行う方が証拠を 1 か所に残せる
- 2027-01-02（計画）: TDD の「落ちる試しを先に」は、dws の中ではなく配る先の一時の clone で行う（Step 2 → Step 7）。足す試しは既にある台本の試しで、dws の中では足した時点から通る。落ちていたのは配る先の版の食い違いで、それを再現して比べるのが要件の REQ-005・REQ-006 のため
- 2027-01-02（計画）: ブランチの名前は `test/plan-completion-tests-in-targets` にした。スタックの #39 が `test/shared-pre-commit-tests` を使っていて、同じ名前にすると origin のブランチと食い違うため
- 2027-01-02（計画）: `038529f` が当たらない時の当て方（Step 3）は、衝突しうるのが manifest と `shared-files.md` の最後の行だけなので、`tests/` は `038529f` から取り、2 つの行だけを手で足す手順にした。main の配る台本が変わって試しが落ちる時は、要件の REQ-010 の (2) のとおり推測で直さず mayor に知らせる
- 2027-01-02（計画）: 一時の clone は各 lane の session の scratchpad の下に作る（要件の「一時の clone は作業木の外（scratchpad）に作り」）。publish の段は、main が動いていなければ Task 1 の notes を根拠にし、動いていれば自分の scratchpad で作り直す
- 2027-01-02（計画）: Step 1 で `HEAD` が `origin/main` と違っても Task を止めず、`HEAD` を「直す前の main」として続けることにした。worktree を用意した後に main が動くのは普通に起こり、`HEAD` も main のコミットなので再現の比べる元として使える。main の動きへの追従は publish の段が Step 3〜10 をやり直して扱う。作業木が空でない時だけは用意の手順が崩れているので止める
- 2027-01-02（計画）: ShellCheck は手元に無いので、CI と同じ版（v0.11.0）を同じ sha256 で確かめて一時の置き場に取る。CI と同じ版で走らせるのが要件の REQ-008 のため
- 2027-01-02（計画）: スタックへの影響の知らせ（REQ-010 の (1)）は Task 1 の最後の Step に置いた。確かめを終えた lane が、S4 の影響が実際に当たることを知った上で送るため。重ねて送らないよう notes を見てから送る
- 2027-01-02（計画）: 計画の front matter の `status` は `draft` にした。この後に plan-review の段があり、計画の承認はその段が決めるため
- 2027-01-02（計画）: この計画の code block の中の字下げは空白で書いた。計画は PR に入り、CI の markdownlint の MD010（hard tabs）が code block の中のタブも落とすため
- 2027-01-02（計画）: 計画を書くときに、`origin/main`（`2fbf37a`）を detach した一時の worktree に `git cherry-pick -n 038529f` を当て、衝突なく 9 ファイルが index に入り、`bash files/all/.lefthook/pre-commit/tests/run.sh` が `0 test file(s) failed` になり、`038529f` の `tests/` との差が 0 行であることを確かめた。同じ日に main の上で `bash sync/tests/run.sh` が rc=0・`ok` 121 行であることも見た。確かめの worktree は消した。配る先の clone での再現と直りは設計の F6・F10 で確かめてあり、計画では走らせ直していない
