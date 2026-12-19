# Models

A model's fields come from its table; the model file writes only behavior:

```iyi
# app/models/post.iyi
# Columns of posts (db/schema.json, kept up to date by `kurt db:migrate`):
#   id          Int64
#   title       String
#   body        String
#   published   Bool
#   user_id     Int64
#   created_at  Time
#   updated_at  Time
class Post < ApplicationRecord
  belongs_to user : User
  has_many comments : Comment

  validates :title, :user_id, presence: true
  validates :title, length: {maximum: 120}

  def self.feed : Query(Post)
    query.where(published: true).order_desc(:created_at)
  end
end
```

## Querying and saving

```iyi
Post.all!                                      # Array(Post) | DBError
Post.find(id)!                                 # Post | NotFound | DBError; id is a number or params[:id]
Post.find?(id)!                                # Post? | DBError
Post.feed.paginate(page, per: 20).all!
Post.title("Hello").first?!                    # a typed finder per field; a wrong field is a compile error
Post.where(user_id: 5).count!
post.save!                                     # Bool | DBError; when false, the reasons are in post.errors
post.update(title: "New")!                     # sets the fields and saves; Bool like save
post.update(post_params)!                      # from a form: permitted fields, converted to their types
post = Post.create(title: "Hello", body: "...", user_id: 1)!   # hands Invalid up when invalid (422)
post.user!.name                                # belongs_to: one query
post.comments.order(:id).limit(5).all!         # has_many: a lazy query
post.increment(:comments_count)!
post.destroy!
```

Every call answers either a value or an error, and `!` hands the error up.
iyi has no exceptions: `raise` is a panic that cannot be caught.

An `Int64` field also takes an `Int32` (`Post.create(user_id: 1)`).
`created_at` and `updated_at`, when present, are filled by `save`.

The autoloader appends `derive model` to the end of the class. It generates:
- the table name (change it with `@[Table("people")]`);
- the row mapping;
- a `new(**)` where every field is optional;
- the class and instance methods;
- one finder per field.

## The schema

`kurt db:migrate` (and `db:rollback`) reads the tables from the database and
writes them to `db/schema.json`. It also refreshes the column comment at
the top of each model; the compiler does not read that comment. The build
reads this file, not the database, and adds a `property` for each column.
Commit `db/schema.json` to git.

| SQL | iyi |
|---|---|
| `TEXT`, `VARCHAR` | `String` |
| `INTEGER`, `BIGINT` | `Int64` (PostgreSQL's 4-byte `integer` is `Int32`) |
| `REAL`, `DOUBLE PRECISION` | `Float64` |
| `BOOLEAN` | `Bool` |
| `DATETIME`, `TIMESTAMPTZ` | `Time` |
| a column that allows `NULL` | nilable (`String?`) |

SQLite has no real boolean or date type, but it keeps the declared type
name. That is why the generators write `BOOLEAN` and `DATETIME` in SQLite
migrations too.

A `property` the model writes itself, with another type or a default
value, wins over the schema's:

```iyi
class Post < ApplicationRecord
  property published : Bool = true
end
```

For a new column, write a migration and run `kurt db:migrate`; the model
does not change. The build warns about a model whose table has not been
migrated yet.

## Validations and callbacks

They go in the class body, and each line adds to the ones before it:

```iyi
class User < ApplicationRecord
  validates :name, :email, presence: true
  validates :name, length: {maximum: 60}                 # minimum:, maximum:, is:, in: 2..60
  validates :email, format: /\A[^@\s]+@[^@\s]+\z/, uniqueness: true
  validates :role, inclusion: {in: ["admin", "member"]}, message: "must be admin or member"

  before_validation :normalize_email
  after_create :send_welcome

  def normalize_email
    @email = email.strip.downcase
  end

  # Your own rules: runs after the validates lines.
  def validate(errors : Errors) : Nil
    errors.add("name", "can't be root") if name == "root"
  end
end
```

| Rule | Message |
|---|---|
| `presence: true` | `can't be blank` (empty text, nil, or an `*_id` still 0) |
| `length: {minimum: 2}` / `{maximum: 60}` / `{is: 5}` / `{in: 2..60}` | `is too short (minimum is 2 characters)` and so on |
| `format: /regex/` | `is invalid` |
| `inclusion: {in: [...]}` | `is not included in the list` |
| `uniqueness: true` | `has already been taken` (asks the database; the record itself does not count) |

- `message:` replaces every message on its line.
- `uniqueness` is a query. To be safe against race conditions, the
  database also needs a `UNIQUE` index.
- A `NULL` field passes `length` and `format`.
- Scaffolded models come with `validates ..., presence: true` for their
  text fields and references.

Callbacks run in this order:
1. `before_validation`
2. validation
3. `before_save`
4. `before_create` or `before_update`
5. the write
6. `after_create` or `after_update`
7. `after_save`

Destroying runs `before_destroy` and `after_destroy`.

A callback that answers a `DBError` stops the save, and the error is handed
up (with `!`: `Profile.create(user_id: id)!`). Any other return value is
ignored.

## Destroying associated records

```iyi
class User < ApplicationRecord
  has_many posts : Post, dependent: :destroy        # each post is destroyed with its own
end                                                 # callbacks and its own dependents

class Post < ApplicationRecord
  has_many comments : Comment, dependent: :delete_all   # one DELETE, nothing loaded
end
```

`has_one` takes `dependent:` too. A model with dependents is destroyed in
its own transaction: either everything goes or nothing does.

## Transactions

```iyi
Order.transaction do |tx|
  order.save(on: tx)!
  item.update(on: tx, quantity: 2)!
  Stock.where(product_id: item.product_id).on(tx).delete_all!
end
```

An error the block answers (`Invalid`, `NotFound`, `DBError`, ...) rolls
everything back and is returned. Leaving the block early with `!` also
rolls back. Otherwise the transaction commits and the block's value is
returned.

`Order.transaction(on: tx) do |inner| ... end` opens a nested transaction
(a savepoint); its error rolls back only itself.

The transaction is passed explicitly: `on: tx`, `Post.on(tx).find(id)`,
`query.on(tx)`. A server runs many requests at once, and a query that found
"the current transaction" by itself could land in another request's.

A callback gets the transaction of the save it runs in from
`current_transaction`:

```iyi
after_create :open_profile

def open_profile
  Profile.create(user_id: id, on: current_transaction)!
end
```

`save` does not open a transaction by itself. If a record and its
callbacks must be written together, save it in a `transaction` block.

## Joins, calculations and other queries

```iyi
Post.joins(:user).where("users.name", "Ada").all!        # INNER JOIN users ON users.id = posts.user_id
Post.joins(:comments).distinct.count!                    # posts with a comment, each once
User.left_joins(:posts).where_sql("posts.id IS NULL").all!   # users without posts
Post.joins("INNER JOIN tags ON tags.id = posts.tag_id")  # a join written out

Post.pluck(:title, String)!                   # Array(String)
Post.pluck(:id, :title)!                      # Array(Array(DBValue))
Post.where(published: true).ids!              # Array(Int64)
Post.select(:user_id).distinct.count!
Post.select_sql("posts.*, users.name AS author").joins(:user).all!

Order.sum(:total)!                            # Float64; 0.0 when no row matches
Order.sum(:quantity, Int64)!
Order.average(:total)!                        # Float64?, nil when no row matches
Order.minimum(:created_at, Time)!             # Time?
Order.maximum(:total)!                        # DBValue

Order.pluck_sql("SUM(price * quantity)", Float64)!    # an expression: Array(Float64)
Post.order_sql("LOWER(title) DESC").all!

Post.group_by(:user_id).counts!               # {1 => 3, 2 => 1}: Hash(DBValue, Int64)
Post.group_by(:user_id).having("COUNT(*) > ?", [1]).counts!
Order.group_by(:status).sums(:total)!         # also averages, minimums, maximums

Post.where(published: true).or_where(Post.where(user_id: 5)).all!
```

- A method that takes a column takes its name only: `title`, or
  `posts.title`. Anything else is a `DBError` when the query runs, so
  `Post.order(params[:sort])` cannot run SQL a visitor sent. It can still name
  any column, `password_digest` too: offer a list of your own, and fall back
  on one of its names.
- SQL of your own goes to `where_sql`, `order_sql`, `select_sql`,
  `group_by_sql` and `pluck_sql`, to `having`, and to `joins` with a string.
  Never put text from a request in it; `where_sql` and `having` take such
  values as `?` arguments.
- PostgreSQL's `SUM` of whole numbers is a `NUMERIC`, which is read as text:
  `pluck_sql("CAST(SUM(quantity * 2) AS BIGINT)", Int64)`. `sum(:quantity)` does
  that itself.
- `joins(:name)` and `left_joins(:name)` follow the model's `belongs_to`,
  `has_many` and `has_one` lines. An unknown name answers a `DBError` when
  the query runs.
- Once a query joins, a column of the model's own (`where(id: 5)`,
  `order(:title)`) is written with its table's name, so it is not
  ambiguous. Columns of other tables are written with theirs:
  `where("users.name", "Ada")`.
- A `has_many` join returns a row once per associated row; `distinct`
  returns each once.
- `select` changes the columns read. `all` still makes models, so a
  selection has to give every field the model has (`posts.*, ...`). For
  other values use `pluck`.
- Two names are reserved words in iyi: `group` (the task group) is
  `group_by`, and `.or` (error recovery) is `or_where`.
- Grouped `counts`, `sums`, `averages`, `minimums` and `maximums` answer a
  hash keyed by the group's value. `group_by(:user_id).count` counts the
  groups.

## Bulk writes

```iyi
Post.insert_all([{title: "A", user_id: 1}, {title: "B", user_id: 1}])!     # Array(Int64): the new ids
User.upsert_all([{email: "ada@example.com", name: "Ada"},
                 {email: "bob@example.com", name: "Bob"}], unique_by: :email)!
```

- Each is one `INSERT ... VALUES (...), (...) RETURNING id`, on SQLite
  and PostgreSQL alike. No model is made, and no validation or callback
  runs.
- `insert_all` skips a row that would break a unique index
  (`ON CONFLICT DO NOTHING`). With `skip_duplicates: false`, such a row
  makes the statement fail.
- `upsert_all` inserts the rows, and updates every other column of a row
  whose `unique_by` columns (`:email`, or `[:account_id, :email]`) match
  one there already (`ON CONFLICT (...) DO UPDATE`). The row keeps its id
  and `created_at`. `unique_by` needs a unique index on those columns.
- The rows are named tuples of one shape, or hashes with the same keys
  (`Hash(String, DBValue)`). `created_at` and `updated_at` are filled when
  the table has them and the rows do not.
- Both take `on: tx`.
- The answer has the ids of the rows written. A row skipped, or left alone
  because only its key was given, is not among them.
- The databases limit how many values one statement binds (SQLite 32,766;
  PostgreSQL 65,535). Split a larger batch.

## has_many :through

```iyi
class Post < ApplicationRecord
  has_many taggings : Tagging
  has_many tags : Tag, through: :taggings          # taggings.post_id and taggings.tag_id
end

class User < ApplicationRecord
  has_many posts : Post
  has_many comments : Comment, through: :posts     # posts.user_id and comments.post_id
end

post.tags.order(:name).all!
user.comments.count!
Post.joins(:tags).where("tags.name", "iyi").distinct.all!
```

The through table is the one its name says. Kurt reads from the target's
columns which side holds the key: a `Comment` with `post_id` belongs to the
through table, and a `Tag` without `tagging_id` is pointed at by
`taggings.tag_id`. `source_key: :label_id` names that key when it is not
`<target>_id`. `includes` does not preload a through association.

## Preloading (`includes`)

A list that asks for each row's association separately makes 26 queries
for 25 posts (N+1). `includes` loads the associations with the rows, one
query per association (`WHERE user_id IN (...)`). After that, `post.user!`
and `post.comments` do not go back to the database:

```iyi
posts = Post.includes(:user, :comments).order_desc(:id).paginate(page).all!
posts.each do |post|
  post.user!.name                    # loaded, no query
  post.comments.count!               # loaded, no query
  post.comments.where(approved: true).all!   # narrowing asks again
end
```

- It works for `belongs_to`, `has_many` and `has_one`.
- Inside a transaction (`Post.on(tx).includes(:user)`), the preload queries
  run in that transaction too.
- An unknown association name answers a `DBError`.
- A scaffold's index page preloads, on its own, the references it shows by
  name.

## A table of values in a model

A model that needs a lookup table, such as the statuses an order may move to,
cannot keep it in a `Hash` or `Array` constant that an action reaches:

```iyi
class Order < ApplicationRecord
  NEXT = {"pending" => ["paid", "cancelled"], "paid" => ["shipped"]}   # does not build
end
```

The build stops with `the block Router#get keeps, which may run on other
threads … reaches Order::NEXT : Hash(String, Array(String)) (not Share)`
(SPEC.md III.4.5). Requests run on several threads, and iyi does not let
them share a collection that something could change. Put the table in a
method, which builds it on each call:

```iyi
class Order < ApplicationRecord
  def next_statuses : Array(String)
    case status
    when "pending" then ["paid", "cancelled"]
    when "paid"    then ["shipped"]
    else                [] of String
    end
  end
end
```
