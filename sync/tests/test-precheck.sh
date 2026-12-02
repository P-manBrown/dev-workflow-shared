#!/usr/bin/env bash
# Source validation: stop without writing anything to the target when it does not fit
source "$(dirname "$0")/helpers.sh"

# expect_stop <name> <source> <string contained in stderr>
expect_stop() {
  rm -rf "$WORK/dst"
  make_target "$WORK/dst"
  local before
  before=$(git -C "$WORK/dst" rev-parse HEAD)
  run_sync "$2" "$WORK/dst" target-a
  assert_eq "$1: sync fails" 1 "$sync_status"
  assert_contains "$1: reason is reported" "$sync_err" "$3"
  assert_eq "$1: target is untouched" "" "$(git -C "$WORK/dst" status --porcelain)"
  assert_eq "$1: target HEAD is unchanged" "$before" "$(git -C "$WORK/dst" rev-parse HEAD)"
}

make_source "$WORK/ok"
make_target "$WORK/dst"
run_sync "$WORK/ok" "$WORK/dst" target-a
assert_eq "matching paths pass" 0 "$sync_status"

make_source "$WORK/missing-file"
git -C "$WORK/missing-file" rm -q -r files/all/.claude/skills/demo
git -C "$WORK/missing-file" commit -q -m "remove demo"
expect_stop "copy path missing in files/all" "$WORK/missing-file" "missing in files/all: .claude/skills/demo"

make_source "$WORK/paths-short"
write_rule "$WORK/paths-short" ".claude/shared-files.json" ".claude/rules/shared/shared-files.md" ".claude/hooks/protect-shared-files.sh" ".github/COMMIT_CONVENTION/**"
commit_all "$WORK/paths-short"
expect_stop "paths missing" "$WORK/paths-short" "paths missing in shared-files.md: .claude/skills/demo/**"

make_source "$WORK/paths-extra"
write_rule "$WORK/paths-extra" "${FIXTURE_PATHS[@]}" ".claude/rules/shared/extra.md"
commit_all "$WORK/paths-extra"
expect_stop "paths extra" "$WORK/paths-extra" "paths extra in shared-files.md: .claude/rules/shared/extra.md"

make_source "$WORK/paths-dir"
write_rule "$WORK/paths-dir" ".claude/shared-files.json" ".claude/rules/shared/shared-files.md" ".claude/hooks/protect-shared-files.sh" ".claude/skills/demo" ".github/COMMIT_CONVENTION/**"
commit_all "$WORK/paths-dir"
expect_stop "directory without /**" "$WORK/paths-dir" "paths missing in shared-files.md: .claude/skills/demo/**"

make_source "$WORK/paths-order"
write_rule "$WORK/paths-order" ".claude/rules/shared/shared-files.md" ".claude/shared-files.json" ".claude/hooks/protect-shared-files.sh" ".claude/skills/demo/**" ".github/COMMIT_CONVENTION/**"
commit_all "$WORK/paths-order"
expect_stop "paths in another order" "$WORK/paths-order" "not in copy order or are repeated"

make_source "$WORK/paths-repeat"
write_rule "$WORK/paths-repeat" "${FIXTURE_PATHS[@]}" ".github/COMMIT_CONVENTION/**"
commit_all "$WORK/paths-repeat"
expect_stop "repeated paths" "$WORK/paths-repeat" "not in copy order or are repeated"

make_source "$WORK/replacement-missing"
git -C "$WORK/replacement-missing" rm -q files/all/.claude/skills/demo/SKILL.md
git -C "$WORK/replacement-missing" commit -q -m "remove the replacement"
expect_stop "replaced_by missing in a copied directory" "$WORK/replacement-missing" "replaced_by missing in files/all: .claude/skills/demo/SKILL.md"

make_source "$WORK/gitlink-top"
git -C "$WORK/gitlink-top" rm -q -r files/all/.github/COMMIT_CONVENTION
git -C "$WORK/gitlink-top" update-index --add --cacheinfo "160000,1111111111111111111111111111111111111111,files/all/.github/COMMIT_CONVENTION"
git -C "$WORK/gitlink-top" commit -q -m "gitlink"
expect_stop "gitlink as a copy entry" "$WORK/gitlink-top" "unsupported entry in files/all: .github/COMMIT_CONVENTION"

make_source "$WORK/gitlink-nested"
git -C "$WORK/gitlink-nested" update-index --add --cacheinfo "160000,1111111111111111111111111111111111111111,files/all/.claude/skills/demo/vendor"
git -C "$WORK/gitlink-nested" commit -q -m "nested gitlink"
expect_stop "gitlink inside a copied directory" "$WORK/gitlink-nested" "unsupported entry in files/all: .claude/skills/demo/vendor"

make_source "$WORK/symlink-top"
git -C "$WORK/symlink-top" rm -q files/all/.claude/hooks/protect-shared-files.sh
git -C "$WORK/symlink-top" update-index --add --cacheinfo "120000,$(printf 'target-text' | git -C "$WORK/symlink-top" hash-object -w --stdin),files/all/.claude/hooks/protect-shared-files.sh"
git -C "$WORK/symlink-top" commit -q -m "symlink"
expect_stop "symlink as a copy entry" "$WORK/symlink-top" "unsupported entry in files/all: .claude/hooks/protect-shared-files.sh"

make_source "$WORK/symlink-nested"
git -C "$WORK/symlink-nested" update-index --add --cacheinfo "120000,$(printf 'target-text' | git -C "$WORK/symlink-nested" hash-object -w --stdin),files/all/.claude/skills/demo/link"
git -C "$WORK/symlink-nested" commit -q -m "nested symlink"
expect_stop "symlink inside a copied directory" "$WORK/symlink-nested" "unsupported entry in files/all: .claude/skills/demo/link"

rm -rf "$WORK/dst"
make_target "$WORK/dst"
printf '{ not json' >"$WORK/dst/.claude/settings.json"
commit_all "$WORK/dst" "broken settings"
run_sync "$WORK/ok" "$WORK/dst" target-a
assert_eq "invalid settings.json: sync fails" 1 "$sync_status"
assert_contains "invalid settings.json: reason is reported" "$sync_err" "not valid JSON: .claude/settings.json"
assert_eq "invalid settings.json: target is untouched" "" "$(git -C "$WORK/dst" status --porcelain)"

finish
