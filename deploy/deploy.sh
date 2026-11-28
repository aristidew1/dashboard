#!/usr/bin/env bash
set -euo pipefail

# Run after reviewing and updating the checkout. Only public/ is published.
repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
deploy_dir=/srv/aris-dashboard
revision="$(git -C "$repo_dir" rev-parse --short=12 HEAD)"
release_id="$(date -u +%Y%m%dT%H%M%S)-${revision}-$$"
release_dir="$deploy_dir/releases/$release_id"

if [[ $EUID -ne 0 ]]; then
  echo 'Run this script with sudo or as root.' >&2
  exit 1
fi

for file in index.html styles.css script.js favicon.svg robots.txt; do
  test -s "$repo_dir/public/$file"
done

install -d -m 0755 "$deploy_dir" "$deploy_dir/releases" "$release_dir"
cp -R -- "$repo_dir/public/." "$release_dir/"
find "$release_dir" -type d -exec chmod 0755 {} +
find "$release_dir" -type f -exec chmod 0644 {} +

if [[ -L "$deploy_dir/current" ]]; then
  previous_release="$(readlink "$deploy_dir/current")"
  ln -s -- "$previous_release" "$deploy_dir/.previous-$$"
  mv -Tf -- "$deploy_dir/.previous-$$" "$deploy_dir/previous"
fi

ln -s -- "releases/$release_id" "$deploy_dir/.current-$$"
mv -Tf -- "$deploy_dir/.current-$$" "$deploy_dir/current"
printf 'Published %s to %s/current\n' "$release_id" "$deploy_dir"
