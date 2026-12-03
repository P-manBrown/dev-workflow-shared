# このリポジトリ自身を共通ファイルの同期の配る先にする

- **Status:** Accepted
- **Verification Status:** Unverified
- **Date:** 2026-12-02
- **Related Files:** `.github/workflows/sync.yml`, `sync/check-target-names.sh`, `sync/tests/test-target-names.sh`, `sync/targets.txt`, `.claude/rules/shared-files-source.md`, `.claude/shared-files.json`, `.claude/settings.json`

## Context

- このリポジトリは共通ファイルの正本（`files/all/`）を持ち、同期のワークフロー（`.github/workflows/sync.yml`）が`sync/targets.txt`に書いた配る先へ同期のPRで写す。このリポジトリ自身は配る先ではなかったので、このリポジトリの中の共通のルール・hook・PRテンプレートは、正本と別に古くなっていた
- このリポジトリの名前は、AGENTS.md・`sync.yml`・共通ファイルの文など多くの所に書かれている。`sync/check-target-names.sh`は、`sync/targets.txt`の名前が許す場所の外に無いことを確かめる
- `sync/sync.sh`をこのリポジトリ自身に走らせると、写し、置き換えで消えるルール、`.claude/settings.json`のhookの登録ができる。写しの`.claude/shared-files.json`には、manifestの`delete`の`repos`に配る先の名前がある
- ルール・Skill・CLAUDE.mdを変えるときの比較テストは`rule-tester`を使うが、このリポジトリには`rule-tester`が無かった
- `shared-checks-distribution.md`は、配る経路を「`files/all/`をmanifestの`copy`に従って配る先の同じ道へ写す」1つに決めている

## Decision

- 同期のワークフローの`targets`ジョブが、`sync/targets.txt`の空でない行に、ワークフローを動かしているリポジトリの名前（`GITHUB_REPOSITORY`の`/`の後ろ）を足してmatrixを組む（軸1の方式A）。このリポジトリ自身は`sync/targets.txt`に書かない
- 名前は`github.event.repository`から取らない。`schedule`の実行のpayloadに無いため
- `sync/check-target-names.sh`は、根の`.claude/shared-files.json`（このリポジトリへのmanifestの写し）を、名前を許す場所に足す
- 最初の同期は、自身を配る先にするPRの中で`sync/sync.sh`をこのリポジトリ自身に走らせ、その出力を手を加えずにコミットする（軸2の方式A2）。土台が動いたら、そのコミットを新しい出力で作り直す
- 同期のGitHub Appを、このリポジトリにも入れる

## Considered Options

### 軸1: このリポジトリ自身を同期の対象にする形

#### A. 同期のワークフローが、自身のリポジトリを常に配る先に足す

- 長所:
  - 今の同期の経路と同じ。同期のPR・差が無いときの扱い・失敗の扱いが、ほかの配る先と同じになる
  - `sync/targets.txt`に名前を書かないので、名前の確かめと衝突しない
  - `files/all/`を変えるPRがどの順でマージされても、次の同期がこのリポジトリの写しを揃える
- 短所:
  - 同期のGitHub Appをこのリポジトリに入れる人の操作が要る
  - 「配る先の一覧は`sync/targets.txt`だけ」の決まりを変える
  - `files/all/`を変えるPRのマージの後、このリポジトリにもう1本の同期のPRが来る

#### B. `sync/targets.txt`にこのリポジトリを書き、名前の確かめが自身の名前を除く

- 長所: ワークフローを変えない。配る先の一覧が1か所のまま
- 短所: 自身の名前は多くの所にあり、名前の確かめに「自身の名前だけ別」の扱いを足す。自身の名前の知り方（決め打ちか、remoteから読むか）の決めが増える。名前を一覧の外に書かない決まりの例外が、名前の確かめの中に隠れる

#### C. 正本を変えるPRの中で写しも揃え、CIで一致を確かめる

- 長所: GitHub Appが要らない。写しが遅れない。PRが1本で済む
- 短所: 同期のワークフローの対象にならず、「同期の対象にする」に当たらない。`files/all/`を変えるPRとスタックのすべてが写しも持ち、差分が倍になる。`shared-checks-distribution.md`が1つに決めた配る経路に、2つ目の受け取り方を作る

### 軸2: 最初の同期の入れ方

#### A2. 自身を配る先にするPRの中で、自身への同期の出力をコミットする

- 長所:
  - `rule-tester`がこのリポジトリに入り、同じスタックの中でルール・Skill・CLAUDE.mdの比較テストを手順どおりに行える
  - マージの時点でPRテンプレートが今の置き場を指し、GitHub Appを入れる時期に左右されない
  - 自身を同期したときに消える・置き換わる・登録される物を、レビューで見られる
- 短所:
  - 差分が大きい
  - 土台が動くと写しが古くなるので、restackのたびに作り直す

#### A1. このスタックでは写さず、マージの後の同期のワークフローに任せる

- 長所: 差分が小さい。restackで作り直す物が無い
- 短所: `rule-tester`が無いまま同じスタックでルール・Skill・CLAUDE.mdを変えることになり、比較テストを手順どおりに行えない。GitHub Appが入るまでPRテンプレートが古い置き場を指したまま

## Consequences

- `files/all/`を変えるPRのマージの後、このリポジトリにも同期のPRが来る。写しはこのリポジトリでも直さず、`files/all/`を直す
- 同期のGitHub Appがこのリポジトリに入っていないと、このリポジトリへの同期のジョブがtokenの作成で落ちる。ほかの配る先のジョブは`fail-fast: false`で続く
- このリポジトリで始めたClaude Codeのセッションに、`.claude/settings.json`に登録したhook（共通ファイルの保護、記録の確かめ、文書の確かめ）が効く
- 根の`.claude/shared-files.json`を名前を許す場所から外すのは、manifestの`delete`の`repos`を消す時（技術的負債`manifest-delete-repos-after-first-sync.md`）
