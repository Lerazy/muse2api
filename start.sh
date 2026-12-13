#!/usr/bin/env bash
# muse2api 便携版一键启动（macOS / Linux）
# 首次运行会自动创建 .venv、安装依赖、生成 .env；之后直接秒启动。
set -eu

cd "$(dirname "$0")"
export PYTHONUTF8=1
export PYTHONIOENCODING=utf-8

# ---------- 1. 找一个可用的 Python ----------
PY=""
for c in "${PYTHON:-}" python3.13 python3.12 python3.11 python3.10 python3; do
  [ -n "$c" ] || continue
  if command -v "$c" >/dev/null 2>&1; then
    if "$c" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)' 2>/dev/null; then
      PY="$c"; break
    fi
  fi
done
if [ -z "$PY" ]; then
  echo "✗ 没找到 Python 3.10 以上版本。"
  echo "  macOS 可以执行: brew install python@3.13"
  echo "  Ubuntu/Debian: sudo apt install python3 python3-venv"
  exit 1
fi
echo "→ 使用 $($PY -V 2>&1)"

# ---------- 2. 虚拟环境与依赖 ----------
if [ ! -x .venv/bin/python ]; then
  echo "→ 首次运行，创建虚拟环境 .venv ..."
  "$PY" -m venv .venv
fi
if [ ! -f .venv/.deps-ok ]; then
  echo "→ 安装依赖（首次需要 1-2 分钟）..."
  ./.venv/bin/python -m pip install --quiet --upgrade pip
  ./.venv/bin/python -m pip install --quiet -r requirements.txt
  touch .venv/.deps-ok
fi

# ---------- 3. 配置文件 ----------
if [ ! -f .env ]; then
  cp .env.example .env
  echo "→ 已生成 .env（默认只监听 127.0.0.1:18610）"
fi

# ---------- 4. 读配置并启动 ----------
read -r HOST PORT KEY < <(./.venv/bin/python - <<'PY'
import config
c = config.CFG
print(c.host, c.port, "已设置" if c.api_key else "首次启动自动生成")
PY
)
# 兜底：万一配置读取为空，不要交给 uvicorn 空字符串（那会变成监听 0.0.0.0）
[ -n "${HOST:-}" ] || HOST=127.0.0.1
[ -n "${PORT:-}" ] || PORT=18610
[ -n "${KEY:-}" ] || KEY="首次启动自动生成"

CHROME=$(./.venv/bin/python -c 'import config;print(config.CFG.chromium)')
echo "→ 浏览器: ${CHROME}"
echo "→ API Key: ${KEY}（可在 .env 的 MUSE2API_KEY 查看）"
echo "→ 管理页: http://127.0.0.1:${PORT}/admin"
echo "→ 停止服务: 按 Ctrl+C"
echo

exec ./.venv/bin/python -m uvicorn app:app --host "$HOST" --port "$PORT"
