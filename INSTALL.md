# Installing ad5x-ifs-assist (Flashforge AD5X, Z-Mod)

> ⚠️ **BETA.** The plugin is written but has NOT yet been verified on a
> real printer. Install and use at your own risk. The author is not
> liable for printer damage, ruined filament or any other harm.
>
> Русская версия: [INSTALL-RU.md](INSTALL-RU.md).

## 1. Set up the printer

1. Open `mod_data/user.moonraker.conf` (Fluidd: settings -> Config
   Files, or via SSH).
2. Append at the end:

       [update_manager ad5x-ifs-assist]
       type: git_repo
       channel: dev
       path: /root/printer_data/config/mod_data/plugins/ad5x-ifs-assist
       origin: https://github.com/Night-Devil/ad5x-ifs-assist.git
       is_system_service: False
       primary_branch: main

   > **Important:** the block must exist BEFORE `ENABLE_PLUGIN`.
   > Without it, `ENABLE_PLUGIN` replies «Плагин ad5x-ifs-assist не
   > найден в файлах moonraker.conf...» — that is not a plugin error,
   > just a missing config entry. The block is added once and may stay
   > in place after uninstall (see "Uninstalling").

3. Reboot the printer.
4. In the console: `ENABLE_PLUGIN name=ad5x-ifs-assist`

5. If `ENABLE_PLUGIN` fails (repository not found, path missing, etc.),
   two options:

   **a) No SSH — the "Restore" button.** Open the Updates section in
   Fluidd: after the reboot a row named `ad5x-ifs-assist` appears.
   Click **Restore** next to it — Moonraker will clone the repository
   from `origin` into the configured `path`. Once done, run
   `ENABLE_PLUGIN name=ad5x-ifs-assist` again to register the plugin
   and run `install.sh`. Then reboot the printer.

   **b) Via SSH — manually:**

       chroot /usr/data/.mod/.zmod/
       cd /opt/config/mod_data/plugins/
       git clone https://github.com/Night-Devil/ad5x-ifs-assist.git
       exit

   Then run `ENABLE_PLUGIN name=ad5x-ifs-assist` again and reboot.

6. Check: `IFS_ASSIST_START` and `IFS_ASSIST_STOP` appear in the macro
   list.
7. Load TPU into the IFS slot the normal way, run `IFS_ASSIST_START` —
   the channel clamps and a message appears in the console. Done.

## Reinstalling (no SSH)

A full "wipe and reinstall" cycle using only the web UI:

1. In the Fluidd console: `DISABLE_PLUGIN name=ad5x-ifs-assist`
2. Config Files -> `mod_data/plugins/` -> delete the `ad5x-ifs-assist`
   folder (trash icon next to it).
3. Do **not** touch the `[update_manager ad5x-ifs-assist]` block in
   `user.moonraker.conf` — it is what makes the next install possible.
4. Reboot the printer.
5. Updates -> click **Restore** next to `ad5x-ifs-assist` (the button
   appears because the block exists but the folder does not — Moonraker
   re-fetches the repository).
6. In the console: `ENABLE_PLUGIN name=ad5x-ifs-assist`
7. Reboot and check the `IFS_ASSIST_START` / `IFS_ASSIST_STOP` macros.

## 2. Slicer setup (OrcaSlicer)

The assist needs nothing in the machine templates — no changes to
machine start G-code are required. Only the following (item 4 is a
recommendation, not a plugin requirement):

1. **TPU filament profile** (the IFS slot holding TPU):
   - Filament start G-code: `IFS_ASSIST_START`
   - Filament end G-code: `IFS_ASSIST_STOP`
   - temperature 220–230 C;
   - print speed 20–40 mm/s, max volumetric speed ~4 mm3/s;
   - retraction: 1–2 mm at 25–30 mm/s (direct drive; more causes TPU
     drooling in the nozzle and worse assist behaviour).

2. **Sending to the printer**: enable «Use 3MF instead of G-code»
   (Orca 2.5+ with Z-Mod 1.7.5+), protocol Klipper/Octo — otherwise
   color changes and IFS will not work.

3. **Slot selection**: pick the IFS slot in Orca as a regular
   filament. The assist works with the printer's active channel.

4. **Filament change G-code (Change filament G-code)**. If your
   profile uses a modified change template (Bambufy/Nopoop-like), it
   starts with `M204 S9000` — an acceleration of 9000 mm/s2 for the
   whole change procedure (tool change, flush, wipe) so it does not
   crawl at the TPU profile's low acceleration. At the end of the
   template the acceleration is restored:

       {if layer_z <= (initial_layer_print_height + 0.001)}
       M204 S[initial_layer_acceleration]
       {else}
       M204 S[default_acceleration]
       {endif}

   The assist does not need this line and its logic does not depend on
   it — it only speeds up the change itself. When adapting the
   template, keep the pair "set at the start — restore at the end".
   If the template calls the `_NOPOOP`, `_GOTO_TRASH`,
   `_SBROS_TRASH` macros, they must exist on the printer (see
   "Incompatibilities").

If you print NOT through the IFS (spool straight into the extruder) —
run `IFS_ASSIST_STOP` before such prints, otherwise the channel stays
clamped.

## 3. Checks before the first real print

1. `IFS_ASSIST_START` while idle -> console message, the tick is
   silent.
2. A short single-color TPU print -> nudges only while printing, no
   head stutter.
3. A model with retractions -> no feed errors.
4. Make sure the `IFS_F10`/`F24`/`F39` macros in your Z-Mod build
   accept the `PRUTOK`, `LEN`, `SPEED`, `WAIT` parameters (the macro
   list and their parameters are visible in Fluidd).

## Troubleshooting

| Symptom | Fix |
|---|---|
| ENABLE_PLUGIN: repository not found | The repository must be Public, URL without typos; or install manually via SSH (section 1, step 5) |
| "Main plugin file not found" | The repository lacks `ad5x-ifs-assist.cfg` or the last commit is missing — git pull / reinstall |
| No macros | Check `[include ad5x-ifs-assist.cfg]` in printer.cfg, then RESTART |
| Conflict with Bambufy/lessWaste/Nopoop | Color-change plugins and the assist are incompatible — choose one |

## Uninstalling

### Without SSH (via Fluidd)

1. In the Fluidd console: `DISABLE_PLUGIN name=ad5x-ifs-assist`
2. Config Files -> `mod_data/plugins/` -> delete the `ad5x-ifs-assist`
   folder.
3. Remove the `[update_manager ad5x-ifs-assist]` block from
   `mod_data/user.moonraker.conf`. If you plan to reinstall the plugin,
   you may keep the block — then reinstalling comes down to
   `ENABLE_PLUGIN` (see "Reinstalling").
4. Reboot the printer.

### Via SSH

1. Disable the plugin — in the Fluidd console:

       DISABLE_PLUGIN name=ad5x-ifs-assist

   (the web console is the standard path; continue via SSH from step 2).

2. Delete the plugin folder and cfg leftovers. Paths are duplicated
   because some directories are visible both through the Z-Mod chroot
   and directly under `/usr/data`:

       rm -rf /usr/data/config/mod_data/plugins/ad5x-ifs-assist
       rm -f  /usr/data/config/ad5x-ifs-assist.cfg
       rm -rf /usr/data/.mod/.zmod/opt/config/mod_data/plugins/ad5x-ifs-assist
       rm -f  /usr/data/.mod/.zmod/opt/config/ad5x-ifs-assist.cfg

3. Remove the include from `printer.cfg` and verify nothing is left:

       sed -i '/\[include ad5x-ifs-assist\.cfg\]/d' /usr/data/config/printer.cfg
       grep -ri "ifs-assist\|ifs_assist" /usr/data/config --include="*.cfg" --include="*.conf" 2>/dev/null

   The last command must return nothing (or only your
   `[update_manager ...]` block, if you keep it for reinstalling).

4. Remove the `[update_manager ad5x-ifs-assist]` block from
   `mod_data/user.moonraker.conf` manually (editor or Fluidd) if you
   are not planning a reinstall.
5. Reboot the printer:

       reboot

6. Check: `IFS_ASSIST_VARS` in the Fluidd console replies
   "Unknown command" — the macros are gone along with the plugin config.

## For the author

- The scripts `install.sh`, `update.sh`, `uninstall.sh` must have the
  executable bit set in the repository:
  `git update-index --chmod=+x *.sh`.
- The config name is the same in all scripts: `ad5x-ifs-assist.cfg`
  (with hyphens). Do not rename it — Z-Mod and the scripts look it up
  by exact name.
