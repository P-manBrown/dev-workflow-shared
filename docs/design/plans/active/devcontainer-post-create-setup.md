---
schema: gc.build.plan.v1
workflow:
  id: dws-s75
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
    - path: docs/design/specs/devcontainer-post-create-setup/requirements.md
      hash: sha256:0bb084c579b551f02cdaf261a4ad9d89cb0b8039f23e83264a64057217a25328
      ids: [REQ-001, REQ-002, REQ-003, REQ-004, REQ-005, REQ-006, REQ-007, REQ-008, REQ-009]
    - path: .claude/specs/devcontainer-post-create-setup/brainstorming/design.md
      hash: sha256:7588a98c5be3477fc2b38c9da3e6874f96f62a7533cfb99f687537308e193889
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
      status: deferred
      rationale: 依頼の (4)（lefthook の hook）は、入れる hook の定義・道具・依存が dws に無いのでこの PR では作らない。作るかは Task 2 の最後の Step で mayor に返す依頼のメール（REQ-008）の先の別の作業で決める
    - id: REQ-008
      status: covered
    - id: REQ-009
      status: covered
---

# dws 自身の Dev Container の作り方を直す（仕事 2）実装計画

Spec: docs/design/specs/devcontainer-post-create-setup/requirements.md

> **実装の lane へ:** 下の `### Task N` は decompose でそれぞれ 1 つの実装の bead になる。2 つは同じファイル（`postCreateCommand.sh`）に触れるので、Task 1 → Task 2 の順に 1 つずつ行う（並べて走らせない）。各 Task は formula の prepare の手順が用意した item の worktree とブランチで行う（Task 2 は Task 1 の item のブランチの上）。ブランチの用意・計画と spec の文書のコミット・push・PR の作成は formula の段の仕事で、Task には無い。各 Step は checkbox（`- [ ]`）で追う。provider の subagent は使わない。

**Goal:** `--skip-post-create` で作り直した dws の Dev Container でも gh の資格情報の helper と `~/.config/gh` の所有者が入り、どの clone でも git-spice の downstack merge が squash で使えるようにする。

**Architecture:** (6) は `.devcontainer/postCreateCommand.sh` の Git の節に 2 行足す。(5) は dws の中の Local Feature `.devcontainer/gh-git-credential` に移し、像の build のときに root で `~/.config/gh` を作って `node` の物にし、`git config --system` で helper を入れる。(4) lefthook は入れず、mayor に返す。

**Tech Stack:** Bash（`set -eu`、タブで字下げ。ただしこの計画の code block の中では、markdownlint の MD010 を通すため字下げを空白 4 つで書いた。リポジトリの `.sh` ではタブにする）、Dev Container の Local Feature（`devcontainer-feature.json` ＋ `install.sh`）、git 2.49、git-spice 0.33、ShellCheck v0.11.0、markdownlint-cli2

---

## Summary

dws（dev-workflow-shared）自身の Dev Container の作り方を直す。依頼は dws-nwl の「仕事 2」（workflow root dws-s75）。設計は `.claude/specs/devcontainer-post-create-setup/brainstorming/design.md`（autonomous で承認）、要求は Spec の行の `requirements.md`（REQ-001〜REQ-009、AC1〜AC8）。

- 土台は PR #26 のブランチ `chore/disable-git-spice-navigation-comment`（origin で 33fed33、main の 1 つ上。workflow root の `gc.var.base_branch`）。各 Task のブランチは formula の prepare の手順が git-spice で土台の上に積み、名前もそこで決まる（`gc.git_branch` に記録される）。1 本の PR に束ねるのと、push・PR の作成は formula の publish の段が行う（City の決まり 1）。この計画はブランチ名を決め打ちしない
- 変える物は `.devcontainer.json` と `.devcontainer/` の下だけ。ほかに PR に入るのは、publish の段が入れる 3 つの文書（`docs/design/specs/devcontainer-post-create-setup/requirements.md`・同じ所の `design-candidate.md`・この計画）だけ（REQ-005）
- 実装の lane のコンテナには docker が無く、sudo にはパスワードが要る。像の build・`devcontainer up --skip-post-create`・root での `install.sh` は lane では試せない。lane では台本を一時のディレクトリで `node` のまま試し、コンテナでの確かめは PR の Testing で人に頼む（requirements の R2）

再開する人へ: 「Proposed Implementation」の Task 1 から順に、checkbox の付いていない最初の Step から再開する。決めたことは「Decision Log」にある。

## Current System

土台のブランチ `origin/chore/disable-git-spice-navigation-comment`（33fed33）の状態（この計画を書くときに `git show` で確かめた）。

`.devcontainer.json`（関係する所だけ。全体は 34 行）:

```json
{
  "image": "mcr.microsoft.com/devcontainers/javascript-node:1-22-bookworm",
  "features": {
    "ghcr.io/devcontainers/features/common-utils:2": {
      "configureZshAsDefaultShell": true,
      "upgradePackages": false
    },
    "ghcr.io/devcontainers/features/git:1": {},
    "ghcr.io/P-manBrown/devcontainer-features/git-spice:1": {},
    "ghcr.io/devcontainers/features/github-cli:1": {},
    "ghcr.io/devcontainers-extra/features/bun:1": {},
    "ghcr.io/P-manBrown/devcontainer-features/claude-code:1": {},
    "ghcr.io/P-manBrown/devcontainer-features/claude-mem:1": {},
    "ghcr.io/P-manBrown/devcontainer-features/codex:3": {},
    "ghcr.io/P-manBrown/devcontainer-features/rtk:1": {
      "claudeCodeHook": true
    }
  },
  "mounts": [
    "source=gh-config-${devcontainerId},target=/home/node/.config/gh,type=volume"
  ],
  "remoteUser": "node",
  "postCreateCommand": "bash ./.devcontainer/postCreateCommand.sh"
}
```

`.devcontainer/postCreateCommand.sh`（mode 100755、字下げはタブ。下では空白 4 つで示す）:

```bash
#!/usr/bin/env bash
set -eu

echo 'Setting up Git...'
# Stop git-spice from adding its stack navigation comment to pull requests.
# .git/config is shared by every worktree, so setting it once here is enough.
git config --local spice.submit.navigationComment false

echo 'Setting up GitHub CLI...'
# ~/.config/gh is a named volume; Docker creates its mount point owned by root.
sudo chown -R "$(whoami)" "${HOME}/.config/gh"
# Let git use the gh login for GitHub (what gh auth setup-git writes, without
# requiring a login first), so a new clone works without extra setup.
for host in github.com gist.github.com; do
    git config --global "credential.https://${host}.helper" ''
    git config --global --add "credential.https://${host}.helper" '!gh auth git-credential'
done
if ! gh auth status > /dev/null 2>&1; then
    echo 'GitHub CLI is not logged in. Log in with "gh auth login --with-token < <token file>".'
fi
```

- `.devcontainer/` の下は `postCreateCommand.sh` だけ。根に `.devcontainer-lock.json` がある
- 困っていること: City は `devcontainer up --skip-post-create` でコンテナを作り直すので、`postCreateCommand.sh` が走らず、資格情報の helper も `~/.config/gh` の所有者の直しも入らない。git-spice の `spice.experiment.merge`・`spice.merge.method` はどこでも入らない
- dws には `lefthook.yml`・`package.json` などの依存の定義も lefthook の道具も無い（design.md の「lefthook について」）
- CI（`.github/workflows/ci.yml`）: `shellcheck` の job が `git ls-files '*.sh'` の全部に ShellCheck v0.11.0 をかけ、`markdownlint` の job が `**/*.{md,markdown}` に markdownlint-cli2 をかける（設定は根の `.markdownlint-cli2.jsonc`）。`checks` の job が全部の成功を求める
- この計画を書くときに、ShellCheck v0.11.0 と markdownlint-cli2 v0.20.0 を一時のディレクトリで使い、下の Task の台本と確かめの台本を試した（Decision Log）。`brainstorming/design-approval.md` には MD025（H1 が 2 つ）が 1 件あるが、publish の段はこのファイルを PR に入れないので直さない

## Proposed Implementation

### 変えるファイルと役目

| ファイル | 変え方 | 役目 | Task |
|---|---|---|---|
| `.devcontainer/postCreateCommand.sh` | 変える | clone に git-spice の設定を入れる（Task 1）。helper と `sudo chown` を消し、ログインの案内だけ残す（Task 2） | 1, 2 |
| `.devcontainer/gh-git-credential/devcontainer-feature.json` | 作る | Local Feature の定義。`installsAfter` で common-utils・git・github-cli の後に入れる | 2 |
| `.devcontainer/gh-git-credential/install.sh` | 作る（mode 100755） | 像の build のときに root で走り、`~/.config/gh` を `remoteUser` の物にし、system の git の設定に helper を入れる | 2 |
| `.devcontainer.json` | 1 行足す | `features` に `"./.devcontainer/gh-git-credential": {}` | 2 |

`image` と `.devcontainer-lock.json` は変えない（Local Feature は lock に入らない。requirements の R1）。計画と spec の文書（`requirements.md`・`design-candidate.md`・この計画）は Task では入れず、publish の段が 1 つのコミットで入れる。

### 段の順と依存

- Task 1（(6)）→ Task 2（(5) と mayor への依頼）。Task 2 は Task 1 の後の `postCreateCommand.sh` を前提にし、Task 1 の item のブランチの上で行う
- コミットは Task ごとに 1 つ（計 2 つ）。それぞれの Task の item のブランチ（formula の prepare の手順が用意した物）に `git-spice commit create` で積む。ブランチの用意と restack は formula の段の仕事
- コミットメッセージは英語（`git-spice-workflow` skill）。コミットの前に、下に添えた日本語訳を作業の記録に示す
- 文書のコミット・push・PR の作成・PR 本文は publish の段の仕事。PR 本文に書くことは下の「PR 本文に書くこと」

### 確かめに使う一時の道具（リポジトリに入れない）

lane のコンテナに ShellCheck が無いので、CI と同じ v0.11.0 を一時のディレクトリに入れる。下の Task は `$SC` をこの道として使う。

```bash
sc_dir=$(mktemp -d)
arch=$(uname -m)   # x86_64 か aarch64
archive="shellcheck-v0.11.0.linux.${arch}.tar.xz"
"$GC_CITY/assets/bin/net-retry" curl -fsSL -o "$sc_dir/$archive" "https://github.com/koalaman/shellcheck/releases/download/v0.11.0/${archive}"
tar -xJf "$sc_dir/$archive" -C "$sc_dir"
SC="$sc_dir/shellcheck-v0.11.0/shellcheck"
"$SC" --version   # version: 0.11.0
```

確かめの台本は、リポジトリの外の一時のディレクトリ（`$CHECKS`）に置く。コミットしない。

```bash
CHECKS=$(mktemp -d)
```

### Task 1: (6) git-spice の merge の設定を clone に入れる

**Files:**

- Modify: `.devcontainer/postCreateCommand.sh`（Git の節、5〜7 行目の所）
- Test: `$CHECKS/check-post-create.sh`（一時。コミットしない）

**Acceptance criteria:** AC1（REQ-001）。`postCreateCommand.sh` が `git config --local spice.experiment.merge true` と `git config --local spice.merge.method squash` を走らせ、`spice.forge.github.stacks` を書かない。PR #26 の `spice.submit.navigationComment false` の行と注記はそのまま残る。

- [ ] **Step 1: 作業する所を確かめる**

ブランチは作らない。formula の prepare の手順が用意した item の worktree（`gc.git_branch` のブランチ）の中で、作業する所が土台の上にあることだけを確かめる。

```bash
"$GC_CITY/assets/bin/net-retry" git fetch origin
git branch --show-current
git merge-base --is-ancestor origin/chore/disable-git-spice-navigation-comment HEAD && echo "on base"
```

Expected: 1 行目に item のブランチの名前（`chore/disable-git-spice-navigation-comment` でも `main` でもない）が出て、`on base` が出る。違えば編集もコミットもせず、prepare の手順の食い違いとして bead に記録して止まる。

- [ ] **Step 2: 落ちる確かめを書く**

`$CHECKS/check-post-create.sh` を次の中身で作る。一時の clone の中で `postCreateCommand.sh` を走らせ、clone の設定を見る。`sudo` と `gh` は失敗するだけの代わりの物にし、`GIT_CONFIG_GLOBAL` を一時のファイルに向けるので、lane の `~/.gitconfig` には書かない。

```bash
#!/usr/bin/env bash
# Usage: bash check-post-create.sh <worktree of the branch>
set -u
repo=$1
t=$(mktemp -d)
mkdir "$t/bin"
printf '#!/bin/sh\nexit 1\n' >"$t/bin/sudo"
printf '#!/bin/sh\nexit 1\n' >"$t/bin/gh"
chmod +x "$t/bin/sudo" "$t/bin/gh"
git init -q "$t/clone"
git -C "$t/clone" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m init
git -C "$t/clone" worktree add -q "$t/wt"
(cd "$t/clone" && PATH="$t/bin:$PATH" GIT_CONFIG_GLOBAL="$t/global" GIT_CONFIG_NOSYSTEM=1 bash "$repo/.devcontainer/postCreateCommand.sh")
echo "script exit: $?"
fail=0
check() {
    if [ "$2" = "$3" ]; then echo "ok: $1"; else echo "NG: $1 (got '$2', want '$3')"; fail=1; fi
}
check navigationComment "$(git -C "$t/clone" config --local --get spice.submit.navigationComment)" false
check experiment.merge "$(git -C "$t/clone" config --local --get spice.experiment.merge)" true
check merge.method "$(git -C "$t/clone" config --local --get spice.merge.method)" squash
check forge.github.stacks "$(git -C "$t/clone" config --local --get spice.forge.github.stacks)" ''
check merge.method-in-worktree "$(git -C "$t/wt" config --get spice.merge.method)" squash
check global-config-untouched "$(cat "$t/global" 2>/dev/null)" ''
exit "$fail"
```

- [ ] **Step 3: 落ちることを確かめる**

Run: `bash "$CHECKS/check-post-create.sh" "$(git rev-parse --show-toplevel)"; echo "rc=$?"`

Expected（土台のままの台本。計画を書くときに試した結果）:

```text
Setting up Git...
Setting up GitHub CLI...
script exit: 1
ok: navigationComment
NG: experiment.merge (got '', want 'true')
NG: merge.method (got '', want 'squash')
ok: forge.github.stacks
NG: merge.method-in-worktree (got '', want 'squash')
ok: global-config-untouched
rc=1
```

`script exit: 1` は代わりの `sudo` が失敗するため。Git の節はその前に走り終わっている。

- [ ] **Step 4: 2 行と注記を足す**

`.devcontainer/postCreateCommand.sh` の Git の節を次の形にする（足すのは 3 行。ほかの行は変えない）。

```bash
echo 'Setting up Git...'
# Stop git-spice from adding its stack navigation comment to pull requests.
# Let the merge commands of git-spice merge a stack by squash.
# .git/config is shared by every worktree, so setting it once here is enough.
git config --local spice.submit.navigationComment false
git config --local spice.experiment.merge true
git config --local spice.merge.method squash
```

Run: `git diff -- .devcontainer/postCreateCommand.sh`

Expected: `+` の行が `# Let the merge commands of git-spice merge a stack by squash.`・`git config --local spice.experiment.merge true`・`git config --local spice.merge.method squash` の 3 つだけで、`-` の行が無い。`spice.forge.github.stacks` を足さない。

- [ ] **Step 5: 通ることを確かめる**

Run: `bash "$CHECKS/check-post-create.sh" "$(git rev-parse --show-toplevel)"; echo "rc=$?"`

Expected: `Setting up Git...`・`Setting up GitHub CLI...`・`script exit: 1` の後に `ok:` が 6 つで `rc=0`。`script exit: 1` は、まだ `sudo chown` の行が残っているためで、この Task では正しい（Task 2 で 0 になる）。

- [ ] **Step 6: 形の確かめ**

Run: `bash -n .devcontainer/postCreateCommand.sh && "$SC" .devcontainer/postCreateCommand.sh && echo OK`

Expected: `OK`（ShellCheck は何も出さない）

- [ ] **Step 7: コミットする**

日本語訳（記録に示す。コミットには入れない）: 「chore: Dev Container で git-spice がスタックを squash でマージできるようにする ／ git-spice 0.33 がスタックを下から順にマージするには、リポジトリの設定に spice.experiment.merge と spice.merge.method が要る。Dev Container で作るどの clone でもスタックを squash でマージできるよう、navigation comment の設定と一緒に入れる。spice.forge.github.stacks は既定の true のままにする。」

```bash
git add .devcontainer/postCreateCommand.sh
git-spice commit create -m "$(cat <<'EOF'
chore: let git-spice merge stacks by squash in the dev container

git-spice 0.33 needs spice.experiment.merge and spice.merge.method in the repository configuration to merge a stack from the bottom. Set them with the navigation comment setting, so every clone made in the dev container can merge stacks by squash. spice.forge.github.stacks is left at its default, true.
EOF
)"
git log --oneline -1
```

Expected: 新しいコミットが 1 つでき、`git status --short` に `.devcontainer/postCreateCommand.sh` が出ない。

### Task 2: (5) 資格情報の helper と `~/.config/gh` の所有者を Local Feature に移し、(4) の前提が無いことを mayor に返す

**Files:**

- Create: `.devcontainer/gh-git-credential/devcontainer-feature.json`
- Create: `.devcontainer/gh-git-credential/install.sh`（mode 100755）
- Modify: `.devcontainer.json`（`features` に 1 行）
- Modify: `.devcontainer/postCreateCommand.sh`（GitHub CLI の節）
- Test: `$CHECKS/check-install.sh`（一時。コミットしない）、`$CHECKS/check-post-create.sh`（Task 1 の物。無ければ Task 1 の Step 2 の中身で作り直す）

**Acceptance criteria:** AC2〜AC5（REQ-002〜REQ-005）。像の build で `install.sh` が `${_REMOTE_USER_HOME}/.config` と `${_REMOTE_USER_HOME}/.config/gh` を作って `${_REMOTE_USER}` の物にし、github.com・gist.github.com の helper を `''`・`!gh auth git-credential` の順で system の git の設定に書く。`postCreateCommand.sh` に helper と `sudo chown` の行が残らず、ログインの案内は残る。`image` と `.devcontainer-lock.json` は変わらない。AC7 のうちメールの所（REQ-008）: mayor に依頼のメールを 1 通だけ送り、root に `gc.build.lefthook_request_mail_sent` を付ける。

作業する所: Task 1 の item のブランチの上に formula の prepare の手順が用意した item の worktree とブランチ。Task 1 の Step 1 と同じ確かめをしてから始める（`git log --oneline -1 origin/chore/disable-git-spice-navigation-comment..HEAD` に Task 1 のコミットが出ること）。

- [ ] **Step 1: 落ちる確かめを書く**

`$CHECKS/check-install.sh` を次の中身で作る。root が使えないので、`_REMOTE_USER` を自分（`node`）にし、`_REMOTE_USER_HOME` と `GIT_CONFIG_SYSTEM` を一時の道に向けて走らせる。

```bash
#!/usr/bin/env bash
# Usage: bash check-install.sh <worktree of the branch>
set -u
repo=$1
script="$repo/.devcontainer/gh-git-credential/install.sh"
[ -f "$script" ] || { echo "NG: $script does not exist"; exit 1; }
t=$(mktemp -d)
me=$(id -un)
_REMOTE_USER="$me" _REMOTE_USER_HOME="$t/home" GIT_CONFIG_SYSTEM="$t/system" bash "$script"
echo "script exit: $?"
fail=0
for d in "$t/home/.config" "$t/home/.config/gh"; do
    owner=$(stat -c %U "$d" 2>/dev/null)
    if [ "$owner" = "$me" ]; then echo "ok: owner of $d"; else echo "NG: owner of $d is '$owner'"; fail=1; fi
done
for host in github.com gist.github.com; do
    got=$(GIT_CONFIG_SYSTEM="$t/system" git config --system --get-all "credential.https://${host}.helper" | paste -sd '|')
    if [ "$got" = '|!gh auth git-credential' ]; then echo "ok: helper of $host"; else echo "NG: helper of $host is '$got'"; fail=1; fi
done
exit "$fail"
```

- [ ] **Step 2: 落ちることを確かめる**

Run: `bash "$CHECKS/check-install.sh" "$(git rev-parse --show-toplevel)"; echo "rc=$?"`

Expected: `NG: .../.devcontainer/gh-git-credential/install.sh does not exist` と `rc=1`

- [ ] **Step 3: Feature の定義を作る**

`.devcontainer/gh-git-credential/devcontainer-feature.json`（字下げは空白 2 つ。`id` は folder の名前と同じにする。CLI は folder の名前を id に使う）:

```json
{
  "id": "gh-git-credential",
  "version": "1.0.0",
  "name": "GitHub CLI git credential",
  "description": "Makes ~/.config/gh owned by the remote user and lets git use the gh login for GitHub.",
  "installsAfter": [
    "ghcr.io/devcontainers/features/common-utils",
    "ghcr.io/devcontainers/features/git",
    "ghcr.io/devcontainers/features/github-cli"
  ]
}
```

- [ ] **Step 4: `install.sh` を作る**

`.devcontainer/gh-git-credential/install.sh`（字下げはタブ。注記は今の `postCreateCommand.sh` の物を移し、像で作る理由を足す）:

```bash
#!/usr/bin/env bash
set -eu

# ~/.config/gh is a named volume. Docker creates its mount point owned by root
# unless the image has the directory, and a new volume takes the owner of the
# image's directory, so make it here owned by the remote user.
mkdir -p "${_REMOTE_USER_HOME}/.config/gh"
chown "${_REMOTE_USER}:" "${_REMOTE_USER_HOME}/.config" "${_REMOTE_USER_HOME}/.config/gh"

# Let git use the gh login for GitHub (what gh auth setup-git writes, without
# requiring a login first), so a new clone works without extra setup.
for host in github.com gist.github.com; do
    git config --system "credential.https://${host}.helper" ''
    git config --system --add "credential.https://${host}.helper" '!gh auth git-credential'
done
```

字下げをタブにし、実行できるようにする（計画の code block は空白 4 つで書いてあるため）:

```bash
sed -i 's/^    /\t/' .devcontainer/gh-git-credential/install.sh
chmod +x .devcontainer/gh-git-credential/install.sh
grep -c "$(printf '^\t')" .devcontainer/gh-git-credential/install.sh
grep -c '^ ' .devcontainer/gh-git-credential/install.sh
```

Expected: `2`（タブで始まる行が 2 つ）と `0`（空白で始まる行が無い）

- [ ] **Step 5: 通ることを確かめる**

Run: `bash "$CHECKS/check-install.sh" "$(git rev-parse --show-toplevel)"; echo "rc=$?"`

Expected（計画を書くときに同じ中身で試した結果）:

```text
script exit: 0
ok: owner of /tmp/.../home/.config
ok: owner of /tmp/.../home/.config/gh
ok: helper of github.com
ok: helper of gist.github.com
rc=0
```

root で走らせたときに所有者が `root` から `node` に変わることは lane では確かめられない（sudo にパスワードが要る）。PR の Testing で人に頼む（下の「PR 本文に書くこと」）。

- [ ] **Step 6: `.devcontainer.json` に Feature を足す**

`"ghcr.io/devcontainers/features/github-cli:1": {},` の行の直後に 1 行足す（ほかの行は変えない）:

```json
    "ghcr.io/devcontainers/features/github-cli:1": {},
    "./.devcontainer/gh-git-credential": {},
    "ghcr.io/devcontainers-extra/features/bun:1": {},
```

Run: `python3 -m json.tool .devcontainer.json >/dev/null && python3 -m json.tool .devcontainer/gh-git-credential/devcontainer-feature.json >/dev/null && echo JSON_OK; git diff -- .devcontainer.json`

Expected: `JSON_OK`。diff は `+    "./.devcontainer/gh-git-credential": {},` の 1 行だけ。

- [ ] **Step 7: `postCreateCommand.sh` から helper と `sudo chown` を消す**

GitHub CLI の節の、`# ~/.config/gh is a named volume; ...` から `done` までの 8 行を消す。見出しの `echo` とログインの案内は残す。変えた後の全体:

```bash
#!/usr/bin/env bash
set -eu

echo 'Setting up Git...'
# Stop git-spice from adding its stack navigation comment to pull requests.
# Let the merge commands of git-spice merge a stack by squash.
# .git/config is shared by every worktree, so setting it once here is enough.
git config --local spice.submit.navigationComment false
git config --local spice.experiment.merge true
git config --local spice.merge.method squash

echo 'Setting up GitHub CLI...'
if ! gh auth status > /dev/null 2>&1; then
    echo 'GitHub CLI is not logged in. Log in with "gh auth login --with-token < <token file>".'
fi
```

上は空白 4 つで示したが、残る `echo` の行はファイルのタブのまま（行を消すだけで、残る行は書き直さない）。

Run: `grep -nE 'credential|sudo chown' .devcontainer/postCreateCommand.sh; echo "grep rc=$?"; grep -c 'GitHub CLI is not logged in' .devcontainer/postCreateCommand.sh; git diff HEAD -- .devcontainer/postCreateCommand.sh | grep -c '^+[^+]'`

Expected: `grep rc=1`（何も出ない）、`1`、`0`（diff は `-` の 8 行だけで、`+` の行が無い）

- [ ] **Step 8: `postCreateCommand.sh` の全体が通ることを確かめる**

Run: `bash "$CHECKS/check-post-create.sh" "$(git rev-parse --show-toplevel)"; echo "rc=$?"`

Expected（計画を書くときに同じ中身で試した結果）:

```text
Setting up Git...
Setting up GitHub CLI...
GitHub CLI is not logged in. Log in with "gh auth login --with-token < <token file>".
script exit: 0
ok: navigationComment
ok: experiment.merge
ok: merge.method
ok: forge.github.stacks
ok: merge.method-in-worktree
ok: global-config-untouched
rc=0
```

- [ ] **Step 9: 形の確かめ**

Run:

```bash
bash -n .devcontainer/postCreateCommand.sh && bash -n .devcontainer/gh-git-credential/install.sh \
  && "$SC" .devcontainer/postCreateCommand.sh .devcontainer/gh-git-credential/install.sh && echo OK
git diff --quiet origin/chore/disable-git-spice-navigation-comment -- .devcontainer-lock.json && echo LOCK_UNCHANGED
git diff origin/chore/disable-git-spice-navigation-comment -- .devcontainer.json | grep -c '"image"'
```

Expected: `OK`、`LOCK_UNCHANGED`、`0`（`image` の行は変わらない）

- [ ] **Step 10: コミットする**

日本語訳（記録に示す。コミットには入れない）: 「chore: gh の git の資格情報の設定を Dev Container の像で入れる ／ devcontainer CLI が --skip-post-create で作るコンテナは postCreateCommand.sh を走らせないので、GitHub 用の git の資格情報の helper が無く、~/.config/gh が root の物のままだった。両方を、像の build のときに走る Local Feature に移す。この Feature は ~/.config/gh を remote user の物にするので、新しい gh-config のボリュームはその所有者で作られる。helper は system の git の設定に書く。」

```bash
git add .devcontainer.json .devcontainer/postCreateCommand.sh .devcontainer/gh-git-credential/devcontainer-feature.json .devcontainer/gh-git-credential/install.sh
git ls-files -s .devcontainer/gh-git-credential/install.sh   # 100755 で始まること
git-spice commit create -m "$(cat <<'EOF'
chore: install the gh git credential setup with the dev container image

Containers that the devcontainer CLI makes with --skip-post-create do not run postCreateCommand.sh, so they had no git credential helper for GitHub and kept ~/.config/gh owned by root. Move both into a local feature that runs while the image is built. It makes ~/.config/gh owned by the remote user, so a new gh-config volume takes that owner, and writes the helper to the system git configuration.
EOF
)"
git log --oneline -2
```

Expected: `install.sh` が `100755` で入り、新しいコミットが 1 つでき、`git status --short .devcontainer .devcontainer.json` に何も出ない。

Local Feature が R1 と違う振る舞いをしたと分かったときだけ（lane では build できないので、人の確かめや CI で分かったとき）、方式 B（`image` をやめて Dockerfile の `RUN` で同じことをする）に切り替え、Decision Log に書く。

- [ ] **Step 11: mayor に依頼のメールを 1 通送る**

送るのはこの Step だけ（REQ-008 は実装の lane が送ってよいとしている）。publish の段は、root の `gc.build.lefthook_request_mail_sent` があれば送らない。やり直しで 2 通にならないよう、先に root の印を見る。

```bash
sent=$(bd show dws-s75 --json | python3 -c 'import json,sys; d=json.load(sys.stdin); d=d[0] if isinstance(d,list) else d; print((d.get("metadata") or {}).get("gc.build.lefthook_request_mail_sent",""))')
echo "sent=[$sent]"
```

`sent` が空のときだけ送り、送れたら印を付ける。

```bash
gc mail send mayor --dedup dws-s75-lefthook-request -s "dws の lefthook の hook（仕事 2 の (4)）に要る前提が無い" -m "$(cat <<'EOF'
dev-workflow-shared（dws）の仕事 2（workflow root dws-s75、依頼 dws-nwl）の (4)「postCreateCommand.sh で lefthook の hook を入れる」は、前提が dws に無いので、この PR では作りませんでした。足りない前提の依頼です。

- 足りないもの: dws に入れる Git の hook の選び方（どの hook で何を走らせるか）、lefthook.yml、lefthook の道具の入れ方（Feature・npm・package.json など）
- どの rig の話か: dev-workflow-shared
- なぜ要るか: これらが dws に無いので、(4) を作ると hook の中身と道具を作り話で決めることになり、正しく作れません
- どこまで要るか: 上の決めが dws にマージされていること（lefthook.yml と道具の入れ方が dws にあること）
- この PR は待たずに (5)(6) だけで終えます（PR #26 のブランチ chore/disable-git-spice-navigation-comment の上に積む 1 本の PR。ブランチと PR の URL は publish の段が開いたときに別に知らせます）
EOF
)" && bd update dws-s75 --set-metadata "gc.build.lefthook_request_mail_sent=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
```

Expected: `gc mail send` が成功し、`bd show dws-s75 --json` の metadata に `gc.build.lefthook_request_mail_sent` が入る。`gc mail send` が失敗したら印を付けずに同じ命令を走らせ直す。`--dedup` があるので、先の 1 通が届いていて mayor がまだ archive していなければ、2 通目は送られない。

### PR 本文に書くこと（publish の段へ）

この計画の Task ではない。publish の段が `.github/pull_request_template.md` と `git-spice-workflow` skill に従って英語で書くときに入れる。

- タイトルの案: `chore: keep gh credentials working in dev containers made without post-create`（開発環境の設定の変更なので `chore`。ブランチ名の type と同じ）
- Changes: `postCreateCommand.sh` が入れる git-spice の 2 つの設定、Local Feature `gh-git-credential`（像の build で `~/.config/gh` の所有者と system の helper を入れる）、`postCreateCommand.sh` から消した行、publish が入れる計画と spec の文書（`requirements.md`・`design-candidate.md`・この計画）
- (4) を入れていない理由: dws には入れる hook の定義（`lefthook.yml`）も lefthook の道具も依存の定義も無く、足せば作り話になる。設定があるときだけ走らせる行は投機的な実装になる。(5)(6) は (4) 無しで正しく作れる。前提が無いことを mayor に返した（Task 2 の Step 11）
- Testing: lane で行った確かめ（Task 1・2 の確かめの結果と、この計画の「Verification」の各項目の判定。判定したコミットの SHA を添える）と、人に頼む確かめを分けて書く。人に頼むのは、docker のある所で新しい gh-config のボリュームで `devcontainer up --skip-post-create` したコンテナで、(a) `ls -ld ~/.config/gh` が `node` の物、(b) `git config --show-origin --get-all credential.https://github.com.helper` が `/etc/gitconfig` から空と `!gh auth git-credential` を返す（gist.github.com も同じ）、(c) `gh auth login` の後に `git ls-remote origin` が通る、の 3 つ
- Related Documents: `- Plan: docs/design/plans/active/devcontainer-post-create-setup.md`（この PR で計画が終わるので ✅ を付ける）と `- Spec: docs/design/specs/devcontainer-post-create-setup/requirements.md`

## Non-Goals

- 依頼の (4) lefthook の hook を入れること（`lefthook.yml`・lefthook の道具・依存の定義・`lefthook install` の行）。前提が dws に無いので、Task 2 の Step 11 で mayor に返す（REQ-007）
- `spice.forge.github.stacks` を足すこと（既定が true なので足さないと依頼が決めている）
- 仕事 1（共通の git-spice-workflow の SKILL.md）・仕事 3（plan-completion の ✅）
- 配る先の Dev Container と `files/all/` の正本・同期の仕組み・CI の workflow を変えること
- City がコンテナを作る手順（`--skip-post-create` を使うこと）を変えること
- `--skip-post-create` のコンテナで、新しい clone に (6) の設定を入れること（`.git/config` は clone に残る）
- gh へのログインを自動にすること
- 前の版で root の物として作られ、中身のある gh-config のボリュームを直すこと（requirements の A4・R3）
- `brainstorming/` の下や review・report の文書を PR に入れること、それらの markdownlint の指摘（`design-approval.md` の MD025）を直すこと。publish の段は決まった 3 つの文書だけを入れる
- 確かめの台本（`check-post-create.sh`・`check-install.sh`）をリポジトリに入れること（REQ-005 の範囲の外。一時のディレクトリだけで使う）
- `image` を Dockerfile に替えること（方式 B）。Local Feature が R1 と違う振る舞いをしたときだけの代わり

## Verification

publish の段が文書をコミットし PR を作る前（`git-spice-workflow` skill）と、PR を作った後の CI で、ブランチの先端について次を 1 件ずつ判定する。「人に頼む」と書いた所は lane では判定せず、PR の Testing で人に頼む。ブランチの全体の確かめは Task ではなく、ここで行う。

ブランチの全体の確かめ（ブランチの先端の worktree で。`$SC` は「確かめに使う一時の道具」の物）:

```bash
base=origin/chore/disable-git-spice-navigation-comment
git diff --name-only "$base"...HEAD
git diff --name-only "$base"...HEAD | grep -vE '^(\.devcontainer\.json|\.devcontainer/.+|docs/design/plans/active/devcontainer-post-create-setup\.md|docs/design/specs/devcontainer-post-create-setup/(requirements|design-candidate)\.md)$'; echo "other files rc=$?"
git diff --name-only "$base"...HEAD | grep -iE 'lefthook|package\.json'; echo "lefthook rc=$?"
git diff "$base"...HEAD -- . ':(exclude).claude' | grep -E '^\+.*lefthook'; echo "lefthook lines rc=$?"
git log --oneline "$base"..HEAD
git ls-files -z -- '*.sh' | xargs -0 "$SC" && echo SHELLCHECK_ALL_OK
```

Expected: `other files rc=1`・`lefthook rc=1`・`lefthook lines rc=1`（どれも何も出ない。`lefthook lines` は、lefthook に触れる文書の `.claude` の下を除いた diff を見る）。`git log` に Task 1・2 の 2 つの実装のコミット（publish の後は文書のコミットを足して 3 つ）。`SHELLCHECK_ALL_OK`（CI の `shellcheck` の job と同じ範囲）。

- [ ] AC1（REQ-001）: `.devcontainer/postCreateCommand.sh` が `git config --local spice.experiment.merge true` と `git config --local spice.merge.method squash` を走らせ、`spice.forge.github.stacks` を書かない。判定: `check-post-create.sh` が `rc=0`、`grep -c 'spice.forge.github.stacks' .devcontainer/postCreateCommand.sh` が `0`
- [ ] AC2（REQ-002）: 像の build で github.com・gist.github.com の helper が `''`・`!gh auth git-credential` の順で system の git の設定に入る。判定: lane では `check-install.sh` が `rc=0`。`--skip-post-create` で作ったコンテナでの `git config --get-all credential.https://github.com.helper` は人に頼む
- [ ] AC3（REQ-003）: 新しい gh-config のボリュームで作ったコンテナ（`--skip-post-create` を含む）で `~/.config/gh` が `node` の物で、`gh auth login` が書ける。判定: lane では `check-install.sh` の所有者の 2 行が `ok`。root で走らせた像とコンテナでの確かめは人に頼む
- [ ] AC4（REQ-004）: `grep -nE 'credential|sudo chown' .devcontainer/postCreateCommand.sh` が何も出さず、`GitHub CLI is not logged in` の案内が 1 つ残る
- [ ] AC5（REQ-005）: 上のブランチの全体の確かめで `other files rc=1`（変えたファイルが `.devcontainer.json`・`.devcontainer/` の下と、publish が入れる 3 つの文書だけ）。`.devcontainer-lock.json` と `image` の行が変わらない（Task 2 の Step 9）
- [ ] AC6（REQ-006）: lane では ShellCheck v0.11.0（`git ls-files '*.sh'` の全部。上の `SHELLCHECK_ALL_OK`）と、publish が入れる 3 つの文書への markdownlint-cli2（rig の根の正本 `requirements.md`・`brainstorming/design.md`・この計画に `"$GC_CITY/assets/bin/net-retry" npx --yes markdownlint-cli2 <3 つの道>` をかけ、`Summary: 0 error(s)`）が通る。PR の CI の `checks` が成功する（PR を作った後に見る）
- [ ] AC7（REQ-007・REQ-008）: 上のブランチの全体の確かめで `lefthook rc=1`・`lefthook lines rc=1`（`lefthook.yml`・`package.json`・`lefthook install` の行が無い）。PR 本文に (4) を入れていない理由と mayor に返したことがある。root の `gc.build.lefthook_request_mail_sent` があり（Task 2 の Step 11）、mayor へのメールが 1 通だけ
- [ ] AC8（REQ-009）: `git-spice ls` で、publish の段が push するブランチが `chore/disable-git-spice-navigation-comment` の上に一直線に積まれ、この計画の PR が 1 本

### 要求との対応

| ID | Status | 満たす所 |
|---|---|---|
| REQ-001 | covered | Task 1、AC1 |
| REQ-002 | covered | Task 2（Step 3〜6）、AC2 |
| REQ-003 | covered | Task 2（Step 4・5）、AC3 |
| REQ-004 | covered | Task 2（Step 7・8）、AC4 |
| REQ-005 | covered | Task 2（Step 9）・Verification のブランチの全体の確かめ、AC5 |
| REQ-006 | covered | Task 1・2 の形の確かめ・Verification のブランチの全体の確かめ、AC6 |
| REQ-007 | deferred | 作らない（Non-Goals）。作るかは mayor に返した別の作業で決める |
| REQ-008 | covered | Task 2 の Step 11、「PR 本文に書くこと」、AC7 |
| REQ-009 | covered | formula の段（prepare の手順が item のブランチを土台の上に積み、publish の段が 1 本の PR にする）、AC8 |

## Decision Log

- 2026-12-19（計画、plan review iteration 1 で改めた）: Task を (6) と (5)＋mayor への依頼の 2 つに分け、Task 1 → 2 の順にした。(5)(6) はどちらも `postCreateCommand.sh` に触れ、Task 2 は Task 1 の item のブランチの上に積むので、並べて走らせると食い違うため。初めは文書のコミットとブランチ全体の確かめを Task 3 にしていたが、文書のコミットは publish の段の仕事（決まった 3 つのファイルを実装の前に 1 つのコミットで入れる）と二重になり食い違うので外し、ブランチ全体の確かめは Verification に移した
- 2026-12-19（plan review iteration 1）: ブランチの用意（`git-spice branch create` と決め打ちの名前）を計画から外した。item ごとの worktree とブランチは formula の prepare の手順が `gc.var.base_branch` か先の Task の `gc.git_branch` の上に作って記録し、1 本の PR に束ねるのは publish の段（City の決まり 1）なので、計画で名前を決めると二重になり `gc.git_branch` と食い違うため。Task 1 の Step 1 は、item のブランチが土台の上にあることを確かめるだけにした
- 2026-12-19（計画）: 確かめの台本はリポジトリに入れず、一時のディレクトリで使う。REQ-005 が変えてよいファイルを `.devcontainer.json`・`.devcontainer/` の下と文書に限っており、台本を `.devcontainer/` に置くと CI の ShellCheck の範囲と保守の物が増えるだけで、依頼の (5)(6) に要らないため
- 2026-12-19（計画）: requirements の確かめ方は `install.sh` の root の所を `sudo` で試すとしていたが、lane の sudo にはパスワードが要る（`sudo -n true` が失敗）。そのため `_REMOTE_USER` を自分にして `node` のまま試し、root で走らせたときの所有者の変化は人に頼む確かめに回した
- 2026-12-19（計画）: `install.sh` の所有者は `chown "${_REMOTE_USER}:"` で、user とその login group にした。今の `sudo chown -R "$(whoami)"` と違い `-R` を付けないのは、像の build のときは作ったばかりの空のディレクトリで、中身が無いため
- 2026-12-19（計画）: 計画を書くときに、Task の台本（`install.sh`、変えた後の `postCreateCommand.sh`）と確かめの台本 2 つを一時のディレクトリで ShellCheck v0.11.0（aarch64）にかけ、走らせた。Task 1〜2 の Expected はその結果
- 2026-12-19（plan review iteration 1）: `brainstorming/design-approval.md` の MD025 は直さない。publish の段は `requirements.md`・`design-candidate.md`・この計画の 3 つだけを入れ、`brainstorming/` の下は PR に入らないため（初めの案の「見出しを 1 段下げる」Step は Task 3 と一緒に外した）。markdownlint の lane の確かめは、PR の CI と範囲を合わせてこの 3 つに向ける（AC6）
- 2026-12-19（計画、plan review iteration 1 で改めた）: mayor への依頼のメール（REQ-008）は Task 2 の Step 11 だけが送り、root の `gc.build.lefthook_request_mail_sent` と `gc mail send --dedup` で 2 通目を防ぐ。requirements は「実装か PR の lane」としており、送る所を 1 つに決めないと 2 通になりうるため。Task 3 を外したので、最後の実装の Task の最後の Step に移した。メールの本文はブランチ名を決め打ちせず、ブランチと PR は publish の段が知らせるとした
- 2026-12-19（計画）: この計画の code block の中の字下げは、タブではなく空白 4 つで書いた。計画は PR に入り、CI の markdownlint の MD010（hard tabs）が code block の中のタブも落とすため。リポジトリの `.sh` はタブなので、`install.sh` は Task 2 の Step 4 の `sed` でタブに直し、`postCreateCommand.sh` は行を足す・消すだけにして残る行を書き直さない
- 2026-12-19（plan review iteration 1）: Task 3 の Step 7 から Verification に移したブランチの全体の確かめで、2 つの誤りを直した。`\.devcontainer/` を `$` で閉じていたので `.devcontainer/` の下のファイルが「ほかのファイル」に出る所を `\.devcontainer/.+` にした。publish が入れる計画と `requirements.md` は lefthook に触れるので、`+` の行の lefthook の確かめは `.claude` の下を除いた diff に向けた
