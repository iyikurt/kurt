# Authentication

The model names the modules it uses, one routes line draws their pages,
and Kurt ships the controllers, views and mails.

```sh
kurt generate authentication                       # the default modules
kurt generate authentication confirmation lock    # and others
kurt db:migrate
```

```iyi
# app/models/user.iyi
class User < ApplicationRecord
  authentication :password, :registration, :recovery, :remember_me, :validation
end

# config/routes.iyi
authentication_for "users"

# app/controllers/application_controller.iyi
class ApplicationController < Controller
  authentication_helpers User
end

# a controller whose pages need a signed-in user
class PostsController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
end
```

| Module | What it does | Columns |
|---|---|---|
| `password` | Signs in with an address and a bcrypt password; `password=`, `valid_password?`, `User.authenticate(email, password)` | `email`, `encrypted_password` |
| `registration` | Sign-up, the account page (changes need the current password), deleting the account | |
| `recovery` | "Forgot your password?": a mail with a link good for 6 hours and until the password changes | |
| `remember_me` | "Remember me": a cookie that signs the user in again for two weeks, void after signing out | `remember_created_at` |
| `validation` | Address present, well formed and unique; password 8 to 72 bytes and confirmed | |
| `confirmation` | No sign-in until the link in the confirmation mail is followed (3 days) | `confirmed_at`, `confirmation_sent_at` |
| `lock` | 5 wrong passwords lock the account for an hour, or until the unlock mail's link | `failed_attempts`, `locked_at` |
| `tracking` | Counts sign-ins, with their times and addresses | `sign_in_count`, `current_sign_in_at`, `last_sign_in_at`, `current_sign_in_ip`, `last_sign_in_ip` |
| `timeout` | A session idle for 30 minutes ends (not one remembered by the cookie) | |

`kurt generate authentication` writes the model (or adds `authentication` to a
`User` that exists), a migration with every module's columns (turning a
module on later needs no migration), `authentication_for "users"`,
`authentication_helpers User`, the layout's links, `ApplicationMailer` and the mail
layouts, and `test/authentication_test.iyi`. A `User` scaffold already has
`POST /users`, so then the scope's pages go under `/auth`
(`authentication_for "users", path: "auth"`).

The pages:

| Path | |
|---|---|
| `GET/POST /users/sign_in`, `DELETE /users/sign_out` | signing in and out |
| `GET /users/sign_up`, `POST /users` | signing up |
| `GET /users/edit`, `PATCH /users`, `DELETE /users` | the account |
| `/users/password/new`, `/users/password/edit` | a forgotten password |
| `/users/confirmation/new`, `/users/confirmation?confirmation_token=` | confirming the address |
| `/users/unlock/new`, `/users/unlock?unlock_token=` | unlocking |

Options go on the `authentication` line: `authentication_key: :username`,
`password_length: 12`, `maximum_attempts: 3`, `unlock_in: 7200`,
`remember_for: 2592000`, `timeout_in: 900`, `reset_password_within:`,
`confirm_within:` (times in seconds).

In controllers and views (from `authentication_helpers User`):

- `current_user` (a `User?`) and `user_signed_in?`.
- `before_action :authenticate_user!`: a visitor who is not signed in goes
  to `/users/sign_in` and, after signing in, back to the page they asked
  for. JSON gets 401. iyi has no `!` in names: `authenticate_user` answers
  `Unauthorized` or nil, and iyi's `!` hands it up, which stops the action.
- `sign_in(user, remember: true)` and `sign_out(user)`.
- `after_sign_in_path_for(user)` and `after_sign_out_path_for(user)`,
  which a controller may override.

Security:
- Passwords are stored with bcrypt (`std/password`; tests use the lowest
  cost).
- `User.authenticate` checks a password even when no user has the
  address, so the response time does not tell which addresses are
  registered. A wrong password and an unknown address get the same message.
- Signing in renews the session id.
- Reset, confirmation, unlock and remember tokens are not stored. Each is
  HMAC-SHA256-signed with `SESSION_SECRET` and carries the record's id and
  an expiry. What it depends on is signed, not sent: a reset token stops
  working once the password changes, a remember token once the user signs
  out.
- The forms for signing in, resetting a password and resending
  instructions are rate limited: ten requests a minute from one address,
  then 429. `lock` limits one account; this limits one client across
  accounts. The limit is off under `KURT_ENV=test`.
- "Forgot your password?" answers the same whether or not the address has
  an account.

Mail goes through the mailer (see [Mailers](mailers.md)): `UserAuthenticationMailer` sends the
reset, confirmation and unlock instructions. Links start with `APP_URL`
(`kurt dev` sets it to its own address; production sets it).

To change the pages, copy them into the application:

```sh
kurt generate authentication:views        # app/views/authentication/: the pages and the mails
kurt generate authentication:controllers  # app/controllers/user_sessions_controller.iyi and the rest,
                                          # app/mailers/user_authentication_mailer.iyi, and the views
```

A copy in the application is used instead of Kurt's; delete it to go back.
Kurt's own are written into `.kurt/build/authentication/` at every build.

In tests, `sign_in(users(:ada))` makes the following
requests as that user, and `sign_out` undoes it. It works only with
`KURT_ENV=test`, which `kurt test` sets. A fixture's `password:` becomes
its `encrypted_password`.

Not yet: signing in with another service (OAuth), confirming a changed address,
more than one model signing in from the same session at once, and sessions
stored in the database so they can be ended remotely.
