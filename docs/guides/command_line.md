# The kurt command

| Command | What it does |
|---|---|
| `kurt new NAME [--css none]` | A new application in `./NAME`, with Tailwind CSS and daisyUI; `--css none` leaves them out |
| `kurt generate scaffold NAME FIELD...` | Model, migration, controller, five views, routes and a test |
| `kurt generate model NAME FIELD...` | Model and migration |
| `kurt generate controller NAME ACTION...` | Controller, views and routes |
| `kurt generate migration NAME` | An empty migration |
| `kurt generate attachments` | The migration of `kurt_attachments`, the table `has_one_attached` keeps files in |
| `kurt generate job NAME` | A background job, its test, and the queue's migration (`kurt_jobs`) when there is none |
| `kurt generate mailer NAME METHOD...` | A mailer, a text and an HTML view per method, the mail layouts and a test |
| `kurt generate locale LANGUAGE` | `config/locales/<language>.yml` with every message Kurt shows, in English, to translate (`kurt new` writes `en.yml`) |
| `kurt generate authentication [MODULE...]` | users: sign-in, sign-up, password reset, remember me; `confirmation`, `lock`, `tracking`, `timeout` on request |
| `kurt generate authentication:views` / `authentication:controllers` | Copies Kurt's authentication pages, mails and controllers into the application, to change them |
| `kurt db:migrate` / `db:rollback [N]` / `db:status` / `db:reset` | Manage the schema (`db:reset` also runs the seeds) |
| `kurt db:seed` | Runs `db/seeds.iyi` |
| `kurt routes` | Lists every route with its path and `Controller#action` |
| `kurt jobs` | Runs the background jobs worker on its own |
| `kurt dev [-p PORT]` | Runs the server; on a change it rebuilds, restarts and reloads the page |
| `kurt test` | Migrates a fresh test database and runs each `test/*_test.iyi` with fixtures |
| `kurt build` | A release binary in `bin/NAME`, with minified CSS and the migrations inside |
| `kurt export [-o DIR] [PATH...]` | The application as static files in `dist/` (or `DIR`), for hosting with no server |
| `kurt css:build [--minify]` | Compiles `app/assets/tailwind/app.css` to `public/assets/app.css` |
| `kurt css:install` | Downloads the Tailwind CLI and daisyUI, for an application created offline |

Field types:
- `string`, `text`, `int`, `float`, `bool`, `time`;
- `references`: `user:references` gives a `user_id` column and `belongs_to user`;
- `attachment`: `avatar:attachment` gives no column but `has_one_attached :avatar`
  and a file field (see [File uploads](uploads.md)).

The database is `DATABASE_URL`, or `sqlite3:./db/<env>.sqlite3` when that
is not set. The environment is `KURT_ENV` (default `development`). The same
application runs on PostgreSQL with a `postgres://` URL, and the generators
then write migrations in PostgreSQL's dialect.

## Hot reload

`kurt dev` watches `app/`, `config/`, `db/schema.json` and `iyi.mod`. When
a file changes:
1. It builds the application beside the running one (a few seconds).
2. If the build succeeds, it stops the old server and starts the new one.
3. Open pages reload themselves: the layout's
   `<%= raw(live_reload_tag) %>` prints a script, only under `kurt dev`.

A change that does not build shows iyi's error, with the line of the file
you wrote, and the last good server keeps running.

A change to the text of views alone needs no build. Under `kurt dev` a page
reads the text of its views, partials and layouts from their files as it
renders; only the code in the tags is compiled. So when every changed file is
a view whose `<%= %>` and `<% %>` tags are as they were (a new heading, a
class, a paragraph), `kurt dev` restarts the server without building and the
page shows the edit at once. An edit to a tag builds; until that build is
done, or when it fails, pages show the text of the last build. A mailer's
views (`welcome.text.eiy`, `welcome.html.eiy`) are compiled with their text
and build on every change, as do `kurt build`, `kurt test` and `kurt export`.

`public/` is served from disk, so changes there need no restart.
`kurt dev --no-reload` runs without watching.
