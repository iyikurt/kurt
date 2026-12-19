# Translations

Every text Kurt shows people goes through `t(key)`: validation messages,
field names, form labels and buttons, the scaffold's pages (titles, links,
buttons, "Page 2 of 3", the flash after a save), the authentication pages and
their mails. Kurt has them in English; `kurt new` writes them all to
`config/locales/en.yml`. To write another language, start from the same list:

```sh
kurt generate locale tr          # config/locales/tr.yml, every message in English
```

Translate the text, not the keys, and pick the language in
`config/application.iyi`. A message left in English stays as it is; a key
you delete falls back to Kurt's English:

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
- A model and its fields are named under `models.<model>` (one),
  `models_plural.<model>` (several) and `attributes.<model>.<field>`. The
  scaffold's pages use them for titles, column headings and "New post"; with
  none written they are the model's name, made plural, and the field's name
  humanized:

  ```yaml
  tr:
    models:
      post: Yazı
    models_plural:
      post: Yazılar
    attributes:
      post:
        title: Başlık
  ```

  A locale file is indented blocks, one key a line: `models: {post: Yazı}` is
  read as the text `{post: Yazı}`, not as a key.
- The scaffold writes its pages with `t("ui.new", model: model_name("Post"))`
  and the like, so an application that changes a text changes it once, in
  its locale file. A page copied out with `kurt generate authentication:views`
  keeps its `t(...)` calls.
- Every key and its English is in [support/locales/en.yml](../../support/locales/en.yml). It is Kurt's own file, read into the program when it is built, so a release binary needs nothing beside it; `kurt new` and `kurt generate locale` copy it.

Not yet: a language per request (from the browser or the user).
