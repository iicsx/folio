# Folio

A Quickshell desktop shell for Wayland, designed for Hyprland. Folio provides a top bar with workspace and window information, a bottom bar with time and notifications, and interactive menus for the system tray, audio, brightness, and session actions.

![Folio preview](./preview.png)

## Disclaimer

The core of this shell was created by [seg6](https://github.com/seg6). This repos is a modification for hyprland and an extension of the base shell found in his [dotfiles](https://github.com/seg6/dotfiles) at the time of commit `[bdb4a58](https://github.com/seg6/dotfiles/commit/bdb4a581352a1ba993879a13ea00a39cf3bb8524)`

## Requirements

- Quickshell
- Hyprland
- `socat` (for compositor event updates)
- `brightnessctl` (brightness controls)
- Lua (loads the user configuration)
- PipeWire/WirePlumber (audio controls)

Some optional features use tools such as `wl-clipboard`, `cliphist`, `kitty`, and `pavucontrol`.

## Install

Place this directory at `~/.config/quickshell/folio` and start it with:

```sh
quickshell -c folio
```

Folio reads one Lua configuration file from `~/.config/folio/folio.lua` (or
`$XDG_CONFIG_HOME/folio/folio.lua`). Start with [`folio.lua.example`](./folio.lua.example)
and copy it to that location.

Configure Folio with `fl.config({ ... })`. Colors live under `colors`; personal
values such as `city`, `place`, `latitude`, and `longitude` are top-level
options. Calls can be repeated to extend or override settings, and nested
tables merge. This leaves room for future APIs that accept arguments, such as
an animation configuration function. Folio reloads the file when it changes.
Lua config files are executable code, so only use a config you trust.
