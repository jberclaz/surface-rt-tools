# surface-rt-tools

Desktop helpers for Linux on the first-generation **Microsoft Surface RT** (Tegra 3), written
for an Xfce desktop (X11, or Wayland with labwc). Each part can be installed on its own.

| Part | What it does |
|---|---|
| **rotation** (`srt-rotate`, `srt-autorotate`) | Screen and touchscreen follow the accelerometer (rot8). Rotation lock and fixed orientations from the menu, a panel widget that toggles auto-rotate. The setting is kept across logins. |
| **osk** (`srt-osk`, `srt-osk-cover`) | On-screen keyboard (wvkbd) that appears when the Touch/Type Cover is detached and hides when it's attached. Panel widget and menu entry to show/hide it by hand. |
| **idle-lock** (`srt-idle-lock-start`) | Wayland screen lock with swayidle and gtklock: locks when the Xfce Power Manager switches the screen off, and before every suspend. No settings of its own: the delay follows the power manager (see below). |
| **charge-limit** | Battery charge limit through the Surface RT embedded controller: keep the battery between 75 and 80 %, hold, or charge fully; one-shot full charge. Service, settings dialog, panel indicator. See [charge-limit/README.md](charge-limit/README.md). |
| **config** | udev rule giving the seat user access to the cover keyboard (for [keyclick](https://github.com/jberclaz/keyclick)'s Wayland backend), and a gtklock config that shows [gtklock-osk-module](https://github.com/jberclaz/gtklock-osk-module)'s keyboard while the cover is detached. |

## Install

```sh
sudo make install                 # everything
sudo make install-rotation        # or one part: install-osk, install-idle-lock,
                                  # install-charge-limit, install-config
sudo systemctl preset charge-limit          # if you installed charge-limit with make
                                            # (packages apply the preset themselves)
```

`DESTDIR`, `PREFIX` and `SYSCONFDIR` work as usual. Scripts go to `/usr/bin` (`charge-limit` to
`/usr/sbin`), autostart entries to `/etc/xdg/autostart`.

### Dependencies

| Part | Needs |
|---|---|
| rotation | rot8, systemd (user instance); X11: xrandr, xinput; Wayland: wlr-randr, and `<touch mapToOutput="LVDS-1"/>` in labwc's `rc.xml` |
| osk | wvkbd (`wvkbd-deskintl`), udev (`udevadm`), busybox |
| idle-lock | swayidle, gtklock, xfce4-power-manager, xfconf (`xfconf-query`), udev (`udevadm`), procps or busybox (`pgrep`) |
| charge-limit | python3, PyGObject, GTK 3, polkit, i2c-tools |
| panel widgets | xfce4-genmon-plugin; notifications: libnotify (`notify-send`) |

### Panel widgets

Panel → Add New Items → Generic Monitor, then set its command to `srt-rotate genmon`,
`srt-osk genmon` or `charge-limit-genmon`, no label. `srt-rotate` and `srt-osk` refresh their
widget themselves when the state changes, so a long period is fine; use 10 s for
`charge-limit-genmon`.

### idle-lock settings

All in the Xfce Power Manager:

| Setting | Effect |
|---|---|
| Display → "Switch off after" (on battery / plugged in) | The screen switches off and the session locks at the same moment. "Never" also turns the idle lock off. |
| System → "When inactive for" | Suspend when idle (the power manager does this; every suspend is locked first). |
| Presentation mode (power manager panel plugin) | No screen off, no lock, no suspend, e.g. while playing with a gamepad, which doesn't count as activity. |

"Put to sleep after" has no effect on Wayland: the power manager only uses "Switch off after"
there. Changes apply at once, as does plugging the charger in or out.

## About

Used daily on a Surface RT running postmarketOS-based Nura with Xfce. Hardware names
(output `LVDS-0`/`LVDS-1`, touchscreen `hid-over-i2c 03EB:8207`, cover at i2c `5-0000`, EC on
i2c bus 4) are the Surface RT's, so these scripts are not meant for other devices as they are.

Developed with the help of an AI assistant (Claude); reviewed and tested by the author.

License: MIT.
