#!/usr/bin/env bash
# Usage: workspace-session.sh <workspace> <repo>
set -euo pipefail

ws=${1:?usage: workspace-session.sh <workspace> <repo>}
repo=${2:?usage: workspace-session.sh <workspace> <repo>}
ttl=12h
domain=${INFISICAL_DOMAIN:-https://192.168.86.247}
# The open-source edition has exactly one Agent Vault project.
project=${AGENT_VAULT_PROJECT_ID:-b206793a-944f-432e-a721-2cb760c09045}

created=$(infisical agent-vault sessions create --domain "$domain" --project-id "$project" \
  --access-bundle "$repo" --ttl "$ttl" --label "workspace-$ws" --metadata "workspace=$ws" --silent -o json)
id=$(jq -r .id <<<"$created")
expires=$(jq -r .expiresAt <<<"$created")

# Atomic rename: the template's startup waits for a non-empty file.
if ! jq -j .token <<<"$created" | coder ssh "$ws" -- \
  'umask 077 && mkdir -p ~/.agent-vault && cat >~/.agent-vault/session-token.new && mv ~/.agent-vault/session-token.new ~/.agent-vault/session-token'; then
  unset created
  if infisical agent-vault sessions revoke "$id" --domain "$domain" --silent; then
    echo "could not write the session token into $ws; revoked session $id" >&2
  else
    echo "WARNING: could not write the session token into $ws, and revoking session $id failed: it stays live until $expires. Revoke it on the Sessions page." >&2
  fi
  exit 1
fi
unset created

echo "session $id on bundle $repo: token written to $ws, expires $expires"
