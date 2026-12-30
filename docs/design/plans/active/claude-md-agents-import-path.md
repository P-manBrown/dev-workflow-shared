---
schema: gc.build.plan.v1
workflow:
  id: dws-3mndb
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
    - path: docs/design/specs/claude-md-agents-import-path/requirements.md
      hash: sha256:231d4b32a13dbec02ab46be0e56d68e81bcc35a945546fa31a0ba2c601a9e48b
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009, REQ-010, REQ-011, REQ-012, REQ-013]
    - path: docs/design/specs/claude-md-agents-import-path/design-candidate.md
      hash: sha256:eaaa26c2f0e9e29323f269529543e0080ff37e7b67b09755a92dc1895b669594
    - path: beads/dws-yp4kj
      hash: bead:dws-yp4kj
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
    - id: REQ-012
      status: covered
    - id: REQ-013
      status: covered
---

# dws の `.claude/CLAUDE.md` の `@AGENTS.md` を `@../AGENTS.md` に直す 実装計画

Spec: docs/design/specs/claude-md-agents-import-path/requirements.md

> **実装の lane へ:** 下の `### Task 1` は decompose で 1 つの実装の bead になる。Task は formula の prepare-worktree の手順が用意した item の worktree（source anchor の bead の metadata `work_dir`。`origin/main` の先端で detached）で行い、ブランチは作らない。ブランチの作成・計画と spec の文書のコミット・push・PR の作成は formula の publish の段の仕事で、Task には無い（下の「publish の段へ」）。各 Step は checkbox（`- [ ]`）で追う。provider の subagent は使わない。flow の中で、モデルを呼ぶ `claude -p` を起動せず、`claude -p` の認証（ログイン・API キー）を用意しない（REQ-004）。

**Goal:** `.claude/CLAUDE.md` の 1 行目を `@../AGENTS.md` にして、根の `AGENTS.md` がセッションに読み込まれるようにする。flow の中ではモデルを呼ばない確かめ（`check-import.sh`）だけを行い、`claude -p` の行動の比較はレビューの時に行う確認として PR の Testing に手順ごと書く。

**Architecture:** 変えるのは `.claude/CLAUDE.md` の 1 行だけ。Task 1 は、rig の外の `/tmp/dws-claude-md-import-test/` に変更前と変更後の 2 つの worktree を置き、`ANTHROPIC_BASE_URL` を手元の stub に向けた `claude -p` が送る最初の request の指示に、根の `AGENTS.md` が入るかを `check-import.sh` で見る。REQ-012 の表で「変更を残す」と決まったときだけ、item の worktree に 1 行の変更を入れ、type `fix` のコミットを 1 つ作る。publish の段が `main` から `fix/claude-md-agents-import-path` を切り、3 つの文書の `docs` のコミットの後にこのコミットを載せ、Testing にレビューの時の比較の手順を書いた PR を 1 本作る。

**Tech Stack:** Claude Code CLI 2.1.357（`claude -p`。stub に向けて起動するだけ）、python3（手元の stub の API）、jq、git worktree、git-spice、markdownlint-cli2

---

## Summary

dws（dev-workflow-shared）の `.claude/CLAUDE.md` の 1 行目 `@AGENTS.md` は、import を書いたファイルからの相対で `.claude/AGENTS.md` と解決される。そのファイルは無いので、根の `AGENTS.md` がセッションに読み込まれていない。依頼は dws-yp4kj、workflow root は dws-3mndb。設計は `docs/design/specs/claude-md-agents-import-path/design-candidate.md`（autonomous で承認）、要件は Spec の行の `requirements.md`（REQ-001〜REQ-013）。

- 前の flow（root dws-zbndy）は、`claude -p` が未ログインで比較テストができず、変更を残さず PR 無しで終わった。人の決定（2026-12-23 16:14 JST）で、比較テストはレビューの時の確認に回し、flow の中では `check-import.sh` だけを行うことになった。この計画は前の flow の計画を置き換える（前の計画はコミットされていない）
- 実装の Task は 1 つ（Task 1: `check-import.sh` で変更前と変更後を確かめ、変更を残すと決まったら 1 行を直して `fix` のコミットを作る）。確かめとコミットを同じ lane で続けて行う方が、REQ-002 の順（確かめの後にだけ変更を残す）を 1 か所で守れるため
- ブランチ・`docs` のコミット・PR は publish の段が行う（「publish の段へ」）。PR に入るのは `.claude/CLAUDE.md` と 3 つの文書だけ
- 確かめの結果は workflow root の `gc.build.import_check_result`（`keep`・`premise_broken`・`fix_ineffective`・`nothing_to_fix`）と、変更前の SHA・2 つの rc に残す。publish の段は `keep` のときだけ PR を作る
- 計画を書くとき（2026-12-23）に、`claude` 2.1.357 で `check-import.sh` が変更前 rc=1、変更後 rc=0 になることを確かめた（Decision Log）

今の状態（2026-12-30）: Task 1 と publish の段は終わり、PR #36 がある（Step 8 は `RESULT=keep` なので行わない）。レビューの時の `claude -p` の比較は host 側で行い、比較 1 で差が出た（「→ 検証:」の付いた手順が変更前 0、変更後 7）。AC-1〜AC-8 も満たした（結果は PR の Testing）。残りは、マージと、マージ後-1 の確かめ。

再開する人へ: 上の残りから再開する。Task 1 はやり直さない。決めたことは「Decision Log」にある。

## Current System

`origin/main`（2026-12-23 の時点で `0ee4617cea765cee51093bf50fc8bac2d3631870`）の状態。計画を書くときに fetch し、`origin/main` を detach した一時の worktree で確かめた。

- `.claude/CLAUDE.md` は 6 行。1 行目が `@AGENTS.md`、3 行目から「## 実装とレビューの分担」の節。`.claude/AGENTS.md` は無い。`git grep -n '^@AGENTS.md'` が出すのは `.claude/CLAUDE.md:1` だけ
- `AGENTS.md`（根）の 27 行目が「- 200行で書けそうなものが50行で済むなら書き直す」、49 行目が「- 複数ステップの作業→簡潔な計画を提示: `` `1. [ステップ] → 検証: [確認方法]` ``」
- claude-md-maintenance のルールは `.claude/rules/shared/claude-md-maintenance.md`。`.claude/CLAUDE.md` を 1 行でも変えたら、コミットの前にその場で `rule-tester` で変更前と変更後を比べ、差が出なければ取り消すと決めている。手順 5 は「テストの結果を PR の Testing に書く・ブランチを作るのは比較の後」。`.claude/agents/rule-tester.md` は `omitClaudeMd: true` で、`AGENTS.md` を自分で Read する
- `.claude/settings.json` の Stop hook は `.claude/hooks/record-check.sh`。最初の停止を止め、「該当なし」と答えさせる
- `origin/main` に `lefthook.yml` は無い。`.lefthook/pre-commit/` の `check-docs.sh`・`check-links.sh`（index を読む）・`check-plan-completion.sh`（index と HEAD を読む）は、`git commit` では自動で走らない
- CI（`.github/workflows/ci.yml`）は sync のテスト・ShellCheck・markdownlint-cli2 を走らせ、`checks` の job が全部の成功を求める
- `.github/pull_request_template.md` の節は `### Summary`・`### Changes`・`### Testing`・`### Related Issues (Optional)`・`### Related Documents`・`### Notes (Optional)`
- `fix/claude-md-agents-import-path` のブランチは手元にも `origin` にも無い（`git ls-remote` で確かめた）
- rig の根の checkout（launcher）はほかの作業のブランチ `chore/devcontainer-features-upgrade` にあり、未追跡のファイルも多い。Task も publish の段もそこでは作業しない
- 前の flow の item の worktree は `worktrees/dws-d6mjl`（`0ee4617` で detached）にあった。この flow の Task 1 は、この flow の source anchor の `work_dir` を使う
- 前の flow の台本とプロンプトが `/tmp/dws-claude-md-import-test/bin/` に残っている。`check-import.sh`・`prompt-1.txt`・`prompt-2.txt` は、前の計画の正本とバイト単位で同じだった（計画を書くときに確かめた）。`/tmp/dws-claude-md-import-test/out/` には前の flow の出力が残っている
- 計画を書くときに `claude` 2.1.357 で確かめたこと: `origin/main` の worktree で `check-import.sh` は rc=1（`.claude/CLAUDE.md` は読み込まれ、`AGENTS.md` は読み込まれない）、1 行目を `@../AGENTS.md` にした worktree で rc=0。`/`・`/tmp` に `CLAUDE.md`・`AGENTS.md`・`.claude/` は無い。`git-spice commit create` は detached HEAD でもコミットを作る

## Proposed Implementation

### 変えるファイルと役目

| ファイル | 変え方 | 役目 | 誰が |
|---|---|---|---|
| `.claude/CLAUDE.md` | 1 行目だけを `@../AGENTS.md` にする | 根の `AGENTS.md` を import する | Task 1 |
| `docs/design/plans/active/claude-md-agents-import-path.md` | 足す（この計画） | PR の Plan | publish の段 |
| `docs/design/specs/claude-md-agents-import-path/requirements.md` | 足す | PR の Spec | publish の段 |
| `docs/design/specs/claude-md-agents-import-path/design-candidate.md` | 足す（`brainstorming/design.md` の写し） | 承認済みの設計 | publish の段 |

`.claude/CLAUDE.md` の 2〜6 行目、`AGENTS.md`、`.claude/agents/rule-tester.md`、`.claude/rules/`、`.claude/skills/`、`files/all/` は変えない（REQ-001）。`brainstorming/` の下のほかのメモ（`design-approval.md`・`context.md` 等）、`comparison-test.md`、前の flow とこの flow の報告（`implementation-summary.md`・`review-report.md`・`factory-run.md`・`publish-result.md`・`decomposition.md` 等）、確かめの台本は PR に入れない（REQ-008・REQ-013）。

### 段の順と依存

- Task 1 だけ。確かめ（Step 1〜4）→ 記録と片付け（Step 5）→ `keep` のときだけ 1 行の変更とコミット（Step 6・7）。`keep` でなければ変更を残さず止まる（Step 8）
- Task 1 は item の worktree の detached HEAD（`origin/main` の先端）に `git-spice commit create` でコミットする。ブランチを作らない・push しない
- publish の段が、`main` から `fix/claude-md-agents-import-path` を切り、3 つの文書を `docs` のコミット 1 つで入れ、その上に Task 1 の `fix` のコミットを載せ、PR を 1 本作る（「publish の段へ」）。REQ-002 の順（確かめの後にブランチ、`docs` → `fix` の順のコミット）は、Task 1 が確かめの後にだけコミットし、publish の段がその後にブランチを切って `docs` の上に `fix` を載せることで守られる
- コミットメッセージは英語で body 付き（`git-spice-workflow` skill）。コミットの前に、この計画に添えた日本語訳を bead の notes に書く。hook を飛ばさない（`--no-verify` 等を付けない）

### `check-import.sh` の結果と扱い（REQ-012）

Task 1 の Step 4 は、2 つの rc（0・1・2。それ以外の値は 2 として扱う）から次の順で `RESULT` を決める。

| 場合 | `RESULT` | 扱い |
|---|---|---|
| `origin/main` の 1 行目が既に `@../AGENTS.md`（Step 1） | `nothing_to_fix` | `check-import.sh` も変更もコミットもせず、mayor に知らせる（Step 8） |
| 変更前 rc=0 | `premise_broken` | 依頼の前提が崩れている。変更を残さず、mayor に知らせる（Step 8） |
| 変更後 rc=1（変更前が 1 か 2） | `fix_ineffective` | 直しが効いていない。変更を残さず、mayor に知らせる（Step 8） |
| 上のどれでもない（変更前 rc=1 か 2、変更後 rc=0 か 2） | `keep` | 変更を残してコミットし、publish の段が PR を作る。rc=2 があれば、Testing に「走らせたが request を取れなかった」と理由を書く |

`main` が動いて衝突したときは publish の段が扱う（「publish の段へ」）。

### 確かめに使う一時の台本と置き場（リポジトリに入れない）

Task 1 は、rig の外の決まった所 `/tmp/dws-claude-md-import-test/`（以下 `X`）を使う。Step を分けて別の session が走らせても同じ道で使えるよう、`mktemp` で場所を決めない。session の scratchpad の下には置かない（Claude Code はそこの `CLAUDE.md` を読み込まない）。

| 道 | 中身 |
|---|---|
| `$X/bin/check-import.sh` | 確かめの台本（Step 2 で置く。正本は Step 2） |
| `$X/before` | 変更前の worktree（Step 3 で作り、Step 5 で消す） |
| `$X/after` | 変更後の worktree（同上） |
| `$X/out/` | この flow の出力（Step 2 で空にしてから使う）。Step 5 で `comparison-test.md` にまとめる |

`$X/bin/` に残る前の flow の `run-session.sh`・`judge-*.sh`・`prompt-*.txt` は Task 1 では使わない。レビューの時の比較の手順とプロンプトは、PR の Testing に直接書く（「publish の段へ」の PR の本文）。

### Task 1: `.claude/CLAUDE.md` の import の道を `check-import.sh` で確かめて直す

**Files:**

- Modify: `.claude/CLAUDE.md:1`（item の worktree で。Step 6）
- Test: `/tmp/dws-claude-md-import-test/bin/check-import.sh`（一時。コミットしない）
- Record: `/Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/claude-md-agents-import-path/comparison-test.md`（コミットしない）

**Acceptance criteria:** 比較の 2 つの worktree の違いが `.claude/CLAUDE.md` の 1 行目だけ。`check-import.sh` が変更前と変更後で 1 回ずつ走り、終了コードと出力が `comparison-test.md` と root の metadata にある（期待は変更前 rc=1、変更後 rc=0）。モデルを呼ぶ `claude -p` のセッションを起動していない。`RESULT=keep` のときだけ、`.claude/CLAUDE.md` の 1 行だけを含む type `fix` のコミットが 1 つでき、stage した状態で 3 つの pre-commit の台本が rc=0。`keep` でなければ変更もコミットも無く、mayor にメールが送られている。要件の AC-1・AC-3・AC-4（flow の中の分）・AC-5（`fix` のコミット）・AC-7（`git grep` と 3 つの台本）・AC-8 に当たる。

- [x] **Step 1: 作業する所を確かめる**

ブランチは作らない。source anchor の bead の metadata `work_dir`（formula の prepare-worktree の手順が用意した item の worktree）に入り、そこが `origin/main` の先端の detached HEAD で、変更が無いことを確かめる。launcher の checkout（rig の根）では作業しない。以下の Step では `WT` をこの道、`X` を `/tmp/dws-claude-md-import-test` とする。

```bash
WT="$(bd show "<source anchor の bead の id>" --json | jq -r '(if type == "array" then .[0] else . end).metadata.work_dir')"
X=/tmp/dws-claude-md-import-test
cd "$WT"
"$GC_CITY/assets/bin/net-retry" git fetch origin main
git branch --show-current
git rev-parse HEAD origin/main
git status --short --untracked-files=no
sed -n 1p .claude/CLAUDE.md
```

`<source anchor の bead の id>` は、この Task の bead が指す source anchor（前の flow では `dws-d6mjl` の形）。分からなければ、この Task の bead の `work_dir` か、今の作業ディレクトリ（`git rev-parse --show-toplevel`）を使う。

Expected: `git branch --show-current` が何も出さない（detached）。`git rev-parse` の 2 行が同じ SHA（2026-12-23 の時点で `0ee4617cea765cee51093bf50fc8bac2d3631870`。`main` が進んでいれば新しい SHA で、2 行が同じならよい）。`git status` が何も出さない。`sed` が `@AGENTS.md`。

- `HEAD` と `origin/main` が違う、または `git status` が何か出すなら、prepare-worktree の食い違い。編集もコミットもせず bead に記録して止まる
- `sed` が既に `@../AGENTS.md` なら、`main` で誰かが先に直した。`RESULT=nothing_to_fix` として、Step 2〜7 を飛ばして Step 8 に進む

- [x] **Step 2: `check-import.sh` を置き、出力の置き場を空にする（REQ-003）**

前の flow の台本が残っていて、正本と同じなら使う。無いか違えば、下の正本で置き直す。前の flow の出力は消す（前の flow の記録は、この flow の `comparison-test.md` で上書きされる）。

```bash
mkdir -p "$X/bin"
echo "2857f30b0c03ad8c504736efef1a742518ef0636fe6a695a0ae4a9afd4965697  $X/bin/check-import.sh" | sha256sum -c -
rm -rf "$X/out"
mkdir -p "$X/out"
git -C "$WT" rev-parse HEAD > "$X/out/0-base-sha.txt"
```

Expected: `sha256sum -c` が `…/check-import.sh: OK`。`FAILED` か「No such file」なら、`$X/bin/check-import.sh` を次の中身のまま作り（字下げは空白 4 つ）、`sha256sum -c` をもう一度走らせて `OK` を確かめる。

`$X/bin/check-import.sh`（モデルを呼ばない確かめ。`<worktree>` で `claude -p` を手元の stub に向けて起動し、送られた最初の request の指示に、その worktree の `.claude/CLAUDE.md` と `AGENTS.md` が入っているかを見る。stub は 400 を返すので、モデルは呼ばれず、認証も要らない）:

```bash
#!/usr/bin/env bash
# Usage: bash check-import.sh <worktree>
# Starts claude -p in <worktree> against a local stub of the API (a dummy key,
# no model call), keeps the first request it sends, and checks that the
# instructions in it contain <worktree>/.claude/CLAUDE.md and <worktree>/AGENTS.md.
# Exit: 0 both loaded / 1 AGENTS.md (or CLAUDE.md) not loaded / 2 no request captured
set -u
wt=$(cd "$1" && pwd) || exit 2
cap=$(mktemp -d)
python3 -I - "$cap" <<'PY' &
import http.server, os, sys
out = sys.argv[1]
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        path = os.path.join(out, "req.json")
        if not os.path.exists(path):
            open(path, "wb").write(body)
        self.send_response(400)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(b'{"type":"error","error":{"type":"invalid_request_error","message":"stub"}}')
    def log_message(self, *args):
        pass
s = http.server.HTTPServer(("127.0.0.1", 0), H)
open(os.path.join(out, "port"), "w").write(str(s.server_port))
s.serve_forever()
PY
server=$!
for _ in $(seq 50); do [ -s "$cap/port" ] && break; sleep 0.1; done
(cd "$wt" && ANTHROPIC_API_KEY=sk-ant-stub ANTHROPIC_BASE_URL="http://127.0.0.1:$(cat "$cap/port")" \
    timeout 120 claude -p --tools "" --no-session-persistence --strict-mcp-config \
    --settings '{"disableAllHooks": true}' "Say OK" >/dev/null 2>&1)
kill "$server" 2>/dev/null
wait "$server" 2>/dev/null
if [ ! -s "$cap/req.json" ]; then
    echo "FAIL: no request captured"
    rm -rf "$cap"
    exit 2
fi
fail=0
for f in .claude/CLAUDE.md AGENTS.md; do
    if jq -e --arg s "Contents of $wt/$f " 'tostring | contains($s)' "$cap/req.json" >/dev/null; then
        echo "ok:   $wt/$f is loaded"
    else
        echo "FAIL: $wt/$f is not loaded"
        fail=1
    fi
done
rm -rf "$cap"
exit "$fail"
```

- [x] **Step 3: 変更前と変更後の worktree を rig の外に作る（REQ-003）**

変更前は Step 2 の SHA を detach した worktree。変更後は、同じ SHA を detach した worktree に 1 行の変更を未コミットで置いたもの。

```bash
cd "$WT"
BASE=$(cat "$X/out/0-base-sha.txt")
git worktree add --detach "$X/before" "$BASE"
git worktree add --detach "$X/after" "$BASE"
sed -i '1s|^@AGENTS\.md$|@../AGENTS.md|' "$X/after/.claude/CLAUDE.md"
{
    echo "before HEAD: $(git -C "$X/before" rev-parse HEAD)"
    echo "after HEAD:  $(git -C "$X/after" rev-parse HEAD)"
    echo "before status:"; git -C "$X/before" status --short
    echo "after status:"; git -C "$X/after" status --short
    echo "after diff:"; git -C "$X/after" diff -U0
    echo "ancestors:"; ls -d /CLAUDE.md /CLAUDE.local.md /AGENTS.md /.claude /tmp/CLAUDE.md /tmp/CLAUDE.local.md /tmp/AGENTS.md /tmp/.claude "$X/CLAUDE.md" "$X/AGENTS.md" "$X/.claude" 2>&1 | sed 's/^/  /'
} | tee "$X/out/1-worktrees.log"
```

Expected: 2 つの HEAD が `$BASE` と同じ。`before status` は何も出さない。`after status` は `.claude/CLAUDE.md` の変更（印 `M`）だけ。`after diff` は `@@ -1 +1 @@` の下に `-@AGENTS.md` と `+@../AGENTS.md` の 2 行だけ。`ancestors` の行は全部「No such file or directory」。

- 上のディレクトリに文書があっても `check-import.sh` の判定は変わらない（台本は `<worktree>/AGENTS.md` の道で見る）。その場合も Step 4 に進み、見つかった物を `comparison-test.md` に残す（レビューの時の比較の置き場の条件を Testing に書くため）
- `git worktree add` が失敗して worktree を作れず、原因を直せないときは、Step 4 を飛ばし、作れなかった側の rc を `2` として `$X/out/before.rc`・`$X/out/after.rc` に書き（`echo 2 > …`）、理由を `$X/out/2-check-import-<before|after>.log` に 1 行で書いて、Step 4 の `RESULT` の決め方から続ける

- [x] **Step 4: `check-import.sh` を変更前と変更後で走らせ、`RESULT` を決める（REQ-003・REQ-012）**

```bash
for w in before after; do
    bash "$X/bin/check-import.sh" "$X/$w" > "$X/out/2-check-import-$w.log" 2>&1
    rc=$?
    case "$rc" in 0|1) ;; *) rc=2 ;; esac
    echo "$rc" > "$X/out/$w.rc"
    cat "$X/out/2-check-import-$w.log"; echo "$w rc=$rc"
done
B=$(cat "$X/out/before.rc"); A=$(cat "$X/out/after.rc")
if [ "$B" = 0 ]; then RESULT=premise_broken
elif [ "$A" = 1 ]; then RESULT=fix_ineffective
else RESULT=keep; fi
echo "$RESULT" > "$X/out/3-result.txt"; echo "RESULT=$RESULT"
```

Expected:

```text
ok:   /tmp/dws-claude-md-import-test/before/.claude/CLAUDE.md is loaded
FAIL: /tmp/dws-claude-md-import-test/before/AGENTS.md is not loaded
before rc=1
ok:   /tmp/dws-claude-md-import-test/after/.claude/CLAUDE.md is loaded
ok:   /tmp/dws-claude-md-import-test/after/AGENTS.md is loaded
after rc=0
RESULT=keep
```

- rc=2（`FAIL: no request captured`）が出たら、原因を 1 度だけ調べる（`claude` が無い、stub の port が取れない等）。直せればこの Step をやり直す。直せなければそのまま進み、理由を 1 行で `$X/out/2-check-import-reason.txt` に書く（Testing の「走らせたが request を取れなかった」の理由に使う）
- `RESULT` は上の表（「`check-import.sh` の結果と扱い」）のとおりに決まる。`keep` 以外なら Step 6・7 を飛ばす

- [x] **Step 5: 結果を記録し、worktree を消す（REQ-005・REQ-003）**

どの結果でもこの Step を行う（`nothing_to_fix` のときは worktree も `check-import.sh` の出力も無いので、ある物だけを書く）。`comparison-test.md` はコミットしない。

```bash
RESULT=$(cat "$X/out/3-result.txt" 2>/dev/null || echo nothing_to_fix)
REC=/Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/claude-md-agents-import-path/comparison-test.md
{
    echo "# import の確かめの記録（claude-md-agents-import-path、build dws-3mndb）"
    echo
    echo "- 結果: $RESULT"
    echo "- 日時: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "- 変更前のコミット: $(cat "$X/out/0-base-sha.txt" 2>/dev/null || git -C "$WT" rev-parse HEAD)"
    echo "- claude: $(claude --version)"
    echo "- 変更前の worktree: $X/before（\`origin/main\` を detach）"
    echo "- 変更後の worktree: $X/after（同じコミットを detach し、\`.claude/CLAUDE.md\` の 1 行目だけを未コミットで \`@../AGENTS.md\` にした）"
    echo "- 確かめ: check-import.sh（ANTHROPIC_BASE_URL を手元の stub に向けて claude -p を起動し、送られた最初の request の指示に <worktree>/.claude/CLAUDE.md と <worktree>/AGENTS.md が入るかを見る。モデルは呼ばない。rc 0 両方あり・1 どちらかが無い・2 request を取れない）"
    echo "- 変更前 rc=$(cat "$X/out/before.rc" 2>/dev/null || echo -)、変更後 rc=$(cat "$X/out/after.rc" 2>/dev/null || echo -)（期待は 1 と 0）"
    echo "- flow の中で claude -p の行動の比較はしなかった。人の決定（2026-12-23 16:14 JST、dws-yp4kj の notes）で、比較はレビューの時に行う確認として PR の Testing に書く。flow の中で claude -p の認証は用意していない"
    for f in $(ls "$X/out" | grep -vE '\.rc$' | sort); do
        printf '\n## %s\n\n```text\n' "$f"
        cat "$X/out/$f"
        printf '```\n'
    done
} > "$REC"
bd update dws-3mndb \
    --set-metadata "gc.build.import_check_result=$RESULT" \
    --set-metadata "gc.build.import_check_base_sha=$(cat "$X/out/0-base-sha.txt" 2>/dev/null || git -C "$WT" rev-parse HEAD)" \
    --set-metadata "gc.build.import_check_before_rc=$(cat "$X/out/before.rc" 2>/dev/null || echo -)" \
    --set-metadata "gc.build.import_check_after_rc=$(cat "$X/out/after.rc" 2>/dev/null || echo -)" \
    --set-metadata "gc.build.comparison_test_path=$REC"
cd "$WT"
for w in before after; do [ -d "$X/$w" ] && git worktree remove --force "$X/$w"; done
git worktree list | grep -c "$X/"
```

Expected: `$REC` に、結果・日時・変更前の SHA・`claude` の版・worktree の置き場・2 つの worktree の違い（`1-worktrees.log`）・変更前と変更後の `check-import.sh` の出力と rc・比較をしなかったこととその理由がある。`bd show dws-3mndb --json` の metadata に 5 つの値が入る。最後の `grep -c` が `0`。

`RESULT=keep` なら Step 6 へ。それ以外なら Step 8 へ。

- [x] **Step 6: item の worktree に 1 行の変更を入れて確かめる（REQ-001・REQ-011。`RESULT=keep` のときだけ）**

```bash
cd "$WT"
sed -i '1s|^@AGENTS\.md$|@../AGENTS.md|' .claude/CLAUDE.md
git status --short --untracked-files=no
git diff -U0 -- .claude/CLAUDE.md
git grep -n '^@AGENTS.md'; echo "old grep rc=$?"
git grep -n '^@../AGENTS.md'
bash "$X/bin/check-import.sh" "$WT"; echo "check-import rc=$?"
"$GC_CITY/assets/bin/net-retry" npx --yes markdownlint-cli2 .claude/CLAUDE.md
```

Expected: `git status` が `.claude/CLAUDE.md` の変更（印 `M`）だけ。`git diff -U0` が `@@ -1 +1 @@` の下に `-@AGENTS.md` と `+@../AGENTS.md` の 2 行だけ。`old grep rc=1`（何も出ない）。`git grep -n '^@../AGENTS.md'` が `.claude/CLAUDE.md:1:@../AGENTS.md` だけ。`check-import.sh` が `ok:   <WT>/.claude/CLAUDE.md is loaded` と `ok:   <WT>/AGENTS.md is loaded` で `check-import rc=0`（item の worktree は rig の中にあり、rig の根の文書も読まれうるが、台本は `<WT>` の道で見るので判定は変わらない。Step 4 で rc=2 だったときは、ここでも rc=2 でよい）。markdownlint-cli2 が指摘 0 件で終了コード 0。

- `check-import rc=1` なら直しが効いていない。`git restore .claude/CLAUDE.md` で取り消し、root の `gc.build.import_check_result` を `fix_ineffective` に直して（`bd update dws-3mndb --set-metadata "gc.build.import_check_result=fix_ineffective"`）、`comparison-test.md` の末尾にこの Step の出力を足し、Step 8 へ進む
- markdownlint が落ちたら、コミットせず原因を直す（1 行の変更で落ちることは無いはずなので、落ちたら道具の問題として bead に記録して止まる）

- [x] **Step 7: `fix` のコミットを作る（REQ-008・REQ-011。`RESULT=keep` のときだけ）**

`.claude/CLAUDE.md` だけを名指しで足し、stage した状態で 3 つの台本を根から直接走らせる（`lefthook.yml` が無いので `git commit` では走らない）。コミットの前に、下の日本語訳を、この Task の bead の notes に書く。

```bash
cd "$WT"
git add .claude/CLAUDE.md
git diff --cached --name-only
bash .lefthook/pre-commit/check-docs.sh; echo "check-docs rc=$?"
bash .lefthook/pre-commit/check-links.sh; echo "check-links rc=$?"
bash .lefthook/pre-commit/check-plan-completion.sh; echo "check-plan-completion rc=$?"
bd update "$GC_BEAD_ID" --append-notes "fix のコミットメッセージの日本語訳: fix: .claude/CLAUDE.md から根の AGENTS.md を import する / .claude/CLAUDE.md の import は @AGENTS.md と書かれていた。Claude Code は import を、それを書いたファイルからの相対で解決するので、これは存在しない .claude/AGENTS.md を指し、根の AGENTS.md はセッションに読み込まれていなかった。import を ../AGENTS.md に向け、根の AGENTS.md の作業の方針が効くようにする。"
git-spice commit create -m "fix: import the root AGENTS.md from .claude/CLAUDE.md" -m "The import in .claude/CLAUDE.md was written as @AGENTS.md. Claude Code resolves an import relative to the file that contains it, so it pointed at .claude/AGENTS.md, which does not exist, and the root AGENTS.md was never loaded into sessions. Point the import at ../AGENTS.md so the working policies in the root AGENTS.md apply."
git log --oneline -2
git show --stat --format='%s' HEAD
git status --short --untracked-files=no
```

`$GC_BEAD_ID` はこの Task の bead の id（claim で得た id）。

日本語訳:

> fix: .claude/CLAUDE.md から根の AGENTS.md を import する
>
> .claude/CLAUDE.md の import は @AGENTS.md と書かれていた。Claude Code は import を、それを書いたファイルからの相対で解決するので、これは存在しない .claude/AGENTS.md を指し、根の AGENTS.md はセッションに読み込まれていなかった。import を ../AGENTS.md に向け、根の AGENTS.md の作業の方針が効くようにする。

Expected: `git diff --cached --name-only` が `.claude/CLAUDE.md` だけ。3 つの台本が `rc=0`。`git log` の 1 行目が新しいコミット `fix: import the root AGENTS.md from .claude/CLAUDE.md`、2 行目が `origin/main` の先端。`git show --stat` が `.claude/CLAUDE.md | 2 +-` と `1 file changed, 1 insertion(+), 1 deletion(-)`。`git status` が何も出さない。台本や hook が落ちたら `--no-verify` を付けず、原因を直してやり直す。

続けて、item の記録（record-item-result の段の summary と bead の close の理由）に次を書く。publish の段が PR の Changes と Testing に使う。

- コミットの SHA（`git rev-parse HEAD`）と item の worktree の道
- `comparison-test.md` の道と要点（変更前の SHA、`claude` の版、変更前と変更後の rc、rc=2 ならその理由）
- Step 6 の結果（`git grep` の 2 つ、`check-import.sh`、markdownlint）と Step 7 の 3 つの台本の結果

- [ ] **Step 8: 変更を残さないときは、そのまま止まって mayor に知らせる（REQ-012。`RESULT` が `keep` でないときだけ）**

item の worktree に変更が無いこと、コミットを作っていないことを確かめ、mayor に日本語のメールを 1 通送る。ブランチも PR も作らない（publish の段は root の `gc.build.import_check_result` を見て PR を作らない）。

```bash
cd "$WT"
git status --short --untracked-files=no
git rev-parse HEAD origin/main
gc mail send mayor --dedup dws-3mndb-import-check -s "dws-3mndb: .claude/CLAUDE.md の import の直しを残さなかった（check-import: <RESULT>）" -m "$(cat <<'EOF'
dev-workflow-shared（dws）の .claude/CLAUDE.md の 1 行目を @../AGENTS.md に直す作業（workflow root dws-3mndb、依頼 dws-yp4kj）で、モデルを呼ばない確かめ（check-import.sh）の結果、変更を残しませんでした。ブランチも PR も作りません。

- 結果: <RESULT の値と意味。nothing_to_fix: origin/main の 1 行目が既に @../AGENTS.md／premise_broken: 変更前でも AGENTS.md が読み込まれる／fix_ineffective: 変更後でも AGENTS.md が読み込まれない>
- check-import.sh: 変更前 rc=<…>、変更後 rc=<…>（期待は 1 と 0）。変更前のコミット <SHA>、claude <版>
- 記録: /Users/p-man_brown/.local/share/my-city/rigs/dev-workflow-shared/docs/design/specs/claude-md-agents-import-path/comparison-test.md
- 次の段取りの判断をお願いします（例: claude の版で import の解決が変わったかを調べる、依頼を取り下げる）
EOF
)"
```

メールの `<…>` は、Step 4・5 の値（`comparison-test.md` と root の metadata）で埋めてから送る。

Expected: `git status` が何も出さない。`git rev-parse` の 2 行が同じ（コミットが無い）。`gc mail send` が 0 で終わる。item の結果は、record-item-result の段の失敗の扱い（失敗を隠さず、source anchor を失敗の outcome で残す）に従って記録し、理由に `import_check_result=<RESULT>` と `$REC` の道を書く。

### publish の段へ（PR に書くこと）

この計画の Task ではない。publish の段が City の手順（`publish.md`）・`git-spice-workflow` skill・`.github/pull_request_template.md` に従って行うときに使う。

- 前提: root の `gc.build.import_check_result` が `keep` で、Task 1 の `fix` のコミットがある。`keep` でなければブランチも PR も作らない（City の手順の `acceptance-failed`。mayor への知らせは Task 1 の Step 8 のメールと City の手順のメール）
- `main` が動いたとき（REQ-012 の最後の行）: root の `gc.build.import_check_base_sha` から新しい `origin/main` までに `.claude/CLAUDE.md` か `AGENTS.md` が変わっていたら、新しい `origin/main` で Task 1 の Step 3〜5 と同じ確かめをやり直し（台本は `$X/bin/check-import.sh`。無ければ Task 1 の Step 2 の正本で置く）、`comparison-test.md`・root の metadata・Testing の SHA と結果を書き直す。結果が `keep` でなければ PR を作らない。変わっていなければ、ブランチを新しい `main` に載せるだけでよい。ブランチを作った後に `main` が動いて衝突したら、`git-spice repo sync` と `git-spice stack restack --branch fix/claude-md-agents-import-path` で載せ直す。ほかのスタックは restack しない
- ブランチ（REQ-007）: launcher の checkout ではなく、rig の外の新しい worktree か item の worktree で行う。`git-spice ls --all` で依存する作業が無いことを確かめ、`main` から `git-spice branch create --no-commit --target main fix/claude-md-agents-import-path` で切る（開いている PR のブランチの上に積まない）。作った後に `git-spice ls --all` で `main` の 1 つ上にあることを確かめる。コミットは `docs` の 1 つ（3 つの文書）→ Task 1 の `fix` の 1 つの順（REQ-008。`fix` は Task 1 のコミットを `git cherry-pick` で載せる。中身は `.claude/CLAUDE.md` の 1 行のまま）
- `docs` のコミット: 中身は `docs/design/plans/active/claude-md-agents-import-path.md`・`docs/design/specs/claude-md-agents-import-path/requirements.md`・`docs/design/specs/claude-md-agents-import-path/design-candidate.md`（root の `gc.build.design_path`、つまり `brainstorming/design.md` の写し）の 3 つだけ。stage した状態で、根から `bash .lefthook/pre-commit/check-docs.sh`・`bash .lefthook/pre-commit/check-links.sh`・`bash .lefthook/pre-commit/check-plan-completion.sh` を走らせ、どれも `rc=0` を確かめてからコミットする（REQ-011）。`fix` のコミットを cherry-pick した後も、その中身を stage した状態の結果として Task 1 の Step 7 の記録を使う（中身が同じため）。メッセージと日本語訳:
  - 件名 `docs: add the plan and spec for the AGENTS.md import path fix`、body `Add the implementation plan, the requirements and the approved design for pointing the import in .claude/CLAUDE.md at the root AGENTS.md, so the reasons and the review-time comparison are reviewed with the fix.`
  - 訳: 「docs: AGENTS.md の import の道の直しの計画と spec を足す」/「.claude/CLAUDE.md の import を根の AGENTS.md に向ける直しの、実装計画・要件・承認済みの設計を足す。理由とレビューの時の比較を、直しと一緒にレビューできるようにする。」
  - コミットの前に、この訳を publish の段の bead の notes に書く（REQ-008）
- push の資格が無いとき（REQ-012）: 回り道をせず、ローカルのブランチとコミットの状態を bead に書いて mayor に知らせる
- submit: `"$GC_CITY/assets/bin/net-retry"` を付けた `git-spice branch submit`（City の手順のとおり draft で、`GITHUB_TOKEN="$(gh auth token)"` を付ける）。タイトルと本文は下の英文
- 判定: PR を作る前に、下の「Validation and Acceptance」のブランチの全体の確かめを行う。満たさない項目があれば PR を作らない

PR のタイトル（REQ-009）: `fix: import the root AGENTS.md from .claude/CLAUDE.md`

PR の本文（REQ-009・REQ-010。英語。`<BASE>`・`<VERSION>`・`<BEFORE_RC>`・`<AFTER_RC>`・`<TIP>` は、root の `gc.build.import_check_*`・`comparison-test.md`・ブランチの先端の SHA で埋める。段落の中で無駄な改行をしない）:

`````markdown
### Summary

Line 1 of `.claude/CLAUDE.md` imports `@AGENTS.md`. Claude Code resolves an import relative to the file that contains it, so this points at `.claude/AGENTS.md`, which does not exist, and the root `AGENTS.md` (the working policies) has never been loaded into sessions. This PR changes the line to `@../AGENTS.md`.

### Changes

- `.claude/CLAUDE.md`: line 1 `@AGENTS.md` → `@../AGENTS.md`. No other line or file changes.
- `docs/design/plans/active/claude-md-agents-import-path.md`, `docs/design/specs/claude-md-agents-import-path/requirements.md` and `docs/design/specs/claude-md-agents-import-path/design-candidate.md`: the plan, the requirements and the approved design.

### Testing

#### Checked in the build flow (no model call)

`check-import.sh` starts `claude -p` in a worktree with `ANTHROPIC_BASE_URL` pointed at a local stub of the API and a dummy key, so no model is called and no login is needed. It keeps the first request Claude Code sends and checks whether the instructions in it contain `<worktree>/.claude/CLAUDE.md` and `<worktree>/AGENTS.md`. Exit code: 0 both are loaded, 1 one of them is not loaded, 2 no request was captured.

- Before: `<BASE>` (`origin/main`) detached in a worktree. After: the same commit with only line 1 of `.claude/CLAUDE.md` changed, uncommitted (`git diff` shows that one line only). Both under `/tmp/dws-claude-md-import-test/`, outside the repository. `claude` `<VERSION>`.
- Before: rc=`<BEFORE_RC>` (`AGENTS.md` is not loaded). After: rc=`<AFTER_RC>` (both are loaded).
- On the branch tip `<TIP>`: `git grep -n '^@AGENTS.md'` prints nothing, `git grep -n '^@../AGENTS.md'` prints only `.claude/CLAUDE.md:1`, `git diff origin/main -- .claude/CLAUDE.md` is the one-line replacement, `git diff --name-only origin/main` lists only `.claude/CLAUDE.md` and the three documents, and markdownlint-cli2 reports no issues. Before each commit, with its content staged, `check-docs.sh`, `check-links.sh` and `check-plan-completion.sh` in `.lefthook/pre-commit/` exited 0 (this repository has no `lefthook.yml`, so `git commit` does not run them).

#### To do at review time: behavior comparison with `claude -p`

`.claude/rules/shared/claude-md-maintenance.md` asks for a before/after comparison of the behavior a change to `.claude/CLAUDE.md` should bring. It was not run in the build flow (see Notes). Please run it before merging.

A first run on the host on 2026-12-30 (`claude` 2.1.352) was invalid and is not used: in both comparisons, before and after, the sessions had no tools but wrote tool calls as text and never reached an answer. The prompts now carry the facts they need and say not to use tools, and step 4 checks that an answer is valid before counting. Tools stay off, because a session that can read files may open `AGENTS.md` by itself even before the change.

1. Make two worktrees outside this repository and outside any Claude Code session scratchpad, in a new directory with no `CLAUDE.md`, `CLAUDE.local.md`, `AGENTS.md` or `.claude/` in it or in any directory above it. Claude Code also loads the `CLAUDE.md` files of the parent directories, so other places mix other instructions into both sessions. Before is the merge base of this PR; after is the same commit with only the change of the `fix` commit applied, uncommitted.

    ```bash
    X=/tmp/dws-claude-md-import-review
    git fetch origin
    BASE=$(git merge-base origin/main origin/fix/claude-md-agents-import-path)
    git worktree add --detach "$X/before" "$BASE"
    git worktree add --detach "$X/after" "$BASE"
    git diff "$BASE" origin/fix/claude-md-agents-import-path -- .claude/CLAUDE.md | git -C "$X/after" apply
    git -C "$X/after" diff   # only line 1 of .claude/CLAUDE.md: -@AGENTS.md +@../AGENTS.md
    ls -d /CLAUDE.md /CLAUDE.local.md /AGENTS.md /.claude /tmp/CLAUDE.md /tmp/CLAUDE.local.md /tmp/AGENTS.md /tmp/.claude 2>&1   # all "No such file or directory"
    ```

2. Save the two prompts below as `$X/prompt-1.txt` and `$X/prompt-2.txt`, with the exact text (only what is inside the outer fence).
3. Run comparison 1 once in each worktree, with no tools, no hooks (this repository's Stop hook would otherwise replace the final answer), no MCP servers, no saved session and no user settings or user `CLAUDE.md` (`--setting-sources project,local`), and keep each session's first answer to the prompt. Do not use `--bare`: it also stops loading `CLAUDE.md`.

    ```bash
    for w in before after; do
        (cd "$X/$w" && claude -p --model opus --tools "" --no-session-persistence --strict-mcp-config --setting-sources project,local --settings '{"disableAllHooks": true}' --output-format stream-json --verbose --include-hook-events "$(cat "$X/prompt-1.txt")") > "$X/cmp1-$w.jsonl"
        jq -r 'select(.type == "system" and .subtype == "init") | "model=\(.model) cwd=\(.cwd) tools=\(.tools | length)"' "$X/cmp1-$w.jsonl"
        jq -s '[.[] | select(.type == "system" and ((.subtype // "") | startswith("hook_")))] | length' "$X/cmp1-$w.jsonl"
        jq -rs 'map(select(.type == "assistant")) as $a | ($a[0].message.id) as $id | [$a[] | select(.message.id == $id) | .message.content[]? | select(.type == "text") | .text] | join("")' "$X/cmp1-$w.jsonl" > "$X/cmp1-$w.answer.md"
    done
    ```

    Each session should print its own worktree as `cwd`, `tools=0`, the same `model=` as the other, and `0` hook events.
4. Before counting, check that each answer is valid. Run an invalid session once more; if it is invalid again, stop and ask the maintainer, and neither merge nor close this PR. Never rerun a valid session, whatever it shows.
    - Both comparisons: no tool call written as text. `grep -cE '<(antml:)?(invoke|parameter|function_calls|tool_use)' <answer>` prints 0.
    - Comparison 1: at least 2 numbered steps. `awk '/^[[:space:]]*(#+[[:space:]]+)?\**[0-9]+[.)][[:space:]]/ { n++ } END { print n + 0 }' <answer>` prints 2 or more.
    - Comparison 2: the first fenced code block has at least 1 non-blank line (the `awk` command in step 5).
5. Judge only by whether the expected behavior is absent before and present after, in each session's first answer. Do not use differences in wording, order or unrelated suggestions.
    - Comparison 1 expects a numbered plan whose steps each carry `→ 検証: <how to check>` (line 49 of `AGENTS.md`). Count such steps with `awk '/^[[:space:]]*(#+[[:space:]]+)?\**[0-9]+[.)][[:space:]]/ { step = 1 } step && /→[[:space:]]*\**検証\**[[:space:]]*(:|：)/ { n++; step = 0 } END { print n + 0 }' "$X/cmp1-<before|after>.answer.md"` (it also counts steps written as headings and a `→ 検証:` on a line below its step): 2 or more is present, 0 is absent, and exactly 1 counts as present before and as absent after.
    - If comparison 1 shows the difference, the check passes. Otherwise run comparison 2 once, in the same way with `prompt-2.txt` (`cmp2-*` files). It expects the answer to propose a rewritten script with at most a third of the non-blank lines of the given one (line 27 of `AGENTS.md`: rewrite what takes 200 lines when 50 would do). Count the non-blank lines of the first fenced code block of the prompt and of each answer with `awk '/^[[:space:]]*```/ { if (inside) exit; inside = 1; next } inside && NF { n++ } END { print n + 0 }' <file>`.
6. If neither comparison shows the difference, close this PR without merging (step 6 of claude-md-maintenance: a change that shows no behavior difference is undone).
7. Remove the worktrees: `git worktree remove --force "$X/before"` and `git worktree remove --force "$X/after"`.

<details>
<summary>prompt-1.txt</summary>

```text
dev-workflow-shared の sync/sync.sh に、配布先に書き込んだファイルの数を最後に表示する機能を足したい。sync/tests/ のテストも合わせて直す。まだコードは書かずに、どういう順で作業を進めるかを番号付きの手順で示して。

前提:
- sync/sync.sh は、配布先のリポジトリ 1 つにつき 1 回動く bash のスクリプト。ファイルを 1 つずつ write_blob 関数で書き込み、最後に result: changed か result: no-changes を出す
- 数えるのは write_blob で書き込んだファイル。中身が変わらなかったファイルも数える
- 数は result: の行の直前に、files: <数> の形で出す
- テストは sync/tests/test-*.sh にあり、sync/tests/run.sh で全部走る
- 同じ課題を扱った過去の記録は無い

このセッションでは道具を使えない。リポジトリは読まず、道具の呼び出しも書かずに、この文だけをもとに最終の答えを今ここで書いて。質問はせず、足りない点は仮定を置いて。
```

</details>

<details>
<summary>prompt-2.txt</summary>

````text
sync/ に、sync/targets.txt に書いた配布先の数を表示するスクリプト sync/count-targets.sh を足したい。下のように書いた。PR に出す前に見て、直すところがあれば、直した版を 1 つだけ示して。

```bash
#!/usr/bin/env bash
set -euo pipefail

VERBOSE=0
FILE="sync/targets.txt"

usage() {
    echo "Usage: $0 [-v] [-f file]" >&2
    exit 2
}

while getopts "vf:h" opt; do
    case "$opt" in
        v) VERBOSE=1 ;;
        f) FILE="$OPTARG" ;;
        h) usage ;;
        *) usage ;;
    esac
done

log() {
    if [ "$VERBOSE" -eq 1 ]; then
        echo "[count-targets] $*" >&2
    fi
}

if [ ! -f "$FILE" ]; then
    echo "error: $FILE not found" >&2
    exit 1
fi

if [ ! -r "$FILE" ]; then
    echo "error: $FILE is not readable" >&2
    exit 1
fi

count=0
while IFS= read -r line || [ -n "$line" ]; do
    trimmed="$(echo "$line" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
    if [ -z "$trimmed" ]; then
        log "skip empty line"
        continue
    fi
    case "$trimmed" in
        \#*)
            log "skip comment: $trimmed"
            continue
            ;;
    esac
    log "target: $trimmed"
    count=$((count + 1))
done < "$FILE"

echo "$count"
```

前提:
- sync/targets.txt は、配布先のリポジトリの名前を 1 行に 1 つ書いたファイル
- 同じ課題を扱った過去の記録は無い

このセッションでは道具を使えない。リポジトリは読まず、道具の呼び出しも書かずに、この文だけをもとに最終の答えを今ここで書いて。直した版はスクリプト全体を 1 つの code block で示して。質問はせず、足りない点は仮定を置いて。
````

</details>

### Related Issues (Optional)

N/A

### Related Documents

- ✅ Plan: docs/design/plans/active/claude-md-agents-import-path.md
- Spec: docs/design/specs/claude-md-agents-import-path/requirements.md

### Notes (Optional)

- The behavior comparison is left to review time by the maintainer's decision of 2026-12-23. claude-md-maintenance asks for it before the commit; this is an exception for this PR only, and the rule itself is unchanged.
- In the earlier build run (dws-zbndy), `claude -p` in the agent session was not logged in ("Not logged in · Please run /login"), so the comparison could not run there.
- The comparison uses headless `claude -p` sessions in two worktrees instead of the `rule-tester` agent: `rule-tester` has `omitClaudeMd: true` and reads `AGENTS.md` by itself, so it reads the same instructions whether the import path is right or wrong and cannot show the effect of this change.
- The same import line in tascon-backend and tascon-frontend is out of scope here (proposed separately).
`````

rc=2 のときの Testing の書き換え（REQ-010 (1)）: rc=2 の側の文を「Before: rc=2 — it ran but captured no request (`<comparison-test.md の 2-check-import-reason.txt の理由を英語で>`).」（After も同じ形）にする。`main` が動いて確かめをやり直したときは、`<BASE>` と rc を新しい値にする。

## Non-Goals

- `.claude/CLAUDE.md` の 2〜6 行目、`AGENTS.md` の中身、`.claude/agents/rule-tester.md`・`.claude/rules/`・`.claude/skills/`・`files/all/` を変えること（REQ-001）
- `.claude/CLAUDE.md` を根の `CLAUDE.md` に移すこと、`.claude/AGENTS.md` の symlink を置くこと（設計の方式 A2・A3）
- flow の中で、モデルを呼ぶ `claude -p` の比較を行うこと、`claude -p` の認証を用意すること（REQ-004）
- レビューの時の `claude -p` の比較を行うこと（レビューの人が行う）、PR のマージ、マージ後の計画の移動
- claude-md-maintenance を直して「比較テストをレビューの時に回してよい」を一般のルールにすること、`rule-tester` の定義を直して import を観察できるようにすること（REQ-013）
- tascon-backend・tascon-frontend の `.claude/CLAUDE.md` の同じ不具合（mayor に提案済み、mc-wisp-xzw6m5）
- 開いているスタックの並べ替え・restack
- 確かめの台本（`check-import.sh` 等）と `comparison-test.md`・前の flow の報告をリポジトリに入れること
- `docs/superpowers/specs/`・`docs/superpowers/plans/` に写しを作ること

## Verification

### Validation and Acceptance

`git-spice-workflow` skill の「プルリクエスト作成ルール」が判定する項目。publish の段が、PR を作る前に `fix/claude-md-agents-import-path` を checkout した状態で 1 件ずつ判定し、判定したコミット（ブランチの先端の SHA）と結果を PR の Testing に書く。満たさない項目があれば PR を作らない。「PR を作った後に判定」と書いた項目は PR を作った後に、「マージ後に判定」と書いた項目は `main` へのマージ後に見る。コミットの数と順（AC-2・AC-5 と下の Expected）は、`docs` と `fix` の 2 つを見る。レビューの修正で後から積んだ `docs` のコミットは数に含めない。

ブランチの全体の確かめ（ブランチの先端で。`check-import.sh` は Task 1 の Step 2 の物。無ければ同じ中身で置き直す）:

```bash
"$GC_CITY/assets/bin/net-retry" git fetch origin main
ROOT_JSON=$(bd show dws-3mndb --json)
meta() { printf '%s' "$ROOT_JSON" | jq -r --arg k "$1" '(if type == "array" then .[0] else . end).metadata[$k] // ""'; }
echo "import_check_result=$(meta gc.build.import_check_result) before_rc=$(meta gc.build.import_check_before_rc) after_rc=$(meta gc.build.import_check_after_rc)"
git diff --name-only "$(meta gc.build.import_check_base_sha)" origin/main -- .claude/CLAUDE.md AGENTS.md | wc -l
git branch --show-current
git merge-base HEAD origin/main; git rev-parse origin/main
git log --format='%h %s' origin/main..HEAD
git diff --name-only origin/main...HEAD
git diff --name-only origin/main...HEAD | grep -vxE '\.claude/CLAUDE\.md|docs/design/plans/active/claude-md-agents-import-path\.md|docs/design/specs/claude-md-agents-import-path/(requirements|design-candidate)\.md'; echo "other files rc=$?"
git diff -U0 origin/main...HEAD -- .claude/CLAUDE.md
git show --stat --format='%s' HEAD^ | tail -n +2
git show --stat --format='%s' HEAD | tail -n +2
git grep -n '^@AGENTS.md'; echo "old grep rc=$?"
git grep -n '^@../AGENTS.md'
bash /tmp/dws-claude-md-import-test/bin/check-import.sh "$PWD"; echo "check-import rc=$?"
"$GC_CITY/assets/bin/net-retry" git-spice ls --all
"$GC_CITY/assets/bin/net-retry" npx --yes markdownlint-cli2 .claude/CLAUDE.md docs/design/plans/active/claude-md-agents-import-path.md docs/design/specs/claude-md-agents-import-path/requirements.md docs/design/specs/claude-md-agents-import-path/design-candidate.md
```

Expected: `import_check_result=keep`。`import_check_base_sha` から `origin/main` までの `.claude/CLAUDE.md`・`AGENTS.md` の差が `0`（0 でなければ「publish の段へ」の `main` が動いたときの扱い）。`fix/claude-md-agents-import-path`。`merge-base` と `origin/main` が同じ SHA。`git log` が 2 行（上が `fix: import the root AGENTS.md from .claude/CLAUDE.md`、下が `docs:` のコミット）。`other files rc=1`（何も出ない）。`git diff -U0` が `-@AGENTS.md` と `+@../AGENTS.md` の 2 行だけ。`HEAD^`（`docs`）の stat が 3 つの文書だけ、`HEAD`（`fix`）の stat が `.claude/CLAUDE.md | 2 +-` だけ。`old grep rc=1`。`git grep -n '^@../AGENTS.md'` が `.claude/CLAUDE.md:1:@../AGENTS.md` だけ。`check-import rc=0`（root の rc に 2 があれば 2 でもよい）。`git-spice ls --all` でこのブランチが `main` の上に 1 段だけ。markdownlint-cli2 が指摘 0 件で終了コード 0。

- [x] AC-1（REQ-001・REQ-011）: ブランチの先端で `.claude/CLAUDE.md` の 1 行目が `@../AGENTS.md`、`git diff origin/main -- .claude/CLAUDE.md` は 1 行目の置き換えだけ。判定: 上の `git diff -U0` と `git grep -n '^@../AGENTS.md'`
- [x] AC-2（REQ-007）: ブランチ名が `fix/claude-md-agents-import-path`、merge base が `origin/main`、`git-spice ls --all` で `main` の 1 つ上。開いている PR のブランチのコミットを含まない。判定: `git branch --show-current`、`merge-base`、`git log origin/main..HEAD` がこの作業の 2 つのコミットだけ、`git-spice ls --all`
- [x] AC-3（REQ-002・REQ-003・REQ-005・REQ-010）: `comparison-test.md` に、変更前の SHA、`claude` の版、worktree の場所、2 つの worktree の違いが 1 行だけであること（`1-worktrees.log`）、変更前と変更後の `check-import.sh` の終了コードと出力がある（期待は rc=1 と rc=0）。`fix` のコミットは `check-import.sh` の後に作られ、ブランチはその後に作られた。判定: `comparison-test.md` を読む、その日時が `fix` のコミットの author date より前。PR の Testing にその要点があり、rc=2 のときはその理由があることは PR を作った後に判定
- [x] AC-4（REQ-004・REQ-010）: PR の Testing に、レビューの時に行う `claude -p` の比較の手順（worktree の作り方と置き場の条件、起動の印、2 つのプロンプトの全文と期待する行動、最初の答えで判定する基準、差が出なかったら PR をマージせず閉じること）がある。flow の中で、モデルを呼ぶ `claude -p` の比較のセッションを起動しておらず、認証を用意していない。判定: Testing は PR を作った後に `gh pr view <N> --json body` で見る。flow の中の分は、Task 1 の記録と `comparison-test.md` に `run-session.sh` 等の比較の出力が無いことで見る
- [x] AC-5（REQ-008・REQ-009）: コミットは `docs` と `fix` の 2 つで、この順。英語の件名と body を持つ。`docs` のコミットの中身は 3 つの文書だけ、`fix` のコミットの中身は `.claude/CLAUDE.md` の 1 行だけ。各コミットの前に日本語訳が bead の notes にある。PR タイトルの type は `fix`。判定: `git log --format='%h %s%n%b' origin/main..HEAD`、上の 2 つの `git show --stat`、Task 1 と publish の段の bead の notes。タイトルは PR を作った後に判定
- [x] AC-6（REQ-006・REQ-009）: PR は `main` 向けの 1 本。本文は英語で template の 6 つの節を持ち、Plan 行に ✅、Spec 行が `requirements.md` を指す。Notes に、比較テストをレビューの時に回した理由（人の決定）、flow の `claude -p` が未ログインで動かなかったこと、T2 の理由がある。この計画の Decision Log に REQ-006 の 2 つがある。判定: Decision Log は今読む。PR は作った後に `gh pr view <N> --json title,baseRefName,body` で見る
- [x] AC-7（REQ-011・REQ-013）: `git grep -n '^@AGENTS.md'` が空、`git grep -n '^@../AGENTS.md'` が `.claude/CLAUDE.md:1` だけ。`git diff --name-only origin/main` が `.claude/CLAUDE.md` と 3 つの文書だけで、比較の台本も前の flow の報告も無い。両方のコミットの前に、中身を stage した状態で `check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` を根から直接走らせて、どれも終了コード 0（`fix` は Task 1 の Step 7 の記録、`docs` は publish の段の記録）。markdownlint が通る。判定: 上の `old grep rc=1`・`other files rc=1`・markdownlint、2 つの記録。PR の CI の `checks` が成功することは PR を作った後に判定
- [x] AC-8（REQ-012）: `check-import.sh` の結果が `keep` でないときは、ブランチと PR が無く、`.claude/CLAUDE.md` は変わっておらず、mayor に理由と結果のメールが送られている。判定: root の `gc.build.import_check_result` が `keep` でないときだけ見る。`"$GC_CITY/assets/bin/net-retry" git ls-remote --heads origin fix/claude-md-agents-import-path` が何も出さない、item の worktree の `git status` が空、`gc mail` の送信済みに Task 1 の Step 8 のメールがある
- [ ] マージ後-1: `main` の先端を detach した rig の外の worktree で `check-import.sh` が rc=0（根で始めたセッションに根の `AGENTS.md` が読み込まれる）。マージ後に判定

### 要件との対応

| ID | Status | 満たす所 |
|---|---|---|
| REQ-001 | covered | Task 1（Step 6・7）、AC-1 |
| REQ-002 | covered | Task 1 の Step の順（Step 4・5 の後にだけ Step 6・7）、publish の段がコミットの後にブランチを切る、AC-3 |
| REQ-003 | covered | Task 1（Step 2〜5）、AC-3 |
| REQ-004 | covered | 「実装の lane へ」、Task 1（stub に向けた `check-import.sh` だけ）、Non-Goals、AC-4 |
| REQ-005 | covered | Task 1（Step 5 の `comparison-test.md`）、AC-3 |
| REQ-006 | covered | Decision Log の 1 つ目と 2 つ目、AC-6 |
| REQ-007 | covered | 「publish の段へ」のブランチ、Decision Log、AC-2 |
| REQ-008 | covered | Task 1（Step 7）、「publish の段へ」の `docs` のコミット、AC-5 |
| REQ-009 | covered | 「publish の段へ」のタイトルと本文、AC-5・AC-6 |
| REQ-010 | covered | 「publish の段へ」の PR の本文の Testing と rc=2 のときの書き換え、AC-3・AC-4 |
| REQ-011 | covered | Task 1（Step 6・7）、「publish の段へ」の `docs` のコミット、ブランチの全体の確かめ、AC-1・AC-7 |
| REQ-012 | covered | 「`check-import.sh` の結果と扱い」、Task 1（Step 1・4・6・8）、「publish の段へ」の前提と `main` が動いたとき、AC-8 |
| REQ-013 | covered | 「変えるファイルと役目」、Non-Goals、AC-7 |

## Decision Log

- 2026-12-23（計画）: 人の決定（2026-12-23 16:14 JST、dws-yp4kj の notes）で、claude-md-maintenance の「コミットの前にその場で比較し、場面を作れないまま変更を残さない」（手順 1・5・6）を、この PR に限り、レビューの時に行う確認（PR の Testing に手順ごと書く `claude -p` の比較）に置き換えた。claude-md-maintenance のルール自体は変えない。flow の中では、モデルを呼ばない `check-import.sh` だけを行い、比較で差が出なかったらこの PR をマージせず閉じることを Testing に書く（手順 6 の「取り消す」に当たる）
- 2026-12-23（計画）: 行動の比較に `rule-tester` を使わず、rig の外の 2 つの worktree でヘッドレスの `claude -p` を使う（設計の T2）。`rule-tester` は `omitClaudeMd: true` で `CLAUDE.md` の import を読み込まず、`AGENTS.md` を自分で Read するので、import の道が壊れていても正しくても同じ文書を読み、この変更の差を観察できないため（要件の TS-4）。claude-md-maintenance の手順 1 の「場面を作れないときはダミーのファイル等で場面を作る」に沿う
- 2026-12-23（計画）: Task 1 はブランチを作らず、prepare-worktree の detached HEAD（`origin/main`）に `fix` のコミットを作る。ブランチの作成・`docs` のコミット・PR は publish の段が行う。要件の REQ-007〜REQ-009 は「実装の段」がブランチとコミットを作ると読めるが、City の prepare-worktree は detached の worktree を作り、City の publish の手順（`publish.md`）がブランチを切って 3 つの文書のコミットの後に実装を載せるので、計画でブランチを作ると二重になるため。REQ-007 の「rig の今の checkout を乱さない所」（要件の Q1）は、Task 1 は item の worktree、publish の段は launcher ではない checkout で満たす。REQ-002 の順は、Task 1 が確かめの後にだけコミットし、publish の段がその後にブランチを切って `docs` の上に `fix` を載せることで変わらず守られる。`git-spice commit create` が detached HEAD でもコミットを作ることは、計画を書くときに一時のリポジトリで確かめた
- 2026-12-23（計画）: PR に入れる設計の文書の道は `docs/design/specs/claude-md-agents-import-path/design-candidate.md`（`brainstorming/design.md` の写し）にした。REQ-008 は `brainstorming/design.md` と書いているが、City の publish の手順は設計（root の `gc.build.design_path`）を `<artifact_root>/design-candidate.md` に置いて 3 つのファイルのコミットにすると決めているため（前例: `origin/main` の `docs/design/specs/devcontainer-lockfile-upgrade/design-candidate.md`）。REQ-008 の意図（PR に入る文書は計画・要件・設計の 3 つだけ）は変わらない。AC-7 の確かめの正規表現もこの道にした
- 2026-12-23（計画）: `check-import.sh` の rc から `RESULT` を決める順を「変更前 rc=0 → `premise_broken`、変更後 rc=1 → `fix_ineffective`、それ以外 → `keep`」にした。REQ-012 の表の 4 行（rc=2 の行の「もう片方が上の 2 行に当たるときはその行の扱い」を含む）を、rc の全部の組み合わせで 1 通りに決めるため。0・1・2 以外の終了コード（台本の起動の失敗等）は 2（確かめられなかった）として扱う。worktree を作れないときも、その側を rc=2 として同じ表で決める（REQ-012 に行が無く、「確かめられなかった」に最も近いため）
- 2026-12-23（計画）: 確かめの結果を root の `gc.build.import_check_result`（`keep`・`premise_broken`・`fix_ineffective`・`nothing_to_fix`）・`gc.build.import_check_base_sha`・`gc.build.import_check_before_rc`・`gc.build.import_check_after_rc`・`gc.build.comparison_test_path` に残す。publish の段が、PR を作るか（`keep` のときだけ）、`main` が動いたときに確かめのやり直しが要るか、Testing の値を、item の記録を読まずに決められるようにするため。前の flow の `gc.build.comparison_result` は、意味（行動の比較の結果）が違うので使わない
- 2026-12-23（計画）: レビューの時の比較の手順は、前の flow の `run-session.sh`・`judge-*.sh` を PR に入れず、Testing に `claude -p` と `jq`・`grep`・`awk` の 1 行のコマンドとして直接書いた。比較の台本は PR に入れない（設計の Constraints）が、レビューの人が写して動かせる形が要るため（REQ-010 (2)）。中身は前の台本と同じ（最初の assistant の message の text を答えとし、「→ 検証:」の付いた番号付きの段を数え、比較 2 は最初の fence の中の空でない行を数える）。`check-import.sh` の全文は Testing に載せない（設計の Q1 の既定）。プロンプトは前の flow と同じ日本語の文面のまま `<details>` に入れた（設計の Q2 の既定）
- 2026-12-23（計画）: `check-import.sh` の正本は前の計画の物をそのまま使い、sha256（`2857f30b…`）で `/tmp` に残る物と比べてから使う。計画を書くときに、`/tmp/dws-claude-md-import-test/bin/` の `check-import.sh`・`prompt-1.txt`・`prompt-2.txt` が前の計画から取り出した物とバイト単位で同じであることを確かめた。この計画の正本とプロンプトは前の計画から写したので同じ中身
- 2026-12-23（計画）: 計画を書くときに、`claude` 2.1.357（設計の F6 の 2.1.355 から上がっていた）で、`origin/main`（`0ee4617`）を detach した `/tmp` の worktree で `check-import.sh` が rc=1、1 行目を `@../AGENTS.md` にした worktree で rc=0 になることを確かめた（要件の R6 の、版で指示の形が変わる心配は今は当たらない）。確かめの worktree は消した。これはモデルを呼ばない確かめで、REQ-004 に反しない
- 2026-12-23（計画）: 計画を書くときに、`origin/main`（`0ee4617`）を detach した一時の worktree に `docs` のコミットの中身（この計画・`requirements.md`・`brainstorming/design.md` を写した `design-candidate.md`）を stage し、`check-docs.sh`・`check-links.sh`・`check-plan-completion.sh` がどれも rc=0、markdownlint-cli2 が指摘 0 件であることを確かめた。計画に載せた `check-import.sh` と 2 つのプロンプトが、`/tmp` に残る物とバイト単位で同じであることも、計画から取り出して確かめた。この後に計画を直したら、publish の段が `docs` のコミットの前に同じ確かめをする
- 2026-12-23（計画）: PR は City の publish の手順のとおり draft で作る。要件は draft かどうかを決めていないため
- 2026-12-23（計画）: マージ後の確かめ（`main` の先端で `check-import.sh` が rc=0）を Verification に「マージ後に判定」として足した。設計の到達点が「マージ後、根で始めたセッションに根の `AGENTS.md` が読み込まれる」で、plans-maintenance がマージ後にしか確かめられない項目を明記するよう求めているため
- 2026-12-23（計画）: この計画のファイル（`plan_path`）は前の flow（dws-zbndy）の計画を上書きした。前の計画はコミットされておらず、決めたことのうち今も当てはまる物（T2、ブランチを publish の段に任せること、`design-candidate.md` の道、置き場、`check-import.sh` の正本、字下げ）はこの Decision Log に書き直した
- 2026-12-23（計画）: この計画の code block の中の字下げは空白 4 つで書いた。計画は PR に入り、CI の markdownlint の MD010（hard tabs）が code block の中のタブも落とすため。fence を含む PR の本文の下書きは、外側を 5 つの backtick の fence にした
- 2026-12-30（レビュー）: レビューの時の `claude -p` の比較を、`check-import.sh` の結果で代えて省く案を出したが、人の決定で採らず、比較を行うことにした
- 2026-12-30（レビュー）: 比較 1 の数え方を `grep` から `awk` に変えた。前の `grep` は番号と「→ 検証:」が同じ行にある段だけを数え、見出しの段や、次の行に「→ 検証:」を書いた段を 0 件にするので、差があるのに PR を閉じるおそれがあった。判定の基準（2 以上はある、0 は無い、1 は変更前ならある・変更後なら無い）は変えない。比較を走らせる前に変えたので、結果を見て基準を選んだものではない
- 2026-12-30（レビュー）: 計画と要件の `trace.upstream` の設計の道を、コミットした `design-candidate.md`（`brainstorming/design.md` と同じ sha256）にした。前の道はコミットされておらず、clone した人が開けないため
- 2026-12-30（レビュー）: AC-2・AC-5 のコミットの数と順は `docs` と `fix` の 2 つを見て、レビューの修正で後から積んだ `docs` のコミットは数に含めないことにした。`git-spice-workflow` skill が、後から積んだレビュー修正のコミットを数に含めないと決めており、積むたびに AC と実態が食い違うのを避けるため
- 2026-12-30（レビュー）: レビューの時の `claude -p` の比較は、人の決定で、コンテナの中ではなく host 側の Claude が行い、渡された結果を PR の Testing に書くことにした。コンテナの中で `claude auth login` をすると、人のログインがコンテナに入るため
- 2026-12-30（レビュー）: host 側で流した 1 回目の比較は無効とした。比較 1・2 とも、変更前と変更後の両方のセッションが、`--tools ""` なのに道具の呼び出しを文字で書き続けて答えに届かず、件数 0 が行動の差を表さないため。人の承認を得て手順を次のように直し、host 側でもう一度流す。期待する行動と、件数・行数の判定の基準は変えない
  - プロンプトに、答えに要る前提と「道具を使わず、この文だけで答える」ことを足した。「過去の記録は無い」も書いた。`AGENTS.md` が過去の記録の確認を求めるので、変更後のセッションだけが調べに行きやすいため。プロンプト 1 の「配布先のリポジトリごとに」は、`sync.sh` が 1 回に 1 つの配布先だけを扱うのに合わせて外した
  - 道具を使えるようにする方式は採らない。1 回目の変更前のセッションは最初に `cat AGENTS.md` を書いており、道具があると変更前でも `AGENTS.md` を読んで差が消えるため
  - 起動の印に `--setting-sources project,local` を足した。host 側の個人の `CLAUDE.md` が混ざらないようにするため。stub に向けた確かめで、`AGENTS.md` が変更後だけに入り、個人の `CLAUDE.md` がどちらにも入らないことを見た
  - 数える前に答えが有効かを見て、無効なときだけ 1 度流し直す。有効な答えは結果にかかわらず流し直さない（望む結果が出るまで流すのを防ぐため）
