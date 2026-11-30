#!/usr/bin/env bash
# Sync the shared files into one repository.
# Usage: sync.sh <source repo> <target repo> <target repo name>
# The source is read from the HEAD tree. The target's working tree and index are rewritten; no commit is made.
# Stdout: copied:/deleted:/hook: lines, then result: changed or result: no-changes at the end
set -euo pipefail

manifest_path=files/all/.claude/shared-files.json
rule_path=files/all/.claude/rules/shared/shared-files.md
hooks_path=sync/settings-hooks.json

die() {
  printf 'sync: %s\n' "$1" >&2
  exit 1
}

[ "$#" -eq 3 ] || die "usage: sync.sh <source-repo> <target-repo> <repo-name>"
src=$1
dst=$2
repo=$3

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

src_show() {
  git -C "$src" cat-file blob "HEAD:$1" 2>/dev/null
}

src_entry() {
  git -C "$src" ls-tree HEAD -- "files/all/$1"
}

manifest=$(src_show "$manifest_path") || die "manifest not found: $manifest_path"
jq -e '(.copy | type == "array") and ((.delete // []) | type == "array")' <<<"$manifest" >/dev/null 2>&1 \
  || die "manifest is not valid: $manifest_path"
common_hooks=$(src_show "$hooks_path") || die "not found: $hooks_path"
jq -e 'type == "object"' <<<"$common_hooks" >/dev/null 2>&1 || die "not valid JSON object: $hooks_path"

mapfile -t copy < <(jq -r '.copy[]' <<<"$manifest")

is_covered() {
  local path=$1 entry
  for entry in "${copy[@]}"; do
    if [ "$path" = "$entry" ] || [[ $path == "$entry"/* ]]; then
      return 0
    fi
  done
  return 1
}

# 1. Validate the source (writes nothing to the target)
errors=()
expected_paths=()
for path in "${copy[@]}"; do
  entry=$(src_entry "$path")
  if [ -z "$entry" ]; then
    errors+=("missing in files/all: $path")
    continue
  fi
  read -r mode type _ _ <<<"$entry"
  case $type in
    blob)
      # A symlink is also a blob for git, but only regular files can be copied
      if [ "$mode" = 100644 ] || [ "$mode" = 100755 ]; then
        expected_paths+=("$path")
      else
        errors+=("unsupported entry in files/all: $path")
      fi
      ;;
    tree)
      expected_paths+=("$path/**")
      # Only regular files can be copied: a gitlink or symlink (or anything else) inside the directory would be dropped or copied wrongly
      while IFS=$'\t' read -r meta child; do
        read -r child_mode child_type _ <<<"$meta"
        { [ "$child_type" = blob ] && { [ "$child_mode" = 100644 ] || [ "$child_mode" = 100755 ]; }; } || errors+=("unsupported entry in files/all: ${child#files/all/}")
      done < <(git -C "$src" ls-tree -r HEAD -- "files/all/$path")
      ;;
    *) errors+=("unsupported entry in files/all: $path") ;;
  esac
done

# A deletion held back by replaced_by must have its replacement among the files that will be copied
while IFS= read -r replaced_by; do
  is_covered "$replaced_by" || continue
  [ -n "$(src_entry "$replaced_by")" ] || errors+=("replaced_by missing in files/all: $replaced_by")
done < <(jq -r '.delete // [] | .[] | .replaced_by // empty' <<<"$manifest")

rule=$(src_show "$rule_path") || die "rule not found: $rule_path"
mapfile -t actual_paths < <(sed -n '2,/^---$/p' <<<"$rule" | sed -n 's/^  - "\(.*\)"$/\1/p')
printf '%s\n' "${expected_paths[@]}" | sed '/^$/d' | sort -u >"$tmp_dir/expected"
printf '%s\n' "${actual_paths[@]}" | sed '/^$/d' | sort -u >"$tmp_dir/actual"
paths_errors=${#errors[@]}
while IFS= read -r path; do
  errors+=("paths missing in shared-files.md: $path")
done < <(comm -23 "$tmp_dir/expected" "$tmp_dir/actual")
while IFS= read -r path; do
  errors+=("paths extra in shared-files.md: $path")
done < <(comm -13 "$tmp_dir/expected" "$tmp_dir/actual")
# The sorted lists above ignore order and repeats; the rule must list the paths once each, in copy order
if [ "${#errors[@]}" -eq "$paths_errors" ] \
  && [ "$(printf '%s\n' "${expected_paths[@]}")" != "$(printf '%s\n' "${actual_paths[@]}")" ]; then
  errors+=("paths in shared-files.md are not in copy order or are repeated")
fi

settings_file="$dst/.claude/settings.json"
if [ -f "$settings_file" ] && ! jq empty "$settings_file" >/dev/null 2>&1; then
  errors+=("not valid JSON: .claude/settings.json")
fi

if [ "${#errors[@]}" -gt 0 ]; then
  printf 'sync: %s\n' "${errors[@]}" >&2
  exit 1
fi

# 2. delete
deletes=()
while IFS=$'\t' read -r path replaced_by; do
  is_covered "$path" && continue
  if [ -n "$replaced_by" ] && ! is_covered "$replaced_by"; then
    continue
  fi
  deletes+=("$path")
done < <(jq -r --arg repo "$repo" '
  .delete // [] | .[]
  | select(.repos == null or (.repos | index($repo)) != null)
  | [.path, (.replaced_by // "")] | @tsv' <<<"$manifest")

for path in "${deletes[@]}"; do
  if [ -n "$(git -C "$dst" ls-files -- "$path")" ]; then
    git -C "$dst" rm -r -q -- "$path"
    printf 'deleted: %s\n' "$path"
  fi
done

# 3. copy
write_blob() {
  local mode=$1 sha=$2 path=$3
  mkdir -p "$dst/$(dirname "$path")"
  git -C "$src" cat-file blob "$sha" >"$dst/$path"
  git -C "$dst" add -- "$path"
  if [ "$mode" = 100755 ]; then
    git -C "$dst" update-index --chmod=+x -- "$path"
    chmod 755 "$dst/$path"
  else
    git -C "$dst" update-index --chmod=-x -- "$path"
    chmod 644 "$dst/$path"
  fi
}

# If the target has the path as a submodule, remove its section from .gitmodules. Remove .gitmodules too if no sections remain
drop_gitmodule() {
  local path=$1 key value name
  [ -f "$dst/.gitmodules" ] || return 0
  while read -r key value; do
    if [ "$value" = "$path" ] || [[ $value == "$path"/* ]]; then
      name=${key%.path}
      git config -f "$dst/.gitmodules" --remove-section "$name"
    fi
  done < <(git config -f "$dst/.gitmodules" --get-regexp '^submodule\..*\.path$')
  if [ -z "$(git config -f "$dst/.gitmodules" --name-only --list)" ]; then
    git -C "$dst" rm -q -f -- .gitmodules
  else
    git -C "$dst" add -- .gitmodules
  fi
}

for path in "${copy[@]}"; do
  read -r mode type sha _ <<<"$(src_entry "$path")"
  git -C "$dst" rm -r -q --cached --ignore-unmatch -- "$path" >/dev/null
  rm -rf "${dst:?}/$path"
  drop_gitmodule "$path"
  case $type in
    blob)
      write_blob "$mode" "$sha" "$path"
      ;;
    tree)
      while IFS=$'\t' read -r meta child; do
        read -r child_mode child_type child_sha <<<"$meta"
        [ "$child_type" = blob ] || die "unsupported entry in $path: $child"
        write_blob "$child_mode" "$child_sha" "${child#files/all/}"
      done < <(git -C "$src" ls-tree -r HEAD -- "files/all/$path")
      ;;
  esac
  printf 'copied: %s\n' "$path"
done

# 4. hooks in settings.json
remove=()
for path in "${copy[@]}"; do
  if [[ $path =~ ^\.claude/hooks/[^/]+\.sh$ ]]; then
    remove+=("$path")
  fi
done
remove+=("${deletes[@]}")
remove_json=$(jq -n '$ARGS.positional' --args "${remove[@]}")

current='{}'
if [ -f "$settings_file" ]; then
  current=$(cat "$settings_file")
fi
mkdir -p "$dst/.claude"
# A registration is removed only when its command names a removed path as a whole path (a directory or a file),
# so ".claude/hooks/a.sh.backup" is kept when ".claude/hooks/a.sh" is removed
jq --indent 2 --argjson remove "$remove_json" --argjson common "$common_hooks" '
  def esc: gsub("(?<m>[.^$*+?()\\[\\]{}|\\\\])"; "\\\(.m)");
  def names($c; $r): $c | test("(^|[/\"\u0027\\s])" + ($r | esc) + "($|[/\"\u0027\\s])");
  .hooks = (
    (.hooks // {})
    | with_entries(.value |= (
        map(.hooks |= map(select(
          (.command // "") as $c | ($remove | any(. as $r | names($c; $r))) | not
        )))
        | map(select(.hooks | length > 0))
      ))
    | with_entries(select(.value | length > 0))
    | reduce ($common | to_entries[]) as $e (.; .[$e.key] = ((.[$e.key] // []) + $e.value))
  )' <<<"$current" >"$settings_file"
git -C "$dst" add -- .claude/settings.json
jq -r 'to_entries[] | .key as $event | .value[] | (.matcher // "*") as $matcher
  | .hooks[] | "hook: \($event) \($matcher) \(.command)"' <<<"$common_hooks"

# 5. Decide whether there is a diff
if git -C "$dst" diff --cached --quiet; then
  echo "result: no-changes"
else
  echo "result: changed"
fi
