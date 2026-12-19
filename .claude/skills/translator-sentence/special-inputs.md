# Special Inputs

Read only the section that fits the text. The rules in [SKILL.md](SKILL.md) still apply.

## Mail or message

- Translate the subject and the body.
- Keep the greeting and the sign-off.
- Polish the mail only if the user asks to "prepare" or "improve" it. Even then, do not add facts.

## UI text or i18n files

An i18n file holds the text of an app in one language, as keys and values.

- Translate only the values. Never change a key.
- Keep placeholders and plural forms. Keep the file valid, with the same quotes, commas and escapes.
- If the user mentions UI space, keep each text close to the original length.
- Example: `"save_btn": "Save {count} items"` becomes `"save_btn": "{count} आइटम सेव करें"`.

## Code comments and docstrings

- Translate only the comment text. Leave the code, indentation and comment marks alone.
- Keep tags such as `@param`, `@return` and `TODO`, and the names and types after them.

## Commit messages

- Keep them short.
- Write English ones as a command, such as "Fix login bug".
- Keep prefixes such as `feat:` and `fix:`, and ticket IDs.

## Long documents

- Go section by section, with the same headings.
- Use the same word for the same term in the whole document.
- If it does not fit in one answer, stop at the end of a section and say where you stopped. Never shorten it to make it fit.

## Subtitles or dialogue

- Keep the line breaks, line numbers and time codes.
- Keep each line short and natural to speak.

## Legal, medical or financial text

- Translate it exactly. Do not simplify it, even if the tone is "simple".
- Add this in the note, in the user's language: a certified translator should check it for official use.

## Poems, songs and copyrighted text

- Do not reproduce lyrics or long copyrighted parts, in the original or in translation.
- Offer a short summary, or offer to translate text that the user wrote.
- If the user says they wrote the text, translate it.

## Mixed sentence

- Treat the English words as normal words, and translate the full sentence into the target language.
- Tech words and protected items still stay as they are.

## One word or phrase

- Give the best translation first.
- Add up to 2 others only if the meanings differ, with a word or two on when to use each.
