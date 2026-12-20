# Route files

A route is one door into the project: one method and one path, like `POST /orders`. Each route gets its own file in `work-flow/api/`. Two routes never share one file.

## Find every route

- If `route_sources` names files, start there. If it is missing or `auto`, start where the framework lists its routes. For example:
  - **Mezzio:** `config/routes.php`, and each module's `ConfigProvider`.
  - **Laravel:** `routes/*.php`.
  - **Express, FastAPI or Flask:** the files that create the app or a router.
- Also check other places that add routes, such as modules and plugins.
- Make one file for every route, within the batch limit in [second-run.md](second-run.md). If a route is not clear, still make its file and mark the unclear parts with `TODO: confirm`.
- If the project has no API routes, make no route files and say so in the report.

## Study each route

Do not guess from the route name. Find the chain from the entry files, then read only the files in it:

1. **Route list:** the method and the path.
2. **Middleware:** code that runs before the main code, like a login check.
3. **Validation:** the checks on the input. Look for a separate class and for checks inside the handler.
4. **Handler:** the code that runs when the route is called. Check how it is built, such as a factory or a dependency setting, to see the real parts it uses.
5. **Service and model:** the code that does the work and talks to the database.
6. **Outside calls:** other systems, such as payment or email.
7. **Response:** what goes back to the caller.

Example for Mezzio: route in `config/routes.php` → middleware pipeline → handler `handle()` → handler factory or `ConfigProvider` → service or model → response.

## Name the file

The name tells the thing and the action, not the raw path. Each word starts with a capital letter, with no spaces.

| Route | File |
|---|---|
| `POST /customers/search` | `CustomerSearch.md` |
| `GET /orders` | `OrderList.md` |
| `POST /orders` | `OrderCreate.md` |
| `GET /orders/{id}` | `OrderView.md` |
| `GET /admin/orders/{id}` | `AdminOrderView.md` |

- If two routes would get the same name, add a word from the path, like `Admin`.
- If one route has two big versions with different inputs or outputs, make one file each, such as `CustomerSearch.md` and `CustomerSearchV1.md`. If a version only passes the call along, keep it in the same file as a short part.
- Check the existing files by their method and path before you create one.

## If the file already exists

- Read it first, then compare it with the real code. On later runs, do this only for routes that changed.
- If nothing is different, leave it alone.
- If something is different, correct only the wrong parts in the same file.
- Never change the `Notes` part. The team writes there by hand.
- If the file was made before the template, see "Old route files".

## The template

Every route file is made from one template. A template is a fixed layout that each file copies.

- Use the file in `route_template`, if it is set. Its path is from the project root.
- If it is not set, or is `default`, use [template.md](template.md) in the same folder as this file.
- Read the template before you create or fix a route file.
- If the template file is missing, tell the user and make no route files.

### Parts and order

- Every file has all the parts of the template, with the same names, numbers and order.
- Never remove a part, never rename it and never change the order.
- If a part, table or field has nothing to say, write `None`, so the reader knows it was not forgotten.
- Replace every `<placeholder>` with a fact from the code.
  - A placeholder is a marked gap, such as `<Module>` or `<resource>`.
  - If the code does not prove the fact, write `TODO: confirm`.
- Keep the empty example rows of a table out of the file. Write one row for each real item, or one row with `None`.

### Template parts with special rules

- **Status:** use `Active`, `Deprecated` or `Removed as of <date>`. Do not use the values in the template.
- **Last Updated:** the date this file last changed.
- **Owner, Related CR/BUG and Version:**
  - On a new file, write `N/A` for Owner and Related CR/BUG, and `v1` for Version.
  - The team fills these by hand. Never change a value the team wrote.
- **Business Rules:** real-world rules, such as "A shipped order cannot be cancelled."
- **Database Impact:** table names, with the operation and the columns or condition.
- **Examples:** build them from the real route. Use only real fields from the code. The values look real but are made up.
  - Write `<host>` and `<token>`. Never write a real host, password, key or token.
- **Notes:** the team writes here by hand.
  - On a new file, write `None`.
  - After that, never touch it.
- **Change Log:** one table row for each run that changes this file.
  - Write the date, the current Version, a short change and `work-flow-docs` in the `By` column.
  - On a new file, the first row says `Initial document`.
  - Never edit or remove old rows.
- **Open Questions:** list every `TODO: confirm` in the file, with its part name.
  - When a `TODO: confirm` is fixed, remove its line from this list.
  - If there is none, write `None`.

### Extra parts

The template has no place for these. Add them at the end, after the last template part, with these numbers:

**12. Business story** (for a business analyst, with no code words)

- **Purpose:** the business need, in one line.
- **What it does:** two or three plain bullets.
- **Who uses it:** for example, "logged-in customers only".
- **Result:** what the caller gets when all goes well.

**13. Technical story** (for a team lead who knows basic coding)

- **Entry point:** the file and function that receive the call.
- **Steps:** the files and functions it passes through, in order.
- **Outside calls:** which systems, and what happens when they fail.
- **Related files:** every file the route touches, one path per line.
- **Depends on:** other services it needs, such as an email service.
- **Edge cases:** unusual input, and what happens.
- **How it is tested:** which tests cover it.

**14. Code review:** the findings and the score. See "Code review and score".

### Old route files

A file made before the template is moved to the template layout once.

- Keep the old Notes and Change Log text.
  - Put the old Notes under `Notes`.
  - Put each old change log line as a row in `Change Log`.
- Add one Change Log row that says the file moved to the template.

### Code review and score

- Look for bugs, security gaps, slow queries, missing input checks and dead code.
- Each finding names the file, the function and its risk: high, medium or low.
- For a key or password inside the code, name only the file and the function, never the value.
- Give the route one score. Start at 10. Take off 3 for each high risk, 2 for medium and 1 for low. Never go below 1.
- Write it as `Score: 7/10`, with one short line that says why. With no findings, write `Score: 10/10`.
- The score must match the findings. Give a new score only when the route changed.
