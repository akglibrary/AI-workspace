#!/usr/bin/env bash
# List the files to work on. It only reads. It never changes a file or a git folder.
#
# Usage:
#   changed-files.sh                 every file that changed on the current branch
#   changed-files.sh --all           every file in the project
#   changed-files.sh --all <place>   one file, or every file in one folder
#                                    <place> is a path from the project root, or only a folder name
# Both lists leave out the skip list, and ignored files outside the "always check" folder.
#
# Output, one item on each line (the parts are split by a tab):
#   ROOT  <project root>
#   BASE  <git folder>  <base commit>  <commit date and time>  <branch>
#   SKIP  <git folder>  <branch>
#   FILE  <path from the project root>
# With --all there are no BASE lines.
# Problems go to stderr.
# Exit code: 0 = fine, 1 = not a git repository or a wrong option,
#            2 = some git folder, setting or place has a problem.

set -u

mode="changed"
place=""
if [ $# -gt 0 ]; then
    if [ "$1" != "--all" ] || [ $# -gt 2 ]; then
        echo "BAD_OPTION: use no option, or --all [place]" >&2
        exit 1
    fi
    mode="all"
    place="${2:-}"
fi

CONFIG="coding-review-report.config.md"
REPORT="coding_review.md"
SKIP_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/reference/skip-folder-file.md"

# The project root is the nearest folder with the config file.
# If there is no config file, it is the top folder of the current git repository.
root=""
dir="$PWD"
while :; do
    if [ -f "$dir/$CONFIG" ]; then root="$dir"; break; fi
    [ "$dir" = "/" ] && break
    dir=$(dirname "$dir")
done
[ -n "$root" ] || root=$(git rev-parse --show-toplevel)
if [ -z "$root" ] || ! cd "$root" || ! git rev-parse --git-dir >/dev/null; then
    echo "NOT_GIT: ${root:-$PWD} is not a git repository" >&2
    exit 1
fi

# Print one value from the config file, or the default value ($2).
# The value "none" means empty.
setting() {
    local value=""
    if [ -f "$CONFIG" ]; then
        value=$(tr -d '\r`' < "$CONFIG" | sed -n "s/^[[:space:]]*-[[:space:]]*\*\*$1:\*\*[[:space:]]*//p" | head -n 1 | sed 's/[[:space:]]*$//')
    fi
    [ -n "$value" ] || value="$2"
    [ "$value" = "none" ] || printf '%s' "$value"
}

status=0

# Print a folder setting without "./" at the start and "/" at the end.
folder_setting() {
    local value
    value=$(setting "$1" none)
    [ -n "$value" ] || return 0
    case "/$value/" in
        //*|*/../*) echo "BAD_SETTING: $1 must be a path inside the project: $value" >&2; return 2 ;;
    esac
    value="${value#./}"
    while [ "${value%/}" != "$value" ]; do value="${value%/}"; done
    if [ ! -d "$value" ]; then
        echo "BAD_SETTING: $1 folder not found: $value" >&2
        return 2
    fi
    printf '%s' "$value"
}

always_check=$(folder_setting always_check_folder) || status=2
nested=$(folder_setting nested_git_folder) || status=2
skip_branches=$(setting skip_branches master)

# Return 0 when the branch ($1) is in the skip_branches list.
is_skipped() {
    local item items
    IFS=',' read -ra items <<< "$skip_branches"
    for item in "${items[@]}"; do
        item="${item#"${item%%[![:space:]]*}"}"
        item="${item%"${item##*[![:space:]]}"}"
        [ -n "$item" ] && [ "$item" = "$1" ] && return 0
    done
    return 1
}

# Read the folder and file names to skip, one on each line.
skip_names=()
if [ -f "$SKIP_FILE" ]; then
    while IFS= read -r name; do
        case "$name" in ''|'#'*) continue ;; esac
        skip_names+=("$name")
    done < <(tr -d '\r' < "$SKIP_FILE" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s:/*$::'; echo)
fi

# Return 0 when any part of the path ($1) is in the skip list.
in_skip_list() {
    local name
    for name in ${skip_names[@]+"${skip_names[@]}"}; do
        case "/$1/" in *"/$name/"*) return 0 ;; esac
    done
    return 1
}

# Print where to look for ignored files inside one git folder ($1).
# Print nothing when the "always check" folder is in another place.
ignored_scope() {
    [ -n "$always_check" ] || return 0
    if [ "$1" = "." ]; then printf '%s' "$always_check"; return 0; fi
    case "$1/" in "$always_check"/*) printf '.'; return 0 ;; esac
    case "$always_check/" in "$1"/*) printf '%s' "${always_check#"$1"/}" ;; esac
}

# Print the files of one git folder ($1). $2 is put before each path.
# $3 is the base commit. It is empty when every file is needed.
list_files() {
    local repo="$1" prefix="$2" base="${3:-}" scope file
    scope=$(ignored_scope "$repo")
    {
        # 1. Files that differ from the base commit, committed or not. Or every file that git knows.
        if [ -n "$base" ]; then
            git -C "$repo" diff -z --name-only --relative --no-renames --diff-filter=d "$base" --
        else
            git -C "$repo" ls-files -z --cached
        fi
        # 2. New files that git does not ignore.
        git -C "$repo" ls-files -z --others --exclude-standard
        # 3. Ignored files, only inside the "always check" folder.
        [ -z "$scope" ] || git -C "$repo" ls-files -z --others --ignored --exclude-standard -- "$scope"
    } | while IFS= read -r -d '' file; do
        file="$prefix$file"
        in_skip_list "$file" && continue
        # Files from this list are changed, so do not follow links to other places.
        [ "$mode" = "all" ] && [ -L "$file" ] && continue
        # Keep real files only. A nested git folder shows up here as a folder.
        if [ -f "$file" ] && [ "$file" != "$REPORT" ]; then
            printf 'FILE\t%s\n' "$file"
        fi
    done
    return 0
}

# Print the base details and the changed files of one git folder ($1).
list_repo() {
    local repo="$1" prefix="" label="root" branch base="" date
    if [ "$repo" != "." ]; then prefix="$repo/"; label="$repo"; fi

    if [ "$mode" = "all" ]; then
        list_files "$repo" "$prefix"
        return 0
    fi

    branch=$(git -C "$repo" branch --show-current)
    # The base commit is the oldest reflog entry of the branch.
    if [ -n "$branch" ]; then
        base=$(git -C "$repo" reflog show --format="%H" "refs/heads/$branch" -- 2>/dev/null | tail -n 1)
    fi
    if [ -z "$base" ] || ! date=$(git -C "$repo" show -s --format=%cI "$base" 2>/dev/null); then
        echo "NO_BASE: no base commit found in git folder: $label" >&2
        return 2
    fi
    printf 'BASE\t%s\t%s\t%s\t%s\n' "$label" "$base" "$date" "$branch"

    list_files "$repo" "$prefix" "$base"
}

out=$(list_repo ".") || status=2

if [ -n "$nested" ]; then
    while IFS= read -r repo; do
        repo="${repo#./}"
        [ -n "$repo" ] && [ "$repo" != "." ] || continue
        in_skip_list "$repo" && continue
        branch=$(git -C "$repo" branch --show-current)
        if is_skipped "$branch"; then
            out+=$'\n'"SKIP"$'\t'"$repo"$'\t'"$branch"
            continue
        fi
        chunk=$(list_repo "$repo") || status=2
        out+=$'\n'"$chunk"
    done < <(find "$nested" -name .git -prune -printf '%h\n' | sort -u)
fi

# Keep only the files in the chosen place.
if [ -n "$place" ]; then
    case "$place" in "$root"|"$root"/) place="." ;; "$root"/*) place="${place#"$root"/}" ;; esac
    exact=no
    case "$place" in */*) exact=yes ;; esac
    place="${place#./}"
    while [ "${place%/}" != "$place" ]; do place="${place%/}"; done
    # Skipped git folders help to explain why no file was found.
    skips=$(printf '%s\n' "$out" | grep $'^SKIP\t')
    case "/$place/" in
        */../*|//*) echo "BAD_PLACE: the place must be inside the project: $place" >&2; status=2; out="" ;;
        /./) ;;
        *)
            if [ -f "$place" ] && [ ! -L "$place" ]; then
                # One file that the user chose. Only the skip list can stop it.
                if in_skip_list "$place"; then
                    echo "BAD_PLACE: this file is in the skip list: $place" >&2; status=2; out=""
                else
                    out=$'FILE\t'"$place"
                fi
            else
                # Find every folder that fits. A path must fit fully. A name can be at any depth.
                folders=$(printf '%s\n' "$out" | PLACE="$place" EXACT="$exact" awk -F '\t' '
                    $1 == "FILE" {
                        want = ENVIRON["PLACE"]
                        if (ENVIRON["EXACT"] == "yes") {
                            if (index($2, want "/") == 1) print want
                            next
                        }
                        n = split($2, part, "/"); path = ""
                        for (i = 1; i < n; i++) {
                            path = path (i > 1 ? "/" : "") part[i]
                            if (part[i] == want) print path
                        }
                    }' | sort -u)
                count=$(printf '%s' "$folders" | grep -c '')
                if [ "$count" -eq 1 ]; then
                    out=$(printf '%s\n' "$out" | PLACE="$folders" awk -F '\t' '$1 == "FILE" && index($2, ENVIRON["PLACE"] "/") == 1')
                elif [ "$count" -eq 0 ]; then
                    echo "NO_PLACE: no files found for: $place (wrong name, empty, ignored by git, or in the skip list)" >&2
                    status=2; out="$skips"
                else
                    printf '%s\n' "$folders" | sed 's/^/MANY_PLACES: /' >&2
                    status=2; out=""
                fi
            fi ;;
    esac
fi

printf 'ROOT\t%s\n' "$root"
for kind in BASE SKIP FILE; do
    printf '%s\n' "$out" | grep "^$kind"$'\t' | sort -u
done
exit "$status"
