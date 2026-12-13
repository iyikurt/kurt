# How this repository is laid out

For whoever changes Kurt. Where an application's own files go is in
[Getting started](guides/getting_started.md).

## The folders

Each library is a folder, named after what it serves. A folder may import from
the ones above it in this list, and nothing imports from `cmd/`:

| Folder | What it holds | After |
|---|---|---|
| `support/` | what every other folder may use | Active Support |
| `databases/` | connections, the schema, migrations | Active Record |
| `models/` | queries, records, validations, associations, authentication | Active Record, Active Model |
| `storage/` | files attached to records | Active Storage |
| `jobs/` | background jobs | Active Job |
| `mailers/` | mail | Action Mailer |
| `views/` | helpers and forms | Action View |
| `controllers/` | requests, routes, rendering | Action Pack |
| `testing/` | what an application's tests use | |
| `cmd/` | the `kurt` command | Railties |

Besides them: `kurt.iyi` is the package's index, `version.iyi` the one place the
version is written, `test/` mirrors the folders above, `script/windows.ps1` is the
Makefile's Windows half, and `docs/guides/` is for people who use Kurt.

## The files

| File | What it holds |
|---|---|
| `support/environment.iyi` | `KURT_ENV`, `DATABASE_URL`, the session secret |
| `support/inflector.iyi` | plural and singular, `underscore`, `camelize` |
| `support/json_writer.iyi` | the JSON that `json(data)` writes |
| `support/locale.iyi` | `t`, `set_locale`, Kurt's English messages |
| `databases/datasource.iyi` | the connection pool, the placeholder dialect |
| `databases/schema.iyi` | `db/schema.json`: reading tables, SQL types as iyi types |
| `databases/migrator.iyi` | timestamped SQL migrations |
| `databases/release.iyi` | a release binary's `db:migrate` and `db:status` |
| `models/errors.iyi` | `NotFound`, `Invalid`, `Errors`, `CastError`, `@[Table]` |
| `models/transactions.iyi` | `Transaction`, `transaction`, `session_for` |
| `models/casting.iyi` | database and form values as field types |
| `models/querying.iyi` | `Query(T)`: where, joins, includes, pluck, calculations, group_by |
| `models/writes.iyi` | the rows `save` and `destroy` write; `insert_all`, `upsert_all` |
| `models/validations.iyi` | `validates`, `before_save` and the other callbacks |
| `models/associations.iyi` | `belongs_to`, `has_many` (through), `has_one` |
| `models/record.iyi` | `derive model` |
| `models/authentication.iyi` | `authentication :...` in a model |
| `models/authentication/` | `passwords` (bcrypt), `credentials` (the rules), `tokens` (signed), `rate_limit` |
| `storage/attached.iyi` | `has_one_attached`, `has_many_attached` |
| `storage/attachments.iyi` | the `kurt_attachments` table, the files on disk |
| `storage/content_type.iyi` | a file's type from its first bytes, and how it may be served |
| `storage/routes.iyi` | `/files/...` |
| `jobs/job.iyi` | `Job`: `perform_later`, `perform_now` |
| `jobs/arguments.iyi` | a job's arguments to JSON and back |
| `jobs/queue.iyi` | the `kurt_jobs` table: enqueue, claim, retry |
| `jobs/worker.iyi` | the loop that runs jobs |
| `mailers/mailer.iyi` | `Mailer`: `mail`, `default from:`, `app_url` |
| `mailers/message.iyi` | `Message`: `deliver_now`, `deliver_later`; `deliveries` |
| `mailers/smtp.iyi` | `SMTP_URL`, sending over SMTP |
| `mailers/errors.iyi` | `DeliveryError` |
| `mailers/view_finder.iyi` | the program that finds a mail's views at compile time |
| `views/helpers.iyi` | `link_to`, `truncate` and the other view helpers |
| `views/forms.iyi` | `form_with`'s form builder |
| `controllers/controller.iyi` | `Controller`: params, redirect_to, flash, session, json |
| `controllers/filters.iyi` | `before_action`, `skip_before_action` |
| `controllers/strong_parameters.iyi` | `params.require(...).permit(...)` |
| `controllers/rendering.iyi` | `render`, `form_with`, `form_style` |
| `controllers/routing.iyi` | `resources`, `namespace`, `root`, `get`, `post`; `kurt routes`' table |
| `controllers/errors.iyi` | `Unauthorized`, `Forbidden`, `TooManyRequests`, `Halt` |
| `controllers/error_pages.iyi` | `install_error_pages`, `/up`, live reload |
| `controllers/authentication.iyi` | `authentication_helpers`, `authentication_for`, `sign_in` in tests |
| `testing/requests.iyi` | the `dispatch` an application's tests send requests with |
| `testing/fixtures.iyi` | reads `test/fixtures/*.yml` and loads them into the test database |
| `cmd/kurt.iyi` | the command's usage, and which file runs each command |
| `cmd/kurt/commands/` | `new`, `css`, `generate`, `databases` (`db:`), `server` (`dev`, `test`, `build`, `routes`, `jobs`), `export` |
| `cmd/kurt/generators/` | the text of the files `new` and `generate` write |
| `cmd/kurt/generators/authentication/` | the controllers, views, mails and routes Kurt ships |
| `cmd/kurt/autoload/` | an application's headerless files as modules |
| `cmd/kurt/application.iyi` | reads the application in the current folder |
| `cmd/kurt/builder.iyi` | writes its modules into `.kurt/build/` and has iyi compile them |
| `cmd/kurt/console.iyi` | what commands print and write |
| `cmd/kurt/tailwind.iyi` | the Tailwind CLI and daisyUI |
| `cmd/kurt/exporter.iyi` | `kurt export`'s paths, output files and links |
| `cmd/kurt/locales.iyi` | reads `config/locales/*.yml` into the build |
| `cmd/kurt/version_check.iyi` | whether an application requires this kurt's own Kurt |

## Where new code goes

| What you are adding | Where it goes |
|---|---|
| Something that extends a library | a file in that library's folder |
| Parts of a file that grew too long | a folder with the file's name, beside it |
| A new library (a cache, websockets) | a new folder at the top, even for one file |
| A `kurt` command | `cmd/kurt/commands/`, and its line in `cmd/kurt.iyi` |
| A generator | `cmd/kurt/generators/`, called from `commands/generate.iyi` |
| A module applications use | also a line in `cmd/kurt/autoload/imports.iyi` |
| A folder the `kurt` command uses | also `SOURCES` in the `Makefile` |

No library code goes at the root.

**Names.** The path is the module: `jobs/queue.iyi` is `module jobs/queue`, and
applications import `kurt/jobs/queue`. A file is named after what it holds and
does not repeat its folder, so it is not `jobs/jobs_queue.iyi`. `jobs/job.iyi` is
right, because it holds the class `Job`.

**Size.** Aim for 400 lines or fewer, and split before 700. Split where one other
file uses a group of definitions. Leave a file whole that is short and about one
thing. `models/querying.iyi` and `models/record.iyi` are longer because the
first is one class and the second one macro.

**No front doors.** `import kurt/jobs::*` cannot stand for four modules, because a
`pub import` brings nothing into scope for whoever imports it. A macro's file
does need to `pub import` every module its expansion names in full.

**Tests.** `jobs/queue.iyi` is tested in `test/jobs/queue_test.iyi`, and a whole
library in a file with the folder's name, `test/jobs/jobs_test.iyi`. A test of the
database is also listed under `test-pg` in the `Makefile`. A test that renders
stays one folder deep: `render` looks for `../views/` beside the file that calls
it, which is `test/views/`.

**Not copied from Rails.** One package with one version, not one per library. No
extensions to `String` or `Hash`: iyi closes other modules' types, so `support/`
holds functions. Generator templates are iyi functions, because `kurt` is one
binary.

## Comments

1. A file starts with a header above its `module` line: one sentence that says
   what the module does, then an example, then what a user has to know, such as
   environment variables or what is refused and why.
2. Every `pub` definition has a comment, unless its name and types say it all
   (`production? : Bool`). A private one has a comment when something about it
   would surprise a reader.
3. The first sentence is whole and in the present tense: "Returns the id a
   token names."
4. Say why, and what happens when it fails: when the result is `nil`, which
   error comes back, what the default is. Do not retell the code.
5. An example is code a user would write, indented three spaces after `#`, with
   its result in a comment at the end of the line.
6. Options are a bullet list: `` # * `wait`: seconds to wait; 0 by default ``.
7. What has to be `pub` only for a macro or generated code says so: "Generated
   code calls this; applications do not."
8. Wrap at 80 columns. No banners (`# -----`): a file that needs them is ready to
   be split.

```
# Writes a new file and its folder. A file that is there already is left alone.
pub def write(path : String, contents : String) : Nil
```
