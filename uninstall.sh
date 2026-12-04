#!/bin/bash
# ad5x-ifs-assist - удаление
CONFIG_DIR="/root/printer_data/config"
sed -i '/\[include ad5x_ifs_assist\.cfg\]/d' "$CONFIG_DIR/printer.cfg"
rm -f "$CONFIG_DIR/ad5x_ifs_assist.cfg"
