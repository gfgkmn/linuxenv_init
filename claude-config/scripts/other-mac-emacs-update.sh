#!/usr/bin/env bash
# Make pushed Emacs fixes live on the other Mac.
#
# Usage: other-mac-emacs-update.sh [macbook|macmini]
#
# Over ssh, on the other Mac (the MacBook from the Mac mini and the other
# way round; an argument picks it), for ~/Applications/claude-code-bridge
# and ~/.config/doom:
#   - skip the repo if it has uncommitted changes to tracked files;
#   - git pull --ff-only (a diverged repo is reported, never merged);
#   - load-file each .el the pull added or changed into the running Emacs
#     there, through emacsclient.
# Tests, init.el, packages.el and config.el are never loaded: the last
# three need `doom sync' or a restart, which is reported, not done.
#
# The Emacs maintainer job runs this after pushing a board fix
# (agent-rules/jobs/ccbridge-developer.md); settings.json allows exactly
# this script, not ssh in general.
#
# Exits non-zero when a repo was skipped, a pull failed or a load failed.

set -uo pipefail

if [ "${1:-}" = "--remote" ]; then
  # ---------------------------------------------- runs on the other Mac --
  ec=""
  for c in /opt/homebrew/bin/emacsclient /usr/local/bin/emacsclient \
           /Applications/Emacs.app/Contents/MacOS/bin/emacsclient; do
    [ -x "$c" ] && { ec="$c"; break; }
  done
  [ -n "$ec" ] || { echo "no emacsclient on $(hostname -s)"; exit 1; }
  "$ec" -w 10 --eval t >/dev/null 2>&1 || { echo "no Emacs server answers on $(hostname -s)"; exit 1; }

  status=0
  for repo in "$HOME/Applications/claude-code-bridge" "$HOME/.config/doom"; do
    name="$(basename "$repo")"
    if [ -n "$(git -C "$repo" status --porcelain --untracked-files=no)" ]; then
      echo "$name: SKIPPED, uncommitted changes:"
      git -C "$repo" status --short --untracked-files=no | sed 's/^/  /'
      status=1; continue
    fi
    old="$(git -C "$repo" rev-parse HEAD)"
    if ! out="$(git -C "$repo" pull --ff-only -q 2>&1)"; then
      echo "$name: PULL FAILED: $out"; status=1; continue
    fi
    new="$(git -C "$repo" rev-parse HEAD)"
    if [ "$old" = "$new" ]; then
      echo "$name: already at $(git -C "$repo" log -1 --format=%h)"; continue
    fi
    echo "$name: ${old:0:7} -> ${new:0:7}"
    while IFS= read -r f; do
      case "$f" in
        init.el|packages.el|config.el)
          echo "  $f changed: needs doom sync or a restart"; continue ;;
        tools/*|test/*|tests/*|*_test.el|*-test.el|*/.dir-locals.el|.dir-locals.el)
          continue ;;
      esac
      res="$("$ec" -w 30 --eval "(condition-case err (progn (load-file \"$repo/$f\") \"ok\") (error (error-message-string err)))" 2>&1)"
      if [ "$res" = '"ok"' ]; then
        echo "  loaded $f"
      else
        echo "  LOAD FAILED $f: $res"; status=1
      fi
    done < <(git -C "$repo" diff --name-only --diff-filter=AMR "$old" "$new" -- '*.el')
  done
  exit "$status"
fi

# ---------------------------------------------------------- runs here --
case "${1:-}" in
  macbook|macmini) host="$1" ;;
  "") if scutil --get ComputerName 2>/dev/null | grep -qi macbook; then
        host=macmini
      else
        host=macbook
      fi ;;
  *) echo "usage: $(basename "$0") [macbook|macmini]" >&2; exit 2 ;;
esac

echo "on $host:"
ssh -x -o BatchMode=yes -o ConnectTimeout=10 "$host" bash -s -- --remote < "$0"
