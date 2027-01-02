# 別のworktreeで作業するflowのworkerは、共有のSkillの比較テストを実行できない

- **Status:** Open
- **Priority:** Medium
- **Category:** Infrastructure
- **Area:** `.claude/rules/shared-files-source.md`、`claude-md-maintenance`ルールの比較テスト、`files/all/.claude/skills/`
- **Detected:** 2027-01-02
- **Description:** `claude-md-maintenance`ルールの比較テストのうち、Skillの分は、セッションを起動したcheckoutと別のworktreeで作業していると実行できない。Skillツールは、セッションを起動した時のprojectのディレクトリの`.claude/skills/`だけを読む。`EnterWorktree`で作業のworktreeに移っても、入れ子のworktreeのファイルを読んでも、`SKILL.md`をtouchして40秒待っても、起動したcheckoutの版を返し、新しいSkillは`Unknown skill`のままになる（仕事`dws-rf5fn`の設計のworkerと、flow`dws-blcjx`のworkerが2027-01-02に確かめてmayorに送った報告。claude 2.1.358）。ruleの比較テストは実行できる（`rule-tester`の作業ディレクトリを作業のworktreeにすると、そのworktreeの`.claude/rules/`の版が差し込まれる）。子のclaude（`claude -p`など）を作業のworktreeで起動する方法は、認証が無い環境では使えない。記録の前に、リポジトリの根のcheckoutで`docs/design/specs/skill-comparison-test-in-worktree/design-candidate.md`（コミットされていない設計の案）を探したが、無かった。そのため、退けた案はこの記録に含められない
- **Impact:** `.claude/rules/shared-files-source.md`は、比較テストを行えないときはその変更をPRに入れないと定めている。そのため、別のworktreeで作業するセッションは、`files/all/.claude/skills/`の変更をPRに入れられない。実例: PR #62（共有ファイルの技術用語の直し）は、`doc-gardening`・`git-spice-workflow`・`plan-completion`・`review-walkthrough`の`SKILL.md`の変更を外した（2027-01-02時点でopen）。放置すると、flowで作業するたびに共有のSkillの変更が外れ続ける
- **Proposed Resolution:** 直す場所はこのリポジトリの外で、作業のworktreeをprojectのディレクトリにして起動した認証済みのセッションを使える手段を用意する。手段ができたら、`claude-md-maintenance`ルールに環境に依らない手順を書き、1つのSkillで変更前と変更後を確かめる
- **Related:** `.claude/rules/shared-files-source.md`、PR #62
