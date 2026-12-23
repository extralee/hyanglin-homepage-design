#!/bin/bash
# =======================================================
# auto-block-crawlers.sh (SSOT: server-scripts/auto-block-crawlers.sh)
# 서버 경로: /data/www/hyanglin-home-infra/scripts/auto-block-crawlers.sh
# 목적: 과도한 동적 PHP 요청을 유발하는 분산 크롤러 IP 자동 차단 (#129, #130)
# - 정적 파일(CSS/JS/이미지/폰트 등) 제외하여 일반 방문자 오탐 원천 방지
# - Next.js RSC(_rsc=), /api/, /_next/, /expense/ 및 재정·출결 서비스 오탐 제외 (2026-12-21)
# - 로컬/도커/관리자 화이트리스트/구글봇/Cloudflare 프록시 대역 영구 제외
# =======================================================
set -euo pipefail

BLOCK_CONF="/data/www/hyanglin-home-infra/nginx/conf.d/blockips.inc"
LOG_FILE="/data/log/auto-block-crawlers.log"
NGINX_LOG="/data/log/nginx/access.log"
THRESHOLD=400

if [ ! -f "$NGINX_LOG" ]; then
  exit 0
fi

# 최근 5000줄에서 정적 리소스(XE Optimizer .css.php/.js.php 포함) 및 Next.js/재정/출결 정상 요청을 제외한 동적 200 OK 요청 중 고빈도 IP 추출
CANDIDATES=$(tail -n 5000 "$NGINX_LOG" \
  | awk '$9 == 200 && $7 !~ /\.(css|js|jpg|jpeg|png|gif|ico|svg|webp|woff|woff2|ttf|eot|pdf|mp4|mp3|swf|zip)(\?|$)/ && $7 !~ /\.(css|js)\.php(\?|$)/ && $7 !~ /(_rsc=|\/_next\/|\/api\/|\/expense\/|\/files\/cache\/optimized\/)/ && $11 !~ /(finance\.hyanglin\.org|test-finance\.hyanglin\.org|attendance\.kr)/ {print $1}' \
  | grep -vE "^(127\.|10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[0-1])\.|45\.115\.154\.229|211\.177\.80\.14|58\.233\.222\.210|219\.241\.102\.171|66\.249\.|173\.245\.(4[8-9]|5[0-9]|6[0-3])\.|103\.21\.24[4-7]\.|103\.22\.20[0-3]\.|103\.31\.[4-7]\.|141\.101\.(6[4-9]|[7-9][0-9]|1[0-1][0-9]|12[0-7])\.|108\.162\.(19[2-9]|2[0-4][0-9]|25[0-5])\.|190\.93\.(24[0-9]|25[0-5])\.|188\.114\.(9[6-9]|10[0-9]|11[0-1])\.|197\.234\.24[0-3]\.|198\.41\.(12[8-9]|1[3-9][0-9]|2[0-4][0-9]|25[0-5])\.|162\.15[8-9]\.|104\.(1[6-9]|2[0-7])\.|172\.(6[4-9]|7[0-1])\.|131\.0\.7[2-5]\.|2400:cb00:|2606:4700:|2803:f800:|2405:b500:|2405:8100:|2a06:98c0:|2c0f:f248:)" \
  | sort | uniq -c | awk -v th="$THRESHOLD" '$1 >= th {print $2}' || true)

ADDED=0
BACKUP=$(mktemp)
cp "$BLOCK_CONF" "$BACKUP"

for ip in $CANDIDATES; do
  if ! grep -qF "deny $ip;" "$BLOCK_CONF"; then
    echo "deny $ip; # auto-blocked $(date +%Y-%m-%d_%H:%M)" >> "$BLOCK_CONF"
    echo "[$(date "+%Y-%m-%d %H:%M:%S")] Added deny $ip;" >> "$LOG_FILE"
    ADDED=1
  fi
done

if [ "$ADDED" -eq 1 ]; then
  if docker exec hyanglin-home-infra-nginx-1 nginx -t >/dev/null 2>&1; then
    docker exec hyanglin-home-infra-nginx-1 nginx -s reload >/dev/null 2>&1
    echo "[$(date "+%Y-%m-%d %H:%M:%S")] nginx reloaded successfully" >> "$LOG_FILE"
  else
    cp "$BACKUP" "$BLOCK_CONF"
    echo "[$(date "+%Y-%m-%d %H:%M:%S")] ERROR: nginx -t failed, reverted blockips.inc" >> "$LOG_FILE"
  fi
fi

rm -f "$BACKUP"
