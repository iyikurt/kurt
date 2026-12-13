# Translations

Every text Kurt shows people goes through `t(key)`: validation messages,
field names, form labels and buttons, the authentication pages' notices
and the authentication mails' subjects. Kurt has them in English; an
application writes its own language in `config/locales/<language>.yml` and
picks it in `config/application.iyi`:

```yaml
# config/locales/tr.yml
tr:
  errors:
    blank: "boş olamaz"
    too_short: "çok kısa (en az %{count} karakter)"
    taken: "zaten alınmış"
  attributes:
    user:
      email: "E-posta"
      password: "Parola"
  models:
    song: "Şarkı"
  helpers:
    submit:
      create: "%{model} oluştur"
  authentication:
    signed_in: "Giriş yapıldı."
    invalid: "E-posta ya da parola yanlış."
```

```iyi
# config/application.iyi
set_locale "tr"
```

- `t("errors.too_short", count: 8)` fills `%{count}`. Controllers, views,
  models, mailers and jobs can call `t` for the application's own keys too.
- A key the language does not have falls back to Kurt's English; a key no
  one wrote shows itself, so a missing translation is visible, not fatal.
- `full_messages` is `errors.format` (`%{attribute} %{message}`) with the
  field's name from `attributes.<model>.<field>`, or the field humanized.
  A message on `base` stands alone.
- `kurt dev`, `test` and `build` read the files into the build: a release
  binary needs nothing beside it.
- Every key and its English is in [support/locale.iyi](../../support/locale.iyi).

Not yet: a language per request (from the browser or the user).
