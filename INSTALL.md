# ad5x-ifs-assist installation guide (Flashforge AD5X, Z-Mod)

> ⚠️ **BETA / UNTESTED.** This plugin has never been run on real
> hardware. Install and use at your own risk. The author is not
> responsible for any damage to your printer, ruined filament or any
> other consequences. Russian version: [INSTALL-RU.md](INSTALL-RU.md).

## 1. Create the GitHub repository

1. github.com -> "+" -> New repository: name `ad5x-ifs-assist`, Public,
   do NOT check "Add a README" -> Create.
2. Add file -> Upload files -> drag all plugin files -> Commit.
3. Green Code button -> Codespaces -> Create codespace -> in the
   terminal:

       chmod +x install.sh uninstall.sh update.sh
       git add -A && git commit -m "exec rights" && git push

   Close the Codespace. Without this step Z-Mod will not run the
   installation (Permission denied).

## 2. Set up the printer

1. Open `mod_data/user.moonraker.conf` (Fluidd: settings -> Config
   Files, or via SSH).
2. Append to the end:

       [update_manager ad5x-ifs-assist]
       type: git_repo
       channel: dev
       path: /root/printer_data/config/mod_data/plugins/ad5x-ifs-assist
       origin: https://github.com/Night-Devil/ad5x-ifs-assist.git
       is_system_service: False
       primary_branch: main

3. Reboot the printer.
4. In the console: `ENABLE_PLUGIN name=ad5x-ifs-assist`
5. Check: the macro list now contains `IFS_ASSIST_START` and
   `IFS_ASSIST_STOP`.
6. Load TPU into an IFS slot the normal way, then run
   `IFS_ASSIST_START` - the channel clamps and a message appears in
   the console. Done.

Nothing needs to be started from the slicer: the plugin activates
itself at print start and stops after the print (see section 3).

## 3. Slicer setup (OrcaSlicer)

The plugin does not depend on slicing - do not change the machine
start/end G-code and do not add anything else to the slicer.
Required only:

1. **TPU filament profile** (the IFS slot holding TPU):
   - Filament start G-code: `IFS_ASSIST_START`
   - Filament end G-code: `IFS_ASSIST_STOP`
   - temperature 220-230 C;
   - print speed 20-40 mm/s, max volumetric speed ~4 mm3/s;
   - retraction: 1-2 mm at 25-30 mm/s (direct drive; more - TPU
     oozes in the nozzle and the assist works worse).

2. **Send to printer**: enable "Use 3MF instead of G-code"
   (Orca 2.5+ with Z-Mod 1.7.5+), protocol Klipper/Octo - otherwise
   color changes and the IFS will not work.

3. **Slot selection**: pick the IFS slot in Orca as a regular
   filament. The assist works with the printer's active channel.

If you print NOT through the IFS (spool directly in the extruder) -
run `IFS_ASSIST_STOP` before such a print, otherwise the channel
stays clamped.

## 4. Checks before the first real print

1. `IFS_ASSIST_START` in idle -> console message, the tick is silent.
2. Short single-color TPU print -> pushes only during printing, the
   head does not stutter.
3. A model with retractions -> no feed errors.
4. Make sure the macros `IFS_F10`/`F24`/`F39` in your Z-Mod version
   accept the parameters `PRUTOK`, `LEN`, `SPEED`, `WAIT` (the macro
   list and their parameters are visible in Fluidd).

## Troubleshooting

| Symptom | Fix |
|---|---|
| ENABLE_PLUGIN: repository not found | Repository must be Public, no typos in the URL |
| Permission denied during install | Step 3 of section 1 (chmod) not done |
| Macros missing | Check `[include ad5x_ifs_assist.cfg]` in printer.cfg, then RESTART |
| Conflict with Bambufy/lessWaste/Nopoop | Color-change plugins and the assist are incompatible - pick one |

## Uninstall

`DISABLE_PLUGIN name=ad5x-ifs-assist` -> remove the block from
`user.moonraker.conf` -> reboot the printer.
