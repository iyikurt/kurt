# Seeds, fixtures and tests

`db/seeds.iyi` writes a new database's first records with the models.
`kurt db:seed` runs it, and `kurt db:reset` runs it after migrating.

`find_or_create_by` finds an existing record or creates it, so the file can
be run any number of times. `!` works here too; on an error the command
prints the reason:

```iyi
# db/seeds.iyi
ada = User.find_or_create_by(email: "ada@example.com") do |user|
  user.name = "Ada"                    # the block runs only for a new record
  user.password = "password123"
end!
Post.find_or_create_by(title: "Welcome", user_id: ada.id)!
```

Tests start with the records in `test/fixtures/<table>.yml`. Each test file
loads the fixtures afresh, so a record a previous file deleted or changed
comes back. A test reads a record by its label: `users(:ada)`.

```yaml
# test/fixtures/users.yml
ada:
  name: Ada
  email: ada@example.com
  password: password123      # becomes encrypted_password: a bcrypt digest

# test/fixtures/posts.yml
welcome:
  title: Welcome
  user: ada                  # user_id: the id of ada in users.yml
```

```iyi
# test/posts_test.iyi
sign_in(users(:ada))
assert posts(:welcome).user.as(User).name == "Ada"
```

- A label's id is the same on every run; that is how fixtures refer to
  each other.
- `created_at` and `updated_at` are filled when present.
- A column that does not exist, or a value that does not fit its type, is
  reported with its file and label before the tests start.

`!` does not work at a test's top level, because iyi cannot hand an error
up while it initializes a module. Use `.as(User)` there.

Tests send requests to the routes through iyi-web's harness, so middleware
(sessions, CSRF) is skipped. `dispatch(app, "GET", "/search?q=x")` reads the
part after `?` as the query. Fixtures are loaded once per test file, not
per test.
