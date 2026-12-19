# PHP-READONLY-PROPERTY

- **Rule:** in every `.php` and `.phtml` file, a class property that is set only once, in the constructor, and never changes must be `readonly`. This includes promoted properties, which are written in the constructor's parameter list.
  - **PHP version first:** look at `require.php` in the nearest `composer.json`, one time. Check this rule only if it allows PHP 8.1 or higher and nothing older, such as `^8.1` or `>=8.2`. If not, or if the version is not given, skip the rule and say so once.
  - **It is a problem when all of these are true:**
    - The property has a type, is not `static`, and has no default value. A default value on a promoted property is fine.
    - It is a promoted property, or the constructor sets it only once on each path.
    - Nothing changes it later, inside or outside the class.
  - **These count as a change:**
    - `$this->name = ...` outside the constructor, or a second time inside it.
    - `.=`, `+=`, `++`, `--`, `$this->name[] = ...`, `$this->name['key'] = ...` and `unset($this->name)`.
    - Use by reference: `&$this->name`, `foreach ($this->name as &$item)`, or a function that changes its input, such as `sort($this->name)`.
    - A change on a copy: `$copy = clone $this; $copy->name = ...`.
  - **Where to look for changes:**
    - `private`: this class only. For a trait, also the classes that use it.
    - `protected`: also the child classes.
    - `public`: also the rest of the project. Search for `->name =` and the other changes above.
  - **Not a problem:**
    - Functions, methods, normal variables and normal parameters. PHP does not allow `readonly` there.
    - A property of a `readonly class`.
    - A property that a parent or child class also declares.
    - A property that a library fills after the object is created, such as a database entity.
    - A change inside the object that the property holds. `$this->order->status = 'paid'` does not change `$this->order`.
- **Important:**
  - `Implement`: make the change in the actual file.
  - `Create Report`: do not change the actual file. Write the file name, the actual problem and the suggested solution in the report file.
- **How to fix:**
  - Add `readonly` after `private`, `protected` or `public`. Change nothing else.
  - Do not add it if you are not sure that the property never changes. A later change throws an `Error`. Report it as not changed, with the reason.
- **Wrong:**

  ```php
  class UserService
  {
      private string $table;

      public function __construct(private UserRepository $repository, string $table)
      {
          $this->table = $table;
      }
  }
  ```

- **Correct:**

  ```php
  class UserService
  {
      private readonly string $table;

      public function __construct(private readonly UserRepository $repository, string $table)
      {
          $this->table = $table;
      }
  }
  ```
