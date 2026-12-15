# Story

> **Rules:**
> - Only humans write in this file.
> - AI can read this file, but AI must not write to it or change it.
> - AI can write to this file only when the user specifically passes `@STORY.md write`.
>   When that happens, AI must write in a clear, human style and use bullet points.

## About This Workspace

- This is my full AI collection workspace.
- It holds many AI tools:
  - Skills
  - Agents
  - Commands
  - Other helper items
- All requirements live in this one file (`STORY.md`).
- Each requirement has its own section.
- I do not make a separate file for each requirement.

## How to Add a Requirement

- Find the right group below: Skills, Agents, Commands, Hooks, or Other.
- Add a new section under that group, with the item name as the heading.
- Write the requirement with bullet points:
  - **Goal:** what the item must do.
  - **When to use:** when it should run.
  - **Rules:** what it must do and what it must never do.
  - **Output:** what it creates or returns.

## Common Rules for Every Item

- These rules apply when creating any skill, command, agent, hook, or other item.
- **Write in published mode:**
  - Write every item as if it will be shared publicly.
  - Anyone should be able to install and use it in any project.
- **No project dependency:**
  - Never hard-code a project name, path, URL, database name, or team detail.
  - Never depend on files, code, or folders of one specific project.
- **Make everything configurable:**
  - Keep all project-specific values in a local config file.
  - The item must read its values from this config file.
  - If a value is missing, the item must use a safe default or ask the user.
- **Config file format:**
  - **Type:** Markdown file (`.md`).
  - **File name:** `<item-name>.config.md`
    - Example: `read-only-request.config.md`
  - **Location:** in the root folder of the project that uses the item.
    - Example: `<project-root>/read-only-request.config.md`
    - The item must look for its config file only in the project root.
  - **Template:** each item ships with a template file named `config.example.md`.
    - The template sits next to the item, in the item's own folder.
    - The user copies the template to the project root, renames it to `<item-name>.config.md`, and fills in the values.
  - **Layout inside the file:**
    - A short title and a one-line note about the item.
    - One `## Settings` section with one bullet per value.
    - Each bullet uses the form: `- **key:** value`
    - Example:
      - `- **project_path:** /path/to/project`
      - `- **output_folder:** docs/api`
      - `- **language:** PHP`
  - **Rules for the config file:**
    - Never put passwords, API keys, or tokens in this file.
    - Keep key names in lowercase with underscores (`snake_case`).
    - Keep one config file per item.
- **Document the settings:**
  - Each item must list every config key it needs.
  - For each key, give a short meaning and a default value.

## Skills

- Location: `.claude/skills/`
- No skills yet.

## Agents

- Location: `.claude/agents/`
- No agents yet.

## Commands

- Location: `.claude/commands/`

### read-only-REQUEST

- **Goal:**
  - Read the user's prompt.
  - Return the answer in the chat only.
- **When to use:**
  - Only when the user types `/read-only-request <prompt>`.
- **Allowed tools:**
  - Read
  - Grep
  - Glob
  - Bash (read-only commands only, such as `ls`, `cat`, `find`, `git status`, `git log`)
- **Rules:**
  - It may read files to answer the prompt.
  - It must use only the allowed tools above.
  - It must never create, edit, or delete any file.
  - It must never run commands that change files or system state.
  - It must never run `git commit`.
  - If the prompt asks for a change, explain the change in the chat, but do not apply it.
- **Output:**
  - The answer, shown only in the chat.
  - The answer is written in bullet points.
  - Key words and main points are in **bold** so they stand out.
  - No files are created or changed.

## Hooks

- Location: `.claude/hooks/`
- Hook scripts live in this folder.
- Each hook must also be registered in `.claude/settings.json`.
- No hooks yet.

## Other

- Requirements that do not fit in the groups above.
- No items yet.
