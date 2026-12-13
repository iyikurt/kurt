# File uploads

```iyi
class User < ApplicationRecord
  has_one_attached :avatar, content_types: ["image/png", "image/jpeg"], max_size: 5_000_000
  has_many_attached :documents
end
```

```erb
<% form_with model: @user, multipart: true do |f| %>
  <%= f.file_field :avatar %>
  <%= f.file_field :documents, multiple: true %>
  <%= f.submit %>
<% end %>

<% if (file = @user.avatar.attachment).is_a?(Attachment) %>
  <img src="<%= file.url %>" alt="<%= file.filename %>">
<% end %>
<% @user.documents.all?.each do |doc| %><a href="<%= doc.url %>"><%= doc.filename %></a><% end %>
```

```iyi
def update
  @user.avatar = uploaded_file(:user, :avatar)          # nil when no file was chosen: the old one stays
  @user.documents = uploaded_files(:user, :documents)   # added to the ones there
  if @user.update(user_params)!
    ...
```

- iyi-web reads `multipart/form-data` bodies. It streams each file to a
  temporary file, which it deletes once the response is written.
  `uploaded_file(:user, :avatar)` is the `user[avatar]` field's file.
- `user.avatar = upload` keeps the file until the record saves. It is
  checked with the record's validations (`content_types:`, `max_size:` in
  bytes), and attached once the record has saved. A record that does not
  validate keeps nothing.
- `user.avatar` answers what is attached: `attachment` (an `Attachment` or
  nil), `attached?`, `url?` (for a view), `attach(upload)` or
  `attach(data, "name.pdf")` at once, and `purge`. A new one replaces the
  old one, and its file is deleted. `user.documents` has `all`, `all?`,
  `count`, `attach` and `purge`.
- An `Attachment` has `url`, `filename`, `content_type`, `byte_size`,
  `image?`, `path` (on disk) and `read`.
- Destroying the record deletes its attachments and their files.

Storage:
- Each attachment is a row of `kurt_attachments` and a file under
  `storage/` (or `KURT_STORAGE`), named by a random key: 24 bytes in hex.
  `kurt generate attachments` writes the table's migration and keeps
  `storage/` out of git; a scaffold with an `attachment` field does it on
  its own.
- The browser's file name is kept without its path. Characters that mean
  something to a shell, a path or a header become a dash.
- The type comes from the file's first bytes, not from what the browser
  says: an HTML page sent as `image/png` is `text/html`, and
  `content_types:` refuses it. When the bytes say nothing (plain text, CSV),
  the browser's type is kept, or the extension's when it sent none.
- `GET /files/<key>/<filename>` serves the files once a migration makes
  the table.
  - Images (not SVG) and PDFs are shown in the browser. Anything else is
    sent as a download; `<video>` and `<audio>` still play it.
  - HTML, XML, SVG and JavaScript are sent as `application/octet-stream`, so
    an upload cannot run script on the application's origin. An `<img>` does
    not show an SVG for the same reason.
  - The key cannot be guessed, but anyone with the URL can fetch the file.
    Serve a private file from an action of your own (`env.send_file(attachment.path)`).
- On a server, keep `storage/` on a disk that outlives deploys.

Not yet: storage in S3 or another service, image variants (thumbnails),
direct uploads from the browser, and signed or expiring URLs.
