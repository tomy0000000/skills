#!/usr/bin/env bash
#MISE description="Copy skills uploaded via Claude desktop (My Uploads) into skills/. Pass -n for a dry run."
set -euo pipefail

dest="$(cd "$(dirname "$0")/../skills" && pwd)"
sessions="$HOME/Library/Application Support/Claude/local-agent-mode-sessions"
rsync_flags=(-rlt --checksum --delete --exclude .DS_Store --itemize-changes)
[[ "${1:-}" == "-n" ]] && rsync_flags+=(--dry-run)

shopt -s nullglob
manifests=("$sessions"/*/*/rpm/manifest.json)
[[ ${#manifests[@]} -gt 0 ]] || { echo "No Claude desktop plugin manifest found under $sessions" >&2; exit 1; }

for manifest in "${manifests[@]}"; do
  rpm="$(dirname "$manifest")"
  for id in $(jq -r '.plugins[] | select(.marketplaceKind == "account_uploads") | .id' "$manifest"); do
    for skill in "$rpm/$id"/skills/*/; do
      name="$(basename "$skill")"
      echo "==> $name"
      rsync "${rsync_flags[@]}" "$skill" "$dest/$name/"
    done
  done
done
