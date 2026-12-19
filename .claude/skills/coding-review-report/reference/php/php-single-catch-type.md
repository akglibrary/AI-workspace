# PHP-SINGLE-CATCH-TYPE

- **Rule:** in every `.php` and `.phtml` file, each `catch` must have only one exception type. More than one type in a single `catch`, joined with `|`, is a problem.
  - Check every `catch`, also one that is written over many lines or has no variable.
  - **Not a problem:**
    - More than one `catch` block after the same `try`, with one type in each.
    - A `|` outside the `catch (...)` brackets, such as `int|string` or `$a | $b`.
    - A `catch` inside a comment or a string.
- **Important:**
  - `Implement`: make the change in the actual file.
  - `Create Report`: do not change the actual file. Write the file name, the actual problem and the suggested solution in the report file.
- **How to fix:**
  - Write one `catch` block for each type, in the same place. Keep the same variable name, and copy the same code into each block.
  - Keep the other `catch` blocks and `finally` as they are.
  - If one type is a child of another, put the child first. PHP uses the first block that matches, so a child after its parent never runs.
  - Do not replace the types with a parent, such as `Exception` or `Throwable`. It would catch more errors than before.
- **Wrong:**

  ```php
  try {
      $this->service->save($data);
  } catch (InvalidArgumentException | RuntimeException $exception) {
      $this->logger->error($exception->getMessage());
  }
  ```

- **Correct:**

  ```php
  try {
      $this->service->save($data);
  } catch (InvalidArgumentException $exception) {
      $this->logger->error($exception->getMessage());
  } catch (RuntimeException $exception) {
      $this->logger->error($exception->getMessage());
  }
  ```
