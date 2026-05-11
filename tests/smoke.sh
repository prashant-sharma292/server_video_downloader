#!/usr/bin/env bash
set -euo pipefail

REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

test -x "$REPO_DIR/download.sh"
test -f "$REPO_DIR/davaindia.txt"
test -f "$REPO_DIR/config.yaml"
test -f "$REPO_DIR/.gitignore"
test ! -e "$REPO_DIR/download2.sh"
test ! -e "$REPO_DIR/stores.txt"
test ! -e "$REPO_DIR/stores2.txt"

grep -q 'CONFIG_FILE' "$REPO_DIR/download.sh"
grep -q 'davaindia.txt' "$REPO_DIR/download.sh"
grep -q 'logs' "$REPO_DIR/download.sh"
grep -q 'first_files.txt' "$REPO_DIR/download.sh"

git -C "$REPO_DIR" check-ignore -q davaindia.txt
git -C "$REPO_DIR" check-ignore -q config.yaml
git -C "$REPO_DIR" check-ignore -q logs/rsync.log
