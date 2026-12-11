# =======================================================
# microcache.inc
# 레거시 PHP 사이트 공통 Rate Limiting + 익명 GET Microcaching
# =======================================================

limit_req zone=php_limit burst=20 nodelay;
limit_req zone=foreign_php_limit burst=5 nodelay;
limit_req_status 429;

proxy_cache microcache;
proxy_cache_key "$scheme$host$request_uri";
proxy_ignore_headers Cache-Control Expires Set-Cookie;
proxy_cache_valid 200 15s;
proxy_cache_valid 301 302 10s;
proxy_cache_use_stale error timeout updating http_500 http_502 http_503 http_504;
proxy_cache_background_update on;
proxy_cache_lock on;
proxy_cache_bypass $skip_microcache;
proxy_no_cache $skip_microcache;

# location 내 add_header 사용 시 상위 server 블록의 add_header 상속이 해제되므로 CSP 및 보안 헤더를 함께 명시
add_header Content-Security-Policy "upgrade-insecure-requests;" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header X-Cache-Status $upstream_cache_status always;
