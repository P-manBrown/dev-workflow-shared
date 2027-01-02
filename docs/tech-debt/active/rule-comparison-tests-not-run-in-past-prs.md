# 過去のPRで、ruleの比較テストが実行されないままになっている

- **Status:** Open
- **Priority:** Medium
- **Category:** Test
- **Area:** open PR #41・#42・#43・#44・#45・#48・#51の、`files/all/.claude/rules/shared/`のruleの変更
- **Detected:** 2027-01-02
- **Description:** これまでのflowは、claude-md-maintenanceルールのrule・skillの比較テストを、Bashの環境の`CLAUDE_PROJECT_DIR`が空であることを理由に「行えない」とPRの本文に記録してきた。2027-01-02にflow dws-blcjxのワーカーが`rule-tester`を起動して確かめたところ、ruleの比較テストはflowの中で行える。`CLAUDE_PROJECT_DIR`はhookのcommandには入り、`rule-tester`のReadはguardに止められない。作業のworktreeへ`cd`してから起動すると、そのworktreeの`.claude/rules/`の版が差し込まれる。そのため、過去のPRのruleの変更は、比較テストをやり直せるのに実行されないままになっている。Skillの変更の比較テストはflowの中では行えない（Skillツールはセッションを起動したcheckoutのSkillだけを読む）が、これは別の仕事で扱うので、この記録には含めない。
  - 2027-01-02に、open PRの本文（Testing・Notes）を`gh pr view`で読み、比較テストを「Not run: the session did not start in a dedicated project directory that has the rule-tester agent (CLAUDE_PROJECT_DIR was empty)」と記録しているPRを確かめた。そのうち、ruleのファイルを変えるもの:
    - #44 `feat: share the code comments rule`：`files/all/.claude/rules/shared/code-comments.md`を追加
    - #45 `feat: share the lefthook and CI placement rule`：`lefthook-ci-placement.md`を追加
    - #48 `docs: add the rules for dependencies between skills`：`claude-md-maintenance.md`を変更
    - #51 `docs: let git-spice-workflow own the Related Documents format`：`plans-maintenance.md`を変更（skillの変更も含む）
    - #41・#42・#43：skillの追加が主で、`shared-files.md`（ruleの`paths`の一覧）も変える
  - 同じ記録があるが、変更がskillだけのPR（この記録の範囲外。skillの比較テストは別の仕事）：#49・#50・#52
  - 本文に上の記録が無いPR（#20〜#25は比較テストを行い差が出たと記録している。#35・#39・#46・#47・#53・#56〜#59などは本文に比較テストの記述が無い）は、この記録の対象にしていない。
  - 確かめられなかったもの：計画`finish-old-city-stack-1`の10項目は、open PRのブランチ・mainの`docs/design/plans/`に見つからず、確かめられなかった。PR #52の本文の記録は確かめたが、#52の変更はskillだけなので、ruleの比較テストの対象ではない。`claude-md-agents-import-path`計画にある`CLAUDE.md`の比較テストの見送りも、ruleではないので含めていない。
- **Impact:** ruleを変えるPRが、変更前後の振る舞いの差を確かめないままレビューに出ている。意図した行動が変更後に出るか、変更で別の行動が壊れていないかが、人のレビューまで確かめられない。「行えない」という記録が残り、次のflowも同じ理由で比較テストを飛ばす
- **Proposed Resolution:** 上の一覧のうち、ruleを変えるPR（#44・#45・#48・#51と、`shared-files.md`を変える#41〜#43）について、PRのworktreeへ`cd`してから`rule-tester`で、claude-md-maintenanceルールの手順どおりに比較テストをやり直し、結果をPRのTestingに書く。差が出なければ、その変更を入れるかを判断する。以後のflowは、ruleの比較テストを「`CLAUDE_PROJECT_DIR`が空」を理由に飛ばさない。skillの変更の比較テストは別の仕事で扱う
- **Related:** 仕事dws-blcjxのflow、open PR #41・#42・#43・#44・#45・#48・#49・#50・#51・#52、`.claude/rules/shared/claude-md-maintenance.md`
