# Contributing

Thank you for your help.

## Report a bug or share an idea

Open an [issue](https://github.com/akglibrary/AI-workspace/issues). For a bug, include:

- the skill or command you used, and what you typed
- what you expected and what happened
- your operating system and Claude Code version

Remove private details, such as client names, passwords and keys. For a security problem, follow [SECURITY.md](SECURITY.md).

## Send a change

1. For a new item or a big change, open an issue first.
2. Fork the repo and create a branch.
3. Make the change, run `bash link.sh` and try the item in a real project.
4. Open a pull request. Say what changed, why, and how you tested it.

Keep each pull request to one topic.

## Rules for every item

- **Works in any project:** do not write a project name, path, URL or database name in an item.
- **Settings in a config file:** the item reads `<item-name>.config.md` from the project root. Without this file, it uses safe defaults.
- **Template:** each item has a `config.example.md` in its own folder. Each setting is one line: `- **key:** value`.
- **Documented:** the item lists every setting with its meaning and default.
- **No secrets:** never add passwords, keys or tokens.
- **Simple English:** use short sentences in instructions and code comments.

## Where files go

| Type | Place |
|---|---|
| Skill | `.claude/skills/<name>/SKILL.md` |
| Command | `.claude/commands/<name>.md` |
| Agent | `.claude/agents/<name>.md` |
| Hook | `.claude/hooks/` |

When you add an item, also add it to the tables in [README.md](README.md).
