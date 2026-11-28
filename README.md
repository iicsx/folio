# Folio

A Quickshell desktop shell for Wayland, designed for Hyprland. Folio provides a top bar with workspace and window information, a bottom bar with time and notifications, and interactive menus for the system tray, audio, brightness, and session actions.

![Folio preview](./preview.png)

## Requirements

- Quickshell
- Hyprland
- `socat` (for compositor event updates)
- `brightnessctl` (brightness controls)
- PipeWire/WirePlumber (audio controls)

Some optional features use tools such as `wl-clipboard`, `cliphist`, `kitty`, and `pavucontrol`.

## Install

Place this directory at `~/.config/quickshell/folio` and start it with:

```sh
quickshell -c folio
```

Colors and personal labels can be customized in `colors.json` and `who.json`.
