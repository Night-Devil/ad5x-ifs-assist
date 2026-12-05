#!/bin/bash
# ad5x-ifs-assist - удаление
CONFIG_DIR="/root/printer_data/config"
CFG_NAME="ad5x-ifs-assist.cfg"

# 1. Убрать include из printer.cfg
sed -i "/\[include ${CFG_NAME}\]/d" "$CONFIG_DIR/printer.cfg" && echo "Include removed from printer.cfg"

# 2. Удалить cfg из корня конфигов
rm -f "$CONFIG_DIR/$CFG_NAME" && echo "Removed $CONFIG_DIR/$CFG_NAME"

# 3. Папку плагина не трогаем - её удаляет Z-Mod при uninstall плагина
echo "Uninstall complete. Run RESTART in Fluidd to apply."
