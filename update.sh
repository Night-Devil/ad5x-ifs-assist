#!/bin/bash
# ad5x-ifs-assist - обновление
CONFIG_DIR="/root/printer_data/config"
PLUGIN_DIR="$CONFIG_DIR/mod_data/plugins/ad5x-ifs-assist"
cp "$PLUGIN_DIR/ad5x_ifs_assist.cfg" "$CONFIG_DIR/ad5x_ifs_assist.cfg"
