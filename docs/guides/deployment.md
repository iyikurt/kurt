# Deployment

`kurt build` compiles the application into one executable. The server
needs neither iyi nor the source code, and the migrations are inside the
binary:

```sh
kurt build                                   # bin/blog
scp -r bin/blog public server:/srv/blog/     # public/ sits next to the binary

# on the server
export KURT_ENV=production
export DATABASE_URL=postgres://app@db.local/blog
export SESSION_SECRET=$(openssl rand -hex 32)   # generate once and keep it
./bin/blog db:migrate                        # pending migrations; db:status too
./bin/blog -b 0.0.0.0 -p 8080
```

In production:

- The application refuses to start without a `SESSION_SECRET` of at least
  32 bytes. The development secret is in the repository, so starting with
  it would let anyone forge sessions.
- The session cookie is `Secure`, sent only over HTTPS. Run the application
  behind a proxy that terminates HTTPS (nginx, Caddy, a load balancer).
- `GET /up` answers 200 `OK` when the application and the database are up,
  and 503 otherwise. It is the load balancer's health check.
- Every response carries `X-Content-Type-Options`, `X-Frame-Options` and
  `Referrer-Policy`, and over HTTPS `Strict-Transport-Security`.
- Every request gets an `X-Request-Id`, written to its log line.
- On `TERM` the server stops accepting connections, finishes the requests
  in progress and exits.

Each of these is one line in `config/application.iyi`, which the
application can change.

## Static export

A site with no database writes, such as documentation or a landing page,
can be hosted without a server. `kurt export` writes the application as
static files:

```sh
kurt export                      # dist/
kurt export -o public_html /posts/1 /posts/2
```

1. It builds the application and runs it on a local port.
2. It fetches every GET route that has no parameter (`/`, `/guide`, not
   `/posts/:id`).
3. It follows the local links (`href`, `src`) on each HTML page it fetches.
4. It fetches each `PATH` given, for pages with parameters that no page
   links to.
5. It copies `public/` as it is.

Each page goes where static hosts serve it at the same URL: `/` is
`dist/index.html`, `/guide` is `dist/guide/index.html`, `/llms.txt` is
`dist/llms.txt`. A page that does not answer 200 is skipped and named.
Upload `dist/` to GitHub Pages, Netlify, S3 or any web server.

- The pages are what the application answers when it starts, from the
  development database unless `DATABASE_URL` says otherwise.
- Forms, sessions and anything else that needs a server do not work in the
  exported site.
- The site must be served from the domain's root, since links start with
  `/`.
- `kurt export` empties a directory it wrote before, and refuses any other
  directory that is not empty.
