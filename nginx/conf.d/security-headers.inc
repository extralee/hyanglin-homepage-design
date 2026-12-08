# Security Headers Snippet (2026-09-23 보안 감사)
# 각 server 블록에서 include /etc/nginx/conf.d/security-headers.inc; 로 사용
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
