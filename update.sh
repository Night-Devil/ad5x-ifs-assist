#!/bin/bash
# ad5x-ifs-assist - обновление
CONFIG_DIR="/root/printer_data/config"
PLUGIN_DIR="$CONFIG_DIR/mod_data/plugins/ad5x-ifs-assist"
CFG_NAME="ad5x-ifs-assist.cfg"

# 1. Скопировать свежий cfg в корень конфигов
cp "$PLUGIN_DIR/$CFG_NAME" "$CONFIG_DIR/$CFG_NAME" || exit 1

# 2. Убедиться, что printer.cfg включает плагин (если ставится с нуля)
if ! grep -q "\[include ${CFG_NAME}\]" "$CONFIG_DIR/printer.cfg"; then
    echo "\[include ${CFG_NAME}\]" >> "$CONFIG_DIR/printer.cfg"
    echo "Added include to printer.cfg"
fi

echo "Update complete. Run RESTART in Fluidd to apply."
