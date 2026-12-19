# The hash check and the re-run rules

On every run, the hash check comes first. Study nothing before it.

## The hash check

Run this from the project root. It compares the files with `map.md` and prints only the differences.

Change it to match the settings: `OUT`, the file endings, and one more `-o -name <folder>` for each name in `skip_folders`.

```bash
OUT=work-flow
NEW=$(mktemp); OLD=$(mktemp)
find . -type d \( -name vendor -o -name node_modules -o -name .git -o -name graphify-out \
    -o -name dist -o -name build -o -name cache -o -name "$OUT" \) -prune \
  -o -type f \( -name '*.php' -o -name '*.py' -o -name '*.js' -o -name '*.ts' -o -name '*.sql' \
    -o -name '*.json' -o -name '*.yml' -o -name '*.yaml' -o -name '*.xml' -o -name '*.ini' \
    -o -name '*.toml' -o -name '.env*' \) \
  ! -name '*.min.*' ! -name composer.lock ! -name package-lock.json -print0 \
  | xargs -0 -r sha256sum | sed -E 's/^([0-9a-f]{64})  \.\/(.*)$/\2 \1/' | LC_ALL=C sort > "$NEW"
echo "NEW HASH LIST: $NEW ($(wc -l < "$NEW") files)"
if [ -f "$OUT/map.md" ]; then
  grep -E ' [0-9a-f]{64}$' "$OUT/map.md" > "$OLD"
  awk '{ h = substr($0, length($0) - 63); p = substr($0, 1, length($0) - 65) }
    pass == 1 { old[p] = h; next }
    !(p in old) { print "NEW", p; next }
    { if (old[p] != h) print "CHANGED", p; delete old[p] }
    END { for (p in old) print "DELETED", p }' pass=1 "$OLD" pass=2 "$NEW"
  sed -n '/^## Pending routes/,$p' "$OUT/map.md"
else
  echo "NO map.md: FIRST RUN"
fi
```

- On macOS, use `shasum -a 256` in place of `sha256sum`.
- A renamed file shows as one deleted file and one new file.
- Keep the path of the new hash list. You need it to save the hashes.
- No git is needed.

## What to do next

- **No `map.md`:** this is a first run. Go to "First run".
- **Differences found:** go to "Study the differences".
- **No differences, but routes are pending:** do the pending routes.
- **No differences and nothing pending:**
  1. Check that `tech-debt.md`, `ARCHITECTURE.md` and one file for every route are there. Create only what is missing.
  2. Check the tree, as described in [documents.md](documents.md). If it is different, fix only `ARCHITECTURE.md`.
  3. If all was fine, change no file and say "Already up to date".

## First run

A first run is long and can stop halfway. Work in this order, so the next run can carry on from there:

1. List every route.
2. Create `ARCHITECTURE.md`, and `tech-debt.md` with the weak spots you know so far.
3. Write `map.md` with the new hash list, and put every route under `## Pending routes`.
4. Study the routes, up to the batch limit. After each one, write its file, add its weak spots to `tech-debt.md`, and remove it from `## Pending routes`.

If there is no `map.md` but some route files are there, keep them. Compare them with the code and fix only the wrong parts.

## Study the differences

Look only at the files in the list. For each one, find:

- What the file does now.
- Which documents name it. Use the graph, or search the documents for the file name.

Then:

- Fix only the wrong parts of those documents.
- If a file was deleted or renamed, fix every place that names it.
- If the documents are still right, for example when only a comment changed, do not touch them.

## Route changes

If a file that lists routes is in the list, read the route list again and compare it with the route files.

| What happened | What to do |
|---|---|
| A route changed, or any file it uses changed (handler, validation, service, model) | Correct the wrong parts of its file |
| New route | Create its file |
| Route removed | Keep the file. Set the status to `Removed as of <date>` and add a Change Log row |
| Method or path changed | Mark the old route as removed, and create a file for the new one |
| A removed route is back | Set the status to `Active`, update the file and add a Change Log row |
| A route file is missing | Study only that route and create the file again |

## Batch limit

One shared file can make many routes count as changed. To keep the cost low, study at most `batch_limit` routes in one run. This also applies to the first run.

1. List the routes to do, in this order. Sort A to Z inside each group.
   1. Routes already under `## Pending routes`.
   2. Routes whose own handler changed.
   3. Routes that only use a changed shared file.
2. Do the first ones, up to the limit. Never study a route twice in one run.
3. Write the rest under `## Pending routes` at the end of `map.md`. Remove each route that is done. Never drop a route that is still waiting. New routes go at the end of their group.

While any route is pending, never say "Already up to date". The limit does not apply to `tech-debt.md` and `ARCHITECTURE.md`.

## Save the hashes

Save a file's hash only after its documents are fixed. If a run stops halfway, the unfinished files keep their old hash, so the next run checks them again.

On a first run, the pending list does this job. See "First run".

- If routes are left over because of the batch limit, write `## Pending routes` first, then save the hashes. The pending list now holds the rest of the work.
- Copy the hashes from the new hash list with a shell command. Do not type them.
- When all files are done, replace the whole hash list in `map.md` with the new one. Keep the `## Pending routes` section.
- At the very end, write the new date at the top of `tech-debt.md` and `map.md`.
- A route file gets a new date only when that route file changes.
