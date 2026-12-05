#!/bin/bash
# ad5x-ifs-assist: установка плагина на AD5X (Z-Mod / Klipper)
# Идемпотентный: повторный запуск не создаёт дублей в конфигах
# и чинит ранее повреждённые строки (например, \[include ...\] со слэшами).

set -e

REPO_URL="https://github.com/Night-Devil/ad5x-ifs-assist.git"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="/usr/data/config"
PLUGIN_DIR="$CONFIG_DIR/mod_data/plugins/ad5x-ifs-assist"
PRINTER_CFG="$CONFIG_DIR/printer.cfg"
MOONRAKER_CONF="$CONFIG_DIR/mod_data/user.moonraker.conf"

echo "=== ad5x-ifs-assist: установка ==="

# 1. Файлы плагина: клон из репозитория, иначе копия локальных файлов
mkdir -p "$(dirname "$PLUGIN_DIR")"
copied=0
if command -v git >/dev/null 2>&1; then
    if [ -d "$PLUGIN_DIR/.git" ]; then
        echo "Плагин уже клонирован, обновляю из $REPO_URL ..."
        if git -C "$PLUGIN_DIR" pull --ff-only; then copied=1; fi
    else
        rm -rf "$PLUGIN_DIR"
        if git clone --depth 1 "$REPO_URL" "$PLUGIN_DIR"; then
            copied=1
            echo "OK: плагин склонирован в $PLUGIN_DIR"
        fi
    fi
fi
if [ "$copied" -ne 1 ]; then
    mkdir -p "$PLUGIN_DIR"
    if [ -f "$SRC_DIR/ad5x-ifs-assist.cfg" ]; then
        cp "$SRC_DIR/ad5x-ifs-assist.cfg" "$PLUGIN_DIR/ad5x-ifs-assist.cfg"
        echo "OK: файлы плагина скопированы в $PLUGIN_DIR (без git)"
    else
        echo "ОШИБКА: $SRC_DIR/ad5x-ifs-assist.cfg не найден"
        exit 1
    fi
fi

# 2. Include в printer.cfg: сначала вычистить ВСЕ старые строки
#    (правильные, кривые со слэшами, дубли), потом вставить одну чистую
if [ -f "$PRINTER_CFG" ]; then
    sed -i '/ad5x-ifs-assist\.cfg/d' "$PRINTER_CFG"
    sed -i "1i [include ./mod_data/plugins/ad5x-ifs-assist/ad5x-ifs-assist.cfg]" "$PRINTER_CFG"
    echo "OK: include добавлен в printer.cfg (одна строка, без дублей)"
else
    echo "ОШИБКА: $PRINTER_CFG не найден"
    exit 1
fi

# 3. Блок update_manager — только если его нет
if [ -f "$MOONRAKER_CONF" ]; then
    sed -i '/\[update_manager ad5x-ifs-assist\]/,/primary_branch: main/d' "$MOONRAKER_CONF"
    cat >> "$MOONRAKER_CONF" <<EOF

[update_manager ad5x-ifs-assist]
type: git_repo
primary_branch: main
path: $PLUGIN_DIR
origin: $REPO_URL
EOF
    echo "OK: update_manager добавлен в user.moonraker.conf"
else
    echo "ПРЕДУПРЕЖДЕНИЕ: $MOONRAKER_CONF не найден — кнопка «Обновить» не появится"
fi

echo ""
echo "Готово. В консоли Klipper выполните:"
echo "  ENABLE_PLUGIN name=ad5x-ifs-assist"
echo "  RESTART"
