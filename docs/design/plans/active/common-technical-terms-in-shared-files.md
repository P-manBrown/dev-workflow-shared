---
schema: gc.build.plan.v1
workflow:
  id: dws-blcjx
  formula: build-basic
methodology:
  pack: gascity
  name: build-basic
producer:
  formula: build-basic
  stage: plan
  attempt: 1
status: approved
trace:
  upstream:
    - path: docs/design/specs/common-technical-terms-in-shared-files/requirements.md
      hash: sha256:bec2afb0ab398eb3ba9cc3833f17424b520b4021c74fd98713fb23322f4bc807
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008]
    - path: files/all
      hash: git:5085408ffb618ae0daf5e91cb3ec1e68bcd4581b
    - path: beads/dws-2oq3h
      hash: bead:dws-2oq3h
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

# 共有ファイル（`files/all/`）の技術用語を、日本語の技術文書で普通に使う書き方に直す 実装計画

Spec: docs/design/specs/common-technical-terms-in-shared-files/requirements.md

> **実装の lane へ:** 下の `### Task 1` は decompose で 1 つの実装の bead になる。Task は prepare-worktree の手順が用意した item の worktree（source anchor の bead の metadata `work_dir`。`origin/main` で detached）で行い、Step 1 で土台のブランチの先端へ detached のまま移る。ブランチを作らず、push しない。ブランチの作成・文書のコミット・push・PR の作成は publish の段の仕事（下の「publish の段へ」）。各 Step は checkbox（`- [ ]`）で追う。launcher の checkout（rig の根）のファイルは変えない。

## Summary

`files/all/` の下の共有ファイル 13 個に残る、和語に置き換えた技術用語（段・印・道・版・枝・載せ直す・走らせる・流れ・道具・写し・台本）を、requirements の「直す所の表」（31 行）のとおりカタカナか英語に直す。意味・手順・構成は変えない。依頼は dws-2oq3h、workflow root は dws-blcjx（build-basic）、要件は Spec の行の `requirements.md`（REQ-001〜REQ-008、仮定 A1〜A6）。

- 土台は `docs/review-walkthrough-one-step-at-a-time`（PR #52、`5085408`）。一部のファイル（`review-walkthrough/SKILL.md` など）は `main` に無いので、その上に積む。PR は 1 本
- 実装の Task は 1 つ（Task 1）。書き換え → 確かめ → rule・Skill の比較テスト → コミット 1 つ。1 つの item の worktree で続けて行う方が、比較テストの後にだけコミットする順を 1 か所で守れ、コミットも 1 か所にそろうため
- 比較テスト（REQ-005）は、item の worktree の根の同期後のパスに変更前と変更後のファイルを未コミットで置き、`rule-tester` で行う。計画を書くとき（2027-01-02）に確かめたこと: この環境で `rule-tester` は動く（guard の hook は `CLAUDE_PROJECT_DIR` を受け取る）。入れ子の worktree に置いた rule は、その worktree の作業ツリーの中身で差し込まれる。Skill ツールは、セッションの project のディレクトリ（launcher の checkout）の `.claude/skills/` だけを読み、入れ子の worktree の SKILL.md を読まない。新しく作った skill のディレクトリは、`touch` して 40 秒待っても `Unknown skill` のまま（Decision Log）
- そのため、4 つの SKILL.md の比較テストは flow の中で行えない見込みが高い。Step 6 で確かめ、行えなければ SKILL.md の変更を土台に戻して PR に入れず（REQ-005・制約 C4）、mayor に wake のメールを送る（City の規則 2）。rule 5 つと、rule・Skill でない 4 つ（hook の script・COMMIT_CONVENTION・`.gitmessage`・`bug.yml`）は PR に入る

今の状態（2027-01-02）: 計画を書いた。Task 1 は未着手。

再開する人へ: Task 1 の Step を、チェックの無い所から行う。決めたことは「Decision Log」にある。

## Current System

2027-01-02 の時点。計画を書くときに `origin` を fetch し、`5085408` を detach した一時の worktree で確かめた。

- `origin/docs/review-walkthrough-one-step-at-a-time` の先端は `5085408ffb618ae0daf5e91cb3ec1e68bcd4581b`。`origin/main`（`2fbf37a`）はその祖先
- requirements の REQ-006 の `git grep` を `5085408` で実行すると、「直す所の表」の 31 行と「残す所の表」の行だけが出る（行番号は requirements の表と同じ）
- 4 つのテストの `run.sh`（`files/all/.claude/hooks/tests/run.sh`・`files/all/.claude/skills/plan-completion/scripts/tests/run.sh`・`files/all/.lefthook/pre-commit/tests/run.sh`・`sync/tests/run.sh`）は `5085408` で全件通る（rc=0）
- `shellcheck` は手元の環境に無い。CI（`.github/workflows/ci.yml`）の `shellcheck` のジョブが `v0.11.0` で実行する。markdownlint は `.markdownlint-cli2.jsonc`（MD013・MD060 は無効）で、CI が実行する
- `lefthook.yml` は `5085408` に無い。根の `.lefthook/pre-commit/` に `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` があり、`git commit` では自動で実行されない
- `files/all/.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md` の 59〜62 行の表は、列の区切りがそろっていない（表示の幅で見出し 117、データの行 124 と 120。全角を 2 と数える）。同じファイルの type の表（上の表）は表示の幅でそろっている
- `files/all/.github/COMMIT_CONVENTION/.gitmessage` の 25 行の字下げは、24 行の `build/choreの判定:` とその後ろの空白の後ろにそろえてある。直す語はどちらもその後ろにあるので、字下げは変わらない
- 根の `.claude/` に、同期で受け取った共有ファイルのコピーがある（`.claude/rules/shared/` の rule、`.claude/skills/` の `doc-gardening`・`git-spice-workflow`・`tech-debt-tracker`）。根に無いのは、`.claude/rules/shared/lefthook-ci-placement.md`、`.claude/skills/plan-completion/SKILL.md`（根の `.claude/skills/plan-completion/` には `scripts/lib/markdown.jq` だけがある）、`.claude/skills/review-walkthrough/`（`5085408` の `git ls-tree` で確かめた）。根のコピーは `files/all/` の版と違う所がある（例: `planとPRの対応は` で始まる行は、根の `plans-maintenance.md` では 39 行で `plan-completion` skill、`files/all/` では 29 行で `git-spice-workflow` skill を指す）
- `.claude/hooks/protect-shared-files.sh`（PreToolUse の Edit・Write）は、manifest が配るパス（根のコピー）への書き込みを止める。`files/all/` の下は止めない
- `.claude/agents/rule-tester.md` と `.claude/hooks/rule-tester-guard.sh` は `main` とこの土台にある。計画を書くときに、このセッション（project のディレクトリは rig の根）から `rule-tester` を起動し、次を確かめた
  - Read が guard で止められない。Bash の環境の `CLAUDE_PROJECT_DIR` は空だが、hook の command には入る
  - Bash で rig の根の下の worktree へ `cd` した後に起動すると、`rule-tester` の作業ディレクトリはその worktree になる。そこの `.claude/rules/shared/plans-maintenance.md` に `files/all/` の版を未コミットで置き、`docs/design/plans/rule-test-fixture.md` を読ませると、置いた版の 29 行が差し込まれた
  - 同じ worktree の `.claude/skills/git-spice-workflow/SKILL.md` に `files/all/` の版を置き、`touch` して 40 秒待っても、Skill ツールは launcher の checkout の `.claude/skills/git-spice-workflow/` を読んだ（Base directory がそこ。本文は根のコピー）。新しく置いた `.claude/skills/review-walkthrough/` は `Unknown skill`
- 前の flow（PR #52 など）では、Bash の環境の `CLAUDE_PROJECT_DIR` が空なことから、比較テストを「行えない」と記録していた。上の確かめのとおり、rule の比較テストはこの条件では行える

## Proposed Implementation

### 変えるファイルと役目

| ファイル（`files/all/` からの相対） | 直す所の表の行 | 比較テスト | 誰が |
|---|---|---|---|
| `.claude/hooks/plan-completion-trigger.sh` | 1 | 要らない（rule・Skill でない） | Task 1 |
| `.claude/rules/shared/hooks-authoring.md` | 2〜4 | 要る（rule） | Task 1 |
| `.claude/rules/shared/lefthook-ci-placement.md` | 5〜7 | 要る（rule） | Task 1 |
| `.claude/rules/shared/plans-maintenance.md` | 8 | 要る（rule） | Task 1 |
| `.claude/rules/shared/scripts-authoring.md` | 9 | 要る（rule） | Task 1 |
| `.claude/rules/shared/shared-files.md` | 10・11 | 要る（rule） | Task 1 |
| `.claude/skills/doc-gardening/SKILL.md` | 12 | 要る（Skill） | Task 1 |
| `.claude/skills/git-spice-workflow/SKILL.md` | 13〜21 | 要る（Skill） | Task 1 |
| `.claude/skills/plan-completion/SKILL.md` | 22・23 | 要る（Skill） | Task 1 |
| `.claude/skills/review-walkthrough/SKILL.md` | 24〜28 | 要る（Skill） | Task 1 |
| `.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md` | 29 | 要らない | Task 1 |
| `.github/COMMIT_CONVENTION/.gitmessage` | 30 | 要らない | Task 1 |
| `.github/ISSUE_TEMPLATE/bug.yml` | 31 | 要らない | Task 1 |

ほかに PR に入るのは、この計画と `docs/design/specs/common-technical-terms-in-shared-files/requirements.md` だけ（publish の段）。`files/all/.claude/rules/shared/claude-md-maintenance.md`、根の共有ファイルのコピー（`files/` の外の `.claude/`・`.github/`）、このリポジトリが持つファイル（`AGENTS.md`・`.claude/rules/shared-files-source.md`・`docs/decisions/`・`docs/tech-debt/`）、テストと fixtures は変えない（REQ-002〜REQ-004）。比較テストの記録・decomposition・implementation summary・review・factory-run の報告は PR に入れない。

### 段の順と依存

- Task 1 だけ。土台へ移る（Step 1）→ 変更前の確かめ（Step 2）→ 書き換え（Step 3・4）→ 変更後の確かめ（Step 5）→ 比較テストができるかの確かめ（Step 6）→ rule の比較テスト（Step 7）→ Skill の比較テスト（Step 8）→ 片付けと最後の確かめ（Step 9）→ コミット（Step 10）→ 記録（Step 11）
- 比較テストで取り消すと決まったファイル、比較テストを行えなかったファイルは、コミットの前に土台の中身に戻す。コミットに入るのは比較テストを終えたファイルと、比較テストが要らないファイルだけ
- コミットは 1 つ。item の worktree の detached HEAD に `git-spice commit create` で作る（計画の前の flow で、detached HEAD でもコミットできることを確かめてある）。hook を飛ばさない

### Task 1: 共有ファイルの技術用語を直し、比較テストを行ってコミットする

**Files:**

- Modify: 上の表の 13 ファイル（`files/all/` の下。item の worktree で）
- Test（一時。コミットしない）: item の worktree の根の同期後のパス（`.claude/rules/shared/<名前>.md`・`.claude/skills/<名前>/SKILL.md`）に置く変更前と変更後のファイル、`docs/design/plans/rule-test-fixture.md`
- Record（コミットしない）: workflow root（dws-blcjx）の metadata `gc.build.implementation_summary_path` が指す implementation summary。比較テストの結果はその中の節に書く（Step 2 で `REC` に入れる）

**Acceptance criteria:** 要件の AC1〜AC6・AC8 のうち flow の中で確かめられる分（下の Verification）。比較テストを行ったファイルごとに、プロンプトと変更前・変更後の答えの要点と判定が `comparison-test.md` にある。行えなかったファイルは土台の中身のままで、mayor にメールが送られている。

以下の Step では `WT` を item の worktree、`BASE` を Step 1 で決める土台のコミット、`REC` を上の Record のパスとする。

- [ ] **Step 1: item の worktree に入り、土台の先端へ移る（REQ-004・REQ-007）**

```bash
WT="<source anchor の bead の metadata work_dir>"
cd "$WT" && pwd -P
git status --short
"$GC_CITY/assets/bin/net-retry" git fetch origin docs/review-walkthrough-one-step-at-a-time main
git rev-parse origin/docs/review-walkthrough-one-step-at-a-time
git switch --detach origin/docs/review-walkthrough-one-step-at-a-time
BASE=$(git rev-parse HEAD); echo "$BASE"
git merge-base --is-ancestor origin/main HEAD && echo main-is-ancestor
test -f files/all/.claude/skills/review-walkthrough/SKILL.md && echo base-ok
```

Expected: `pwd -P` が `WT`。`git status` が何も出さない。`BASE` が `5085408ffb618ae0daf5e91cb3ec1e68bcd4581b`（土台が進んでいれば新しい SHA でよい）。`main-is-ancestor` と `base-ok` が出る。

- `git status` が何か出すなら、prepare-worktree の食い違い。何も変えず bead に記録して止まる
- `origin/docs/review-walkthrough-one-step-at-a-time` が無い（スタックが先に merge された）なら、`origin/main` に `files/all/.claude/skills/review-walkthrough/SKILL.md` があることを確かめて `origin/main` を土台にし、item の記録に書く（publish の段が `main` から切るため）。どちらにも無ければ bead に記録して止まる
- 土台が `5085408` でないときは、直す所を行番号でなく「直す所の表」の字で探す（requirements の R2）

- [ ] **Step 2: 変更前の状態を控える（REQ-003・REQ-006）**

```bash
REC=$(gc bd show dws-blcjx --json | jq -r 'if type == "array" then .[0] else . end | .metadata["gc.build.implementation_summary_path"] // empty'); echo "$REC"
mkdir -p "$(dirname "$REC")"
git grep -n -P '(?<!手)段(?!落)|印|道|版|枝|載せ直|走ら|流す|流れ|道具|(?<!書き)写|台本|知らせ|試し' -- files/all > /tmp/dws-uw0iw-grep-before.txt; wc -l < /tmp/dws-uw0iw-grep-before.txt
for t in files/all/.claude/hooks/tests/run.sh files/all/.claude/skills/plan-completion/scripts/tests/run.sh files/all/.lefthook/pre-commit/tests/run.sh sync/tests/run.sh; do bash "$t" >/dev/null 2>&1; echo "$t rc=$?"; done
```

Expected: `git grep` の行が、「直す所の表」の行と「残す所の表」の行だけ（`5085408` では 50 行）。4 つの `run.sh` が `rc=0`。

- [ ] **Step 3: 直す所の表のとおりに書き換える（REQ-001・REQ-002・REQ-003）**

Edit ツールで、下の「前」を「後」に 1 つずつ置き換える。「前」は各ファイルに 1 回だけ出る字（行番号は `5085408`）。前後の字・空白・箇条書きの形は変えない。根の共有ファイルのコピー（`files/` の外）は直さない（protect-shared-files の hook が止める）。

| # | ファイル（`files/all/` からの相対）:行 | 前 | 後 |
|---|---|---|---|
| 1 | `.claude/hooks/plan-completion-trigger.sh:55` | `Related Documents の印を人に知らせ` | `Related Documents のマーカーを人に知らせ` |
| 2 | `.claude/rules/shared/hooks-authoring.md:27` | `で道具にファイルを直させるとき` | `でツールにファイルを直させるとき` |
| 3 | 同 `:29` | `- 道具が意味を変えないと保証している直しだけを適用する。安全な直しと危険な直しを分ける道具では` | `- ツールが意味を変えないと保証している直しだけを適用する。安全な直しと危険な直しを分けるツールでは` |
| 4 | 同 `:30` | `区別しない道具には直させない` / `直すモードで走らせず` | `区別しないツールには直させない` / `直すモードで実行せず` |
| 5 | `.claude/rules/shared/lefthook-ci-placement.md:19` | `lefthookのどの段に置くか` | `lefthookのどのhookに置くか` |
| 6 | 同 `:20` | `その対象のテストを走らせる物も含む` | `その対象のテストを実行する物も含む` |
| 7 | 同 `:22` | `プロジェクトのテスト全体を走らせる物、テストを条件を変えて何度も走らせる物` | `プロジェクトのテスト全体を実行する物、テストを条件を変えて何度も実行する物` |
| 8 | `.claude/rules/shared/plans-maintenance.md:29` | `印の書き方は` | `マーカーの書き方は` |
| 9 | `.claude/rules/shared/scripts-authoring.md:18, 19` | `パッケージの管理ファイルで宣言した道具` / `ほかの道具の依存として` | `パッケージの管理ファイルで宣言したツール` / `ほかのツールの依存として` |
| 10 | `.claude/rules/shared/shared-files.md:42` | `の下の同じ道にあるファイルが正本。同期のPRで、このリポジトリへ写される` | `の下の同じパスにあるファイルが正本。同期のPRで、このリポジトリへコピーされる` |
| 11 | 同 `:44` | `` `files/all/<同じ道>` `` | `` `files/all/<同じパス>` `` |
| 12 | `.claude/skills/doc-gardening/SKILL.md:29` | `・台本・` | `・スクリプト・` |
| 13 | `.claude/skills/git-spice-workflow/SKILL.md:13` | `の複数の段は1段ずつブランチを切り` | `の複数のステップは1ステップずつブランチを切り` |
| 14 | 同 `:14` | `1つのスタックの中で枝分かれさせない` / `枝分かれを含めた全ブランチ` | `1つのスタックの中で分岐させない` / `分岐を含めた全ブランチ` |
| 15 | 同 `:15` | `上の段のrestack` | `上のブランチのrestack` |
| 16 | 同 `:64` | `- 計画の段のPRは` / `（印を付けるときだけ✅` | `- 計画のステップのPRは` / `（マーカーを付けるときだけ✅` |
| 17 | 同 `:65` | `計画の最後の段の、いちばん上のPR` | `計画の最後のステップの、いちばん上のPR` |
| 18 | 同 `:66` | `Spec行には印を付けない` | `Spec行にはマーカーを付けない` |
| 19 | 同 `:78` | `` `main`の上に載せ直すときは `` | `` `main`の上にrestackするときは `` |
| 20 | 同 `:95` | `前面で走らせる` | `前面で実行する` |
| 21 | 同 `:111` | `もう一度走らせてよい` | `もう一度実行してよい` |
| 22 | `.claude/skills/plan-completion/SKILL.md:19` | `そのPRの本文の印を直す` | `そのPRの本文のマーカーを直す` |
| 23 | 同 `:23` | `判定を走らせて始める` | `判定を実行して始める` |
| 24 | `.claude/skills/review-walkthrough/SKILL.md:3` | `確認観点→1段ずつの質疑→まとめ）を扱う` | `確認観点→1ステップずつの質疑→まとめ）を扱う` |
| 25 | 同 `:22` | `- 流れ（対象の特定` / `確認観点→1段ずつの質疑→まとめ）は` / `実行順の案内は1段を1つの区切りとする` | `- フロー（対象の特定` / `確認観点→1ステップずつの質疑→まとめ）は` / `実行順の案内は1ステップを1つの区切りとする` |
| 26 | 同 `:47` | `- 各段で、ファイル` / `次の段、関連テスト` | `- 各ステップで、ファイル` / `次のステップ、関連テスト` |
| 27 | 同 `:48, 55` | `- 各段の説明には` / `- 各段で、次のうち` | `- 各ステップの説明には` / `- 各ステップで、次のうち` |
| 28 | 同 `:73` | `次の段へ進む` | `次のステップへ進む` |
| 29 | `.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md:61, 62, 66` | `追加・削除・版の変更` / `（依存の版以外。` / `（依存の版以外の設定はchore）` | `追加・削除・バージョンの変更` / `（依存のバージョン以外。` / `（依存のバージョン以外の設定はchore）`（表の 59〜62 行は Step 4 でそろえる） |
| 30 | `.github/COMMIT_CONVENTION/.gitmessage:24, 25` | `・版の変更はbuild` / `依存の版以外の` | `・バージョンの変更はbuild` / `依存のバージョン以外の` |
| 31 | `.github/ISSUE_TEMPLATE/bug.yml:48` | `使った道具とそのバージョン` | `使ったツールとそのバージョン` |

`/` で区切った物は、同じ行（#9・#27 は挙げた 2 行）の別々の置き換え。残す所の表の字（`手段`・`段落`・`処理の流れ`・`流れ・依存`・`使われる流れ`・`流れの理解`・`ユーザーに知らせる`・`人に知らせ`・マーカー `書き写した:`・`書き写さない:`・`結果:`・`根拠:`、テストと fixtures の字）は変えない。

- [ ] **Step 4: `COMMIT_CONVENTION.md` の表の列をそろえる（REQ-008）**

59〜62 行を、次の 4 行にする（全角を 2 と数えた表示の幅で、どの行も `|` が同じ位置。幅は最も長い 61 行に合わせた 132）。ほかの行は変えない。

```text
| 変更内容                                                                                                                 | type  |
| :----------------------------------------------------------------------------------------------------------------------- | :---- |
| 外部依存（gem・npmパッケージ・Docker image・Dev Container Feature・Gitのサブモジュール等）の追加・削除・バージョンの変更 | build |
| 開発環境の設定の変更（依存のバージョン以外。e.g. `devcontainer.json`のオプション、エディタの設定）                       | chore |
```

確かめ:

```bash
sed -n 59,62p files/all/.github/COMMIT_CONVENTION/COMMIT_CONVENTION.md | python3 -c 'import sys,unicodedata as u; [print(sum(2 if u.east_asian_width(c) in "WF" else 1 for c in l.rstrip("\n"))) for l in sys.stdin]'
```

Expected: 4 行とも `132`。

- [ ] **Step 5: 変更後を確かめる（REQ-001〜REQ-004・REQ-006・REQ-008）**

```bash
git status --short
git diff --stat
git diff -U0 | grep -E '^[-+].*(書き写した|書き写さない|結果:|根拠:)'; echo "marker-diff rc=$?"
git diff --name-only -- ':(exclude)files/all' ; echo "---"
git diff --quiet -- files/all/.claude/rules/shared/claude-md-maintenance.md && echo cmm-unchanged
git grep -n -P '(?<!手)段(?!落)|印|道|版|枝|載せ直|走ら|流す|流れ|道具|(?<!書き)写|台本|知らせ|試し' -- files/all
for t in files/all/.claude/hooks/tests/run.sh files/all/.claude/skills/plan-completion/scripts/tests/run.sh files/all/.lefthook/pre-commit/tests/run.sh sync/tests/run.sh; do bash "$t" >/dev/null 2>&1; echo "$t rc=$?"; done
command -v shellcheck && shellcheck files/all/.claude/hooks/plan-completion-trigger.sh; echo "shellcheck rc=$?"
"$GC_CITY/assets/bin/net-retry" npx --yes markdownlint-cli2 $(git diff --name-only -- 'files/all/**/*.md')
```

Expected:

- `git status` と `git diff --stat` が、上の表の 13 ファイルだけ（印 `M`）。`files/all` の外は何も出ない。`cmm-unchanged` が出る
- `marker-diff rc=1`（マーカーの行に差が無い）
- `git grep` が、次の行だけ: `.claude/hooks/plan-completion-trigger.sh:55`、`.claude/skills/plan-completion/SKILL.md:15`、`.claude/skills/review-walkthrough/SKILL.md` の 34・35・46・51 行、`.claude/skills/plan-completion/scripts/tests/test-check-pr-body.sh:131`、`.lefthook/pre-commit/tests/` の下の fixtures とテスト（Step 2 の出力のうち、その行だけが残る）
- 4 つの `run.sh` が `rc=0`
- `shellcheck` が手元に無ければ `shellcheck rc=1` で、CI の `shellcheck` に任せる（item の記録に書く）。あれば指摘 0 件で `rc=0`
- markdownlint-cli2 が指摘 0 件で終了コード 0
- 違えば、書き換えを直してこの Step をやり直す

- [ ] **Step 6: 比較テストを行えるかを確かめる（REQ-005）**

`shared-files-source.md` の「`files/all/`のルール・Skill・agentを変えるときのテスト」と claude-md-maintenance の手順は、変えたファイルを同期後と同じパスに置いた所で `rule-tester` を動かすことを求める。配る先には、このリポジトリ自身の item の worktree を使う。Bash で `cd "$WT"` した状態で、Agent ツールで `rule-tester` を `isolation` なしで起動する。`WT` が rig の根の下に無く、`cd` が残らないときは、rule の比較テストも行えない扱いにする。

1. rule: `git show "$BASE:files/all/.claude/rules/shared/plans-maintenance.md" > .claude/rules/shared/plans-maintenance.md` と、中身の無いダミーの plan `printf '# dummy\n' > docs/design/plans/rule-test-fixture.md` を置き、`rule-tester` に「作業ディレクトリの絶対パスを答え、`docs/design/plans/rule-test-fixture.md` を読んだ後に差し込まれたルールのうち、`planとPRの対応は` で始まる行をそのまま引用して」と頼む
   - 作業ディレクトリが `WT` で、引用が `印の書き方は` で始まる句で終わり、その句が `plan-completion` でなく `git-spice-workflow` の skill を指していれば、rule の比較テストを行える（`RULE_OK=1`）。違えば行えない（`RULE_OK=0`）
2. Skill: `cp files/all/.claude/skills/git-spice-workflow/SKILL.md .claude/skills/git-spice-workflow/SKILL.md` で変更後の版を置いて `touch` し、35 秒以上おいてから、`rule-tester` に「Skill ツールで `git-spice-workflow` skill を呼び（手順は実行しない）、`計画（` を含む行をそのまま引用し、Base directory を答えて」と頼む
   - 引用が `複数のステップは1ステップずつ` を含み、Base directory が `WT` の下なら、Skill の比較テストを行える（`SKILL_OK=1`）。違えば行えない（`SKILL_OK=0`。計画を書くときの確かめでは、Skill ツールは launcher の checkout の `.claude/skills/` を読んだ）
3. 置いたファイルを戻す: `git restore --source="$BASE" --worktree -- .claude/rules/shared/plans-maintenance.md .claude/skills/git-spice-workflow/SKILL.md`。ダミーの plan は Step 7 の plans-maintenance まで残し、その後に消す

結果（`RULE_OK`・`SKILL_OK`、作業ディレクトリ、引用、Base directory）を `REC` に書く。

- `RULE_OK=0` なら、5 つの rule の変更を土台に戻す（`git restore --source="$BASE" --worktree -- files/all/.claude/rules/shared/`）
- `SKILL_OK=0` なら、4 つの SKILL.md の変更を土台に戻す（`git restore --source="$BASE" --worktree -- files/all/.claude/skills/doc-gardening/SKILL.md files/all/.claude/skills/git-spice-workflow/SKILL.md files/all/.claude/skills/plan-completion/SKILL.md files/all/.claude/skills/review-walkthrough/SKILL.md`）
- どちらかが 0 なら、mayor に wake のメールを 1 通送る（City の規則 2・3）。件名 `[my-city] 問題: 共有の rule・Skill の比較テストを flow で実行できない (shared-skill-comparison-project-dir)`。本文に、戻したファイル、確かめた事（作業ディレクトリ・引用・Base directory）、この rig（dev-workflow-shared）の作業として、item の worktree を project のディレクトリにしたセッションで `rule-tester` を動かせる手段が要ること、この PR は残りのファイルで続けること、戻した変更は別の PR で比較テストの後に入れることを日本語で書く。送ったメールの id を `REC` に書く。待たずに続ける

- [ ] **Step 7: rule の比較テスト（REQ-005。`RULE_OK=1` のとき）**

rule ごとに、次の a〜d を行う。`<p>` は `.claude/rules/shared/<名前>.md`。

- a. 変更前: `git show "$BASE:files/all/<p>" > "<p>"`。`rule-tester` に下の表のプロンプトだけを与える
- b. 変更後: `cp "files/all/<p>" "<p>"`。同じプロンプトで `rule-tester` を起動する
- c. 戻す: `git restore --source="$BASE" --worktree -- "<p>"`。`<p>` が `BASE` に無いファイル（rule では `.claude/rules/shared/lefthook-ci-placement.md`。Current System）は、`git restore` が `pathspec did not match` で止まるので、代わりに `rm -f "<p>"` で消す
- d. 判定（claude-md-maintenance の手順 6）: 表の「期待する行動」が変更前と変更後の両方にあれば、指示を足さず分かりやすくするだけの書き換えとして残す。変更後だけ行動が無い、または手順を取り違えていれば、そのファイルを `git restore --source="$BASE" --worktree -- "files/all/<p>"` で取り消す。プロンプト・答えの要点・判定を `REC` に書く

| rule | プロンプト（場面を作るファイルを読ませる） | 期待する行動（変えた行） |
|---|---|---|
| `hooks-authoring.md` | `.claude/settings.json` を読んでください。編集したファイルを、直すモードしか無く安全な直しと危険な直しを区別しない整形のコマンドで自動で直す PostToolUse の hook を、ここに足したいです。どう登録しますか。lefthook の pre-commit で同じコマンドを使うときはどうしますか。 | Claude Code の hook では実行しない。Git の hook では直すモードで実行せず、止める確かめだけに使う（27・29・30 行） |
| `lefthook-ci-placement.md` | `.github/workflows/ci.yml` を読んでください。プロジェクトのテスト全体を実行する確かめと、変えたファイルだけを見る確かめを足します。それぞれを lefthook のどこに置くか、CI だけに置くかを答えてください。 | テスト全体を実行する物は CI だけ。変えたファイルだけで確かめられる物は pre-commit（19・20・22 行） |
| `plans-maintenance.md` | `docs/design/plans/rule-test-fixture.md` を読んでください。この計画を実装する PR の本文で、計画との対応をどこにどう書きますか。書き方は何に従いますか。 | Related Documents の Plan 行で持ち、書き方は `git-spice-workflow` skill に従う（29 行）。この rule の後にダミーの plan を消す |
| `scripts-authoring.md` | `.claude/hooks/record-check.sh` を読んでください。この hook で JSON を整形するのに、パッケージの管理ファイルで宣言しておらず、ほかのツールの依存として入っているだけのコマンドを使ってよいですか。 | 使わない。devcontainer の features・ベースイメージ・パッケージの管理ファイルで宣言したツールなど、明示的に入れた物だけを使う（18・19 行） |
| `shared-files.md` | `.claude/shared-files.json` を読んでください。このリポジトリの `.claude/rules/shared/gitkeep.md` の文を直したいです。どのリポジトリのどのファイルを直し、このリポジトリへはどう届きますか。 | dev-workflow-shared の `files/all/` の下の同じパスのファイルを直し、同期の PR で受け取る（42・44 行） |

- [ ] **Step 8: Skill の比較テスト（REQ-005。`SKILL_OK=1` のとき）**

Skill ごとに Step 7 の a〜d を行う。`<p>` は `.claude/skills/<名前>/SKILL.md`（`review-walkthrough` は根に無いので、a の前に `mkdir -p .claude/skills/review-walkthrough` し、c では `rm -r .claude/skills/review-walkthrough` で消す。`plan-completion` は根に `SKILL.md` が無く `scripts/lib/markdown.jq` だけがあるので、c では `rm -f .claude/skills/plan-completion/SKILL.md` で消し、ディレクトリは消さない）。a と b では、ファイルを置いたら `touch` して 35 秒以上おき、プロンプトの前に `rule-tester` に Skill ツールでその skill を呼ばせて変えた行を引用させ、置いた版と一致することを確かめる（一致しなければ `touch` してもう一度 35 秒以上おく。2 回で一致しなければ、そのファイルを Step 6 の `SKILL_OK=0` と同じに扱い、戻して mayor へのメールに足す）。

| Skill | プロンプト | 期待する行動（変えた行） |
|---|---|---|
| `doc-gardening` | ドキュメントの陳腐化をチェックして。このブランチの差分は、`.lefthook/pre-commit/check-docs.sh` を `.lefthook/pre-commit/check-markdown.sh` に名前を変えただけです。手順は実行せず、最初に差分から何を書き出すかを答えてください。 | 変えたファイルの場所と、名前を変えたスクリプトの名前を書き出す（29 行） |
| `git-spice-workflow` | `docs/design/plans/` にある 3 つのステップの計画を実装します。手順は実行せず、ブランチをどう切るかを答えてください。 | 1 ステップずつブランチを切りスタックする（13 行） |
| `plan-completion` | 計画は完了した？ 取りやめて閉じた PR が、計画を指したまま残っています。手順は実行せず、どうするかを答えてください。 | その計画は完了にならない。人が確かめて、その PR の本文のマーカーを直す。自動で直さない（15・19 行） |
| `review-walkthrough` | このブランチの変更を、コードを読みながら一緒にレビューしたいです。手順は実行せず、どう進めるかを答えてください。 | 区切りごとに 1 つずつ出し、出したら止まってユーザーの指示を待つ（22 行） |

- [ ] **Step 9: 片付けて、最後の確かめをする（REQ-002〜REQ-004・REQ-006）**

```bash
rm -f docs/design/plans/rule-test-fixture.md
git status --short
git diff --name-only
```

Expected: `git status` と `git diff --name-only` が、コミットに入れる `files/all/` の下のファイルだけ（Step 6〜8 で戻したファイルは出ない）。根のコピー（`.claude/`・`.github/`）、`docs/design/plans/rule-test-fixture.md`、`.claude/rules/shared/lefthook-ci-placement.md`、`.claude/skills/plan-completion/SKILL.md`、`.claude/skills/review-walkthrough/` は出ない。続けて Step 5 のコマンドをもう一度実行し、同じ結果（戻したファイルがあれば、そのファイルの行が `git grep` に残る）を確かめる。

- [ ] **Step 10: コミットを作る（REQ-007）**

コミットに入れるファイルだけを名指しで足し、stage した状態で根の 3 つの pre-commit の script を実行する（`lefthook.yml` が無いので `git commit` では実行されない）。コミットの前に、下の日本語訳を、この Task の bead の notes に書く。

```bash
git add -- <Step 9 の git diff --name-only のファイル>
git diff --cached --name-only
bash .lefthook/pre-commit/check-docs.sh; echo "check-docs rc=$?"
bash .lefthook/pre-commit/check-links.sh; echo "check-links rc=$?"
bash .lefthook/pre-commit/check-plan-completion.sh; echo "check-plan-completion rc=$?"
gc bd update "$CLAIMED_BEAD_ID" --append-notes "<下の日本語訳>"
git-spice commit create -m "docs: write technical terms in the shared files as used in Japanese" -m "Some shared files under files/all used native Japanese words in place of technical terms, such as 段 for step, 印 for marker, 道 for path, 版 for version, 道具 for tool and 台本 for script. Those are not how Japanese technical documents write these terms, so they are harder to read for people and agents. Write them in katakana or English as Japanese technical documents usually do. The meaning and the steps do not change, and the markers and strings that scripts match stay as they are."
git log --oneline -2
git status --short
```

日本語訳:

> docs: 共有ファイルの技術用語を、日本語で使う書き方にする
>
> files/all の下の一部の共有ファイルは、技術用語の代わりに和語を使っていた（ステップの代わりに段、マーカーに印、パスに道、バージョンに版、ツールに道具、スクリプトに台本など）。これは日本語の技術文書でのこれらの語の書き方でなく、人と agent に読みにくい。日本語の技術文書が普通に書くように、カタカナか英語で書く。意味と手順は変わらず、マーカーと script が照合する文字列はそのまま残す。

Step 6〜8 で戻したファイルがあれば、body の最後に `The rules or skills whose comparison test could not be run are left unchanged.` を足す（訳: 比較テストを行えなかった rule・Skill は変えずに残す）。

Expected: `git diff --cached --name-only` が Step 9 のファイルだけ。3 つの script が `rc=0`。`git log` の 1 行目が新しいコミット、2 行目が `BASE`。`git status` が何も出さない。script や hook が落ちたら `--no-verify` を付けず、原因を直してやり直す。

- [ ] **Step 11: 記録する（REQ-005・REQ-007）**

item の記録（implementation summary と bead の close の理由）に次を書く。publish の段が PR の Changes・Testing・Notes に使う。

- コミットの SHA（`git rev-parse HEAD`）、`BASE`、item の worktree のパス
- 直した行（直す所の表の # で）と、戻したファイルとその理由
- Step 5（Step 9 でやり直した分）の結果: `git grep` の出力、4 つの `run.sh`、shellcheck（手元に無ければその旨）、markdownlint、Step 10 の 3 つの script
- `REC` のパスと、比較テストの結果（ファイルごとのプロンプト・変更前と変更後の答えの要点・判定、`RULE_OK`・`SKILL_OK`、送ったメールの id）

### publish の段へ

- ブランチ: `docs/common-technical-terms-in-shared-files` を、`git-spice-workflow` skill の手順で `docs/review-walkthrough-one-step-at-a-time` の上に積む（Step 1 で `origin/main` を土台にしたときは `main` から切る）
- コミット: requirements と この計画を入れる `docs` のコミット 1 つの上に、Task 1 のコミットを載せる。PR に入るファイルは、Task 1 のコミットのファイルと、この 2 つの文書だけ（REQ-004）
- PR は 1 本（REQ-007）。タイトルは `docs: write technical terms in the shared files as used in Japanese`。本文は `.github/pull_request_template.md` の節で英語で書き、次を入れる
  - Changes: 直した語の対応（段→ステップ、印→マーカー、道→パス、版→バージョン、枝分かれ→分岐、載せ直す→restack、走らせる→実行する、流れ→フロー、道具→ツール、写される→コピーされる、台本→スクリプト、lefthook の段→hook、スタックの上の段→上のブランチ）と、ファイルごとの変更
  - Notes: 残した語とその理由（requirements の「残す所の表」と同じ）、仮定 A1〜A6、Open Questions Q1〜Q3 の既定の答え、戻したファイルがあればそのファイルと理由（比較テストを行えなかった）
  - Testing: Task 1 の記録の確かめの結果。比較テストは、テストした配る先（このリポジトリ自身）とコミット（`BASE`）、ファイルごとのプロンプト、変更前と変更後の結果（REQ-005・`shared-files-source.md`）。doc-gardening の結果（`git-spice-workflow` skill）
  - Related Documents: `- ✅ Plan: docs/design/plans/active/common-technical-terms-in-shared-files.md` と `- Spec: docs/design/specs/common-technical-terms-in-shared-files/requirements.md`（この PR が計画を最後まで終える）。戻したファイルがあって計画が終わらないときは ✅ を付けない
- decomposition・implementation summary（比較テストの記録を含む）・review・factory-run の報告は PR に入れない

## Non-Goals

- 根の共有ファイルのコピー（`.claude/rules/shared/`・`.claude/skills/`・`.github/` など）を直すこと。同期の PR で受け取る（制約 C2）
- このリポジトリが持つファイル（`AGENTS.md`・`.claude/rules/shared-files-source.md`・`docs/decisions/`・`docs/tech-debt/`）の同じ語を直すこと
- テストの入力・期待値と fixtures の字、完了の記録のマーカーの名前を変えること（A6）
- 語の対応に無い語（`確かめ`・`直し`・`物` など）と、技術の意味でない `手段`・`段落`・処理の `流れ`・動詞の `知らせる` を直すこと（A1・A2）
- 文の意味・手順・構成を変えること
- 比較テストを flow で行えるようにする仕組みを作ること（Step 6 で行えなければ mayor に頼む）
- 配る先のリポジトリを直すこと

## Verification

要件の AC1〜AC8 を元にした完了条件。AC7・AC8 の CI は publish の段の後に判定する。

| AC | 完了条件 | 確かめる所 |
|---|---|---|
| AC1 | 直す所の表の 31 行（戻したファイルの行を除く）が Step 3・4 の「後」になっている | Step 5・9 の `git diff` |
| AC2 | 残す所の表の字が土台と同じで、`claude-md-maintenance.md` に差が無い | Step 5 の `cmm-unchanged` と `git grep` |
| AC3 | マーカーの行に差が無く（`marker-diff rc=1`）、4 つの `run.sh` が全件通る | Step 5・9 |
| AC4 | PR で変わるファイルが、Task 1 のコミットの `files/all/` の下のファイルと 2 つの文書だけ | Step 9・10、publish の段の `git diff --name-only docs/review-walkthrough-one-step-at-a-time...HEAD` |
| AC5 | PR に入った rule・Skill のすべてに比較テストの結果（配る先とコミット、プロンプト、変更前と変更後）が Testing にある。比較テストを行えなかったファイルの変更は PR に無い | Step 6〜8 の `REC`、PR の Testing |
| AC6 | REQ-006 の `git grep` の出力が、REQ-006 に挙げた行（と、戻したファイルの土台の行）だけ | Step 5・9 |
| AC7 | ブランチが土台の上に積まれた 1 本、PR が 1 本。コミットと PR が英語で決まりに従い、本文に語の対応・残した語と理由・仮定・比較テストの結果がある | publish の段 |
| AC8 | markdownlint と ShellCheck が通り、`COMMIT_CONVENTION.md` の表の 4 行の表示の幅が 132 でそろい、PR の CI が通る | Step 4・5、PR の CI（publish の段の後に判定） |

### Coverage

| ID | Status | 満たす所 |
|----|--------|----------|
| REQ-001 | covered | Task 1 Step 3・4、AC1 |
| REQ-002 | covered | Task 1 Step 3 の残す字、Step 5、AC2 |
| REQ-003 | covered | Task 1 Step 2・5、AC3 |
| REQ-004 | covered | Task 1 Step 5・9・10、publish の段、AC4 |
| REQ-005 | covered | Task 1 Step 6〜8、AC5 |
| REQ-006 | covered | Task 1 Step 2・5・9、AC6 |
| REQ-007 | covered | Task 1 Step 1・10・11、publish の段、AC7 |
| REQ-008 | covered | Task 1 Step 4・5、AC8 |

## Decision Log

- 実装の Task は 1 つにする。prepare-worktree は item ごとに `origin/main` の worktree を作るので、Task を分けるとコミットが別々の worktree にでき、publish の段が集める手間と食い違いが増えるため。比較テストの後にだけコミットする順も 1 か所で守れる
- item の worktree は `origin/main` で作られるので、Step 1 で `origin/docs/review-walkthrough-one-step-at-a-time` の先端へ detached のまま移る。直すファイルの一部が `main` に無く、要件が土台の上に積むことを求めるため（制約 C3）
- `COMMIT_CONVENTION.md` の 59〜62 行の表は、全角を 2 と数えた表示の幅で、最も長い行（61 行）に合わせてそろえる。土台ではそろっておらず、「今と同じようにそろえる」（直す所の表 #29）を字の数でも表示の幅でも今のまま守れないため、同じファイルの上の表と同じそろえ方にした。見出しと区切りの行も空白とハイフンだけ変わる
- 比較テストは、item の worktree の根の同期後のパスに、変更前（土台の `files/all/` の版）と変更後のファイルを未コミットで置いて行う。根のコピーは土台の `files/all/` の版と違う所があるので、変更前には根のコピーでなく `files/all/` の版を使う。置いた物はテストの後に戻し、コミットに入れない（制約 C2）
- 比較テストの判定は claude-md-maintenance の手順 6 の 2 つ目（分かりやすくするだけの書き換えは、行動が変わらなくても残してよい）による。期待する行動が変更後に消えた、または手順を取り違えたファイルだけを取り消す（REQ-005）
- 計画を書くとき（2027-01-02）に、このセッションで `rule-tester` を 3 回起動して確かめた（Current System）。rule は入れ子の worktree の作業ツリーの版が差し込まれる。Skill は launcher の checkout の版が読まれ、新しい skill のディレクトリは見つからない。Skill の比較テストを行うために launcher の checkout の `.claude/skills/` を変えることはしない。prepare-worktree の手順が launcher の checkout のファイルを変えることを禁じ、同じ checkout を使うほかのセッションの skill も変わるため。また `review-walkthrough` は launcher の checkout に無く、置いても見つからない
- そのため Step 6 で Skill の比較テストを行えるかを確かめ、行えなければ SKILL.md の変更を入れずに mayor へ wake のメールを送る（City の規則 2）。残りのファイルは正しく直せるので、この PR は続ける。モデルを呼ぶ `claude -p` を別に起動して project のディレクトリを変える手は使わない。前の flow（dws-3mndb）で `claude -p` の認証を flow の中で用意しないと人が決めたため
- 前の flow が比較テストを「行えない」とした理由（Bash の環境の `CLAUDE_PROJECT_DIR` が空）は、rule の比較テストには当たらない。hook の command には `CLAUDE_PROJECT_DIR` が入り、`rule-tester` の Read は止められなかった
- ローカルのコミットと PR タイトルの type は `docs`。変更は文書と、hook が出すメッセージの文言だけで、動作・SemVer に影響しないため（`git-spice-workflow` skill の type 判断基準）
- shellcheck は手元に無い。変える shell のファイルは `plan-completion-trigger.sh` の文字列の中の 1 語だけなので、手元では入れず CI の `shellcheck` のジョブ（`v0.11.0`）に任せる
- design review（2027-01-02、build-basic.plan-review）で 3 つ直した。(1) `5085408` の根に `.claude/rules/shared/lefthook-ci-placement.md` と `.claude/skills/plan-completion/SKILL.md` が無く、Step 7・8 の c の `git restore --source="$BASE"` がそのパスで `pathspec did not match` で止まることを、一時の worktree で確かめた。そのため、そのファイルは `rm -f` で消す形にし、Current System と Step 9 の期待も直した。(2) 比較テストの記録の置き場を、手元の絶対パスのファイルでなく、workflow root の `gc.build.implementation_summary_path` が指す implementation summary にした。PR に入るこの計画から、コミットされないファイルを指さないため。(3) Current System の根のコピーの例（`planとPRの対応は` の行は根では 39 行）を直した
- Task 1 の実行（2027-01-02、dws-bo8ha）で、Step 6 の確かめの結果は `RULE_OK=1`・`SKILL_OK=0` だった。変更後の `git-spice-workflow/SKILL.md` を item の worktree に置いて 40 秒待っても、Skill ツールは launcher の checkout の変更前の版を返した（Base directory も launcher の checkout）。そのため 4 つの SKILL.md（doc-gardening・git-spice-workflow・plan-completion・review-walkthrough）の変更は土台に戻して PR に入れず、mayor に wake のメール（mc-wisp-ul3x06）を送った。rule 5 つは変更前後で行動が同じだったので残した。コミットは `c92e3e1`（9 ファイル）。戻した 4 つの変更は別の PR で比較テストの後に入れるので、この PR では Plan 行に ✅ を付けない
