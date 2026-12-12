# charge-limit — Surface RT battery charge limit

The Surface RT EC has a "Battery Thermal Limit" register (EC 0x00, written by Windows RT's
`BAT0._DSM`). On EC firmware 0x0a.0x0d it only knows two states: 100 = charge at the full rate,
anything lower = don't charge (the adapter keeps powering the tablet). The EC keeps the value
across suspend, reboot and power-off, so the service always writes 100 when it stops.

Kernels with `charge_behaviour` support in the surface-rt-ec driver (applied upstream in
December 2026, expected in Linux 7.5) expose the register as
`/sys/class/power_supply/surface-rt-battery/charge_behaviour` (`auto` / `inhibit-charge`);
otherwise the script falls back to `i2cset` on bus 4, address 0x0a.

## Modes (`/etc/charge-limit.conf`)

| Mode | Behaviour on the adapter |
|---|---|
| `limit` (default) | Keep the battery between `START` and `STOP` % (75–80) |
| `hold` | Don't charge; the battery stays where it is |
| `full` | Charge to 100 % |
| one-shot (`ONCE=1`) | Charge to 100 % now; ends by itself when the adapter is unplugged |

Below `FLOOR` (20 %) it always charges.

## Files

| File | Installed as |
|---|---|
| `charge-limit` | `/usr/sbin/charge-limit`: daemon (`run`) and CLI |
| `charge-limit.service` | systemd unit (`ExecStopPost` restores normal charging) |
| `charge-limit.conf` | `/etc/charge-limit.conf` |
| `charge-limit-settings` (+ `.desktop`) | "Battery Charging" dialog in the Xfce Settings Manager (Python, GTK 3) |
| `charge-limit-genmon` | Panel indicator for `xfce4-genmon-plugin`; click opens the dialog |
| `org.open-surface-rt.charge-limit.policy` | polkit: the local session can change the setting without a password; ssh needs one |

## CLI

```
charge-limit status [--short]          # anyone
sudo charge-limit limit|hold|full      # change mode
sudo charge-limit set START=70 STOP=80 # thresholds (20 <= START, START + 3 <= STOP <= 100)
sudo charge-limit once | cancel-once   # one-shot full charge
```

Changes are applied at once (the CLI sends SIGUSR1 to the service).

## Panel indicator

Panel → Add New Items → Generic Monitor, then in its properties: Command
`charge-limit-genmon`, no label, period 10 s. It shows the charge, ⏸ when the adapter is
on but the battery isn't charging, and the reason in the tooltip.

## Remove

`sudo systemctl disable --now charge-limit` (restores normal charging), then uninstall the package, or delete the files listed above.
