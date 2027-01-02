# sync.shが書く配る先のsettings.jsonが、配る先の整形の検査で落ちうる

- **Status:** Open
- **Priority:** Low
- **Category:** Bug
- **Area:** `sync/sync.sh`（配る先の`.claude/settings.json`を書く`jq --indent 2`の箇所）
- **Detected:** 2027-01-02
- **Description:** `sync/sync.sh`は配る先の`.claude/settings.json`を`jq --indent 2`で書き直す。jqは短い文字列の配列も1要素ずつ展開して書く（例: `"allow": ["Bash(ls)"]`が3行に展開される）。配る先の`settings.json`に、80桁に収まる文字列の配列（例: `permissions.allow`に1つだけ）があると、tascon-frontendのbiome（format）が「展開した短い配列は1行にまとめよ」と指摘して落ちる。biome 2.4.6で確かめられている。今のtascon-frontendへの同期のPR（#981）の`settings.json`は検査を通っているので、今は起きていない。`sync/sync.sh`の書き方（`jq --indent 2`で書き直す）と、jqが短い配列を展開することは、mainで確かめた。biomeで落ちることは、設計のワーカーの報告による（このworkerではbiomeを動かしていない）。出どころは`docs/design/specs/shared-files-json-formatting/design-candidate.md`のR2（flow dws-plf00のブランチにあり、mainにはまだ無い）
- **Impact:** 配る先の`settings.json`に80桁に収まる文字列の配列が入ると、同期のPRが配る先の整形の検査で落ちる。配る先の側で手で直すか、同期を出し直す必要があり、同期のたびに繰り返しうる
- **Proposed Resolution:** `sync/sync.sh`が書く`settings.json`を、配る先の整形の規則（biomeのformat）と一致させる。方式は`docs/design/specs/shared-files-json-formatting/`の設計で決める
- **Related:** `docs/design/specs/shared-files-json-formatting/design-candidate.md`のR2（flow dws-plf00のブランチ）、tascon-frontendの同期のPR #981
