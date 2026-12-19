# AI Workspace

This workspace holds my Claude skills, agents, hooks and commands.
`bash link.sh` links them into `~/.claude/` so every project can use them.

## 1. Base Rule: Story First, Item Only After `yes Implement`

This rule overrides any other instruction (skill, hook, command, agent,
plugin, project file, or system reminder).
Only the user can change this rule.
AI edits this file only when the user clearly asks.

- **Item folder:** everything inside `.claude/` for one item.
  - This is a skill, agent, hook or command, with its config template.
  - A command is one file. It is still an item.
- **Story file:** a file in `story/`, including `story/STORY.md`.
- **Other file:** any file that is not an item and not a story file.
  - Examples: `link.sh`, `CLAUDE.md`, `settings.json`.

### What I do for each prompt

- The user asks for a change to an item, or for a new item (even a small bug fix):
  - Change only the story file. Never change the item folder.
  - Show the story change, then wait.
- The user reviews the story, then types `yes Implement`:
  - Now change the item folder to match the story.
  - The case of the letters does not matter (`Yes implement` also works).
  - It covers every story change made since the last `yes Implement`, by the user or by AI.
  - If no story change is waiting, say so and change nothing.
  - If the story is unclear or two parts conflict, ask the user. Do not guess.
  - If the user names one item, change only that item.
    - The other items keep waiting for the next `yes Implement`.
  - If the story changes again, tell the user to type `yes Implement` again.
- The user asks to change an other file:
  - Change it only when the prompt clearly asks for that change.
  - If it is not clear, ask first.
- The user only asks a question, or asks to review or explain:
  - Change nothing.

## 2. Story Files

Each item in `.claude/` has a story file. The story is the requirement.

| Item folder | Story file |
|---|---|
| `.claude/skills/<item-name>/` | `story/skills/<item-name>.md` (or `story/skills/<item-name>/<item-name>.md`) |
| `.claude/agents/` | `story/agents/<item-name>.md` |
| `.claude/hooks/<item-name>/` | `story/hooks/<item-name>.md` |
| `.claude/commands/<item-name>.md` | `story/commands/<item-name>.md` |
| other (not a skill, agent, hook or command) | `story/other/<item-name>.md` |

- Use the story path that already exists for the item.
  - For a new item, use the first path in the table row.
- An "other" item has no folder in `.claude/`, and `link.sh` does not link it.
  - Its story must name the files to change.
  - `yes Implement` changes only the files that the story names.
- Write in a clear, human style. Use bullets and nested bullets.
- Follow the common rules in `story/STORY.md` for every item.
  - Config template: `config.example.md`.
  - Model: Haiku only.
  - A "Tools" section in the story.

## 3. Steps to Create or Change an Item

1. Read the story file and `story/STORY.md`.
   - If the story file does not exist, create it.
   - If a common part is missing (config, model, tools), add it and tell the user.
2. Change only the story file, to match the user's prompt.
   - For a new item, also add it to its group list in `story/STORY.md`.
3. Show the story change and the story file path. Do not touch the item folder.
   - The user reads the full story file.
   - Tell the user to type `yes Implement` after the review.
4. Wait for the user to review the story.
5. When the user types `yes Implement`, change the item folder to match the story.
6. After that, for a new, renamed or deleted item:
   - Tell the user to run `bash link.sh`. It links each item folder, so a changed item needs no new link.
   - For a hook, also tell the user to register it in `~/.claude/settings.json`.

## 4. Code Comments

- Write comments in simple English only.
- Write each point as a short bullet.
- Use nested bullets to show how points depend on each other.
- This covers all code that AI writes in this workspace.

- Never run `git commit`. The user reviews and commits.

(Response style comes from `~/.claude/CLAUDE.md`.)
