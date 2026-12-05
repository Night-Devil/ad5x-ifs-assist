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

The plugin does not depend on slicing — no changes to machine start
G-code or anything else in the slicer. Only the following is required:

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

If you print NOT through the IFS (spool straight into the extruder) —
run `IFS_ASSIST_STOP` before such prints, otherwise the channel stays
clamped.

## 3. Checks before the first real print

1. `IFS_ASSIST_START` while idle -> a console message, the tick is
   silent.
2. A short single-color TPU print -> nudges only during printing, the
   head does not stutter.
3. A model with retractions -> no feed errors.
4. Make sure the `IFS_F10`/`F24`/`F39` macros in your Z-Mod build
   accept the `PRUTOK`, `LEN`, `SPEED`, `WAIT` parameters (the macro
   list and parameters are visible in Fluidd).

## Troubleshooting

| Symptom | Fix |
|---|---|
| ENABLE_PLUGIN: «Плагин не найден в файлах moonraker.conf...» | The `[update_manager ad5x-ifs-assist]` block is missing from `user.moonraker.conf` (section 1, step 2) or the printer was not rebooted after adding it |
| ENABLE_PLUGIN: repository not found | The repository must be Public, URL free of typos; otherwise use the Restore button in Updates, or install via SSH (section 1, step 5b) |
| «Основной файл плагина не найден» | The repository lacks `ad5x-ifs-assist.cfg` or is behind the latest commit — git pull / reinstall |
| Macros missing | Check `[include ad5x-ifs-assist.cfg]` in printer.cfg, then RESTART |
| Plugin changes not applied after update | Run RESTART (or FIRMWARE_RESTART) in Fluidd — the cfg is only re-read on restart |
| Conflict with Bambufy/lessWaste/Nopoop | Color-change plugins and the assist are incompatible — pick one |

## Uninstalling

1. In the console: `DISABLE_PLUGIN name=ad5x-ifs-assist`
2. Delete the `mod_data/plugins/ad5x-ifs-assist` folder (Fluidd or SSH).
3. The `[update_manager ad5x-ifs-assist]` block in
   `user.moonraker.conf`:
   - **remove** it if the plugin will not be needed again;
   - **keep** it if you plan to reinstall — then reinstalling boils
     down to "Restore" + `ENABLE_PLUGIN`.
4. Reboot the printer.

## For the plugin author

- `install.sh`, `update.sh`, `uninstall.sh` must carry the executable
  bit in the repository
  (`git update-index --chmod=+x install.sh update.sh uninstall.sh`).
- The config name is uniform across all scripts: `ad5x-ifs-assist.cfg`
  (with hyphens, matching the plugin folder). Do not rename.
