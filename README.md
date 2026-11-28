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

Configure Folio with `fl.config({ ... })`. An example configuration can be found below.

```lua
fl.config({
    colors = { 
        accent = "#e6e1d5",
        bg = "#1b1b1b",
        bg_alt = "#0a0a0b",
        blue = "#a39f95",
        cyan = "#bdb8ac",
        dim = "#8b877d",
        fg = "#e6e1d5",
        green = "#c9c4b8",
        magenta = "#b7b2a6",
        red = "#ff4a2b",
        surface = "#1c1b1a",
        surface_alt = "#343330",
        yellow = "#d9d4c7",
    },
    city = "Frankfurt",
    place = "Frankfurt",
    latitude = 50.11,
    longitude = 8.68,
})
  ```
