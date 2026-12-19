# Rule Master

All the rules for the `coding-review-report` skill. Add one row for each rule. The full explanation goes in the rule's own detail file.

- **Rule Unique ID:** upper case, with `-` in place of each space, such as `PHP-RULE-NAME`. Every ID must be different.
- **Rule Description:** what the code must follow, in 25 words or less.
- **Rule md file:** the path of the detail file, from this folder, such as `php/php-rule-name.md`. Use one folder for each language, such as `php/`, `python/`, `angular/`, `javascript/` or `mysql/`.

Each detail file has only one rule. Use this layout. Every PHP rule must have the "Important" point, with the same text:

```markdown
# PHP-RULE-NAME

- **Rule:** the full explanation.
- **Important:**
  - `Implement`: make the change in the actual file.
  - `Create Report`: do not change the actual file. Write the file name, the actual problem and the suggested solution in the report file.
- **How to fix:** how to change the code.
- **Wrong:** a short code example, if it helps.
- **Correct:** the same example after the fix.
```

| Rule Unique ID | Rule Description | Rule md file |
|---|---|---|
| `PHP-DECLARE-STRICT-TYPES` | Every `.php` and `.phtml` file must have `declare(strict_types=1);` as its first PHP statement. | `php/php-declare-strict-types.md` |
| `PHP-READONLY-PROPERTY` | In `.php` and `.phtml` files, a class property that is set only once, in the constructor, and never changes must be `readonly`. | `php/php-readonly-property.md` |
| `PHP-SINGLE-CATCH-TYPE` | In `.php` and `.phtml` files, each `catch` must have only one exception type. Never join types with `\|`. | `php/php-single-catch-type.md` |
