#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BIN="$ROOT/.build/release/DiskCleaner"
DEBUG_BIN="$ROOT/.build/debug/DiskCleaner"

need_build=0
if [[ ! -x "$BIN" && ! -x "$DEBUG_BIN" ]]; then
  need_build=1
fi

# Rebuild if sources newer than binary
if [[ -x "$BIN" ]]; then
  if find "$ROOT/Sources" -type f -newer "$BIN" | grep -q .; then
    need_build=1
  fi
elif [[ -x "$DEBUG_BIN" ]]; then
  if find "$ROOT/Sources" -type f -newer "$DEBUG_BIN" | grep -q .; then
    need_build=1
  fi
fi

if [[ "$need_build" -eq 1 ]]; then
  echo "正在编译 DiskCleaner（首次稍慢）…"
  if ! swift build -c release 2>/tmp/diskcleaner-build.log; then
    echo "Release 编译失败，尝试 debug…"
    cat /tmp/diskcleaner-build.log
    swift build
  fi
fi

if [[ -x "$BIN" ]]; then
  exec "$BIN"
elif [[ -x "$DEBUG_BIN" ]]; then
  exec "$DEBUG_BIN"
else
  echo "编译产物未找到，请查看错误日志。"
  exit 1
fi
