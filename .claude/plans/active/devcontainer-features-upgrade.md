# devcontainer-features-upgrade

## 目的

`.devcontainer-lock.json` を `devcontainer upgrade` で作り直し、全ての features を最新の版に上げる。claude-mem を 1.1.0 にして、Gas City の Rig のコンテナで起動の台本が su で落ちるのを直す。

## 実装

- [x] `npx @devcontainers/cli@0.93.0 upgrade --workspace-folder .` を main から切ったブランチで実行する
- [x] `.devcontainer-lock.json` だけをコミットする（`.devcontainer.json` は変えない）

## Decision Log

- 2026-12-20: 新しい major は無いので、`.devcontainer.json` の固定した major は変えない
- 2026-12-20: 実際のコンテナのビルドの確認は人が行う
