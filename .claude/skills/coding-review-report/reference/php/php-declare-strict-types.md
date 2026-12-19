# PHP-DECLARE-STRICT-TYPES

- **Rule:** every `.php` and `.phtml` file must have `declare(strict_types=1);` as its first PHP statement.
  - Only comments may come between `<?php` and this line. It comes before `namespace` and `use`.
  - Nothing may come before the opening `<?php`, not even HTML, a space or an empty line. Only a `#!` line is allowed there.
  - These are problems: the line is missing, it is in the wrong place, or its value is `0`.
  - Spaces do not matter: `declare(strict_types = 1);` is correct.
  - A `.phtml` file with only HTML also needs it. Skip a file that is fully empty.
  - A line inside a comment or a string does not count.
- **Important:**
  - `Implement`: make the change in the actual file.
  - `Create Report`: do not change the actual file. Write the file name, the actual problem and the suggested solution in the report file.
- **How to fix:**
  - If the file starts with `<?php`, add the line after it, and after the file comment if there is one.
  - If a `.phtml` file starts with HTML or `<?=`, add `<?php declare(strict_types=1); ?>` as a new first line.
  - If the line is in the wrong place, move it. If the value is `0`, change it to `1`.
  - Add the line even though PHP then stops converting types by itself in calls from this file. If you see a call that passes a wrong type, such as a string to an `int` parameter, do not change it. Report it, because it can now throw a `TypeError`.
- **Wrong:**

  ```php
  <?php

  namespace App\Service;
  ```

  ```php
  <h1><?= $title ?></h1>
  ```

- **Correct:**

  ```php
  <?php

  declare(strict_types=1);

  namespace App\Service;
  ```

  ```php
  <?php declare(strict_types=1); ?>
  <h1><?= $title ?></h1>
  ```
