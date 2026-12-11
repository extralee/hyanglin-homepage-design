#!/usr/bin/env bash
# ─────────────────────────────────────────────
# 향린교회 프로덕션 서버 자동 헬스 체크 (서버 내부 실행용)
# 위치: /home/wonhyukc/scripts/health-check-cron.sh
# Cron: 약 14분 간격 실행, 장애(FAIL) 발생 시 텔레그램 경보 발송
# ─────────────────────────────────────────────

# ── 텔레그램 설정 ─────────────────────────────
TELEGRAM_BOT_TOKEN="8037347881:AAEXiAPgEC3iEzv-6MwNC0AN2ughbtZqm3E"
TELEGRAM_CHAT_ID="-1004408048565"

# ── 내부 웹 엔드포인트 검증 대상 ──────────────
# 이름|내부포트|경로
SITES=(
  "향린 메인|8080|/"
  "향린 출석 관리|3101|/login"
  "안병무도서관(신규)|8093|/"
  "안병무도서관(레거시)|8087|/"
  "이양노 갤러리|8081|/home/"
  "법무법인오늘|8091|/home/"
  "박형규 기념사업회|8082|/"
  "해랑|8083|/"
  "교육비평|8084|/"
  "길목|8085|/new/"
  "심원 아카이브|8086|/"
  "로로브레인|8088|/"
  "비북|8089|/"
  "시네마 버킷리스트(Next)|8092|/"
)

# ── Nginx 라이브 SSL 인증서 검증 대상 (127.0.0.1:443 SNI) ──
# 이름|도메인
SSL_SITES=(
  "향린 메인|www.hyanglin.org"
  "향린 재정|finance.hyanglin.org"
  "향린 출석|attn.hyanglin.org"
  "새교우 안내|new.hyanglin.org"
  "향린 2026|2026.hyanglin.org"
  "안병무도서관|www.ahn-library.org"
  "이양노 갤러리|www.ongallery.co.kr"
  "법무법인오늘|www.xn--wh1b76ni4aba943jj2b.com"
  "박형규 기념사업회|www.parkhyungkyu.org"
  "해랑|www.haerangart.com"
  "교육비평|www.educrit.org"
  "길목|www.gilmok.org"
  "심원 아카이브|www.simwon.org"
  "로로브레인|www.rorobrain.com"
  "비북|www.b-book.co.kr"
  "시네마 버킷리스트|www.cinemabucketlist.com"
  "출석(attendance.kr)|attendance.kr"
  "홈라이브러리|homelibrary.co.kr"
)

DISK_WARN=80
SSL_WARN_DAYS=14
SSL_FAIL_DAYS=7

# ── 카운터 및 실패/경고 목록 ──────────────────
PASS=0; FAIL=0; WARN=0
FAIL_ITEMS=()
WARN_ITEMS=()
LOG="/data/log/health-check.log"

now() { date '+%Y-%m-%d %H:%M KST'; }

# ── HTTP 상태 코드 및 본문 DB 에러 조회 (타임아웃 시 000 반환, HTTP 200 DB 오류 감지) ──
http_check() {
  local url="$1"
  local _code _tmp _err
  _tmp=$(mktemp /tmp/hc-body.XXXXXX)
  _code=$(curl -s -o "$_tmp" -w '%{http_code}' --max-time 10 "$url" 2>/dev/null) || _code="000"
  if [[ "$_code" == "200" ]] && grep -Eq 'XE cannot handle DB connection|DB 접속시 에러|DB Select 에러' "$_tmp" 2>/dev/null; then
    _code="DB_ERR"
  fi
  rm -f "$_tmp"
  echo "$_code"
}

# ── HTTP 상태 코드 조회 + 1회 재시도 ───────────
http_check_with_retry() {
  local url="$1"
  local code
  code=$(http_check "$url")
  if [[ "$code" == "200" || "$code" == "301" || "$code" == "302" ]]; then
    echo "$code"
    return
  fi
  sleep 5
  code=$(http_check "$url")
  echo "$code"
}

# ── Nginx 라이브 SSL 인증서 유효성 및 만료일 점검 ──
check_local_ssl() {
  local name="$1"
  local domain="$2"
  local raw enddate expiry_epoch now_epoch days_left

  raw=$(echo | timeout 5 openssl s_client -verify_hostname "$domain" -servername "$domain" -connect 127.0.0.1:443 2>&1 || true)

  if echo "$raw" | grep -qi "Hostname mismatch"; then
    FAIL=$((FAIL+1))
    FAIL_ITEMS+=("• SSL ${name} (${domain}): 호스트명 불일치")
    return
  fi

  enddate=$(echo "$raw" | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2 || true)
  if [[ -z "$enddate" ]]; then
    FAIL=$((FAIL+1))
    FAIL_ITEMS+=("• SSL ${name} (${domain}): 인증서 조회 실패")
    return
  fi

  expiry_epoch=$(date -d "$enddate" +%s 2>/dev/null || echo 0)
  now_epoch=$(date +%s)
  if [[ "$expiry_epoch" -le 0 ]]; then
    FAIL=$((FAIL+1))
    FAIL_ITEMS+=("• SSL ${name} (${domain}): 만료일 파싱 실패")
    return
  fi

  days_left=$(( (expiry_epoch - now_epoch) / 86400 ))

  if [[ "$days_left" -lt 0 ]] || echo "$raw" | grep -qi "certificate has expired"; then
    FAIL=$((FAIL+1))
    FAIL_ITEMS+=("• SSL ${name} (${domain}): 인증서 만료됨 (${days_left}일)")
    return
  fi

  if ! echo "$raw" | grep -q "Verify return code: 0 (ok)"; then
    FAIL=$((FAIL+1))
    FAIL_ITEMS+=("• SSL ${name} (${domain}): 체인/유효성 검증 실패")
    return
  fi

  if [[ "$days_left" -lt "$SSL_FAIL_DAYS" ]]; then
    FAIL=$((FAIL+1))
    FAIL_ITEMS+=("• SSL ${name} (${domain}): ${days_left}일 후 만료 (즉시 갱신 필요)")
  elif [[ "$days_left" -lt "$SSL_WARN_DAYS" ]]; then
    WARN=$((WARN+1))
    WARN_ITEMS+=("${domain}(${days_left}d)")
  else
    PASS=$((PASS+1))
  fi
}

# ── 1. 내부 웹 엔드포인트 점검 ─────────────────
for entry in "${SITES[@]}"; do
  IFS="|" read -r name port path <<< "$entry"
  code=$(http_check_with_retry "http://localhost:${port}${path}")
  if [[ "$code" == "200" || "$code" == "301" || "$code" == "302" ]]; then
    PASS=$((PASS+1))
  else
    FAIL=$((FAIL+1))
    FAIL_ITEMS+=("• ${name} (${port}): HTTP ${code}")
  fi
done

# ── 2. 향린 재정 PM2 (포트 3000) ───────────────
fin_code=$(http_check_with_retry "http://localhost:3000/")
if [[ "$fin_code" == "200" || "$fin_code" == "301" || "$fin_code" == "302" ]]; then
  PASS=$((PASS+1))
else
  FAIL=$((FAIL+1))
  FAIL_ITEMS+=("• 향린 재정 (3000): HTTP ${fin_code}")
fi

# ── 3. 전 도메인 라이브 SSL 인증서 점검 ────────
for ssl_entry in "${SSL_SITES[@]}"; do
  IFS="|" read -r s_name s_domain <<< "$ssl_entry"
  check_local_ssl "$s_name" "$s_domain"
done

# ── 4. 디스크 사용량 (루트) ────────────────────
disk_pct=$(df / --output=pcent | tail -1 | tr -dc '0-9')
if [ "$disk_pct" -ge "$DISK_WARN" ] 2>/dev/null; then
  FAIL=$((FAIL+1))
  FAIL_ITEMS+=("• 루트 디스크: ${disk_pct}% (${DISK_WARN}% 초과)")
else
  PASS=$((PASS+1))
fi

# ── 5. 데이터 디스크 (/data) ───────────────────
data_pct=$(df /data --output=pcent 2>/dev/null | tail -1 | tr -dc '0-9')
if [[ -n "$data_pct" ]] && [ "$data_pct" -ge "$DISK_WARN" ] 2>/dev/null; then
  FAIL=$((FAIL+1))
  FAIL_ITEMS+=("• 데이터 디스크: ${data_pct}% (${DISK_WARN}% 초과)")
else
  PASS=$((PASS+1))
fi

# ── 6. Docker 컨테이너 수 ──────────────────────
container_count=$( (docker ps --format '{{.Names}}' 2>/dev/null || sudo -n docker ps --format '{{.Names}}' 2>/dev/null) | wc -l)
if [ "$container_count" -lt 13 ] 2>/dev/null; then
  FAIL=$((FAIL+1))
  FAIL_ITEMS+=("• Docker: ${container_count}/13개만 구동 중")
else
  PASS=$((PASS+1))
fi

# ── 결과 로그 기록 ─────────────────────────────
total=$((PASS + WARN + FAIL))
warn_note=""
if [[ ${#WARN_ITEMS[@]} -gt 0 ]]; then
  warn_note=" [SSL 갱신대기: ${WARN_ITEMS[*]}]"
fi
echo "[$(now)] PASS=${PASS} WARN=${WARN} FAIL=${FAIL} (총 ${total})${warn_note}" >> "$LOG"

# ── 텔레그램 경보 (장애 FAIL 시에만 발송) ──────
if [[ ${#FAIL_ITEMS[@]} -gt 0 ]]; then
  text="🚨 *[향린 프로덕션 서버 경보]*%0A"
  text+="📅 $(now)%0A"
  text+="⚠️ *장애 항목 감지 (${#FAIL_ITEMS[@]}건)*:%0A"
  for item in "${FAIL_ITEMS[@]}"; do
    text+="${item}%0A"
  done
  text+="%0A정상: ${PASS}개 / 경고: ${WARN}개 / 장애: ${FAIL}개"

  curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    -d "chat_id=${TELEGRAM_CHAT_ID}" \
    -d "text=${text}" \
    -d "parse_mode=Markdown" >/dev/null 2>&1

  echo "[$(now)] 📢 텔레그램 경보 발송 완료" >> "$LOG"
fi
