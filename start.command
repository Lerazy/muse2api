#!/bin/bash
# macOS 双击启动：会自动打开终端并运行 start.sh
cd "$(dirname "$0")" || exit 1
exec ./start.sh
