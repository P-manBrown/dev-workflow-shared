#!/usr/bin/env bash
set -eu

# ~/.config/gh is a named volume. Docker creates its mount point owned by root
# unless the image has the directory, and a new volume takes the owner of the
# image's directory, so make it here owned by the remote user.
mkdir -p "${_REMOTE_USER_HOME}/.config/gh"
chown "${_REMOTE_USER}:" "${_REMOTE_USER_HOME}/.config" "${_REMOTE_USER_HOME}/.config/gh"

# Let git use the gh login for GitHub (what gh auth setup-git writes, without
# requiring a login first), so a new clone works without extra setup.
for host in github.com gist.github.com; do
	git config --system "credential.https://${host}.helper" ''
	git config --system --add "credential.https://${host}.helper" '!gh auth git-credential'
done
