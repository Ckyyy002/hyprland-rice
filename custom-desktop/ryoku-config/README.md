# ryoku-config: a copy of the Ryoku config on Amaterasu v1.1.0 (old release)

Home paths are written as `~`. No secrets (API-key fields are empty); `weatherLocation` is empty.

| File | Is | Restore |
|---|---|---|
| `shell.json` | the whole settings store | sections via `../restore_shima.py --write sections`; never copy it over a newer release's file |
| `stage/stage-editor.json`, `stage/ii-faces.json`, `stage.json` | Stage Editor: dock, desktop layout | copy back by hand into `~/.config/ryoku/stage/` (`~` -> your home) and `ryoku reload` |
| `widgets.json`, `desktop.json` | desktop widgets (notes, clock, ...) | copy back by hand |
| `ryogami.json` | video wallpaper engine | copy back by hand |
| `hypr/` | `settings.lua`, `rebinds.lua`, `monitors_user.lua` (written by the Hub), `user.lua` | `~/.config/hypr/` |
| `hypr-user-edits/`, `fish/` | `~/.config/ryoku/user_edits/` overrides | same path |
| the rest | small Hub/Ryoku state files | copy back by hand |

A newer release may have changed the keys inside these files. Compare before copying: the
`theme` section already differs between Amaterasu and Hyperion.
