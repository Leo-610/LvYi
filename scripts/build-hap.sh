#!/bin/zsh
# 确保 macOS 能找到 DevEco 自带的 Java（PackageHap 依赖 `java` 命令）
set -euo pipefail

JBR="/Applications/DevEco-Studio.app/Contents/jbr"
JVM_LINK="$HOME/Library/Java/JavaVirtualMachines/DevEco-JBR.jdk"

if [[ ! -x "$JBR/Contents/Home/bin/java" ]]; then
  echo "未找到 DevEco JBR: $JBR"
  echo "请先安装 DevEco Studio，或手动安装 JDK 17+/21 并设置 JAVA_HOME"
  exit 1
fi

mkdir -p "$HOME/Library/Java/JavaVirtualMachines"
ln -sfn "$JBR" "$JVM_LINK"

export JAVA_HOME="${JAVA_HOME:-$JBR/Contents/Home}"
export PATH="$JAVA_HOME/bin:$PATH"
export DEVECO_SDK_HOME="${DEVECO_SDK_HOME:-/Applications/DevEco-Studio.app/Contents/sdk}"

echo "JAVA_HOME=$JAVA_HOME"
java -version

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

HVIGOR="/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin/hvigorw.js"
NODE="/Applications/DevEco-Studio.app/Contents/tools/node/bin/node"

"$NODE" "$HVIGOR" --mode module -p module=entry@default -p product=default assembleHap --analyze=normal --parallel "$@"
