#!/usr/bin/env bash
set -euo pipefail

# 현재 공인 IP 감지
PUBLIC_IP=$(curl -s https://api.ipify.org 2>/dev/null || curl -s https://icanhazip.com 2>/dev/null || curl -s https://ifconfig.me 2>/dev/null)

if [ -z "$PUBLIC_IP" ]; then
  echo "❌ 공인 IP를 가져오지 못했습니다. 네트워크 연결을 확인하세요." >&2
  exit 1
fi

PORT="${1:-2222}"
TODAY=$(date +%Y%m%d)

# 설명 인자가 없으면 IP 정보를 조회하여 보강
if [ -n "${2:-}" ]; then
  DESC="$2"
else
  # ipinfo를 통한 ISP/지역 간략 정보 추출
  INFO=$(curl -s "https://ipinfo.io/${PUBLIC_IP}/json" 2>/dev/null || true)
  ORG=$(echo "$INFO" | grep -o '"org": "[^"]*' | cut -d'"' -f4 | awk '{print $NF}' || true)
  CITY=$(echo "$INFO" | grep -o '"city": "[^"]*' | cut -d'"' -f4 || true)
  TAG="${ORG}_${CITY}"
  TAG=${TAG#_}
  TAG=${TAG%_}
  if [ -n "$TAG" ]; then
    DESC="정원혁 (${TAG} ${PUBLIC_IP} ${TODAY})"
  else
    DESC="정원혁 (${PUBLIC_IP} ${TODAY})"
  fi
fi

echo "======================================================"
echo "🌐 현재 공인 IP: $PUBLIC_IP"
echo "📝 등록 설명    : $DESC"
echo "======================================================"
echo ""
echo "[가비아 gCloud 콘솔 인바운드 규칙 입력값]"
echo "------------------------------------------------------"
echo "- Service    : SSH (또는 USER)"
echo "- Protocol   : TCP"
echo "- Port       : $PORT ~ $PORT"
echo "- IP/CIDR    : $PUBLIC_IP/32"
echo "- 설명       : $DESC"
echo "------------------------------------------------------"
