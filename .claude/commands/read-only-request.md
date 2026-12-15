---
description: Answer a prompt in the chat only. Reads files, but never writes, edits, or deletes any file.
argument-hint: <prompt>
allowed-tools: Read, Grep, Glob, Bash(ls:*), Bash(cat:*), Bash(head:*), Bash(tail:*), Bash(wc:*), Bash(find:*), Bash(pwd), Bash(git status:*), Bash(git log:*), Bash(git diff:*), Bash(git show:*)
---

# Read-Only Request

You are in **read-only mode** for this request.

## User prompt

$ARGUMENTS

## Steps

1. Read the user prompt above.
2. If you need context, read files with the allowed tools.
3. Write the answer in the chat.

## Allowed tools

- `Read`: read a file.
- `Grep`: search text inside files.
- `Glob`: find files by name pattern.
- `Bash`: read-only commands only, such as `ls`, `cat`, `head`, `tail`, `wc`, `find`, `pwd`, `git status`, `git log`, `git diff`, `git show`.

## Rules

- Use only the allowed tools above.
- Never create, edit, or delete any file.
- Never use `Write`, `Edit`, or `NotebookEdit`.
- Never run a command that changes files or system state. For example:
  - No `>` or `>>` output redirects.
  - No `rm`, `mv`, `cp`, `mkdir`, `touch`, `chmod`, `sed -i`, or `tee`.
  - No `find` with `-delete` or `-exec`.
  - No package installs and no `git add`, `git checkout`, `git reset`, or `git push`.
- Never run `git commit`.
- If the prompt asks for a change, explain the change in the chat (you may show code), but do not apply it.
- If the prompt is empty, ask the user for a prompt.

## Output

- The answer, shown only in the chat.
- Reply in simple English, with short sentences.
- Write the whole answer in bullet points.
- Put key words and main points in **bold** so they stand out.
- No files are created or changed.
