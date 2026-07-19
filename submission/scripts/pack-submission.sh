#!/usr/bin/env zsh
# 打包参赛源码：03-旅忆鸿蒙+羊了个咩.zip
set -euo pipefail

# 本脚本位于 TravelMemoryMuseum/submission/scripts/
PROJ="$(cd "$(dirname "$0")/../.." && pwd)"
OUT_DIR="${PROJ}/submission/dist"
NAME="03-旅忆鸿蒙+羊了个咩"
ZIP_PATH="${OUT_DIR}/${NAME}.zip"
STAGE="${OUT_DIR}/${NAME}"

rm -rf "${STAGE}" "${ZIP_PATH}"
mkdir -p "${STAGE}"

rsync -a \
  --exclude '.hvigor' \
  --exclude '.idea' \
  --exclude '**/build' \
  --exclude 'oh_modules' \
  --exclude '.git' \
  --exclude 'submission/dist' \
  --exclude 'supabase/credentials.env' \
  --exclude '*.hap' \
  --exclude '.DS_Store' \
  "${PROJ}/" "${STAGE}/TravelMemoryMuseum/"

cp "${PROJ}/submission/提交清单.md" "${STAGE}/README-提交说明.md"
cp "${PROJ}/submission/01-作品说明文档-羊了个咩.md" "${STAGE}/" 2>/dev/null || true
cp "${PROJ}/submission/02-演示视频录制提纲.md" "${STAGE}/" 2>/dev/null || true

HAP=$(find "${PROJ}/entry/build" -name "*.hap" 2>/dev/null | head -1 || true)
if [[ -n "${HAP}" ]]; then
  mkdir -p "${STAGE}/hap"
  cp "${HAP}" "${STAGE}/hap/"
  echo "Included HAP: ${HAP}"
fi

(
  cd "${OUT_DIR}"
  zip -r "${NAME}.zip" "${NAME}" -x "*.DS_Store"
)

echo ""
echo "OK -> ${ZIP_PATH}"
ls -lh "${ZIP_PATH}"
