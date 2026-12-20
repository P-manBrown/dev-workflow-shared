# 計画・仕様の古い置き場に配る先の名前を許す除外を、置き場が空になったら消す

- **Status:** Open
- **Priority:** Low
- **Category:** Infrastructure
- **Area:** `sync/check-target-names.sh`、`sync/tests/test-target-names.sh`
- **Detected:** 2026-12-02
- **Description:** このリポジトリの計画・仕様の置き場は`docs/design/`になった。`sync/check-target-names.sh`は、古い置き場の`.claude/specs`・`.claude/plans`にも配る先の名前を許したままで、`sync/tests/test-target-names.sh`の試しはその2つに名前を書いたfixtureで許すことを確かめている。進行中の作業の計画が、古い置き場に文書を作るため残した
- **Impact:** 古い置き場に計画・仕様が無くなった後も除外が残ると、そこへ置いたファイルに配る先の名前があっても確かめが落ちない。名前を1か所に置く決まりの例外が、使われないまま残る
- **Proposed Resolution:** mainの`.claude/plans`・`.claude/specs`に計画・仕様が無くなったら、`sync/check-target-names.sh`の`.claude/specs`・`.claude/plans`の除外と、`sync/tests/test-target-names.sh`のその2つのfixture（と、それを許すことを確かめる試しの名前）を消す。`bash sync/tests/run.sh`が通ることを確かめる
- **Related:** `docs/tech-debt/active/manifest-delete-repos-after-first-sync.md`、`.claude/rules/shared-files-source.md`
