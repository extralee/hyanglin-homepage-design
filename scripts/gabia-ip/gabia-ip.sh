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
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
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

# uv 및 Playwright 환경 확인 — 없으면 설치 안내 후 중지
if ! command -v uv >/dev/null 2>&1; then
  echo ""
  echo "❌ uv가 설치되어 있지 않습니다."
  echo "  curl -LsSf https://astral.sh/uv/install.sh | sh"
  echo ""
  exit 1
fi

# Playwright chromium 바이너리 확인
if ! uv run --project "${REPO_ROOT}" python -c "from playwright._impl._driver import compute_driver_executable" 2>/dev/null; then
  echo ""
  echo "❌ Playwright 패키지가 uv 환경에 없거나 손상되었습니다."
  echo ""
  echo "아래 명령어로 의존성 및 브라우저를 설치하세요:"
  echo ""
  echo "  uv sync --project \"${REPO_ROOT}\""
  echo "  uv run --project \"${REPO_ROOT}\" playwright install chromium"
  echo ""
  exit 1
fi

exec uv run --project "${REPO_ROOT}" python "${SCRIPT_DIR}/auto-register-ip.py" "${PORT}" "${DESC}"
