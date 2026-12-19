#!/usr/bin/env bash
# Link every item of this workspace into ~/.claude, so all projects can use it.
# It is safe to run again. It never changes or deletes a real file or folder.

# The workspace is the folder of this script, so it can move to any place.
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/.claude"
TARGET="$HOME/.claude"

if [ ! -d "$WS" ]; then
  echo "ERROR: folder not found: $WS"
  exit 1
fi

status=0
for d in commands agents skills hooks; do
  mkdir -p "$TARGET/$d"

  # Remove links to items that were renamed or deleted in this workspace.
  for link in "$TARGET/$d"/*; do
    [ -L "$link" ] || continue
    case "$(readlink "$link")" in
      "$WS/$d"/*) ;;
      *) continue ;;
    esac
    if [ ! -e "$link" ]; then
      rm "$link" && echo "REMOVED (item is gone): $d/$(basename "$link")"
    fi
  done

  # Add the missing links and fix the broken ones.
  for item in "$WS/$d"/*; do
    [ -e "$item" ] || continue # skip if the folder is empty
    name=$(basename "$item")
    link="$TARGET/$d/$name"
    if [ -L "$link" ] && [ "$(readlink "$link")" = "$item" ]; then
      echo "OK: $d/$name"
    elif [ -L "$link" ] && [ ! -e "$link" ]; then
      if rm "$link" && ln -s "$item" "$link"; then
        echo "FIXED (link was broken): $d/$name"
      else
        echo "ERROR: $d/$name"
        status=1
      fi
    elif [ -e "$link" ]; then
      echo "SKIP (another item has this name): $d/$name"
    elif ln -s "$item" "$link"; then
      echo "LINKED: $d/$name"
    else
      echo "ERROR: $d/$name"
      status=1
    fi
  done
done
exit $status
