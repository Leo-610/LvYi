#!/bin/zsh
# 后台轮询：检测到 DevEco 安装后自动打开旅忆工程
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SETUP="$PROJECT_DIR/scripts/setup-deveco.sh"
INTERVAL=15
MAX_MINUTES=120
START_TS=$(date +%s)

print "等待 DevEco Studio 安装中…（每 ${INTERVAL}s 检测一次，最长 ${MAX_MINUTES} 分钟）"
print "工程: $PROJECT_DIR"
print "安装完成后将自动执行 setup-deveco.sh"
print ""

while true; do
  NOW=$(date +%s)
  ELAPSED=$(( (NOW - START_TS) / 60 ))
  if (( ELAPSED >= MAX_MINUTES )); then
    print "超时未检测到 DevEco，请手动安装后运行:"
    print "  zsh \"$SETUP\""
    exit 1
  fi

  if [[ -d "/Applications/DevEco-Studio.app" || -d "/Applications/DevEco Studio.app" ]]; then
    print "检测到 DevEco，正在打开工程…"
    zsh "$SETUP"
    exit 0
  fi

  HIT="$(mdfind 'kMDItemCFBundleIdentifier == "com.huawei.devecostudio*"' 2>/dev/null | head -1 || true)"
  if [[ -n "${HIT:-}" && -d "$HIT" ]]; then
    print "检测到 DevEco: $HIT"
    zsh "$SETUP"
    exit 0
  fi

  print "[$(date +%H:%M:%S)] 尚未安装…已等待 ${ELAPSED} 分钟"
  sleep "$INTERVAL"
done
