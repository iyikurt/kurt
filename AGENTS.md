# Working on Kurt

This file is for whoever changes Kurt itself, people and coding agents alike.
Applications get an `AGENTS.md` of their own, which
`cmd/kurt/generators/agents.iyi` writes.

Read [docs/layout.md](docs/layout.md) before you add or move a file: it says
where everything is, and how names, comments and tests are written.

## Commands

```sh
make                # bin/kurt
make test           # every test, on SQLite in memory
make test-pg PG_URL=postgres://user@127.0.0.1:5432/kurt_test
iyi run test/support/inflector_test.iyi      # one test file
```

`~/.local/bin/kurt` links to `bin/kurt` after `make install`, so `make` replaces
the `kurt` you use. To try a change without that, build elsewhere and point it
at this checkout:

```sh
iyi build cmd/kurt.iyi -o /tmp/kurt
KURT_PATH=$PWD /tmp/kurt new /tmp/blog --css none
```

## Before a change is done

- `make test` passes. When it touches SQL, `make test-pg` does too.
- When it touches a macro, a generator or `cmd/kurt/autoload/`, make an
  application with it (`kurt new`, `kurt generate scaffold`,
  `kurt generate authentication`, `kurt db:migrate`) and run `kurt test` there.
  A macro's expansion and the generated imports compile in full only in an
  application; Kurt's own tests do not see every mistake in them.
- A guide in `docs/guides/` says what the change does, and `CHANGELOG.md` has a
  line for it, marked **Breaking** when an application has to change.

## What to know about iyi

- A file's path is its module, and imports may not form a cycle.
- A name has to be imported by the file that uses it, also one another import
  brings along. A `pub import` brings nothing into scope for whoever imports
  that file, but a macro that names `::Kurt::Jobs::Queue` in full needs its
  module to `pub import` `jobs/queue`.
- A type is closed outside its module: a class cannot be spread over files.
- Errors are values. `!` hands one up, and does not work at a file's top level,
  so neither in a test's. `raise` is a panic that nothing catches.
- No folder here may be called `db`, `web`, `pg`, `sqlite` or `std`: those are
  packages.

## Rules

- Kurt is young: delete what a change replaces, rather than keeping both.
- What a user can get wrong is an error with a message that says what to do,
  in the file and line they wrote.
- Values reach SQL as bound parameters, and HTML through escaping. Anything a
  browser sent is untrusted, a file's name and type included.
- Report a vulnerability as [SECURITY.md](SECURITY.md) says, not in an issue.
