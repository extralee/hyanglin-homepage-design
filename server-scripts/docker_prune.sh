#!/bin/bash
# =============================================================================
# docker_prune.sh
# Docker 빌드 캐시 및 미사용 리소스 정기 자동 정리
# - 7일(168시간) 이상 지난 미사용 BuildKit 캐시 삭제
# - 태그 없는 댕글링(dangling) 이미지 안전 정리
# =============================================================================

LOG_DIR="/home/wonhyukc/logs"
LOG_FILE="$LOG_DIR/docker_prune.log"
mkdir -p "$LOG_DIR"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] === Docker 정기 유지보수 시작 ===" >> "$LOG_FILE"

# 1. 3일(72시간) 이상 지난 미사용 빌드 캐시 정리
#    (기존 7일 보관 → 3일 단축: 33GB 누적 인시던트 방지, #105)
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 1. 빌드 캐시 정리 (3일 이상 경과)" >> "$LOG_FILE"
docker builder prune -a -f --filter "until=72h" >> "$LOG_FILE" 2>&1

# 2. 미참조 댕글링(dangling) 이미지 정리
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 2. 댕글링 이미지 정리" >> "$LOG_FILE"
docker image prune -f >> "$LOG_FILE" 2>&1

# 3. 정리 후 디스크 상태 기록
DISK_ROOT=$(df -h / | awk 'NR==2 {print $3 "/" $2 " (" $5 ")"}')
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 정리 완료 — 루트 디스크: ${DISK_ROOT}" >> "$LOG_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] === Docker 정기 유지보수 완료 ===" >> "$LOG_FILE"
