# The three main documents

All three live in `work-flow/`. Each one starts with a `Date: <YYYY-MM-DD>` line.

## tech-debt.md

The date is the day of the last check. For every weak spot, write:

- **Where:** the file and the function.
- **What:** the problem.
- **Why it hurts:** bugs, slow speed, or a security risk.

## map.md

The date is the day of the last run. Then one line per file, sorted by path: `<file path> <hash>`.

- List the code files and config files from `code_extensions` and `config_extensions`, plus `.env` files.
- Do not list other files, such as images and Markdown. A change there does not start a check.
- Do not list skipped folders and files.
- A changed file gets its new hash, a new file gets a new line, and a deleted file loses its line.
- Never put file content in it.
- At the end there may be a `## Pending routes` section, with one route per line, such as `POST /orders`. These routes wait because of the batch limit. Remove the section when the list is empty.
- Only the skill writes this file. The user does not edit it.

## ARCHITECTURE.md

A new person reads this first. The date is the day the tree last changed.

Show the project as a tree, in a code block:

```
my-project/
├── config/  # app and route settings
│   └── routes.php
├── src/  # main code
│   ├── Handler/  # code that runs when a route is called
│   │   └── OrderCreateHandler.php
│   └── Service/  # business logic
└── composer.json
```

- The first line is the name of the project root folder.
- Folder names end with `/`. Folders come first, then files, both A to Z.
- Each folder gets one short note after `  # `, saying what it is for. Write it only when the code proves it. If it is not clear, write `# TODO: confirm`.
- Files get no note. List all files, not only code files. Never put file content in it.
- Use the skip list in [SKILL.md](SKILL.md). It also has the list of paths to leave out of this tree only.

### Make the tree

Run this from the project root. `SKIP` is for every check, and `SKIP_TREE` is only for this tree. Add each name in `skip_folders` to `SKIP`. If `skip_in_tree` is set, put its paths in `SKIP_TREE` in place of the default ones. Put `|` between the names. If it is `none`, leave `SKIP_TREE` empty.

```bash
OUT=work-flow
SKIP="vendor|node_modules|.git|graphify-out|dist|build|cache|$OUT|composer.lock|package-lock.json|*.min.*|*.log|*.sql.gz|*.dump|*.png|*.jpg|*.jpeg|*.gif|*.svg|*.ico|*.webp"
SKIP_TREE="src/*/*/.ai|src/*/*/.claude|src/*/*/docs|src/*/*/.githooks|src/*/*/specs|src/*/*/standards|src/*/*/tools"
TREE=$(mktemp)
tree -a -F --dirsfirst --noreport --matchdirs --charset=UTF-8 -I "$SKIP${SKIP_TREE:+|$SKIP_TREE}" \
  | sed -e 's/\xc2\xa0/ /g' -e 's/ -> .*$//' -e 's/[*@=|>]$//' -e "1s|.*|$(basename "$PWD")/|" > "$TREE"
if [ -f "$OUT/ARCHITECTURE.md" ]; then
  sed -n '/^```/,/^```/p' "$OUT/ARCHITECTURE.md" | sed -e '/^```/d' -e 's|/ *# .*$|/|' \
    | diff - "$TREE" && echo "TREE SAME"
else
  echo "NO ARCHITECTURE.md"; cat "$TREE"
fi
```

- If `tree` is not installed, build the same format from a `find` list with the same skips.

### Check it on every run

This check is separate from the hash check. It finds a new folder or text file that the hash check does not see.

- `TREE SAME`: change nothing, not even the date. A change inside a file does not change the tree.
- Lines with `>` are in the project but not in the file. Add them.
- Lines with `<` are in the file but not in the project. Remove them.
- Fix only those lines, add a note for each new folder, and write the new date.
- File missing: create it from the output, then add the folder notes.
