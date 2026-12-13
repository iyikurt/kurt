# Kurt guides

**Start here**

- [Getting started](getting_started.md): requirements, installing, a first
  application, where its files go
- [The kurt command](command_line.md): every command, field types, hot reload

**The layers**

- [Models](models.md): queries, the schema, validations, callbacks,
  associations, transactions, bulk writes
- [Controllers and routes](controllers.md): routes, filters, strong
  parameters, rendering, errors
- [Views](views.md): templates, helpers, `form_with`

**The other libraries**

- [Authentication](authentication.md): sign-up, sign-in, password reset,
  confirmation, locking
- [Mailers](mailers.md): mail with text and HTML views, over SMTP
- [Background jobs](jobs.md): a queue in the database, retries, the worker
- [File uploads](uploads.md): files attached to records, and how they are served
- [Translations](translations.md): `config/locales`, `t`, `set_locale`
- [Tailwind CSS and daisyUI](tailwind.md): the stylesheet, with no Node

**Testing and shipping**

- [Seeds, fixtures and tests](testing.md)
- [Deployment](deployment.md): a release binary, production settings, static
  export

## If you know Rails

Kurt keeps Rails' names where iyi allows them. It differs where iyi does:

- Errors are values that `!` hands up, not exceptions.
- Types are checked when the application compiles.
- `group` and `.or` are iyi keywords, so Kurt uses `group_by` and
  `or_where`.

Authentication follows the design of
[Devise](https://github.com/heartcombo/devise).

## Not yet

- `with_count` for counting associations.
- A `respond_to` block; there are `wants_json?` and `json(data)`.
- `kurt ui add` and a `/styleguide` page.
- A binary release of the CLI; install it from source with `make install`.

The authentication and upload guides end with what those do not do yet.
