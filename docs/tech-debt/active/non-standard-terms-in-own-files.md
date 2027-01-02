# このリポジトリ自身のファイル（共有ファイル以外）に一般的でない技術用語の書き方が残っている

- **Status:** Open
- **Priority:** Low
- **Category:** Documentation
- **Area:** `AGENTS.md`、`.claude/rules/shared-files-source.md`、`docs/decisions/shared-checks-distribution.md`、`docs/decisions/sync-this-repository-itself.md`、`docs/tech-debt/active/target-names-allowed-in-old-plan-directories.md`
- **Detected:** 2027-01-02
- **Description:** 仕事dws-2oq3h（共有ファイル`files/all/`の技術用語を一般的な書き方に直す）は、直す範囲を`files/all/`だけにした。このリポジトリ自身が持つファイル（共有ファイルでないもの）には、一般的な技術用語でない言い換えが残っている。2027-01-02時点のmainをgrepで確かめた該当は次のとおり（`.claude/rules/shared/`など`files/all/`から同期された写しは、`files/all/`側の仕事で直るので含めない）。
  - `AGENTS.md`：3行目の「開発の流れ」「台本」
  - `.claude/rules/shared-files-source.md`：「道」（9・13・18・26行目）、「写す」（9行目）、「台本」（22・26行目）、「試し」（26行目）
  - `docs/decisions/shared-checks-distribution.md`：「台本」（1・13・18・31・34・48・59行目など）、「道」（21行目）、「写す」（37行目）、「試し」（21・34行目）
  - `docs/decisions/sync-this-repository-itself.md`：「写し」（12・44・46・59行目など）
  - `docs/tech-debt/active/target-names-allowed-in-old-plan-directories.md`：「試し」（8・10行目）
- **Impact:** 共有ファイルは一般的な書き方に直るのに、このリポジトリ自身のファイルには独自の言い換えが残る。同じ概念に2通りの語が混ざり、読む人やエージェントが別の概念と取り違えたり、検索で拾えなかったりする。放置すると、新しく書く文書が手近な独自の語に引きずられて、言い換えが増える
- **Proposed Resolution:** 上の一覧のファイルの、一般的でない言い換えを一般的な技術用語（例：台本→スクリプト、道→パス、写す→コピーする、試し→テスト）に直す。`docs/decisions/`は過去の判断の記録なので、語だけを直し、判断の内容は変えない。直した後、`grep -nE "開発の流れ|台本|写す|写し|試し|道" <該当ファイル>`で残りを確かめる
- **Related:** 仕事dws-2oq3h、`docs/tech-debt/active/manifest-delete-repos-after-first-sync.md`
