# =======================================================
# common-robots.inc
# 전 사이트 공통 robots.txt 서빙 스니펫 (#107)
# 각 server 블록에 include /etc/nginx/conf.d/common-robots.inc; 로 적용
# =======================================================
location = /robots.txt {
    alias /etc/nginx/conf.d/robots.txt;
    add_header Content-Type text/plain;
    access_log off;
}
