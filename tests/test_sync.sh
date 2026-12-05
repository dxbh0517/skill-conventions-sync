#!/usr/bin/env bash
# sync-templates.mjs: dry run, managed vs starter, write.
set -uo pipefail
# shellcheck source=tests/lib.sh
. "$(dirname "$0")/lib.sh"
SYNC="$ROOT/skills/conventions-sync/scripts/sync-templates.mjs"
mkdir -p "$TMP/tpl" "$TMP/code" "$TMP/repo/src"
for f in verify.yml lefthook.yml mise.toml guard-db.ts renovate.json env.ts .env.example; do echo "template $f" > "$TMP/tpl/$f"; done
make_profile "$TMP/profile.yaml" "$TMP/code" "$TMP/tpl"
check_not "dry run reports drift" node "$SYNC" "$TMP/repo" --profile "$TMP/profile.yaml"
check_not "dry run writes nothing" test -e "$TMP/repo/mise.toml"
check "write applies" node "$SYNC" "$TMP/repo" --profile "$TMP/profile.yaml" --write
check "managed file copied" cmp -s "$TMP/tpl/verify.yml" "$TMP/repo/.github/workflows/verify.yml"
check "starter created" test -f "$TMP/repo/src/env.ts"
check "in sync afterwards" node "$SYNC" "$TMP/repo" --profile "$TMP/profile.yaml"
echo "local edit" > "$TMP/repo/src/env.ts"
echo "drift" >> "$TMP/repo/mise.toml"
check_not "managed drift detected" node "$SYNC" "$TMP/repo" --profile "$TMP/profile.yaml"
node "$SYNC" "$TMP/repo" --profile "$TMP/profile.yaml" --write >/dev/null
check "managed drift fixed" cmp -s "$TMP/tpl/mise.toml" "$TMP/repo/mise.toml"
check "starter never overwritten" grep -q "local edit" "$TMP/repo/src/env.ts"
mkdir -p "$TMP/nosrc"
node "$SYNC" "$TMP/nosrc" --profile "$TMP/profile.yaml" --write >/dev/null
check_not "src/ starter skipped without src/" test -e "$TMP/nosrc/src/env.ts"
# Prettier users: managed files go in .prettierignore so a format hook cannot make them drift
mkdir -p "$TMP/pz"
printf '{"devDependencies":{"prettier":"3"}}\n' > "$TMP/pz/package.json"
node "$SYNC" "$TMP/pz" --profile "$TMP/profile.yaml" --write >/dev/null
check "managed files listed in .prettierignore" grep -qx 'renovate.json' "$TMP/pz/.prettierignore"
check "in sync with formatter ignore" node "$SYNC" "$TMP/pz" --profile "$TMP/profile.yaml"
node "$SYNC" "$TMP/pz" --profile "$TMP/profile.yaml" --write >/dev/null
check "ignore entries not duplicated" test "$(grep -cx 'renovate.json' "$TMP/pz/.prettierignore")" -eq 1
check_not "no .prettierignore without prettier" test -e "$TMP/repo/.prettierignore"
q="$(node "$SYNC" "$TMP/pz" --profile "$TMP/profile.yaml" --quiet)"
if [[ -z $q ]]; then ok "--quiet prints nothing when in sync"; else bad "--quiet prints nothing when in sync"; fi
finish
