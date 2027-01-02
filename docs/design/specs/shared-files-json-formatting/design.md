# Design candidate: 配る `.claude/shared-files.json` が配る先の整形の検査（tascon-frontend の biome）を通るように直す

- Bead: dws-4duiq（step `requirements.brainstorm-design`、iteration 1、attempt 1）
- Workflow root: dws-plf00（superpowers-build）／入力の convoy: dws-tg1mh／依頼: dws-mhrmv（human→mayor のメール mc-wisp-ym46nv）
- Approval mode: autonomous（`gc.var.brainstorming_approval_mode=autonomous`）
- Approval status: **approved**（承認の lane dws-6whdh、iteration 1、autonomous、2027-01-02）。autonomous で決めてよい根拠は下の「autonomous の承認の根拠」

## Superpowers checklist 1-5 の記録

| # | 項目 | 状態 | 記録 |
|---|------|------|------|
| 1 | project context の確認 | done | 下の「確かめた文脈」F1〜F12 |
| 2 | Visual Companion | 不要と判断（提案しない） | 成果物は JSON の並べ方と CI のジョブ 1 つ。見て分かる問いが無い |
| 3 | 確かめの問い（1 つずつ） | done（人に聞く問い無し） | 依頼が直す場所（dev-workflow-shared）としないこと（配る先の設定で直さない）を決め、mayor の補足が土台（main）と確かめること（開いているスタック）を決めている。並べ方が通るかは biome 2.4.6 で確かめられる（F6・F7） |
| 4 | 2-3 の方式と推し | done | 下の「方式の比較」（直し方 A〜C、崩れを防ぐ確かめ T1〜T3） |
| 5 | 推す設計を節ごとに提示 | done | 下の「設計」1〜5 |

## 求められていること

依頼（dws-mhrmv の原文）:

> tascon-frontend の sync の PR #981 の CI の biome（yarn biome ci --error-on-warnings .）が、配った .claude/shared-files.json の書式で落ちている（File content differs from formatting output）。配るファイルが配り先のプロジェクトの整形の検査を通るように dev-workflow-shared で直し、#981 を更新する。プロジェクト側の設定では直さない。

mayor の補足（dws-mhrmv の notes、2027-01-02）:

- 土台は main。直しが main に入ると `.github/workflows/sync.yml` が動き、配る先の同期の PR（tascon-frontend の #981）が更新される
- 配る先の設定では直さない
- 開いているスタック（PR #20〜#25・#38〜#52）が同じ manifest を変えているので、そのスタックが同じ問題をすでに直していないかを確かめる

要するに:

1. 正本 `files/all/.claude/shared-files.json` を、配る先の biome が手を加えない並べ方に書き直す
2. 同じ崩れがまた入らないよう、このリポジトリの CI で確かめる
3. main に入った後の同期で #981 が更新され、#981 の biome が通る

## 確かめた文脈

- F1: 同期は `sync/sync.sh` が `files/all/` の下の正本を manifest の `copy` に従って配る先の同じ道へ、バイトのまま写す（`git cat-file blob`）。manifest 自身も `copy` に入っている。例外は配る先の `.claude/settings.json` で、これは `jq --indent 2` で書き直す
- F2: `.github/workflows/sync.yml` は main への push と毎日の cron で動き、配る先ごとに `sync/dev-workflow-shared` のブランチを作り直して force push し、開いている同期の PR の本文を直す。#981 の head はこのブランチ（`headRefName: sync/dev-workflow-shared`）。main に直しが入れば #981 は自動で更新される
- F3: #981 の CI（job 143275248018）で落ちているのは `biome` だけ。biome の指摘は `.claude/shared-files.json` の 1 件だけで、`delete` の 12 行（1 行に 1 つの object を書いた形）。同じ PR の `.claude/settings.json`（jq が書いたもの）・Markdown・台本は通っている
- F4: tascon-frontend の biome は `@biomejs/biome` 2.4.6（`yarn.lock`）。`biome.json` は `formatter.useEditorconfig: true`、`lineWidth` は書いていない（既定の 80）。`.editorconfig` は `[*]` で `indent_style = space`・`indent_size = 2`・`end_of_line = lf`・`insert_final_newline = true`。`files.includes` は `**`（`.claude/` も入る）。lefthook の pre-commit も `*.json` に `biome check --write` を当てる
- F5: ほかの配る先（tascon-backend・devcontainer-features）とこのリポジトリ自身の CI・lefthook には、JSON の整形の確かめが無い（tascon-backend は rubocop・htmlbeautifier、devcontainer-features は devcontainer の試し）
- F6: 手元で biome 2.4.6（`npm exec @biomejs/biome@2.4.6`）を、tascon-frontend と同じ `.editorconfig` と `biome.json` の整形の設定で走らせた（2027-01-02）:

  | 並べ方 | `biome ci --error-on-warnings` |
  |---|---|
  | 今の正本（`delete` を 1 行に 1 object） | 落ちる（exit 1。#981 と同じ差） |
  | `jq --indent 2` の出力（全部を展開） | 落ちる（exit 1。`"repos"` の短い配列を 1 行にまとめよと言う） |
  | biome が書き直した形（80 桁に入る object は 1 行、入らない object は展開） | 通る（exit 0） |
  | `delete` の object を全部展開し、短い文字列の配列だけ 1 行にした形 | 通る（exit 0） |

- F7: 設定ファイル無しで `--indent-style=space --indent-width=2`（行幅は既定の 80）を渡した `biome format` でも、今の正本は exit 1、上の表の最後の形は exit 0。tascon-frontend の設定と同じ判定になる
- F8: 4 つの形はどれも `jq -S .` で同じ中身。`sync/sync.sh`・`sync/check-target-names.sh`・試しは manifest を jq で読むか `git grep` で名前を探すだけで、行の並びに頼らない
- F9: 根の `.claude/shared-files.json` は正本の写し（同期で受け取る。#31 からこのリポジトリも配る先）。`files/all/.claude/rules/shared/shared-files.md` の写しが、このリポジトリでは直さず同期の PR で受け取るよう決めている。今は正本と同じ中身
- F10: 開いているスタックのうち manifest を変えるのは #39〜#47（`test/shared-pre-commit-tests` から `feat/shared-pr-check-workflows` までの 1 本の鎖）。その先端（9e808b3）の manifest も `delete` を 1 行に 1 object で書き、2 行を足している。同じ問題は直していない。#20〜#25・#38・#48〜#52 は開いている PR の中で manifest を変えていない
- F11: このリポジトリの CI（`.github/workflows/ci.yml`）は `test`・`shellcheck`・`markdownlint` をまとめ役の `checks` の `needs` に通す。`shellcheck` のジョブは、版と sha256 を env に固定した公開の版をダウンロードして確かめ、`git ls-files -z` で並べたファイルに当てる。`.claude/rules/shared-files-source.md` は、CI に確かめのジョブを足すときは `checks` の `needs` に入れると決めている
- F12: biome 2.4.6 の GitHub release に単体の `biome-linux-x64` があり、digest は `sha256:6bc192f1f0b3495443472d95bd4dbfc9372c17f7ac51256d635192ca525da59d`（2027-01-02 に `gh release view` で確かめた）。Dev Container は `javascript-node` の image なので、手元では `npm exec @biomejs/biome@2.4.6` で同じ確かめを走らせられる

AGENTS.md の「過去の記録を確かめる」に従い、`docs/decisions/`・`docs/tech-debt/`・`docs/design/`・`.claude/rules/`・git の履歴と claude-mem で、配るファイルの整形を扱った記録を探した。見つからなかった。前に試して落とした方式は無い。配り方の決定（`docs/decisions/shared-checks-distribution.md`: 配る経路は `files/all/` を `copy` に従って写す 1 つだけ、配る物は配る先のすべてでそのまま動く形にする）に、この設計は従う。

## 制約

- 直すのは dev-workflow-shared。配る先（tascon-frontend ほか）の `biome.json`・`.editorconfig`・無視の設定は変えない（依頼）
- 土台は main。直しは main から切った 1 本の PR（City の規則 1。mayor の補足）
- 配る経路は 1 つのまま（`docs/decisions/shared-checks-distribution.md`）。同期の台本に配る先ごとの整形を入れない
- 根の `.claude/shared-files.json`（写し）はこのリポジトリでは直さない（F9）
- CI に足すジョブは `checks` の `needs` に入れ、外から取る物は版と sha256 で固定する（F11）
- 配る先の設定で整形の規則が決まるので、確かめは tascon-frontend の設定と同じ判定にする（F4・F7）

## しないこと（non-goals）

- 配る先の設定（`biome.json` の `ignore`、`.editorconfig` など）を変えること
- #981 を手で直すこと・#981 のブランチに push すること（main への merge の後に `sync.yml` が更新する。F2）
- 根の `.claude/shared-files.json` を、この PR で直すこと（同期の PR で受け取る）
- `sync/sync.sh` が書く配る先の `.claude/settings.json` の並べ方を変えること。今の #981 では通っている（F3）。後で崩れうる点は「残る問い・危険」R2 に書き、mayor に提案する
- 開いているスタック（#39〜#47）の manifest を、この PR で書き直すこと（R1）
- manifest の中身（`copy`・`delete` の項目）を変えること。並べ方だけを変える
- biome の設定ファイル（`biome.json`）をこのリポジトリに置くこと・lefthook に整形を足すこと・`.claude/rules/shared-files-source.md` に手順を書き足すこと。CI の確かめが差と直し方を出すので足りる（設計 4）
- `files/all/` の JSON 以外（Markdown・台本）の整形。配る先の検査で落ちていない

## 方式の比較

### 直し方

| 方式 | 中身 | 長所 | 短所 |
|---|---|---|---|
| **A（推す）** | 正本 `files/all/.claude/shared-files.json` を biome が手を加えない並べ方に書き直す | 配る経路も同期の台本も変わらない。写しはバイトのまま（F1）。F6 で通ることを確かめた | この先 manifest を直す人も同じ並べ方を守る必要がある（→ 確かめ T1 で防ぐ） |
| B | `sync/sync.sh` が写すときに manifest を `jq --indent 2` で書き直す（settings.json と同じ） | 正本の並べ方を気にしなくてよい | jq の展開は biome で落ちる（F6 の 2 行目）。正本と写しのバイトが違う物が増える |
| C | `sync.yml` で、配る先ごとにその整形の道具を走らせてから commit する | どの配る先の規則にも合う | 配る先ごとの依存（node・yarn install）を同期に持ち込む。配る先の設定に同期が頼る。配る経路の決定（1 つの経路、そのまま動く物を配る）から外れる |

A を推す。B は通らない形を作るので採らない。C は、JSON の並べ方 1 つのために重い仕組みを足すので過剰。

並べ方は、F6 で通った 2 つの形のうち「`delete` の object を全部展開し、短い文字列の配列は 1 行」を推す。biome が書き直した形は、object が 80 桁に入るかどうかで 1 行か展開かが分かれ、項目を足す人が桁を数える必要がある。全部を展開した形は、biome が展開された object をそのまま残すので（F6）、足す項目はいつも同じ形で書ける。`copy` の配列は今のまま（1 行に 1 つの文字列を展開した形。biome はそのまま残す）。

### 崩れを防ぐ確かめ

| 方式 | 中身 | 長所 | 短所 |
|---|---|---|---|
| **T1（推す）** | `ci.yml` に `biome` のジョブを足す。biome 2.4.6 の単体の版を sha256 で確かめて取り、`git ls-files` で並べた `files/all/` の下の JSON に `biome format --indent-style=space --indent-width=2` を当てる。`checks` の `needs` に入れる | 配る先の検査と同じ道具・同じ版で判定する（F7）。`shellcheck` のジョブと同じ形（F11）。落ちた時の出力が差をそのまま示す | CI に外の物が 1 つ増える |
| T2 | `sync/tests/` に bash の試しを足し、biome を呼ぶ | `bash sync/tests/run.sh` 1 つで済む | 試しが node か biome の有無に頼る。無い所で飛ばすか落とすかの分かれ道が要る |
| T3 | 確かめを足さず、書き直すだけ | 最小 | 開いているスタック（F10）が 1 行の形の項目を足しているので、merge の順しだいですぐ崩れる |

T1 を推す。確かめの対象は `files/all/` の下の JSON だけにする（配る物だけ。根の写しは同期の PR で揃うので、この PR の CI で落とさない）。

## 設計

### 1. manifest の並べ方（`files/all/.claude/shared-files.json`）

- 中身は変えない（`jq -S .` が直す前と同じ）
- `copy` は今のまま（配列を展開し、1 行に 1 つの文字列）
- `delete` の各 object を展開する（`{` の後で改行し、鍵ごとに 1 行、字下げは空白 2 つずつ）。`repos` の配列は 1 行（`"repos": ["tascon-backend", "tascon-frontend"]`）
- 終わりに改行 1 つ、改行は LF

例（`delete` の最初の 2 件）:

```json
  "delete": [
    {
      "path": ".claude/skills/execution-plan",
      "repos": ["tascon-frontend"]
    },
    {
      "path": ".claude/rules/architecture-md-maintenance.md",
      "replaced_by": ".claude/rules/shared/architecture-md-maintenance.md"
    },
```

### 2. CI の `biome` のジョブ（`.github/workflows/ci.yml`）

- `shellcheck` のジョブと同じ形にする: `runs-on: ubuntu-latest`、`timeout-minutes: 5`、checkout は同じ固定の ID と `persist-credentials: false`
- env に `BIOME_VERSION: 2.4.6` と `BIOME_SHA256: 6bc192f1f0b3495443472d95bd4dbfc9372c17f7ac51256d635192ca525da59d` を置く（F12）
- `https://github.com/biomejs/biome/releases/download/%40biomejs/biome%40${BIOME_VERSION}/biome-linux-x64` を `$RUNNER_TEMP` に取り、`sha256sum --check --strict` で確かめ、実行の権限を付ける
- `git ls-files -z -- ':(glob)files/all/**/*.json'` を一時のファイルに書いてから（`git ls-files` の失敗で step が落ちるように。既存のジョブと同じ注記）、`xargs -0 --no-run-if-empty` で `biome format --indent-style=space --indent-width=2` に渡す。行幅は既定の 80（配る先と同じ。F4）
- 版は tascon-frontend の lockfile の版（2.4.6）に合わせる。配る先が版を上げて判定が変わったら、このジョブの版も上げる（R3）
- `checks` の `needs` に `biome` を足す

### 3. ブランチ・コミット・PR

- main から切った 1 本のブランチ・1 本の PR（City の規則 1）。ブランチ名・タイトル・コミットの分け方・type は計画と `git-spice-workflow` skill が決める。この設計の見込み: 確かめを足すコミット（`ci`）を先に、manifest を書き直すコミット（`fix`）を後に置き、PR のタイトルは配る先の CI の失敗を直すので `fix`
- PR に入れる物は、上の 2 つのファイルと、この flow の文書（workflow root が記録した requirements・design・plan の道）だけ

### 4. 確かめ（落ちる確かめを先に）

1. 直す前: `ci.yml` のジョブと同じ引数で、手元で `npm exec @biomejs/biome@2.4.6 -- format --indent-style=space --indent-width=2 files/all/.claude/shared-files.json` を走らせ、exit 1 と `delete` の行の差が出ることを見る（確かめが落ちることを示す）
2. 書き直した後: 同じ命令が exit 0
3. `jq -S . <直す前>` と `jq -S . <直した後>` が同じ（中身を変えていない）
4. `bash sync/tests/run.sh` が全件通る
5. tascon-frontend の設定の写し（F4 の `.editorconfig` と `biome.json` の整形の設定）を置いた一時のディレクトリで、直した後の manifest に `biome ci --error-on-warnings` が exit 0（配る先と同じ判定）
6. PR の CI で `biome` のジョブと `checks` が通る。直す前の manifest に当てると `biome` のジョブが落ちることは 1 の手元の確かめで示す

ジョブが落ちたときの出力は biome の差（`File content differs from formatting output` と行ごとの差）なので、manifest を直す人は出力か、手元の同じ命令に `--write` を付けて直せる。ルールに手順を書き足さない理由はこれ。

### 5. merge の後

- main に入ると `sync.yml` が動き、tascon-frontend の `sync/dev-workflow-shared` を作り直して #981 を更新する（F2）。その後の #981 の `biome` が通ることを見る。merge は人がするので、この確かめは 計画の `Verification` の中に「マージ後に判定」と明記した項目として置く
- このリポジトリ自身への同期の PR で、根の `.claude/shared-files.json` も同じ並べ方になる

## 受け入れの基準

- AC1: `files/all/.claude/shared-files.json` の中身が直す前と同じ（`jq -S .` で比べる）で、`delete` の各 object が設計 1 の形
- AC2: 直した後の manifest に、biome 2.4.6 の `biome format --indent-style=space --indent-width=2` が exit 0。直す前の manifest には exit 1
- AC3: tascon-frontend と同じ整形の設定（`.editorconfig` と `formatter.useEditorconfig: true`）で、直した後の manifest に `biome ci --error-on-warnings` が exit 0
- AC4: `ci.yml` に `biome` のジョブがあり、版と sha256 を固定して biome を取り、`files/all/` の下の JSON に当て、`checks` の `needs` に入っている。PR の CI で `biome` と `checks` が通る
- AC5: `bash sync/tests/run.sh` が全件通る
- AC6: PR は main から切った 1 本で、変えるファイルは manifest・`ci.yml`・この flow の文書だけ。配る先の設定と根の `.claude/shared-files.json` は変えていない
- AC7（merge の後）: 同期の後の tascon-frontend #981 で `biome` が通る

## 仮定

- tascon-frontend の biome の整形の判定は、設定ファイル無しで `--indent-style=space --indent-width=2` を渡したときと同じ（F7 で今の manifest と推す形について確かめた。ほかの JSON を配るようになったら、ジョブの失敗か配る先の失敗で分かる）
- biome の単体の版（`biome-linux-x64`）は npm の `@biomejs/biome@2.4.6` と同じ整形をする（同じ release）
- #981 は merge の前に閉じられない。閉じられても、次の同期が新しい PR を開くので、AC7 はその PR で見る

## 残る問い・危険

- R1: 開いているスタック #39〜#47 は、1 行の形の `delete` を 2 件足している（F10）。この PR が先に main に入ると、スタックを main に載せ直すときに manifest がぶつかり、足した 2 件も設計 1 の形に直す必要がある。直さないと `biome` のジョブが落ちる。これはこの PR の外の仕事なので、mayor に提案する（City の規則 2）
- R2: `sync/sync.sh` は配る先の `.claude/settings.json` を `jq --indent 2` で書き直す。jq は短い文字列の配列も展開するので、配る先の settings.json に 80 桁に入る文字列の配列（例: `permissions.allow` に 1 つだけ）があると、tascon-frontend の biome で落ちる（F6 の 2 行目と同じ理由）。今の #981 では通っている（F3）ので、この PR では直さず、技術的負債として記録するよう mayor に提案する（City の規則 2）
- R3: tascon-frontend が biome を上げて JSON の整形が変わると、このリポジトリの `biome` のジョブ（2.4.6）と判定がずれうる。その時はジョブの版を上げる（設計 2）
- 人に聞く問いは無い

## autonomous の承認の根拠

- 直す場所（dev-workflow-shared の正本）と直さない場所（配る先の設定）は依頼が決めている。土台（main）と確かめること（スタック）は mayor の補足が決めている
- 通る並べ方は、配る先と同じ biome の版と設定で確かめた事実（F6・F7）で決まる。2 つの通る形のどちらを選んでも配る先の結果は同じで、選んだ理由（項目を足す人が桁を数えなくてよい）はこのリポジトリの中で閉じる
- 確かめのジョブの形は、既存の `shellcheck` のジョブと `.claude/rules/shared-files-source.md` の決まり（F11）で決まる
- 人の判断を要する問いは残っていない。R1・R2 はこの PR の外の仕事で、City の規則 2 に従って mayor に渡す
