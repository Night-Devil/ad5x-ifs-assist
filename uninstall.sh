#!/bin/bash
# ad5x-ifs-assist: удаление. Порядок критичен: сначала include из printer.cfg,
# потом всё остальное — иначе Klipper упадёт («Printer is halted»).

set -e

CONFIG_DIR="/usr/data/config"
PRINTER_CFG="$CONFIG_DIR/printer.cfg"
MOONRAKER_CONF="$CONFIG_DIR/mod_data/user.moonraker.conf"
PLUGIN_DIR="$CONFIG_DIR/mod_data/plugins/ad5x-ifs-assist"

echo "=== ad5x-ifs-assist: удаление ==="

if [ -f "$PRINTER_CFG" ]; then
    sed -i '/ad5x-ifs-assist\.cfg/d' "$PRINTER_CFG"
    echo "OK: include убран из printer.cfg"
fi

if [ -f "$MOONRAKER_CONF" ]; then
    sed -i '/\[update_manager ad5x-ifs-assist\]/,/primary_branch: main/d' "$MOONRAKER_CONF"
    echo "OK: update_manager убран из user.moonraker.conf"
fi

rm -rf "$PLUGIN_DIR"
echo "OK: папка плагина удалена"

echo ""
echo "Готово. Выполните RESTART (или перезагрузите принтер)."
echo "После удаления уберите IFS_ASSIST_START/STOP из шаблона смены и профилей."
