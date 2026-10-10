#!/bin/bash
# =============================================================================
# disk_alert.sh
# 모든 파티션 디스크 사용량을 30분마다 체크하여 임계치 초과 시 텔레그램 경고 발송
# =============================================================================

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
if [ -f "$DIR/settings.conf" ]; then
    source "$DIR/settings.conf"
fi

WARN_THRESHOLD="${DISK_WARN_THRESHOLD:-85}"
CRIT_THRESHOLD="${DISK_CRIT_THRESHOLD:-93}"
EVENT_LOG="${DISK_EVENT_LOG:-/home/wonhyukc/logs/disk_events.log}"
SERVER_NAME="${SERVER_NAME:-향린교회 서버}"
ALERT_SENT=0

mkdir -p "$(dirname "$EVENT_LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Checking disk usage on all partitions..."

# 모든 실제 파티션 순회 (tmpfs, devtmpfs 등 가상 파일시스템 제외)
while IFS= read -r line; do
    PARTITION=$(echo "$line" | awk '{print $1}')
    MOUNT=$(echo "$line"    | awk '{print $6}')
    USED=$(echo "$line"     | awk '{print $3}')
    TOTAL=$(echo "$line"    | awk '{print $2}')
    PERCENT=$(echo "$line"  | awk '{print $5}' | tr -d '%')

    # 숫자가 아닌 경우 건너뜀
    [[ ! "$PERCENT" =~ ^[0-9]+$ ]] && continue

    if [ "$PERCENT" -ge "$CRIT_THRESHOLD" ]; then
        LEVEL="CRITICAL"
        ICON="🚨"
        ALERT_SENT=1
    elif [ "$PERCENT" -ge "$WARN_THRESHOLD" ]; then
        LEVEL="WARNING"
        ICON="⚠️"
        ALERT_SENT=1
    else
        continue
    fi

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ${LEVEL}: ${MOUNT} at ${PERCENT}% (${USED}/${TOTAL})"

    # 이벤트 로그 기록 (daily_report.sh 가 읽음)
    echo "$(date '+%Y-%m-%d %H:%M:%S') | ${LEVEL} | ${MOUNT} | ${PERCENT}% used (${USED} / ${TOTAL}) | ${PARTITION}" >> "$EVENT_LOG"

    # 텔레그램 경고 발송
    if [ -n "$TELEGRAM_BOT_TOKEN" ] && [ -n "$TELEGRAM_CHAT_ID" ]; then
        # 전체 파티션 현황 한 줄 요약
        DISK_SNAPSHOT=$(df -h --output=source,size,used,pcent,target -x tmpfs -x devtmpfs -x squashfs 2>/dev/null \
            | tail -n +2 \
            | awk '{printf "  %s %s/%s (%s)%s", $5, $3, $2, $4, "%0A"}')

        MESSAGE="${ICON} <b>[향린 디스크 ${LEVEL}]</b>%0A"
        MESSAGE+="━━━━━━━━━━━━━━━━━━━━━━━━%0A"
        MESSAGE+="🖥  서버: ${SERVER_NAME}%0A"
        MESSAGE+="📂  경로: ${MOUNT} (${PARTITION})%0A"
        MESSAGE+="💾  사용량: <b>${PERCENT}%</b> (${USED} / ${TOTAL})%0A"
        MESSAGE+="⚠️  임계치: WARNING ${WARN_THRESHOLD}% / CRITICAL ${CRIT_THRESHOLD}%%0A"
        MESSAGE+="⏱  시각: $(date '+%Y-%m-%d %H:%M:%S') KST%0A"
        MESSAGE+="━━━━━━━━━━━━━━━━━━━━━━━━%0A"
        MESSAGE+="<b>전체 파티션 현황:</b>%0A"
        MESSAGE+="${DISK_SNAPSHOT}"

        curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
            -d "chat_id=${TELEGRAM_CHAT_ID}" \
            -d "text=${MESSAGE}" \
            -d "parse_mode=HTML" > /dev/null 2>&1

        echo "[$(date '+%Y-%m-%d %H:%M:%S')] 📢 텔레그램 디스크 ${LEVEL} 경고 발송 완료 (${MOUNT})"
    fi

done < <(df -h --output=source,size,used,avail,pcent,target -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | tail -n +2)

if [ "$ALERT_SENT" -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] All partitions OK (below ${WARN_THRESHOLD}% threshold)."
fi
