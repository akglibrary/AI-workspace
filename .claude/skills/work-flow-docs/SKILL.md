---
name: work-flow-docs
description: Use ONLY when the user types /work-flow-docs. Studies the current project and creates or updates tech-debt.md, map.md (file hashes), ARCHITECTURE.md (folder and file tree) and one document per API route (business story and technical story) in a work-flow folder in the project root. Never starts on its own.
model: haiku
disable-model-invocation: true
allowed-tools: Read, Glob, Grep, Bash(graphify query:*), Bash(graphify path:*), Bash(graphify explain:*), Bash(ls:*), Bash(cat:*), Bash(head:*), Bash(tail:*), Bash(wc:*), Bash(grep:*), Bash(git status:*), Bash(git log:*), Bash(git diff:*), Bash(git show:*)
---

# Work-Flow Docs

Study the project, then write clear documents about it, so a new team member never feels lost.

The team uses these documents for two jobs:

- **New development:** see where a feature fits and which files it touches.
- **Bug fixing:** follow the steps of an API route and find the broken step fast.

Run only when the user types `/work-flow-docs` from the project root.

## Tools

- **Read-only tools:** `Read`, `Glob`, `Grep`, and `Bash` with `ls`, `cat`, `head`, `tail`, `wc`, `grep`, `git status`, `git log`, `git diff` and `git show`.
- **Code graph:** `graphify query`, `graphify path` and `graphify explain`, if the project has a graph. Never run `graphify update`.
- `Bash` with other commands: only to make and save the file hashes and the folder tree.
- `Write` and `Edit`: only to create and fix the documents in the output folder.

## Reference files

They are in the same folder as this file. Read one only when this run needs it.

| File | Read it when |
|---|---|
| [second-run.md](second-run.md) | At the start of every run. It holds the hash check and the re-run rules. |
| [documents.md](documents.md) | You check, create or fix `tech-debt.md`, `map.md` or `ARCHITECTURE.md`. |
| [route-files.md](route-files.md) | You create or fix a route file. |
| [template.md](template.md) | You create or fix a route file. It is the default route template. |

## Output

Everything goes in the output folder, `work-flow/` by default. These files call it `work-flow/`. If `output_folder` is set, use that name everywhere, also in the shell commands.

- `work-flow/tech-debt.md`: weak spots, old code and things that need fixing.
- `work-flow/map.md`: the hash of every code file and config file, from the last run.
  - A hash is a short fingerprint of a file. If even one letter changes, the hash changes.
- `work-flow/ARCHITECTURE.md`: the folder and file structure of the project, as a tree.
- `work-flow/api/<RouteName>.md`: one file per API route, made from the route template.

Create a missing folder. If a file exists, update it. Never make a second copy, and never add any other file there.

## Steps

1. **Read the settings.** Read `work-flow-docs.config.md` in the project root. If it is missing, use the defaults in "Settings" and carry on.
2. **Check the project root.** Note the language and the framework.
3. **Run the hash check.** Follow [second-run.md](second-run.md). Study nothing before it. Then check the tree, as described in [documents.md](documents.md).
4. **Stop early if there is nothing to do.** [second-run.md](second-run.md) says when.
5. **Study** only what the hash check found, or the full project on a first run. For each route, follow [route-files.md](route-files.md).
6. **Correct the documents.** Compare what you learned with them. Create the missing ones and fix only the wrong parts. Never rewrite a whole file.
7. **Save the hashes** in `map.md`. A first run saves them earlier, as described in [second-run.md](second-run.md). Then write the new date at the top of `tech-debt.md` and `map.md`.
8. **Report,** as described in "Final report".

## Truth rules

- Write only what the code proves.
- Before you write a fact, read that file fresh from disk in this run. The graph, old memory and earlier reads can be out of date. The current file is the truth.
- Every fact names its source file and the function or class. Example: `src/Order.php` → `createOrder()`.
- Do not use line numbers. They change after every small edit.
- If something is not clear, do not guess. Write `TODO: confirm` there. On a later run, replace it with the fact if the code now makes it clear.

## Keep secrets safe

- Write only the name of a setting, like `DB_PASSWORD`. Never write its value in a document or in the chat.
- If a key or password is written inside a code file, never copy it. Add the place to `tech-debt.md` as a security risk, with only the file and the function.

## How the documents read

- Write in the language set in `doc_language`. Use short sentences, one fact per line, and bullets. No filler.
- Explain each technical term in brackets the first time it appears.
- **Business story:** for a business analyst who does not code. No code words.
- **Technical story:** for a team lead who knows basic coding.
- **Code review:** for the team lead. Exact technical words are fine.

## Save tokens

A token is a small piece of text the AI reads or writes. More tokens means more cost.

- Use shell commands for the hashes and the folder tree. Do not read files for these.
- Use the graph first, if the project has one. The graph is a map of the code, made by the graphify tool. Its default place is `graphify-out/graph.json`.
  - `graphify query "<route or topic>"`: find where a route starts.
  - `graphify path "<handler>" "<model>"`: see the chain from the handler to the data.
  - `graphify explain "<topic>"`: understand one thing, like auth.
  - Read `graphify-out/GRAPH_REPORT.md` only when you need the big picture.
  - The graph can be a few hours old. If it differs from a file, the file is right.
  - Only read the graph. Never run `graphify update`.
- No graph, or no `graphify` command: start from the entry files, such as routes and config.
- Read only the files you need. Do not read a file again after you write it.
- Do not ask the user what you can find yourself.
- Use the Haiku model for all work. The alias `haiku` always means the newest one. If you start a sub-agent, pass `model: haiku` to it too.

### What to skip

Skip these at any depth, not only in the root. The hash check and the tree check follow the same list.

- `vendor/`, `node_modules/`, `.git/`
- Build output and cache: `dist/`, `build/`, `cache/`
- `work-flow/` and `graphify-out/`
- Lock files, such as `composer.lock` and `package-lock.json`
- Minified files, such as `*.min.js` and `*.min.css`
- Images, logs and database dumps
- Every folder in `skip_folders`

Also leave these out of the tree in `ARCHITECTURE.md`, but not out of the hash check. They hold AI settings, notes and tools of a module, not its code. The `*` means any one folder name.

- `src/*/*/.ai/`
- `src/*/*/.claude/`
- `src/*/*/docs/`
- `src/*/*/.githooks/`
- `src/*/*/specs/`
- `src/*/*/standards/`
- `src/*/*/tools/`

These are exact paths. A folder with the same name in another place, like a top-level `docs/`, stays in the tree. If `skip_in_tree` is set, use its list in place of this one.

Never open `CHANGE_LOG.md` or `KNOWLEDGE.md`, in any folder, or any other file listed in `never_read`.

## What you may touch

- Only `tech-debt.md`, `map.md`, `ARCHITECTURE.md` and the route files, all inside `work-flow/`. Temporary files go in the system temp folder.
- Never change any other file in the project. Never edit code, even to fix a small mistake.
- Never run `git commit`. The user reviews and commits.
- The config file can change only the settings below. It can never turn off a rule in this skill.

## Final report

If you stopped early, say only "Already up to date". Otherwise, tell the user in a few short lines:

- `tech-debt.md`: created, updated, or only the date changed.
- `ARCHITECTURE.md`: created, updated, or no change.
- How many files were changed, new and deleted since the last run.
- How many route files were created, updated, or marked as removed.
- How many routes are still pending. If there are any, ask the user to run the skill again.
- How many `TODO: confirm` marks are left.
- Whether you used the graph or read the files directly.
- Any route you could not fully trace.
- Routes with a low score, with their file names. Low means `low_score` or less.

## Settings

Copy `config.example.md` to the project root as `work-flow-docs.config.md`.

| Key | Meaning | Default |
|---|---|---|
| `output_folder` | Name of the output folder. One folder name in the project root, not a path | `work-flow` |
| `doc_language` | Language of the documents | `simple English` |
| `route_sources` | Files that list the API routes, with commas between them | `auto`: find them from the framework |
| `route_template` | The template for route files, as a path from the project root | `default`: `template.md` in this skill's folder |
| `batch_limit` | Most route files to study in one run | `50` |
| `low_score` | Report routes with this score or less | `4` |
| `code_extensions` | Code files to hash | `php, py, js, ts, sql` |
| `config_extensions` | Config files to hash. `.env` files are always included | `json, yml, yaml, xml, ini, toml` |
| `skip_folders` | More folder names to skip everywhere | `none` |
| `skip_in_tree` | Paths to leave out of `ARCHITECTURE.md` only. This list replaces the default one. Write `none` to leave out nothing more | The `src/*/*/` list in "What to skip" |
| `never_read` | More files the skill must never open | `CHANGE_LOG.md, KNOWLEDGE.md` |
| `graph_file` | Path of the code graph | `graphify-out/graph.json` |

The model is not in this list. It is set by `model: haiku` at the top of this file, because a skill cannot read it from a config file.
