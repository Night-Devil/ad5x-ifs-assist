#!/bin/bash
# ad5x-ifs-assist - установка
CONFIG_DIR="/root/printer_data/config"
PLUGIN_DIR="$CONFIG_DIR/mod_data/plugins/ad5x-ifs-assist"
CFG_NAME="ad5x-ifs-assist.cfg"

# 1. Скопировать cfg в корень конфигов
cp "$PLUGIN_DIR/$CFG_NAME" "$CONFIG_DIR/$CFG_NAME" || { echo "ERROR: $CFG_NAME not found in plugin dir"; exit 1; }

# 2. Убедиться, что printer.cfg включает плагин
if ! grep -qF "[include ${CFG_NAME}]" "$CONFIG_DIR/printer.cfg"; then
    echo "" >> "$CONFIG_DIR/printer.cfg"
    echo "[include ${CFG_NAME}]" >> "$CONFIG_DIR/printer.cfg"
    echo "Added include to printer.cfg"
fi

echo "Install complete. Run RESTART in Fluidd to apply."
