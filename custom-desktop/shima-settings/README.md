# Shima (iris) settings, as on Ryoku Amaterasu v1.1.0 (old release)

Everything the Shima settings overlay shows, saved from `~/.config/ryoku/`:

| File | From | Holds |
|---|---|---|
| `inir.json` | `shell.json` > `inir` | all Shima/iNiR options: `iris` (island, bubbles, dock, appearance, motion), `background` widgets, `sidebar`, `osd`, `lock`, `notifications`, ... |
| `theme.json` | `shell.json` > `theme` | the old release's theme section (`attributes`, `matugen`, `motion`, `theme`); the colours themselves are `themePalette` in `colours.json`. The new release uses other keys (`colours`, `design`, `subshellDesign`, `contrast`, `tint`). |
| `visualizer.json`, `equalizer.json` | `~/.config/ryoku/` | the screen-edge sound bar and the equalizer |
| `launcher.json` | `~/.config/ryoku/` | the Super+Space launcher look |

The overlay sections map to `inir.iris.*`: General, Appearance, Motion (appearance/motion), Island
(bar), Bubbles & Cards (bubbles, pieces), Dock, Desktop & Wallpaper, Side Panels (sidebars),
Control Center, Spotlight, Notifications, Sound & Feedback, Display, Battery, Gaming &
Fullscreen, Now Playing (player), Equalizer, Frame Music, Anime. The Look switch
(Ryoku / Original) is `inir.iris.appearance.frontend` (currently `ryoku`).

Personal data: none. API-key fields are empty, the home path is written as `~`.
The top-level `weatherLocation` of `shell.json` is deliberately not saved.

Restore one value: Hub settings, or `qs -c shell ipc call iris set <path> <value>` for `iris.*` paths.
