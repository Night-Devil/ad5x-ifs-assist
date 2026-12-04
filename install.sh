#!/bin/bash
# ad5x-ifs-assist - установка
CONFIG_DIR="/root/printer_data/config"
PLUGIN_DIR="$CONFIG_DIR/mod_data/plugins/ad5x-ifs-assist"
SRC="$PLUGIN_DIR/ad5x_ifs_assist.cfg"
DST="$CONFIG_DIR/ad5x_ifs_assist.cfg"

cp "$SRC" "$DST"

if ! grep -q "ad5x_ifs_assist.cfg" "$CONFIG_DIR/printer.cfg"; then
    echo "" >> "$CONFIG_DIR/printer.cfg"
    echo "[include ad5x_ifs_assist.cfg]" >> "$CONFIG_DIR/printer.cfg"
fi
