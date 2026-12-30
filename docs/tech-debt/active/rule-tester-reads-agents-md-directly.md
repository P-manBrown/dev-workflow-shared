# rule-testerがAGENTS.mdを自分で読むため、CLAUDE.mdのimportなど読み込みの経路の変更を比較で確かめられない

- **Status:** Open
- **Priority:** Low
- **Category:** Test
- **Area:** `.claude/agents/rule-tester.md`、`.claude/CLAUDE.md`
- **Detected:** 2026-12-30
- **Description:** `rule-tester`は`omitClaudeMd: true`でCLAUDE.mdを自動では読み込まず、指示の1つ目で`.claude/CLAUDE.md`と、そこで読み込みを指定している`AGENTS.md`を自分でReadする。このため`AGENTS.md`は、CLAUDE.mdの`@AGENTS.md`というimportの経路を通らず、Readされた文書として渡る
- **Impact:** CLAUDE.mdのimportの書き方や場所を変えても、`rule-tester`の答えは変わらない。変更前後の比較テストで、読み込みの経路を変える変更（importの有無・パスなど）の効果を確かめられず、経路が壊れていても気づけない
- **Proposed Resolution:** `rule-tester`がimportの経路を通してAGENTS.mdを受け取れるようにするか、経路の変更を別の方法（実際のセッションでの確認など）で確かめる手順を`claude-md-maintenance`ルールに加える。どちらにするかは、`omitClaudeMd`の挙動と合わせて決める
- **Related:** —
