#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ -f "${PROJECT_DIR}/.env" ]] && set -a && source "${PROJECT_DIR}/.env" && set +a

LOG_DIR="${HOME}/logs"
LOG_FILE="${LOG_DIR}/system_monitor.log"

mkdir -p "${LOG_DIR}"

TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Capture CPU usage (100 - idle%)
CPU_USAGE=$(top -bn1 | grep 'Cpu(s)' | grep -oE '[0-9.]+ id' | awk '{printf "%.1f%%", 100-$1}')

# Capture Memory usage
MEM_USAGE=$(free -m | awk '/^Mem:/ {printf "%dMi / %dMi (%.1f%%)", $3, $2, $3*100/$2}')

# Capture Disk usage for root filesystem
DISK_USAGE=$(df -h / | awk 'NR==2 {printf "%s / %s (%s)", $3, $2, $5}')

{
  echo "=========================================="
  echo "Timestamp : ${TIMESTAMP}"
  echo "CPU Usage : ${CPU_USAGE}"
  echo "Memory    : ${MEM_USAGE}"
  echo "Disk (/)  : ${DISK_USAGE}"
} >> "${LOG_FILE}"

# Optional: upload log to Azure Blob Storage if configured
if [[ -n "${AZURE_STORAGE_ACCOUNT:-}" ]] && command -v az >/dev/null 2>&1; then
  az storage blob upload \
    --account-name "${AZURE_STORAGE_ACCOUNT}" \
    --container-name "${AZURE_CONTAINER_NAME:-sample-blobs}" \
    --name "system_monitor.log" \
    --file "${LOG_FILE}" \
    --overwrite \
    --auth-mode login >/dev/null 2>&1 || true
fi
