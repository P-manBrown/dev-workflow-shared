#!/usr/bin/env bash
set -eu

echo 'Setting up Git...'
git-spice --no-prompt repo init --trunk main --remote origin
# Stop git-spice from adding its stack navigation comment to pull requests.
# Let the merge commands of git-spice merge a stack by squash.
# .git/config is shared by every worktree, so setting it once here is enough.
git config --local spice.submit.navigationComment false
git config --local spice.experiment.merge true
git config --local spice.merge.method squash

echo 'Setting up GitHub CLI...'
if ! gh auth status > /dev/null 2>&1; then
	echo 'GitHub CLI is not logged in. Log in with "gh auth login --with-token < <token file>".'
fi

echo 'Setting up Lefthook...'
npm ci
npx lefthook install
