# AI Workspace

Skills and commands for [Claude Code](https://claude.com/claude-code). Install them once and use them in every project.

## What is inside

| Name | What it does | Starts when |
|---|---|---|
| [`/mail-writer`](.claude/skills/mail-writer/SKILL.md) | Turns rough notes in Hindi, Hinglish or English into a professional work mail, in English and Hindi. It never sends the mail. | You type the command or ask for a work mail |
| [`/translator-sentence`](.claude/skills/translator-sentence/SKILL.md) | Translates between Hindi, Hinglish and English. Code, names and tech words stay unchanged. | You type the command or ask for a translation |
| [`/work-flow-docs`](.claude/skills/work-flow-docs/SKILL.md) | Studies a project and writes its documents: architecture, tech debt and one file for each API route. | You type the command |
| [`/read-only-request`](.claude/commands/read-only-request.md) | Answers a prompt in the chat and is told never to change a file. | You type the command |
| [`/story-cleanup`](.claude/commands/story-cleanup.md) | Improves the requirement files in your `story/` folder and removes useless content. It asks you before every change. | You type the command |
| [`/coding-review-report`](.claude/skills/coding-review-report/SKILL.md) | Reviews the files changed on your branch and writes a report. **In progress,** see [Known limits](#known-limits). | You type the command |

## Requirements

- [Claude Code](https://claude.com/claude-code)
- Git
- Bash, on Linux or macOS. On Windows, use WSL.

Tested on Linux only.

## Install

```bash
git clone https://github.com/akglibrary/AI-workspace.git
cd AI-workspace
bash link.sh
```

Then start a new Claude Code session.

The script adds links in `~/.claude/` that point to this folder, so keep the folder after the install. It never replaces a file or folder of yours. If an item with the same name already exists, it prints `SKIP`.

## Examples

```text
/mail-writer client ko batana hai ki release kal hoga, testing pending hai
/translator-sentence The server will be down for 10 minutes tonight.
/read-only-request How does the login flow work in this project?
/work-flow-docs
```

## Settings

Every item works without settings. To change the defaults:

1. Open the item's `config.example.md`.
2. Copy it to the root of the project where you use the item.
3. Rename it to `<item-name>.config.md`, such as `mail-writer.config.md`.
4. Change the values.

| Item | Template |
|---|---|
| `mail-writer` | [config](.claude/skills/mail-writer/config.example.md), [mail style](.claude/skills/mail-writer/style.example.md) |
| `translator-sentence` | [config](.claude/skills/translator-sentence/config.example.md) |
| `work-flow-docs` | [config](.claude/skills/work-flow-docs/config.example.md) |
| `read-only-request` | [config](.claude/commands/read-only-request/config.example.md) |
| `story-cleanup` | [config](.claude/commands/story-cleanup/config.example.md) |
| `coding-review-report` | [config](.claude/skills/coding-review-report/config.example.md) |

Never put passwords, API keys or tokens in these files.

## Update

Run this in the `AI-workspace` folder:

```bash
git pull
bash link.sh
```

## Uninstall

Run this in the `AI-workspace` folder. It removes only the links that point to this folder.

```bash
find ~/.claude/commands ~/.claude/agents ~/.claude/skills ~/.claude/hooks \
  -maxdepth 1 -type l -lname "$(pwd -P)/.claude/*" -delete
```

Then you can delete the folder.

## Known limits

`/coding-review-report` is not finished:

- It has only a few PHP rules now. You can add more in [rule-master.md](.claude/skills/coding-review-report/reference/rule-master.md). For other languages, `Create Report` does a review without rules.
- It finds the start of a branch from the local git history (reflog). If you did not create the branch on your own computer, it can miss changed files.
- It does not review folders such as `tests` and `docs`. You can change this in [skip-folder-file.md](.claude/skills/coding-review-report/reference/skip-folder-file.md).

## Contributing

Bug reports and ideas are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first. For security problems, read [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
