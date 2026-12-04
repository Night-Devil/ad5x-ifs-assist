**English version** | [Русская версия](README-RU.md)

---

# ad5x-ifs-assist

Assist feed for soft filament (TPU) from the IFS tower of the
**Flashforge AD5X** running **Z-Mod** firmware. The plugin feeds
filament based on the actual E-axis consumption: it runs in a standby
mode, can be started at any time and waits for a print; feeding happens
only during printing and pause, in ticks once per second.

> Not suitable for other Flashforge printers (AD5M/AD5M Pro) - they
> have no IFS tower.

Logic:
- every 1 s the E position is read (`gcode_position[3]`), the delta is
  accumulated in `deficit`;
- when the accumulated consumption reaches the threshold (`min`,
  2 mm by default), the IFS pushes a portion (`IFS_F10`, up to `max`
  5 mm) at a speed chosen so the head freeze does not exceed
  `tblock` (0.2 s);
- retractions cancel deficit (negative balance), `G92 E0` is not
  counted as a rollback;
- when the IFS is busy (filament change), the tick is skipped;
- channel clamp `IFS_F24` - on start, release `IFS_F39` - on
  `IFS_ASSIST_STOP`.

## Installation

Full guide: [INSTALL.md](INSTALL.md) (Russian for now)

1. Append to the end of `mod_data/user.moonraker.conf` on the printer:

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

## Usage

- `IFS_ASSIST_START` - start standby mode (clamps the channel, F24);
- `IFS_ASSIST_STOP` - stop (releases the channel, F39).

### Slicer integration (recommended)

The plugin does not detect the material by itself - the assist is
started from the TPU filament profile in OrcaSlicer: the slicer knows
which slot holds TPU and runs the filament G-code on every entry to it.

In OrcaSlicer open the TPU filament profile (Filament Settings) and add:

- Filament start G-code: `IFS_ASSIST_START`
- Filament end G-code: `IFS_ASSIST_STOP`

Nothing else needs to be changed in the slicer: do not touch the
machine start/end G-code. When printing regular plastic the assist
never starts; in multi-color prints it starts and stops automatically
on every entry to / exit from the TPU slot.

If you print TPU NOT through the IFS (spool directly in the extruder) -
run `IFS_ASSIST_STOP` before such a print.

### Tuning variables in `_IFS_ASSIST_VARS`

- `min` - accumulated consumption threshold before a push
  (lower = faster reaction);
- `max` - maximum per single push;
- `tblock` - allowed head freeze;
- `speed_min`/`speed_max` - IFS feed speed limits;
- `verbose` - 1 with console messages, 0 - silent.

## Checks before real printing

1. Make sure `IFS_F24`/`IFS_F39`/`IFS_F10` in your Z-Mod version accept
   the parameters `PRUTOK`, `LEN`, `SPEED`, `WAIT` (the macro list is
   visible in Fluidd/Mainsail).
2. `IFS_ASSIST_START` at idle - the channel clamps, a message appears
   in the console; the tick stays silent while no print is running.
3. Short single-color TPU print: pushes only during printing and pause,
   speed not above 1500 mm/min, no head jerks.
4. Print with retractions: no feed errors, deficit does not grow
   positive during rollbacks.

## Incompatibilities

Color-change plugins (Bambufy, lessWaste, Nopoop) rewrite the same IFS
feed - using both at the same time is not possible, choose one.

## Uninstall

1. In the console: `DISABLE_PLUGIN name=ad5x-ifs-assist`
2. Remove the `[update_manager ad5x-ifs-assist]` section from
   `mod_data/user.moonraker.conf`.
3. Reboot the printer.
