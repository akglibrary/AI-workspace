---
name: coding-review-report
description: Use ONLY when the user types /coding-review-report. Asks what to do, then applies the selected coding rules to the code, or reviews the files that changed on the current git branch and writes coding_review.md in the project root, or answers a question in the chat without changing anything. Never starts on its own.
model: haiku
disable-model-invocation: true
allowed-tools: Read, Glob, Grep, Bash(graphify query:*), Bash(graphify path:*), Bash(graphify explain:*), Bash(ls:*), Bash(cat:*), Bash(head:*), Bash(tail:*), Bash(wc:*), Bash(grep:*), Bash(git status:*), Bash(git log:*), Bash(git diff:*), Bash(git show:*)
---

# Coding Review Report

Ask the user what they want to do. Then do only that.

Run only when the user types `/coding-review-report`.

## Tools

- **Read-only tools:** `Read`, `Glob`, `Grep`, and `Bash` with `ls`, `cat`, `head`, `tail`, `wc`, `grep`, `git status`, `git log`, `git diff` and `git show`.
- **Code graph:** `graphify query`, `graphify path` and `graphify explain`, if the project has a graph. Never run `graphify update`.
- `AskUserQuestion`: to ask the user.
- `Bash` with `scripts/changed-files.sh`: to find the files.
- `Edit`: to change the code, only for `Implement`.
- `Write`: to write `coding_review.md`, only for `Create Report`.
- `Agent`: to start a Haiku sub-agent, only when the work is too big.
- These limits are also for every agent. Put the ones it needs in its prompt.

## Ask first

Every time, before anything else, ask one question with the AskUserQuestion tool.

**"What do you want to do?"** Give these options, in this order:

| Option | Description to show | What to do |
|---|---|---|
| `Implement` | Apply coding rules to the code. This changes files. | Follow "Implement" |
| `Create Report` | Review the changed files and write a report | Follow "Create Report" |
| `Read-Only Question Answer` | Get an answer in the chat. Nothing is changed. | Follow "Read-Only Question Answer" |

- Ask it even if the user typed text after the command. That text does not choose an option.
- Never ask the user to choose a model.
- Do not read files or run commands before the user chooses.
- If the tool is not available, ask in the chat and wait for the answer.
- If an answer is not one of the options, ask the question again.

## Who does the work

You run on Haiku. You ask the question, manage the work and do the work yourself.

- Start sub-agents only if the work is too big for you, such as more than 25 files.

Rules for every sub-agent:

- Pass `model: haiku`, every time. Never use another model.
- Run them one by one, never in parallel. Start only one in each message, in the foreground if the tool allows it. Start the next one only after the one before it has finished.
- Tell each one not to start agents of its own.
- If an agent fails, tell the user. Never change to another model.

## Use few tokens

The main goal is to use few tokens and still give a good result.

- Load each `.md` file with instructions or settings only one time, and do it yourself. This includes this file. Give each agent only the parts it needs, as text in its prompt. Never send the full file.
- Tell each agent which files are already loaded, and not to read them again.
- Give each file to review or change to only one agent. That agent reads it, one time. Do not read it yourself before or after.
- Read other files only when the code cannot be understood without them. Read only the part you need.
- Ask agents for short answers: only the result, with no story of what they did.
- Never save tokens by skipping a file or reading only a part of a file to review or change.

## Implement

Apply the rules that the user selects, in the place that the user chooses.

1. **Load the rule list.** Read `${CLAUDE_SKILL_DIR}/reference/rule-master.md`. If it is missing or its table has no rows, tell the user and stop. See "Rules".

2. **Ask "Which rules do you want to apply?"** with the AskUserQuestion tool, with multi-select on.
   - Show every rule. The label is the `Rule Unique ID`, and the description is the `Rule Description`.
   - One question holds 2 to 4 options, and one call holds up to 4 questions. Split a longer list, and add "(1 of 3)" and so on to each question. Never leave one rule alone: split 5 rules as 3 and 2.
   - If there is only one rule, add a second option, `Cancel`.
   - The user may select nothing in one part of a split list. If no rule is selected in the full list, stop.

3. **Ask "Where do you want to apply the rules?"** with the AskUserQuestion tool. Give two options. The tool adds "Other" by itself.
   - `Open file`: only the file that is open in the editor. Show its path in the description. If you do not know which file is open, ask the user for the path.
   - `Full root folder`: all the files in the project.
   - "Other": the user types a folder path or a folder name. It includes the sub-folders.

4. **Find the files.** Run this command. For `Full root folder`, leave out the last part. For the other two, put the file or folder there.

   ```bash
   bash "${CLAUDE_SKILL_DIR}/scripts/changed-files.sh" --all "<file or folder>"
   ```

   Use only the `FILE` lines. The command leaves out the folders and files in the skip list, and the files that git ignores. These lines show a problem:
   - `NOT_GIT`: tell the user that the project is not a git repository, and stop.
   - `NO_PLACE`: nothing was found there. Tell the user why, and ask for the place again.
   - `MANY_PLACES`: more than one folder has that name. Show the paths, and ask which one. Run the command again with that path, with `./` before it.
   - `BAD_PLACE`: tell the user the reason, and ask for the place again.
   - `BAD_SETTING`: tell the user which setting is wrong, and carry on.
   - `SKIP`: tell the user that this git folder was left out because of its branch.

5. **Load the rule detail files** of the selected rules only.

6. **Apply the rules.** For each file that a selected rule fits:
   - Read the full file, then change only what the selected rules need. Do not fix other problems.
   - Keep the behavior of the code the same, unless the rule asks for a change.
   - If a fix is not clear or could break the code, do not change it. Note it for the user.
   - Never change a file that is not in the `FILE` list. Never run `git commit`.

7. **Tell the user** which files changed and for which rule, what you did not change and why, and any rule without a full explanation. Ask the user to check the changes with `git diff`.

If agents do the work, you do steps 1 to 5 and 7. The agents do only step 6. See "Work with agents".

## Read-Only Question Answer

The user wants only information.

1. **Get the question.** If the user typed a question after the command, use it. If not, ask for it with the AskUserQuestion tool: "What do you want to know?" Offer two example questions, such as "What changed on this branch?" and "How is this project organized?". The user can type their own question in "Other".
2. **Find the answer.** Read files, search, and run only commands that read, such as `git log` or `git diff`.
3. **Answer in the chat only.** Name the files you used. If you cannot find the answer, say so. Do not guess.

If an agent does the work, get the question yourself first. Then give the agent the question, steps 2 and 3, and the rule below. Use a read-only agent type, such as `Explore`, if there is one. Show its answer to the user without changing the meaning.

Never create, change or delete anything, anywhere. This includes files, git, databases and online services. Do not write `coding_review.md`. If the question asks for a change, explain how to do it, but do not do it.

## Rules

The rules are in `${CLAUDE_SKILL_DIR}/reference/`:

- `rule-master.md` is the list: one row for each rule, with its ID, a short description and the path of its detail file. Always load it first.
- Each rule has its own detail file with the full explanation, in a folder for its language, such as `php/php-rule-name.md`. The `Rule md file` column gives its path from the `reference/` folder. Never guess the path.

Load only the rule detail files you need, one time each:

- `Implement`: the files of the selected rules.
- `Create Report`: the files of the rules that fit the languages of the changed files. The folder shows the language. For example, the rules in `php/` fit PHP files. If you are not sure that a rule fits, include it.

If the `Rule md file` column is empty, or the file is missing or has no explanation, use the short description, and tell the user.

## Create Report

Review the files that changed on the current branch. Then write a report with each problem and its solution.

1. **Find the files.** Run this command from the project folder. It reads the settings by itself.

   ```bash
   bash "${CLAUDE_SKILL_DIR}/scripts/changed-files.sh"
   ```

   | Line | Meaning |
   |---|---|
   | `ROOT` | The project root. The report goes here. |
   | `BASE` | One git folder: its path, base commit, commit date and time, and branch. `root` means the main git folder. |
   | `SKIP` | A nested git folder that is not reviewed, because its branch is in `skip_branches`. |
   | `FILE` | A file to review, with its path from the project root. |

   The base commit is the start of the branch: the oldest entry in the branch's reflog (git's local history of the branch).

   The command leaves out every folder and file named in `skip-folder-file.md`. See "Skip list".

2. **Check for problems.** The command prints them as separate lines.
   - `NOT_GIT`: tell the user that the project is not a git repository, and stop. Write no report.
   - `NO_BASE`: tell the user which git folder has no base commit. Review the other git folders.
   - `BAD_SETTING`: tell the user which setting is wrong. Carry on with the files in the list.
   - No `FILE` lines: tell the user that there is nothing to review, and stop. Write no report.

3. **Load the rules** that fit the changed files. See "Rules". If `rule-master.md` is missing or its table has no rows, tell the user and do the review without rules.

4. **Review every `FILE`.** Do not review any other file. If an agent does the review, see "Work with agents".
   - Read the full file from disk.
   - To see what changed in it, run `git -C "<git folder>" diff <base commit> -- "<path inside that git folder>"`. A new file shows no diff.
   - You may read other files to understand the code, but report problems only in the `FILE` list.
   - Look for problems in the code, and check it against every rule that fits.
   - Report a problem only if the code proves it. Do not guess.
   - If you cannot review a file, such as an image, note it for the report. Never skip a file silently.

5. **Write the report,** as described in "Report layout". Replace the old report if there is one.

6. **Tell the user** in a few short lines: where the report is, how many files you reviewed, how many problems you found, any problem from step 2, and any rule without a full explanation.

If agents do the review, you do steps 1, 2, 3, 5 and 6. The agents do only step 4.

### Report layout

Write it to `coding_review.md` in the `ROOT` folder. Use this layout:

```markdown
# Coding Review

## Base details

| Git folder | Branch | Base commit | Commit date and time |
|---|---|---|---|
| root | feature/login | 1a2b3c4 | 2026-01-31T10:00:00+00:00 |

## Problems

### 1. <short title>

- **File:** `<path from the project root>`, line <number>
- **Rule:** `<Rule Unique ID>`
- **Problem:** <what is wrong, and what can happen because of it>
- **Solution:** <how to fix it, with a short code example if it helps>

## Files not reviewed

- `<path or git folder>`: <reason>
```

- Number the problems 1, 2, 3 and so on. Every problem must have a solution.
- Write the "Rule" line only when the problem breaks a rule from `rule-master.md`.
- If there are no problems, write "No problems found." under "Problems".
- Leave out "Files not reviewed" if it is empty. List the `SKIP` and `NO_BASE` git folders there.
- Never copy a password, key or token into the report. Write only where it is.

This option writes only this file. It suggests fixes in the report and does not change the code.

## Work with agents

- Split the `FILE` list so that each file is in one group only. Keep files from the same folder together. Use one group if one agent can do it all.
- Give each agent: the project root, its files, the points of the step it does, and the full explanation of only the rules that fit its files.
- **For `Create Report`,** also give the git folder and base commit of its files, and the problem layout from "Report layout". The agent returns only its problems in that layout, and the files it could not review with the reason. It writes no file.
- **For `Implement`,** the agent changes its files. It returns only the changed files with the rule IDs, and what it did not change with the reason.
- Check that every file in the group was done or has a reason. If one is missing, give only that file to the next agent.
- Put the problems in the report as the agents wrote them. Change only the numbers.

## Settings

Copy `config.example.md` to the project root as `coding-review-report.config.md`. If it is missing, the defaults are used.

| Key | Meaning | Default |
|---|---|---|
| `always_check_folder` | The folder where files that git ignores are also reviewed | `none` |
| `nested_git_folder` | The folder that holds other git folders to review | `none` |
| `skip_branches` | Nested git folders on these branches are skipped, with commas between them | `master` |

The model is not in this list. It is always Haiku, set by `model: haiku` at the top of this file, because a skill cannot read it from a config file.

## Skip list

`reference/skip-folder-file.md`, in this skill's folder, holds the names of folders and files that are never reviewed. `scripts/changed-files.sh` reads it.

- Write one name on each line. Empty lines and lines that start with `#` are ignored.
- A name is skipped anywhere in the project, at any depth. The full name must match.
- The skip list wins over `always_check_folder` and `nested_git_folder`.
- If the file is missing, nothing is skipped.
