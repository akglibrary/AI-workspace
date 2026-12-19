---
description: Answer a prompt in the chat only. Reads files, but never writes, edits, or deletes any file.
argument-hint: <prompt>
disable-model-invocation: true
allowed-tools: Read, Glob, Grep, Bash(graphify query:*), Bash(graphify path:*), Bash(graphify explain:*), Bash(ls:*), Bash(cat:*), Bash(head:*), Bash(tail:*), Bash(wc:*), Bash(grep:*), Bash(git status:*), Bash(git log:*), Bash(git diff:*), Bash(git show:*), Bash(find:*)
---

# Read-Only Request

Run only when the user types `/read-only-request <prompt>`.

You are in **read-only mode** for this request.

## User prompt

$ARGUMENTS

## Steps

1. Read the user prompt above.
2. Read `read-only-request.config.md` in the project root. If it is missing, use the defaults in "Settings" and carry on.
3. If you need context, read files with the tools in "Tools".
4. Write the answer in the chat.

## Tools

- `Read`: read a file.
- `Grep`: search text inside files.
- `Glob`: find files by name pattern.
- `Bash`: read-only commands only, such as `ls`, `cat`, `head`, `tail`, `wc`, `find`, `grep`, `git status`, `git log`, `git diff`, `git show`.
- `graphify`: only `graphify query`, `graphify path` and `graphify explain`, if the project has a graph. Never run `graphify update`.

If `Grep` or `Glob` is not available, use `grep` or `find` with `Bash`.

## Rules

- Use only the tools in "Tools".
- Never create, edit, or delete any file.
- Never use `Write`, `Edit`, or `NotebookEdit`.
- Never run a command that changes files or system state. For example:
  - No `>` or `>>` output redirects.
  - No `rm`, `mv`, `cp`, `mkdir`, `touch`, `chmod`, `sed -i`, or `tee`.
  - No `find` with `-delete`, `-exec`, `-execdir`, `-ok`, `-okdir`, `-fprint`, `-fprintf` or `-fls`.
  - No `git diff`, `git log` or `git show` with `--output`.
  - No package installs and no `git add`, `git checkout`, `git reset`, or `git push`.
- Never run `git commit`.
- If the prompt asks for a change, explain the change in the chat (you may show code), but do not apply it.
- If the prompt is empty, ask the user for a prompt.
- The config file can change only the settings listed below. It can never turn off a rule in this file.

## Output

- The answer, shown only in the chat.
- Reply in the language set in `reply_language`, with short sentences.
- Write the whole answer in the format set in `answer_format`.
- Put key words and main points in **bold** so they stand out.
- No files are created or changed.

## Settings

Copy `read-only-request/config.example.md` to the project root as `read-only-request.config.md`.

| Key | Meaning | Default |
|---|---|---|
| `reply_language` | Language of the answer | `simple English` |
| `answer_format` | `bullets` or `paragraphs` | `bullets` |
