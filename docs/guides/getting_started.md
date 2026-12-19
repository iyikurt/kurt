# Getting started

## Install

macOS and Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/iyikurt/kurt/main/install.sh | sh
```

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/iyikurt/kurt/main/install.ps1 | iex
```

Either one checks what building needs, installs iyi with iyi's own installer
when it is missing, clones the latest release of Kurt, builds it and puts
`kurt` on your `PATH`. Open a new terminal, then `kurt version` prints the
version. `KURT_VERSION=v0.5.0` installs an earlier release.

What has to be there first:

- **macOS:** the command line tools (`xcode-select --install`).
- **Linux:** `git`, a C compiler and SQLite's headers; on Debian and Ubuntu,
  `sudo apt install build-essential git libsqlite3-dev`.
- **Windows:** `git` and the Visual C++ build tools (the Visual Studio Build
  Tools with "Desktop development with C++"), which iyi links with. The
  installer also fetches SQLite's DLL from sqlite.org and makes its import
  library into iyi's library directory.
- iyi 0.21.0 or later (tested with 0.22.0). PostgreSQL is optional.

To work on Kurt itself, clone it and run `make install`
(`bin/kurt` linked into `~/.local/bin`).

Kurt is an iyi package, `github.com/iyikurt/kurt`, versioned by git tags
(`v0.6.0`):
- `kurt new` writes its own version into the application's `iyi.mod`.
- iyi downloads the package on the first build.
- The application's files import it as `kurt/...`:

```
require github.com/iyikurt/kurt v0.6.0 as kurt
```

When working on Kurt itself, `KURT_PATH=~/src/kurt kurt new app` adds a
`replace` line, so the application uses your checkout instead of the
published version.

The `kurt` command and the Kurt an application requires go together: the
command writes the modules the application is built from. When `iyi.mod`
requires another version than `kurt version` prints, `kurt dev`, `test`,
`build`, `export` and `generate` stop and say which is which. Change the
`require` line to the command's version (or install the command of the
application's release). A `replace` line is not checked.
[CHANGELOG.md](../../CHANGELOG.md) says what each release changed and what an
application has to change with it.

## A first application

```sh
kurt new blog
cd blog
kurt generate scaffold Post title:string body:text published:bool
kurt db:migrate
kurt dev            # http://localhost:3000/posts
```

## Application layout

An application's `.iyi` files have no module header and no imports:

```
config/application.iyi     runs at start: middleware, settings
config/routes.iyi          the routes
app/models/post.iyi        class Post < ApplicationRecord
app/controllers/posts_controller.iyi
app/views/posts/index.eiy
app/mailers/user_mailer.iyi        class UserMailer < ApplicationMailer
app/jobs/welcome_job.iyi           class WelcomeJob < ApplicationJob
db/migrations/20261123153000_create_posts.sql
db/seeds.iyi               the first records of a new database
test/posts_test.iyi
test/fixtures/users.yml    the records each test file starts with
AGENTS.md                  the conventions, for coding agents
CLAUDE.md                  points Claude Code at AGENTS.md
```

`AGENTS.md` describes the layout, the commands and the conventions. Coding
agents (Codex, Cursor, Copilot, Gemini CLI and others) read it from the
project root on their own. Claude Code reads `CLAUDE.md`, which imports it.

`kurt dev`, `kurt test` and `kurt build` turn these files into real iyi
modules under `.kurt/build/` ([cmd/kurt/autoload/](../../cmd/kurt/autoload/source.iyi)). That
directory is generated; never edit it.

- **Models:** all of them go into one `app/models` module. Each gets
  `pub`, a `property` for every column of its table (from
  `db/schema.json`) and `derive model`. iyi forbids import cycles, so this
  is how `User` and `Post` can refer to each other: within one module there
  is no cycle.
- **Controllers:** all of them go into one `app/controllers` module,
  `ApplicationController` first. Model variables (`@post`, `@posts`) are
  declared by convention.
- **Routes:** `config/routes.iyi` becomes the body of `def routes : Router`.
- **Imports:** each kind of file gets the imports it needs. A file that
  needs another module writes its own `import` line at the top, and that
  line moves to the module header.

Every piece carries a location pragma. A compile error points at the line
in the file you wrote (`In app/models/post.iyi:13:25`), not at the
generated one, and `render` finds views relative to that file. The cost:
iyi's language server in your editor cannot check a headerless file on its
own.
