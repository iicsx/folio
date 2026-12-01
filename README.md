# Folio

A Quickshell desktop shell for Wayland, designed for Hyprland. Folio provides a top bar with workspace and window information, a bottom bar with time and notifications, and interactive menus for the system tray, audio, brightness, and session actions.

![Folio preview](./preview.png)

## Disclaimer

The core of this shell was created by [seg6](https://github.com/seg6). This repos is a modification for hyprland and an extension of the base shell found in his [dotfiles](https://github.com/seg6/dotfiles) at the time of commit [bdb4a58](https://github.com/seg6/dotfiles/commit/bdb4a581352a1ba993879a13ea00a39cf3bb8524)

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

## Greetd login screen

Folio includes a standalone Quickshell greeter at `greetd.qml`. It uses Quickshell's `Greetd` service for authentication and reuses the animated, ordered-dither artwork from the WORDS view. The greeter launches Hyprland automatically after successful authentication. Set `FOLIO_GREETD_USER` to prefill an account and open directly at the password prompt; built-in restart and shutdown actions are also available.

Greetd does not provide a Wayland compositor, so run the greeter inside a kiosk compositor such as Cage. Install Cage and make the Folio files readable by the greeter account (a system-wide location avoids home-directory permission issues):

```sh
sudo install -d -m 755 /usr/local/share/folio
sudo cp -a ~/.config/quickshell/folio/. /usr/local/share/folio/
```

Set `/etc/greetd/config.toml` to use Folio as greetd's default session:

```toml
[terminal]
vt = 1

[default_session]
command = "cage -s -- quickshell -p /usr/local/share/folio/greetd.qml"
user = "greeter"
```

The optional `FOLIO_GREETD_USER` environment variable can prefill the account and start authentication immediately, e.g. set the command to `env FOLIO_GREETD_USER=alice cage -s -- quickshell -p /usr/local/share/folio/greetd.qml`. The greeter uses Folio's default colors unless the greeter account has its own Folio config.

Once Cage and the command work, disable your current display manager (if any) and enable greetd, for example `sudo systemctl disable --now gdm.service` followed by `sudo systemctl enable --now greetd.service` (replace `gdm.service` with your current manager). Keep a TTY or SSH route available while testing so you can recover from a greeter configuration error. If greetd is already your display manager, changing `[default_session]` and restarting `greetd.service` is enough.

## Configuration

Folio reads one Lua configuration file from `~/.config/folio/folio.lua` (or `$XDG_CONFIG_HOME/folio/folio.lua`). 
An example configuration can be found below.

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
    battery = {
      warning = 0.2,
      critical = 0.1,
    },
    tray = {
        keep_open_on_menu = true -- false will close tray when right-clicking a tray icon to open its menu
    },
    city = "Frankfurt",
    place = "Frankfurt",
    latitude = 50.11,
    longitude = 8.68,
})
  ```
