**English version** | [Русская версия](README-RU.md)

---

# ad5x-ifs-assist

A soft-filament (TPU) feed assistant for the **IFS tower** of the
**Flashforge AD5X** running **Z-Mod** firmware. The plugin feeds
filament based on actual E-axis consumption: it idles in the
background, can be started at any time and simply waits for a print;
feeding happens only while printing or paused, in 1-second ticks.

> ⚠️ **BETA.** The plugin is written but has NOT yet been verified on a
> real printer. Install and use at your own risk. The author is not
> liable for printer damage, ruined filament or any other harm.

> Not suitable for other Flashforge printers — they have no IFS tower.

How it works:
- every 1 s the E position is read (`gcode_position[3]`), the delta is
  accumulated into `deficit`;
- when the accumulated consumption reaches the threshold (`min`,
  2 mm by default), the IFS pushes a portion (`IFS_F10`, up to `max`
  5 mm) at a speed chosen so head freezing never exceeds `tblock`
  (0.2 s);
- retractions offset the deficit (negative balance), `G92 E0` is not
  counted as retraction;
- while the IFS is busy (filament change) the tick is skipped;
- channel clamping `IFS_F24` on start, release `IFS_F39` on
  `IFS_ASSIST_STOP`.

## Installation

Full instructions: [INSTALL.md](INSTALL.md)

1. Append to `mod_data/user.moonraker.conf` on the printer:

```
[update_manager ad5x-ifs-assist]
type: git_repo
channel: dev
path: /root/printer_data/config/mod_data/plugins/ad5x-ifs-assist
origin: https://github.com/Night-Devil/ad5x-ifs-assist.git
is_system_service: False
primary_branch: main
```

2. Reboot the printer.
3. In the console: `ENABLE_PLUGIN name=ad5x-ifs-assist`

If `ENABLE_PLUGIN` cannot find the plugin — click **Restore** next to
the `ad5x-ifs-assist` row in the Fluidd Updates section, then repeat
`ENABLE_PLUGIN` and reboot. Details in INSTALL.md.

## Reinstalling

The full no-SSH cycle is described in [INSTALL.md](INSTALL.md),
section "Reinstalling (no SSH)": `DISABLE_PLUGIN` -> delete the plugin
folder -> reboot -> "Restore" in Updates -> `ENABLE_PLUGIN` -> reboot.

## Usage

- `IFS_ASSIST_START` — start the idle mode (clamps the channel, F24);
- `IFS_ASSIST_STOP` — stop (releases the channel, F39).

### Slicer integration (recommended)

The plugin does not detect the material itself — the assist is started
from the TPU filament profile in OrcaSlicer: the slicer knows which
slot holds TPU and executes the filament G-code every time it enters
that slot.

In OrcaSlicer open the TPU filament profile (Filament Settings) and set:

- Filament start G-code: `IFS_ASSIST_START`
- Filament end G-code: `IFS_ASSIST_STOP`

Do not touch the machine start and end G-code for the assist's sake.
When printing regular plastic the assist never starts; in multi-color printing it starts and stops automatically on
every entry to / exit from the TPU slot.

If the profile uses a modified filament-change G-code (a
Bambufy/Nopoop-like template), it usually starts with `M204 S9000`:
an acceleration of 9000 mm/s2 for the whole change procedure so it
does not crawl at the TPU profile's low acceleration. At the end of
the template the acceleration is restored
(`M204 S[default_acceleration]` / `M204 S[initial_layer_acceleration]`).
The assist does not need this line and its logic does not depend on
it — it only speeds up the change itself.

If you print TPU not through the IFS (spool straight into the
extruder) — run `IFS_ASSIST_STOP` before such prints.

### Tuning variables in `_IFS_ASSIST_VARS`

- `min` — accumulated consumption threshold before a nudge
  (lower = faster reaction);
- `max` — maximum per single nudge;
- `tblock` — allowed head freezing time;
- `speed_min`/`speed_max` — IFS feed speed limits;
- `verbose` — 1 prints console messages, 0 is silent.

## Checks before a real print

1. Make sure `IFS_F24`/`IFS_F39`/`IFS_F10` in your Z-Mod build accept
   the `PRUTOK`, `LEN`, `SPEED`, `WAIT` parameters (the macro list is
   visible in Fluidd/Mainsail).
2. `IFS_ASSIST_START` while idle — the channel clamps, a message
   appears; the tick is silent while no print is running.
3. A short single-color TPU print: nudges only during printing and
   pausing, speed not above 1500 mm/min, no head stutter.
4. A print with retractions: no feed errors, deficit must not grow
   positive during retracts.

## Incompatibilities

Color-change plugins (Bambufy, lessWaste, Nopoop) rewrite the same IFS
feed — they cannot be used at the same time, choose one.

## Uninstalling

Full instructions: [INSTALL.md](INSTALL.md), section "Uninstalling"
(with and without SSH variants).

Briefly, without SSH:

1. In the console: `DISABLE_PLUGIN name=ad5x-ifs-assist`
2. Delete the `mod_data/plugins/ad5x-ifs-assist` folder.
3. Remove the `[update_manager ad5x-ifs-assist]` section from
   `mod_data/user.moonraker.conf` (unless you plan a reinstall).
4. Reboot the printer.

Briefly, via SSH:

```
DISABLE_PLUGIN name=ad5x-ifs-assist   # in the Fluidd console
rm -rf /usr/data/config/mod_data/plugins/ad5x-ifs-assist
rm -f  /usr/data/config/ad5x-ifs-assist.cfg
rm -rf /usr/data/.mod/.zmod/opt/config/mod_data/plugins/ad5x-ifs-assist
rm -f  /usr/data/.mod/.zmod/opt/config/ad5x-ifs-assist.cfg
sed -i '/\[include ad5x-ifs-assist\.cfg\]/d' /usr/data/config/printer.cfg
reboot
```

