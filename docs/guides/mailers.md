# Mailers

```sh
kurt generate mailer User welcome
```

```iyi
# app/mailers/user_mailer.iyi
class UserMailer < ApplicationMailer
  def welcome(user : User)
    @user = user
    mail to: user.email, subject: "Welcome to the blog"
  end
end
```

```erb
<%# app/views/user_mailer/welcome.text.eiy %>
Hello <%= @user.name %>, welcome!

<%# app/views/user_mailer/welcome.html.eiy %>
<p>Hello <%= @user.name %>, <a href="https://blog.example/posts">welcome</a>!</p>
```

```iyi
UserMailer.welcome(user).deliver_now!      # in an action: Message | DeliveryError
```

- A mailer method answers a `Message`, so `!` does not work inside it:
  `@customer = order.customer!` stops the build with `method
  OrderMailer.confirmation must return Message but it is returning
  (DBError | Message | NotFound)`. Load what the mail needs before calling
  it and pass it in (`OrderMailer.confirmation(order, customer)`), or
  handle the answer in the method: `if (c = order.customer?).is_a?(Customer)`
  (`?` answers nil for a missing row).
- `mail` renders `app/views/<mailer>/<method>.text.eiy` and `.html.eiy`.
  Both are optional, but one must exist; with both, the mail is
  `multipart/alternative`.
- When `app/views/layouts/mailer.text.eiy` or `mailer.html.eiy` exists,
  each part is rendered inside it (`<%= content %>`). `layout: false`
  leaves them out, and `template: "other"` renders another view.
- The HTML part is escaped as a page is. The text part is not escaped,
  since it is not HTML.
- `mail` also takes `cc:`, `bcc:`, `reply_to:` and `from:`. An address is
  `"ada@example.com"` or `"Ada <ada@example.com>"`, and `to:` takes one or
  an array.
- `default from: "Blog <noreply@blog.example>"` in a mailer sets its
  sender. Without one, it is `MAIL_FROM`.
- Each public method of a mailer is also a class method:
  `UserMailer.welcome(user)` is `UserMailer.new.welcome(user)`.
- Model variables (`@user`) need no declaration, as in controllers. Any
  other is declared: `@greeting : String = ""`.
- `message.attach("report.pdf", data)` answers the mail with a file
  attached.

Where `deliver_now` sends mail:

| Setting | Where mail goes |
|---|---|
| `SMTP_URL` set | To that server: `smtp://user:password@host:587` (STARTTLS), `smtps://user:password@host:465` (TLS), or `smtp://localhost:1025?security=none` (a local catcher) |
| `KURT_ENV=test` | Into `deliveries`, for tests to read |
| `KURT_ENV=development` | Into the log, and into `deliveries` |
| `KURT_ENV=production` | Nowhere: `deliver_now` answers a `DeliveryError`, which an action's `!` turns into a 503 |

A test reads what was sent:

```iyi
clear_deliveries
res = dispatch(app, form_request("POST", "/posts", "post%5Btitle%5D=Hi"))
assert deliveries.last.subject == "Welcome to the blog"
assert deliveries.last.body.includes?("Hello")
```

`message.deliver_later` sends it from a background job instead (see
[Background jobs](jobs.md)): the mail is rendered at once and waits in the queue. It
answers the job's id, or a `DBError`; `deliver_later(wait: 600)` sends it
in ten minutes. In a test, `perform_enqueued_jobs` sends what is waiting.

Sending uses iyi's `std/smtp` and `std/mail`.
