#!/usr/bin/env bash
# collect-gaps: save the skill gaps from Claude's last reply in one central gap log.
# - Runs on the Stop event.
# - A skill prints each gap as one line:
#   - GAP [<skill-name>]: <type> | <where> | <what is missing>
# - The hook adds each new gap as one row, under the section of its skill.
# - Always exits with code 0, so Claude is never blocked.

# Hide every error from the chat.
exec 2>/dev/null

SELF="$(readlink -f "${BASH_SOURCE[0]}")"

# The lock folder makes two runs at the same time wait for each other.
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/collect-gaps"

command -v jq >/dev/null || exit 0

input=$(cat)

# ---------- Config ----------

# Find the project root.
# - Use CLAUDE_PROJECT_DIR when it is set.
# - Else use "cwd" from the hook JSON.
root="${CLAUDE_PROJECT_DIR:-$(printf '%s' "$input" | jq -r '.cwd // empty')}"

# Find the config file. Use the first one found:
# - 1. The project root. A project file always wins.
# - 2. The hook folder (the global config for all projects).
# - 3. None: use the default values.
config=""
for f in "${root:+$root/collect-gaps.config.md}" "$(dirname "$SELF")/collect-gaps.config.md"; do
  if [ -n "$f" ] && [ -f "$f" ]; then config="$f"; break; fi
done

# Read one value from the config file.
# - The line form is: - **key:** value
# - Prints the default when the file or key is missing.
get_conf() {
  local key="$1" def="$2" val=""
  if [ -n "$config" ]; then
    val=$(grep -m1 -E "^- \*\*$key:\*\*" "$config" | sed -E "s/^- \*\*$key:\*\*[[:space:]]*//; s/[[:space:]]+$//")
  fi
  printf '%s' "${val:-$def}"
}

enabled=$(get_conf enabled true)
gap_log_file=$(get_conf gap_log_file "~/.claude/skill-gaps.md")
story_folder=$(get_conf story_folder "")

# Check the values.
# - Stop when the hook is turned off.
# - Expand ~ at the start of a path.
# - Use the default when a value is not valid.
[ "$enabled" = "false" ] && exit 0
gap_log_file="${gap_log_file/#\~/$HOME}"
story_folder="${story_folder/#\~/$HOME}"
case "$story_folder" in none|None|NONE) story_folder="" ;; esac
case "$gap_log_file" in
  /*.md) ;;
  *) gap_log_file="$HOME/.claude/skill-gaps.md" ;;
esac
[ -n "$story_folder" ] && [ ! -d "$story_folder" ] && story_folder=""

# ---------- Get the reply text ----------

# First, use the last_assistant_message field.
text=$(printf '%s' "$input" | jq -r '.last_assistant_message // empty')

# Else, read the last assistant text from the transcript.
# - Read the file from the end, so we stop at the first match.
# - Skip lines that are not valid JSON.
if [ -z "$text" ]; then
  tp=$(printf '%s' "$input" | jq -r '.transcript_path // empty')
  if [ -n "$tp" ] && [ -f "$tp" ]; then
    text=$(tac "$tp" \
      | jq -Rc 'fromjson? | select(.type == "assistant")
          | [.message.content[]? | select(.type == "text") | .text]
          | join("\n") | select(length > 0)' \
      | head -n1 | jq -r '.')
  fi
fi

# Stop early when the reply has no gap line.
case "$text" in *"GAP ["*) ;; *) exit 0 ;; esac

# ---------- Find the gap lines ----------

# Take only the lines that start with "GAP [".
# - Skip the lines inside code blocks. They are examples, not real gaps.
# - Remove the spaces at the start of a line, so an indented line still counts.
gap_lines=$(printf '%s\n' "$text" | awk '
  /^[[:space:]]*```/ { inside = !inside; next }
  inside { next }
  { sub(/^[[:space:]]+/, "") }
  /^GAP \[/ { print }
')
[ -z "$gap_lines" ] && exit 0

# ---------- Helpers ----------

# Trim the spaces at both ends of a value.
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

# Make the key that finds a duplicate gap.
# - Lower case, with every run of spaces made into one space.
make_key() {
  printf '%s' "$*" | tr '[:upper:]' '[:lower:]' | tr -s '[:space:]' ' '
}

# Check if a text looks like a password, key or token.
# - A setting with a value, such as "password=abc" or "api_key: abc".
# - A known key form, such as a private key block, "Bearer <long text>" or an AWS key.
# - A run of 32 or more letters and digits, with no other sign, which is often a key.
#   - A file path does not match, because / breaks the run.
looks_secret() {
  printf '%s' "$1" | grep -qiE \
    '(password|passwd|pwd|secret|token|api[_-]?key|access[_-]?key|private[_-]?key)[[:space:]]*[:=][[:space:]]*[^[:space:]]+|-----BEGIN|bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|AKIA[0-9A-Z]{16}|(sk|pk|ghp|gho|ghs|xox[abp])[-_][A-Za-z0-9_-]{16,}|[A-Za-z0-9]{32,}'
}

# Find the story file of a skill, for the "Story file" link.
# - Look in the story folder, in this order:
#   - 1. skills/<skill-name>/<skill-name>.md
#   - 2. skills/<skill-name>.md
# - Print N/A when no story folder is set, or no file is found.
story_link() {
  local skill="$1" p
  if [ -n "$story_folder" ]; then
    for p in "$story_folder/skills/$skill/$skill.md" "$story_folder/skills/$skill.md"; do
      if [ -f "$p" ]; then printf '[story](<%s>)' "$p"; return; fi
    done
  fi
  printf 'N/A'
}

# ---------- Build the new rows ----------

project=$(basename "${root:-}")
[ -z "$project" ] || [ "$project" = "/" ] && project="N/A"
project="${project//|//}"
today=$(date +%Y-%m-%d)

declare -A seen
new_rows=""

while IFS= read -r line; do
  # The skill name is the text inside [ ].
  # - Only letters, digits and . _ : - are allowed.
  [[ "$line" =~ ^GAP\ \[([A-Za-z0-9._:-]+)\]:[[:space:]]*(.*)$ ]] || continue
  skill="${BASH_REMATCH[1]}"
  rest="${BASH_REMATCH[2]}"

  # Split "<type> | <where> | <what is missing>".
  # - It needs at least 3 parts.
  # - The first part is the type, and the last part is what is missing.
  # - Any extra parts belong to "where". Their | becomes /.
  IFS='|' read -r -a parts <<< "$rest"
  n=${#parts[@]}
  [ "$n" -ge 3 ] || continue
  type=$(trim "${parts[0]}")
  what=$(trim "${parts[$((n - 1))]}")
  where=$(trim "${parts[1]}")
  for ((i = 2; i < n - 1; i++)); do
    where="$where / $(trim "${parts[$i]}")"
  done
  [ -n "$type" ] && [ -n "$where" ] && [ -n "$what" ] || continue

  # Skip the whole gap when any part looks like a secret.
  looks_secret "$type $where $what" && continue

  # Skip a gap that is in this reply more than once.
  key=$(make_key "$skill|$project|$type|$where|$what")
  [ -n "${seen[$key]}" ] && continue
  seen[$key]=1

  row="| $today | $skill | $(story_link "$skill") | $project | $type | $where | $what | open |"
  new_rows+="$skill"$'\t'"$key"$'\t'"$row"$'\n'
done <<< "$gap_lines"

[ -z "$new_rows" ] && exit 0

# ---------- Write the gap log ----------

mkdir -p "$CACHE" "$(dirname "$gap_log_file")" || exit 0

(
  # Wait for another run that writes the log at the same time.
  # - Give up after 10 seconds.
  if command -v flock >/dev/null; then
    flock -w 10 9 || exit 0
  fi

  # If the log file is missing, create it with its title first.
  if [ ! -f "$gap_log_file" ]; then
    printf '%s\n' \
      "# Skill Gaps" \
      "" \
      "Gaps that skills found in projects. The \`collect-gaps\` hook adds the rows." \
      "" \
      "- Status: \`open\`, \`done\` or \`rejected: <reason>\`. Only you change the status." \
      "- One section for each skill, in A to Z order." \
      > "$gap_log_file" || exit 0
  fi

  tmp=$(mktemp "$CACHE/log.XXXXXX") || exit 0
  rows_file=$(mktemp "$CACHE/rows.XXXXXX") || { rm -f "$tmp"; exit 0; }
  printf '%s' "$new_rows" > "$rows_file"

  # Merge the new rows into the log.
  # - Skip a gap that is already in the log, whatever its status is.
  # - Add a row at the end of its own skill section's table.
  # - Create a missing skill section, in A to Z order of the skill name.
  # - Never change or remove an old line.
  awk -F'\t' '
    function norm(s) { s = tolower(s); gsub(/[[:space:]]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return s }
    function head_lines() {
      return "| Date | Skill | Story file | Project | Type | Where | What is missing | Status |\n|---|---|---|---|---|---|---|---|\n"
    }

    # First file: the new rows, as "skill <tab> key <tab> row".
    FNR == NR { nskill[NR] = $1; nkey[NR] = $2; nrow[NR] = $3; nn = NR; next }

    # Second file: the current log.
    { L[++m] = $0 }

    END {
      # Find the sections, and the keys of the rows that are there.
      # - Columns: Date, Skill, Story file, Project, Type, Where, What is missing, Status.
      for (i = 1; i <= m; i++) {
        if (L[i] ~ /^## /) {
          name = substr(L[i], 4); sub(/[[:space:]]+$/, "", name)
          ns++; sstart[ns] = i; sname[ns] = name; sidx[tolower(name)] = ns
        }
        if (L[i] ~ /^\|/ && L[i] !~ /^\|[-| ]+\|$/) {
          c = split(L[i], f, "|")
          if (c >= 9) {
            k = norm(f[3]) "|" norm(f[5]) "|" norm(f[6]) "|" norm(f[7]) "|" norm(f[8])
            have[k] = 1
          }
        }
      }

      # Keep only the new gaps. Group them by skill.
      for (r = 1; r <= nn; r++) {
        if (nkey[r] in have) continue
        have[nkey[r]] = 1
        s = nskill[r]; ls = tolower(s)
        if (!(ls in add)) { add[ls] = ""; aname[ls] = s }
        add[ls] = add[ls] nrow[r] "\n"
      }

      # For each old section, find the line after which the new rows go.
      # - The last table line of the section.
      # - With no table, the last line that is not empty.
      for (j = 1; j <= ns; j++) {
        e = (j < ns) ? sstart[j + 1] - 1 : m
        lastrow = 0; lastline = sstart[j]
        for (i = sstart[j] + 1; i <= e; i++) {
          if (L[i] ~ /^\|/) lastrow = i
          if (L[i] !~ /^[[:space:]]*$/) lastline = i
        }
        ls = tolower(sname[j])
        if (ls in add) {
          if (lastrow) { at[lastrow] = add[ls] }
          else { at[lastline] = "\n" head_lines() add[ls] }
          done[ls] = 1
        }
      }

      # List the new sections, sorted A to Z.
      nnew = 0
      for (ls in add) if (!(ls in done)) newl[++nnew] = ls
      for (a = 2; a <= nnew; a++) {
        v = newl[a]
        for (b = a - 1; b >= 1 && newl[b] > v; b--) newl[b + 1] = newl[b]
        newl[b + 1] = v
      }

      # Print the log with the new rows and sections.
      p = 1
      for (i = 1; i <= m; i++) {
        if (L[i] ~ /^## /) {
          cur = tolower(substr(L[i], 4)); sub(/[[:space:]]+$/, "", cur)
          while (p <= nnew && newl[p] < cur) {
            printf "## %s\n\n%s%s\n", aname[newl[p]], head_lines(), add[newl[p]]
            p++
          }
        }
        print L[i]
        if (i in at) printf "%s", at[i]
      }
      while (p <= nnew) {
        if (m > 0 && L[m] !~ /^[[:space:]]*$/) { print ""; L[m] = "" }
        printf "## %s\n\n%s", aname[newl[p]], head_lines()
        printf "%s", add[newl[p]]
        p++
        if (p <= nnew) print ""
      }
    }
  ' "$rows_file" "$gap_log_file" > "$tmp"

  # Replace the log only when the merge worked.
  if [ -s "$tmp" ]; then
    cat "$tmp" > "$gap_log_file"
  fi
  rm -f "$tmp" "$rows_file"
) 9> "$CACHE/lock"

exit 0
