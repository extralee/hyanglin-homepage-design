# =======================================================
# microcache-nocache.inc
# 로그인 쿠키 보유·POST·동적 액션 요청(@nocache) 전용 스니펫
# (캐시 미적용 및 Set-Cookie 원본 그대로 통과)
# =======================================================

limit_req zone=php_limit burst=20 nodelay;
limit_req zone=foreign_php_limit burst=5 nodelay;
limit_req_status 429;

# location 내 add_header 사용 시 상위 server 블록의 add_header 상속이 해제되므로 CSP 및 보안 헤더를 함께 명시
add_header Content-Security-Policy "upgrade-insecure-requests;" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header X-Cache-Status "BYPASS" always;
