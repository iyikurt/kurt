# Changelog

A change marked **Breaking** needs something from an application. To move one to
a release, install that release's `kurt` and change the `require` line in the
application's `iyi.mod` to its version.

## Unreleased

- `kurt dev` shows an edit to a view's text without a build: the page reads the
  text of its views and layouts from their files as it renders, so a changed
  heading, class or paragraph is there on the next load (well under a second,
  where a build of an 87-model application took 13 s). An edit to a tag
  (`<%= %>`, `<% %>`) builds as before, and until that build is done, or when
  it fails, pages show the text of the last build. Mailer views, `kurt build`,
  `kurt test` and `kurt export` compile the text in as before.

## 0.6.0 (2026-12-20)

- **Security, Breaking:** sign-up and the account page ask only for the columns
  that `sign_up_fields: [...]` on the model's `authentication` line names, and
  for none when it does not. They asked for every other text column of `users`,
  so with a `role` column a visitor could post `user[role]=admin` and sign up as
  an administrator, and a signed-in user could promote themselves the same way.
  `name` is no longer asked for on its own: write
  `authentication :password, :registration, sign_up_fields: [:name]`. A name that
  is not a text column, or that the authentication modules keep (`email`,
  `encrypted_password`), stops the build with a message.
- `kurt test` builds the tests as one program, once, and runs each test in a
  process of its own, reloading the fixtures and emptying mail and jobs before it.
  File arguments select tests; `--separate` or any flag keeps `iyi test`'s way.
  An application with no job (no `kurt_jobs` table) no longer fails it.
- `kurt routes` reuses the built application, as `kurt dev` does, and rebuilds
  it only when a watched file is newer.
- `kurt new kurt-70` writes the module `kurt70`: iyi refuses `kurt_70`, so
  `kurt build` failed on any name with a digit after a separator.
- `kurt generate` refuses a model or a field named like an iyi keyword (`Macro`,
  `end`: the views and models it wrote did not build, and every test failed) and
  a column named like an SQL keyword (`primary`, `order`), with a name to use
  instead. A migration that fails says which file it is.
- `deleted_at:time?` makes a nullable column (`DATETIME`, no default); so does a
  `?` after another type. Quote it in zsh: `'deleted_at:time?'`.
- `Model.new` takes a column's `DEFAULT`: `schema.json` records a plain default
  (`"default"`) and the model's `property` declares it, so
  `role TEXT NOT NULL DEFAULT 'member'` gives `User.new` the role `"member"`. A
  default that is the zero value of its type, or an expression, is not written.
- A scaffold's list links to the previous and next page, and says which page it
  is; a form's select says in the controller that it loads every row; the test
  sends one `valid_form` to change when a validation refuses `Example`.
- A `.text.eiy` mail view prints a number (`<%= order.total // 100 %>`) as a page
  does.
- Translations: the scaffold's pages, the flash after a save and the
  authentication pages and mails say their text through `t`, so a language is a
  locale file and nothing else. Kurt's own English is one file,
  `support/locales/en.yml`, read into the program when it is built (a release
  binary needs nothing beside it). `kurt new` writes `config/locales/en.yml` from
  it, and `kurt generate locale tr` writes a file of every message to translate.
  `models`, `models_plural` and `attributes` name a model and its fields on the
  pages. Pages already copied with `kurt generate authentication:views` or
  `authentication:controllers` keep their own text.
- Guides: `json(model)` is not available (name the fields to send), a `Hash`
  constant an action reaches does not build, and a mailer method cannot use `!`.
- `install.sh` and `install.ps1` install Kurt in one line, iyi included when it is
  missing; see the guide's Install section.
- On Windows, the authentication pages and mails build: an application's path
  (`C:\Users\...`) was written into the generated code with its `\` read as escapes.

## 0.5.0 (2026-12-14)

- **Breaking:** Kurt's modules moved into a folder per library. An application
  whose files import none of them by name has nothing to change: `kurt` adds
  their imports. Otherwise:

  | 0.4.0 | 0.5.0 |
  |---|---|
  | `kurt/model/<file>` | `kurt/models/<file>` |
  | `kurt/model/passwords` | `kurt/models/authentication/passwords` |
  | `kurt/authentication` | `kurt/models/authentication`, and its parts `tokens`, `credentials`, `rate_limit` below it |
  | `kurt/datasource`, `schema`, `migrator`, `release` | `kurt/databases/...` |
  | `kurt/environment`, `inflector`, `json_writer`, `locale` | `kurt/support/...` |
  | `kurt/helpers`, `kurt/forms` | `kurt/views/helpers`, `kurt/views/forms` |
  | `kurt/strong_parameters` | `kurt/controllers/strong_parameters` |
  | `kurt/storage` | `kurt/storage/attached`, `attachments`, `content_type`, `routes` |
  | `kurt/jobs` | `kurt/jobs/job`, `arguments`, `queue`, `worker` |
  | `kurt/mailers` | `kurt/mailers/mailer`, `message`, `smtp`, `errors` |
  | `kurt/testing`, `kurt/fixtures` | `kurt/testing/requests`, `kurt/testing/fixtures` |

- **Breaking:** an uploaded file's type comes from its first bytes, not from
  what the browser says, and `content_types:` checks that type.
- **Breaking:** opened at their own address, plain text, audio and video are sent
  as downloads, as every type but images and PDFs is now. HTML, XML, SVG and
  JavaScript are sent as `application/octet-stream`, so an `<img>` no longer
  shows an uploaded SVG.
- **Security:** `link_to`, `button_to` and `form_with` no longer write a
  `javascript:` address, or any scheme but `http`, `https`, `mailto` and `tel`.
  Such an address, shown to another user, ran a script in their session.
  **Breaking:** wrap another scheme the application itself writes in `raw(...)`,
  and a hand-written `href` in `safe_url(...)`.
- **Security:** `order`, `where`, `select`, `group_by`, `pluck`, `sum` and the
  other query methods refuse a column that is not a name, with a `DBError`. They
  wrote any string into the SQL, so `Post.order(params[:sort])` ran what a
  visitor sent. **Breaking:** SQL of your own goes to `order_sql`, `select_sql`,
  `group_by_sql`, `pluck_sql` or `where_sql`: `pluck("COUNT(*)")` is now
  `pluck_sql("COUNT(*)")`, and `sum("price * quantity")` is
  `pluck_sql("SUM(price * quantity)", Float64)`.
- **Security:** a form that goes to another site no longer carries the CSRF token.
- Text that is not ASCII is no longer cut short: a mail to
  `"Ayşe Çığ <ayse@example.com>"` went to `ayse@example`, `truncate` kept too few
  characters or half of one, and an address such as `ayse@çığ.com` was refused.
  The same goes for form fields, `SMTP_URL`, the names of migrations, models,
  tables and fields, and paths.
- The AGENTS.md of a new application has a Security section.
- The README is an introduction; its chapters are the guides in
  [docs/guides](docs/guides/README.md).

## 0.4.0 (2026-11-28)

- **Breaking:** `kurt/model` and `kurt/controllers` are split into
  `kurt/model/...` and `kurt/controllers/...`.
- Translations: `config/locales/*.yml`, `set_locale`, and `t` for every message
  Kurt shows.
- `kurt` stops when the application requires another Kurt than its own.
- Fixes for columns named after iyi keywords, nullable `has_many` keys,
  NamedTuples in `json`, locals in `render`, `pluck` of a `Time`, and the query
  string in tests.

## 0.3.0 (2026-11-28)

- **Breaking:** the modules only the `kurt` command uses moved under `cmd/kurt/`.
- Waiting for a database connection no longer sleeps 200 ms.
- `exists?` asks with `EXISTS`, errors of `.json` requests are JSON, and
  resources under `/people` are keyed by `person_id`.

## 0.2.0 (2026-11-28)

- `form_with` and a form builder; scaffolds use it.
- Mailers with text and HTML views, over SMTP.
- `kurt generate authentication`: sign-up, sign-in, password reset, remember me,
  confirmation, locking, tracking and timeout. **Breaking:** it replaces
  `has_secure_password`, `sign_in_as` and `allow_unauthenticated_access`.
- Background jobs on a database queue, `kurt jobs` and `deliver_later`.
- `joins`, `pluck`, calculations, `group_by`, `or_where`, `distinct`, `select`
  and `has_many through:`.
- `insert_all` and `upsert_all`.
- File uploads: `has_one_attached` and `has_many_attached`.
- `make install` and `kurt dev` work on Windows.

## 0.1.0 (2026-11-27)

- The first release: models, controllers, views, generators, migrations,
  `kurt dev` with hot reload, `kurt test` with fixtures, `kurt build` and
  `kurt export`, on SQLite and PostgreSQL.
