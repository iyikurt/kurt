# Controllers and routes

```iyi
# app/controllers/posts_controller.iyi
class PostsController < ApplicationController
  before_action :require_login, except: [:index, :show]

  def index
    posts = Post.feed.all!
    render "posts/index"                   # app/views/posts/index.eiy, inside layouts/application.eiy
  end

  def show
    post = Post.find(params[:id])!         # 404 when there is no such record, with no code
    render "posts/show"
  end
end
```

```iyi
# config/routes.iyi
root HomeController, :index
resources "posts", PostsController       # REST routes for the actions the controller defines
get "/about", PagesController, :about    # post, put, patch and delete too

resources "posts", PostsController do    # nested: /posts/:post_id/comments
  resources "comments", CommentsController
end

namespace "admin" do                     # /admin/users, /admin/users/:id, ...
  resources "users", AdminUsersController
end
```

A nested resource's controller finds the parent record with
`params[:post_id]`; `param: "article_id"` changes the name. `kurt routes`
prints every route of the application:

```
$ kurt routes
  Verb    Path                       Controller#Action
  GET     /posts                     PostsController#index
  GET     /posts/:post_id/comments   CommentsController#index
  ...
```

The controller a scaffold writes:

```iyi
class PostsController < ApplicationController
  before_action :set_post, only: [:show, :edit, :update, :destroy]

  def index
    @posts = Post.order_desc(:id).all!
    render "posts/index"
  end

  def show
    render "posts/show"                    # the view sees @post
  end

  def create
    @post = Post.new(post_params)
    if @post.save!
      redirect_to path_to(@post), notice: "Post was created."
    else
      render "posts/new", status: 422      # the form is drawn again with the reasons in @post.errors
    end
  end

  def update
    if @post.update(post_params)!
      redirect_to path_to(@post), notice: "Post was updated."
    else
      render "posts/edit", status: 422
    end
  end

  def destroy
    @post.destroy!
    redirect_to "/posts", notice: "Post was deleted."
  end

  private def set_post
    @post = Post.find(params[:id])!        # 404 when missing; the action never runs
  end

  private def post_params : Hash(String, String)
    params.require(:post).permit(:title, :body, :published)
  end
end
```

## Instance variables

`@post` and `@posts` need no declaration. iyi cannot infer an instance
variable's type, so the autoloader declares them by convention:
- A variable named after a model (`@post`) holds that model and starts as
  a blank record.
- Its plural (`@posts`) holds an array of that model and starts empty.

Neither is ever `nil`, so actions and views use them without checking.
Any other variable is declared with its type
(`@featured : Array(Post) = [] of Post`). An explicit declaration always
wins.

## Filters

A filter needs no return type and no `nil` at the end. If it answers
`Unauthorized`, `Forbidden`, `NotFound`, `TooManyRequests` or `DBError` (directly, or handed
up with `!`), the action stops. Any other value (an assigned record, a
list, `nil`) lets the action run:

```iyi
Unauthorized.new unless session["user_id"]?
```

## Parameters

- `params[:id]` is `""` when missing.
- `params[:q]?` is `nil` when missing.
- `Post.find(params[:id])` and `paginate(params[:page]?)` take the text as
  it is. An id that is not a number is a 404 before any query runs, and an
  invalid page is page 1.

## Strong parameters

Forms send fields as `post[title]`. `params.require(:post)` collects them,
and `permit` keeps only the ones named.

A model accepts only the `Hash(String, String)` that `permit` answers
(`Post.new(h)`, `post.update(h)`, `Post.create(h)`). Passing unfiltered
parameters to a model is a compile error, not a runtime error.

Values are converted to the field's type. A value that does not convert
("abc" for a number) does not silently become 0: it is a validation error,
and the form comes back with 422. `id` is never assigned.

`save` answers `false` when validation fails and keeps the reasons in the
record's `errors`; its `!` hands only a database error (DBError → 503) up.

## Rendering

- `render "posts/show", layout: "admin"` uses another layout.
- `layout: false` renders without one.
- A template renders a partial with `<%= render "_form.eiy" %>`.

## Errors

Actions hand errors up with `!`. They are turned into responses in one
place, `install_error_pages`:

| Error | Response |
|---|---|
| `NotFound` | 404 |
| `Invalid` | 422 with the list of errors (from `Post.create(...)!`; a scaffold form draws its own with `if post.save!`) |
| `Unauthorized` | A redirect to the sign-in page, `/users/sign_in`; 401 for JSON |
| `TooManyRequests` | 429, with `Retry-After` |
| `Forbidden` | 403 |
| `DBError` | 503; the details go only to the log |
| `DeliveryError` | 503; mail could not be sent (the reason goes to the log) |

An application registers its own page with
`router.error NotFound do |env, err| ... end`, before `install_error_pages`.

## Other helpers

- `redirect_to path, notice: "..."` (or `alert:`)
- `status`, `flash` / `flash?`, `session`, `csrf_field`
- `path_to(record)`
- `json(data)`, `wants_json?`. `data` is a Hash, an Array or a NamedTuple,
  nested as deep as you like, or a class of your own with
  `derive serializable`:
  `json({ok: true, song: {id: song.id, title: song.title}})`.
  A model from `ApplicationRecord` has no `to_json` (`json(song)` stops the
  build with `undefined method 'to_json'`): name the fields to send. A
  model's columns can include a password digest or a token, so none is sent
  for you. For an Array of models, `songs.map { |s| {id: s.id, title: s.title} }`.
