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

# 심볼릭 링크를 따라가서 실제 스크립트 위치 기준으로 경로 설정
SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do
  DIR="$(cd "$(dirname "$SOURCE")" && pwd)"
  SOURCE="$(readlink "$SOURCE")"
  # 상대 경로 심볼릭 링크 처리
  [[ "$SOURCE" != /* ]] && SOURCE="$DIR/$SOURCE"
done
SCRIPT_DIR="$(cd "$(dirname "$SOURCE")" && pwd)"
VENV="${HOME}/.local/share/gabia-env"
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

# Playwright venv 확인 — 없으면 설치 안내 후 중지
if [ ! -f "${VENV}/bin/python3" ]; then
  echo ""
  echo "❌ Playwright 환경이 설치되어 있지 않습니다."
  echo ""
  echo "아래 명령어를 순서대로 실행하여 설치하세요:"
  echo ""
  echo "  # 1. Python 가상환경 생성"
  echo "  python3 -m venv ${VENV}"
  echo ""
  echo "  # 2. 필요 패키지 설치"
  echo "  ${VENV}/bin/pip install playwright requests"
  echo ""
  echo "  # 3. Chromium 브라우저 설치"
  echo "  ${VENV}/bin/python3 -m playwright install chromium"
  echo ""
  echo "설치 완료 후 다시 gabia-ip 를 실행하세요."
  echo ""
  exit 1
fi

# Playwright chromium 바이너리 확인
if ! "${VENV}/bin/python3" -c "from playwright._impl._driver import compute_driver_executable" 2>/dev/null; then
  echo ""
  echo "❌ Playwright 패키지가 venv에 없거나 손상되었습니다."
  echo ""
  echo "아래 명령어로 재설치하세요:"
  echo ""
  echo "  ${VENV}/bin/pip install playwright requests"
  echo "  ${VENV}/bin/python3 -m playwright install chromium"
  echo ""
  exit 1
fi

exec "${VENV}/bin/python3" "${SCRIPT_DIR}/auto-register-ip.py" "${PORT}" "${DESC}"
