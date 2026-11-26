# SDDM theme (login screen)

The ACO login screen, in the spirit of macOS: [SDDM](https://github.com/sddm/sddm) with the QML theme `aco`.

- **Idle**: the wallpaper with the date and a large clock; nothing else.
- **Any key or click** blurs the wallpaper and shows the round picture and name of the last user with a slim
  password field; a typed character already goes into the field. Enter or the arrow logs in, a wrong password shakes
  the field. *Anderer Benutzer* (only with several users) shows every user as a round picture.
- **Sleep, restart, power off** as round buttons at the bottom; the session (bottom left) only shows when there is a
  choice. Esc or a minute without input goes back to the clock.
- Same look as the rest of the desktop: the ACO wallpaper, accent colour and fonts from aco-theme, light text as on the
  lock screen. There is no bar on the login screen.

```bash
sudo aco-login enable                     # use SDDM from the next boot (never done automatically)
sudo aco-login theme michael              # take light/dark, accent and overrides from a user's aco-theme
sudo aco-login background ~/Pictures/my.jpg   # own image (--reset for the ACO one)
sudo aco-login avatar michael ~/Pictures/me.png   # round picture on the login screen
aco-login test                            # preview in a window inside a running session
aco-login status
```

If the greetd login (aco-greetd) is enabled, switch it off first: `sudo aco-greeter disable`.

## How it works

`aco-login theme` assembles the theme in `/var/lib/aco-sddm/themes/aco`: the QML files from
`/usr/share/arch-dotfiles/sddm/theme/`, `theme.conf` rendered by aco-theme from `aco-theme/theme.conf.tpl`, and the
background (the generated ACO wallpaper or your own). `/usr/lib/sddm/sddm.conf.d/zz-aco.conf` selects it and
remembers the last user and session; it is named to be read after SDDM's own `default.conf`, and files in
`/etc/sddm.conf.d/` still win. A drop-in for `sddm.service` re-renders the theme before each start when the package
changed. Pictures come from AccountsService (`/var/lib/AccountsService/icons/<user>`); without one the user's
initial is shown.

| File | Purpose |
| --- | --- |
| `theme/Main.qml` | Layout and behaviour; `Avatar.qml`, `PowerButton.qml`, `LinkButton.qml` are its parts |
| `aco-theme/theme.conf.tpl` | Colours, fonts, rounding (rendered by aco-theme) |
| `system/usr/bin/aco-login` | The command above |

## Security

The package only ships files below `/usr` and has no install scriptlet: it neither enables the service nor touches
`/etc`. Authentication is SDDM's PAM stack; there is no autologin. The theme only displays and forwards the password
to SDDM.

Package: `aco-arch-dotfiles-sddm`. Dependencies: sddm (Qt 6, with its X server), qt6-declarative, librsvg,
adwaita-fonts, ttf-jetbrains-mono-nerd, aco-theme, aco-wallpaper. Details: [PACKAGING.md](PACKAGING.md).
[MIT licence](LICENSE).
