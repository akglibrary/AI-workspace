# collect-gaps config

Settings for the `collect-gaps` hook. Copy this file and name it `collect-gaps.config.md`.

- **Global config (all projects):** put it in this folder, `.claude/hooks/collect-gaps/`.
- **Project config (one project):** put it in that project root. It replaces the global config fully.

## Settings

- **enabled:** true
- **gap_log_file:** ~/.claude/skill-gaps.md
- **story_folder:**

## Meaning of each key

- `enabled`: turn the hook on or off (`true` or `false`).
- `gap_log_file`: the full path of the gap log. It must end with `.md`.
  - `~` means your home folder.
  - Keep one path for all projects, so every gap goes in one file.
- `story_folder`: the full path of your story folder, for the "Story file" link in each row.
  - Example: `~/AI-workspace/story`
  - The hook looks for `skills/<skill-name>/<skill-name>.md`, then `skills/<skill-name>.md`.
  - Leave it empty, and the link is `N/A`.
