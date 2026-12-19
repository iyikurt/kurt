<p align="center">
  <img src="kurt.svg" alt="Kurt" width="160">
</p>

# Welcome to Kurt

<p>
  <img src="https://img.shields.io/badge/iyi-0.21+-BE0E29?style=for-the-badge" alt="iyi 0.21+">
  <img src="https://img.shields.io/badge/version-0.6.0-960720?style=for-the-badge" alt="version 0.6.0">
  <img src="https://img.shields.io/badge/license-MIT-FDA4AF?style=for-the-badge&labelColor=2A0A12" alt="MIT license">
</p>

## What's Kurt?

Kurt is a web framework for [iyi](https://iyi.dev) with everything a
database-backed application needs. It follows the
[Model-View-Controller](https://en.wikipedia.org/wiki/Model-view-controller)
pattern, and an application compiles to one native binary.

MVC divides an application into three layers, each with one responsibility.

## Model layer

The _**model layer**_ holds your domain (an account, a product, a post) and its
rules. A model is a class over a database table. Its fields come from the
table, so the class says only what the table cannot:

```iyi
class Post < ApplicationRecord
  belongs_to user : User
  has_many comments : Comment
  validates :title, presence: true
end
```

The same application runs on SQLite and on PostgreSQL. See the
[Models guide](docs/guides/models.md).

## View layer

The _**view layer**_ is made of templates, HTML with iyi code in it. They render
the pages and the mail. What `<%= %>` prints is escaped:

```erb
<h1><%= @post.title %></h1>
<%= link_to "Edit", path_to(@post) + "/edit" %>
```

See the [Views guide](docs/guides/views.md).

## Controller layer

The _**controller layer**_ answers HTTP requests: it loads and changes models,
then renders a view, redirects or sends JSON. An error is a value that `!` hands
up, so a record that does not exist becomes a 404 without code for it:

```iyi
class PostsController < ApplicationController
  def show
    @post = Post.find(params[:id])!
    render "posts/show"
  end
end
```

`resources "posts", PostsController` routes to it. See the
[Controllers guide](docs/guides/controllers.md).

## Frameworks and libraries

Kurt also comes with:

- [Authentication](docs/guides/authentication.md): sign-up, sign-in, password
  reset, confirmation and locking, from one generator
- [Mailers](docs/guides/mailers.md): mail with text and HTML views, over SMTP
- [Background jobs](docs/guides/jobs.md): a queue in the database, with retries
- [File uploads](docs/guides/uploads.md): files attached to records
- [Translations](docs/guides/translations.md): Kurt's messages and yours, in
  any language
- [Tailwind CSS and daisyUI](docs/guides/tailwind.md), with no Node
- [The `kurt` command](docs/guides/command_line.md): generators, migrations,
  hot reload, tests, release builds and static export

It builds on [iyi-web](https://github.com/sdogruyol/iyi-web) for HTTP, routing,
templates and sessions, and on [db](https://github.com/iyilang/db) for SQL.

## Getting Started

1. Install Kurt ([details](docs/guides/getting_started.md)):

   ```sh
   curl -fsSL https://raw.githubusercontent.com/iyikurt/kurt/main/install.sh | sh
   ```

   On Windows, in PowerShell:

   ```powershell
   irm https://raw.githubusercontent.com/iyikurt/kurt/main/install.ps1 | iex
   ```

2. Create an application, wherever you keep yours:

   ```sh
   kurt new blog
   cd blog
   ```

3. Generate something to look at, and start the server:

   ```sh
   kurt generate scaffold Post title:string body:text published:bool
   kurt db:migrate
   kurt dev
   ```

4. Go to `http://localhost:3000/posts`. Edit a file, and the page reloads.

5. Continue with the guides:
   - [Getting started](docs/guides/getting_started.md)
   - [All guides](docs/guides/README.md)
   - [Deployment](docs/guides/deployment.md)

## Contributing

Contributions are welcome. [AGENTS.md](AGENTS.md) says how to build and test
Kurt, for people and coding agents alike, and [docs/layout.md](docs/layout.md)
says where everything is and how it is written. What each release changed is in
[CHANGELOG.md](CHANGELOG.md).

To report a security vulnerability, follow the
[security policy](SECURITY.md) instead of opening an issue.

## Credits

Kurt's design and most of its API come from
[Ruby on Rails](https://rubyonrails.org), and its authentication from
[Devise](https://github.com/heartcombo/devise). It keeps their names where iyi
allows them, so someone who knows Rails knows Kurt. Kurt is not part of the
Rails project and is not endorsed by it.

## License

Kurt is released under the [MIT License](LICENSE).
