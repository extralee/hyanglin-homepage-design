#!/usr/bin/env bash
# ==============================================================================
# 가비아 gCloud 방화벽 공인 IP 등록 실행기
#
# 실행 방법:
#   gabia-ip                     # 현재 공인 IP를 SSH(2222) 포트에 자동 등록
#   gabia-ip 2222 "정원혁 집"     # 포트 및 상세 설명 지정 등록
#   gabia-ip --manual            # 수동 웹 콘솔 입력 가이드만 출력
#   gabia-ip --reset             # 저장된 로그인 세션 초기화
# ==============================================================================
set -euo pipefail

# 이 스크립트가 위치한 디렉터리 기준으로 경로 설정
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV="/tmp/gabia-env"
PORT="${1:-2222}"
DESC="${2:-}"

cat << 'EOF'
==============================================================================
🛡️  가비아 gCloud 방화벽 IP 자동 등록 도구 (gabia-ip)
==============================================================================
📌 동작 방식:
   1. 현재 접속 환경의 공인 IP 자동 감지
   2. Playwright 전용 프로필로 가비아 gCloud 쿠키 추출
   3. 가비아 방화벽 그룹(fg_10074)에 SSH(2222) 인바운드 허용 규칙 자동 등록/갱신

⚠️  최초 실행 시 브라우저 창이 열려 가비아 로그인이 필요합니다.
   이후 실행부터는 저장된 세션으로 자동 동작합니다.
==============================================================================
EOF

if [ "${1:-}" = "--manual" ] || [ "${1:-}" = "-m" ]; then
  shift
  exec "${SCRIPT_DIR}/get-inbound-rule.sh" "${@}"
fi

if [ "${1:-}" = "--reset" ]; then
  rm -rf ~/.config/gabia-ip/browser-profile
  echo "✅ 로그인 세션이 초기화되었습니다. 다시 실행하면 로그인 창이 열립니다."
  exit 0
fi

# Playwright venv 확인 및 자동 설치
if [ ! -f "${VENV}/bin/python3" ]; then
  echo "📦 Playwright 환경 설치 중 (최초 1회)..."
  python3 -m venv "${VENV}"
  "${VENV}/bin/pip" install --quiet playwright requests
  "${VENV}/bin/python3" -m playwright install chromium
  echo "✅ 설치 완료"
fi

exec "${VENV}/bin/python3" "${SCRIPT_DIR}/auto-register-ip.py" "${PORT}" "${DESC}"
