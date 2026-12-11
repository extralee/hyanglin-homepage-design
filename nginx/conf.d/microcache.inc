# =======================================================
# microcache.inc
# 레거시 PHP 사이트 공통 Rate Limiting + 익명 GET Microcaching
# =======================================================

# 로그인 쿠키·POST·인증/글쓰기 URI($skip_microcache = 1)는 @nocache 로 분기하여 Set-Cookie 보존
error_page 418 = @nocache;
if ($skip_microcache) {
    return 418;
}

limit_req zone=php_limit burst=20 nodelay;
limit_req zone=foreign_php_limit burst=5 nodelay;
limit_req_status 429;

proxy_cache microcache;
proxy_cache_key "$scheme$host$request_uri";
proxy_ignore_headers Cache-Control Expires Set-Cookie;
# 익명 캐시 응답에서 Set-Cookie(PHPSESSID 등)를 숨겨 방문자 간 세션 공유 및 2차 요청 캐시 우회 원천 차단
proxy_hide_header Set-Cookie;
proxy_cache_valid 200 15s;
proxy_cache_valid 301 302 10s;
proxy_cache_use_stale error timeout updating http_500 http_502 http_503 http_504;
proxy_cache_background_update on;
proxy_cache_lock on;

# location 내 add_header 사용 시 상위 server 블록의 add_header 상속이 해제되므로 CSP 및 보안 헤더를 함께 명시
add_header Content-Security-Policy "upgrade-insecure-requests;" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header X-Cache-Status $upstream_cache_status always;
