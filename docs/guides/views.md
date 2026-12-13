# Views

Templates are `.eiy` files: `<%= expr %>` escapes its output, and `raw(x)`
does not. The helpers that write HTML escape it themselves, so they need no
`raw`:

```erb
<%= link_to "Edit", path_to(post) + "/edit", class: "btn" %>
<%= button_to "Delete", path_to(post), method: :delete, confirm: "Delete this post?" %>
<%= render "_form.eiy", post: @post %>             <%# `post` in the partial %>
<%= render "_post.eiy", collection: @posts %>      <%# once per post, as `post` %>
<%= render "_card.eiy", collection: @posts, as: :post %>  <%# as `post` in _card %>
<%= render "_cover.eiy", post: post %>             <%# a local passed on under its own name %>
<%= truncate(post.body, length: 80) %>
<%= pluralize(comments.size, "comment") %>         <%# "1 comment", "3 comments" %>
<%= time_ago_in_words(post.created_at) %> ago      <%# "about 2 hours ago" %>
<%= number_with_delimiter(12345) %>                <%# "12,345" %>
<%= simple_format(post.body) %>                    <%# paragraphs and line breaks %>
<div id="<%= dom_id(post) %>">                     <%# "post_7" %>
<% if current_page?("/posts") %>...<% end %>
```

- `button_to` writes its own form, with the CSRF field and, for
  `PATCH`/`DELETE`, a `_method` field.
- `confirm:` asks before submitting.
- `link_to`, `button_to` and `form_with` go to paths and to `http`, `https`,
  `mailto` and `tel` addresses. Any other scheme leads nowhere, so a
  `javascript:` address a person typed into their profile cannot run. In a tag
  written by hand, call the check yourself:
  `<a href="<%= safe_url(user.website) %>">`. For another scheme the
  application itself wrote, `link_to "Text us", raw("sms:+905551234567")`.
- `link_to` takes other attributes too (`target: "_blank"`,
  `data_turbo: false`).
- Scaffolds use `link_to` for links and `button_to` for deleting. The
  detail page has a delete button too.

Templates have no `!` and no `.or`. An association is narrowed with
`is_a?` instead:

```erb
<% if (user = @post.user?).is_a?(User) %><%= user.name %><% end %>
```

## Forms

`form_with` builds a form from a record. It is a `<% %>` tag,
not `<%= %>`: the form is written as the template runs.

```erb
<% form_with model: @post, class: "card" do |f| %>
  <%= f.label :title %>
  <%= f.text_field :title, placeholder: "A title" %>
  <%= f.text_area :body, rows: 8 %>
  <label><%= f.check_box :published %> Published</label>
  <%= f.select :user_id, @users.map { |u| {u.name, u.id} }, prompt: "Select a user" %>
  <%= f.submit %>                                  <%# "Create Post", or "Update Post" %>
<% end %>
```

- The fields are named in the model's scope (`post[title]`, id
  `post_title`), which is what `params.require(:post)` reads. Each shows
  the record's value.
- A new record posts to `/posts`. A saved one posts to `/posts/7` with
  `_method=patch`. `url:` and `method:` say otherwise.
- The CSRF field is in the form, unless `url:` is on another site.
- A field that did not validate (`@post.errors.on("title")`) gets
  `aria-invalid="true"`. With `form_style :daisyui` it also gets daisyUI's
  `input-error` (`select-error`, `textarea-error`...).
- Without a model, `url:` is the path and the fields are bare, or in
  `scope:`: `form_with url: "/search", method: :get do |f|`.
- `multipart: true` lets a form send files. Other attributes go on the
  `<form>` tag (`data_turbo: false`).

| Builder method | Writes |
|---|---|
| `label :title, "Text"` | `<label for="post_title">`; the text defaults to the humanized field (`user_id` is "User") |
| `text_field`, `email_field`, `password_field`, `number_field`, `url_field`, `search_field`, `telephone_field`, `date_field`, `datetime_field`, `hidden_field` | an `<input>` of that type; `password_field` never shows the value |
| `text_area :body, rows: 8` | a `<textarea>` |
| `check_box :published` | a hidden `0` and a checkbox `1` |
| `select :role, ["admin", "member"]` or `select :user_id, [{"Ada", 1}]` | a `<select>`; `prompt:` or `include_blank: true` adds an empty first option |
| `file_field :avatar` | a file input |
| `submit "Save"` | a submit button |

Every method takes other attributes too (`required: true`,
`autocomplete: "email"`). `class:` replaces the style's class.

`form_style :daisyui` in `ApplicationController` gives the fields daisyUI's
classes (`input`, `select`, `textarea`, `checkbox`, `btn btn-primary`,
labels `fieldset-legend`). `kurt new` writes it into Tailwind applications,
and `app/assets/tailwind/app.css` names these classes with
`@source inline(...)`, since no view contains them. Without `form_style`,
the builder adds no classes.

Scaffolds and `kurt generate authentication` write their forms with
`form_with`.

## Associated records in forms

In a scaffold, a field like `user:references` becomes a select box
(`f.select :user_id, @users.map { |option| {option.name, option.id} }`) when
a `User` model exists. The options show that table's first text column:
`name`, or `title` for posts. If the schema does not have the table yet,
the column is read from its `create_` migration. The controller loads the
list in a filter:

```iyi
before_action :set_users, only: [:new, :create, :edit, :update]

private def set_users
  @users = User.order(:name).all!
end
```

The show and index pages print the name instead of the number. A form
submitted without a choice comes back with 422 and
`user_id can't be blank`.
