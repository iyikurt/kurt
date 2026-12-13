# Tailwind CSS and daisyUI

By default `kurt new` sets the application up with
[Tailwind CSS](https://tailwindcss.com) and [daisyUI](https://daisyui.com);
no Node is needed.
- Tailwind's single-file CLI (v4.3.5) is downloaded once into
  `~/.cache/kurt/` and checked against the release's `sha256sums.txt`.
- daisyUI's two files (v5.8.2) go into the application:

```
app/assets/tailwind/app.css            input: @import "tailwindcss", @plugin "./daisyui.mjs"
app/assets/tailwind/daisyui.mjs        daisyUI
app/assets/tailwind/daisyui-theme.mjs  for writing your own theme
public/assets/app.css                  output (compiled, not in git)
```

`kurt dev` compiles the CSS before every build, and `kurt build` compiles
it minified. Classes are read from `app/views/**/*.eiy`, so writing a new
class in a view and saving is enough.

Themes:
- The theme is chosen in `app.css`'s `@plugin` line. Two are installed:
  `light`, and `dracula` for dark.
- Dracula is used when the system is in dark mode.
  `<html data-theme="dracula">` or `data-theme="light"` fixes one.
- The layout's navbar has a theme button. It switches between the two
  themes and remembers the choice in the browser (`localStorage`); with no
  choice, the system theme applies.

In such an application, scaffolds use daisyUI components:
- `navbar`, `btn`, `table`, `card`, `fieldset`, `alert`;
- `input`, `select` and `textarea`, through `form_with` and
  `form_style :daisyui` (a field that fails validation turns red with
  `input-error`).

`kurt new blog --css none` installs none of this: the application comes
with a plain `public/assets/app.css` and simple classes. For an application
created offline, run `kurt css:install` later.
