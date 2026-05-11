#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
CONFIG_FILE="${CONFIG_FILE:-$SCRIPT_DIR/config.yaml}"
STORE_LIST_DEFAULT=davaindia.txt
REMOTE_BASE_DEFAULT=/home/ubuntu/workspace/mediamtx/recordings
SSH_HOST_DEFAULT=rtsp_auth
LOG_DIR="$SCRIPT_DIR/logs"
LOG="$LOG_DIR/rsync.log"
FIRST_MAP="$SCRIPT_DIR/first_files.txt"

read_config_value() {
  local key=$1
  awk -F ':' -v key="$key" '
    $1 ~ "^[[:space:]]*" key "[[:space:]]*$" {
      value=$0
      sub("^[^:]*:", "", value)
      sub("^[[:space:]]*", "", value)
      sub("[[:space:]]*$", "", value)
      gsub(/^["'\'']|["'\'']$/, "", value)
      print value
      exit
    }
  ' "$CONFIG_FILE"
}

require_file() {
  local path=$1
  local label=$2

  if [ ! -f "$path" ]; then
    echo "ERROR: $label not found: $path" >&2
    exit 1
  fi
}

require_file "$CONFIG_FILE" "config file"

DEST=$(read_config_value destination)
STORE_LIST_CONFIG=$(read_config_value store_list)
REMOTE_BASE=$(read_config_value remote_base)
SSH_HOST=$(read_config_value ssh_host)

STORE_LIST_CONFIG=${STORE_LIST_CONFIG:-$STORE_LIST_DEFAULT}
REMOTE_BASE=${REMOTE_BASE:-$REMOTE_BASE_DEFAULT}
SSH_HOST=${SSH_HOST:-$SSH_HOST_DEFAULT}

if [ -z "$DEST" ]; then
  echo "ERROR: destination is required in $CONFIG_FILE" >&2
  exit 1
fi

case "$STORE_LIST_CONFIG" in
  /*) STORE_LIST=$STORE_LIST_CONFIG ;;
  *) STORE_LIST="$SCRIPT_DIR/$STORE_LIST_CONFIG" ;;
esac

require_file "$STORE_LIST" "store list"

mkdir -p "$DEST" "$LOG_DIR"

store_count=$(awk 'NF && $1 !~ /^#/ { count++ } END { print count + 0 }' "$STORE_LIST")
if [ "$store_count" -eq 0 ]; then
  echo "ERROR: no stores found in $STORE_LIST" >&2
  exit 1
fi

if [ "${1:-}" = "--check-config" ]; then
  echo "config_file=$CONFIG_FILE"
  echo "destination=$DEST"
  echo "store_list=$STORE_LIST"
  echo "remote_base=$REMOTE_BASE"
  echo "ssh_host=$SSH_HOST"
  echo "stores=$store_count"
  exit 0
fi

echo "[$(date '+%F %T')] gathering first-file names from remote..." | tee -a "$LOG"
awk 'NF && $1 !~ /^#/ { print $1 }' "$STORE_LIST" |
  ssh "$SSH_HOST" "cd '$REMOTE_BASE' && while read -r d; do first=\$(ls -1 \"\$d\" 2>/dev/null | sort | head -1); echo \"\$d|\$first\"; done" > "$FIRST_MAP"

count=$(wc -l < "$FIRST_MAP")
echo "[$(date '+%F %T')] got $count entries, starting downloads" | tee -a "$LOG"

i=0
while IFS='|' read -r store first_file; do
  i=$((i + 1))
  [ -z "$store" ] && continue

  echo "" | tee -a "$LOG"
  echo "===== [$i/$count] $store =====" | tee -a "$LOG"

  if [ -z "$first_file" ]; then
    echo "  WARN: empty folder, skipping" | tee -a "$LOG"
    continue
  fi

  echo "  downloading: $first_file" | tee -a "$LOG"
  mkdir -p "$DEST/$store"
  rsync -avhP "$SSH_HOST:$REMOTE_BASE/$store/$first_file" "$DEST/$store/" 2>&1 | tee -a "$LOG"
done < "$FIRST_MAP"

echo "" | tee -a "$LOG"
echo "[$(date '+%F %T')] ALL DONE" | tee -a "$LOG"
