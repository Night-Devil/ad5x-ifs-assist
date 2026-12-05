#!/bin/bash
# ad5x-ifs-assist: обновление. install.sh идемпотентен — конфиги не замусорятся.

set -e
DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== ad5x-ifs-assist: обновление ==="
git -C "$DIR" pull --ff-only || echo "ПРЕДУПРЕЖДЕНИЕ: git pull не удался, продолжаю с локальными файлами"

"$DIR/install.sh"
