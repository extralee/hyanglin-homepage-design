# 🌐 가비아 프로덕션 서버 사이트 목록

> [!IMPORTANT]
> 이 문서는 기존 레거시 경로를 위한 참고 사본입니다. 사이트 목록, 도메인, 포트, 컨테이너와 읽기 전용 정책의 전역 SSOT는 [hyanglin-26의 gabia-server.md](../../hyanglin-26/docs/gabia-server.md)이며, 서버 전역 정보는 그 문서에서만 갱신합니다.

> **서버**: 45.115.154.229 (가비아 VPS)
> **마지막 업데이트**: 2026-10-20

---

## 활성 사이트

정기적으로 사용되며 POST(글쓰기/로그인)가 허용된 사이트입니다.

| # | 사이트명 | 도메인 | 포트 | 컨테이너 | CMS | 설명 |
|---|---|---|---|---|---|---|
| 1 | **향린교회** | [hyanglin.org](https://www.hyanglin.org/) | 8080 | web | XE (PHP 5.6) | 메인 홈페이지. 성도 및 방문자용 |
| 2 | **안병무도서관** | [ahn-library.org](https://www.ahn-library.org/) | 8087 | ahn-library | 그누보드4 + OpenBiblio (PHP 5.6) | 도서 검색·대출, 커스텀 관리자(일정/업무일지/업무시간) |
| 3 | **이양노 갤러리** | [ongallery.co.kr](https://www.ongallery.co.kr/) | 8081 | ongallery | XE (PHP 5.6) | 이양노 10주기 회고전 |
| 4 | **향린 재정 시스템** | [finance.hyanglin.org](https://finance.hyanglin.org/) | 3000 | Host PM2 (Next.js) | Next.js | 지출결의서 및 재정 관리 (**비-Docker**) |
| 5 | **향린 출석 관리** | [attn.hyanglin.org](https://attn.hyanglin.org/) | 3101 | attendance-web (Docker) | Next.js | 출석 관리 시스템 |
| 6 | **법무법인오늘** | [법무법인오늘.com](https://www.xn--wh1b76ni4aba943jj2b.com/home/) | 8091 | cnblaw | XE (PHP 5.6) | 법무법인 오늘 (한글 도메인, 퓨니코드: xn--wh1b76ni4aba943jj2b.com) |
| 7 | **시네마 버킷리스트** | [cinemabucketlist.com](https://www.cinemabucketlist.com/) | 8092 (+8090 PMA 전용) | cinemabucketlist-web | Next.js 15 | 신버전 메인 서비스 중. `/home`·`/schedule`·`/contents`·`/old-movies/`는 410 차단 관찰 중(#103), `/phpMyAdmin`만 레거시 XE(8090, moviediary)로 유지 |

---

## 아카이브 사이트 (읽기 전용)

현재 활발히 사용되지 않으며, 보안을 위해 **POST 요청이 nginx에서 차단**되어 있습니다.

> **[읽기 전용]이란?**
> 파일 시스템의 쓰기 권한 제한이 아니라, **HTTP 프로토콜 레벨의 보안 정책**입니다.
>
> | HTTP 메서드 | 허용 여부 | 설명 |
> |---|---|---|
> | **GET** | ✅ 허용 | 페이지 조회, 글 읽기, 이미지 로딩 등 |
> | **POST** | ❌ 차단 | 글쓰기, 로그인, 댓글, 파일 업로드 등 |
>
> 차단 주체는 **nginx 리버스 프록시**입니다. POST 요청이 백엔드 PHP/XE 앱에 도달하기 전에 nginx가 먼저 막으므로, 사이트 자체는 정상 서비스 중이지만 방문자는 **읽기(열람)만 가능**합니다.

| # | 사이트명 | 도메인 | 포트 | 컨테이너 | CMS | 설명 |
|---|---|---|---|---|---|---|
| 8 | **박형규 기념사업회** | [parkhyungkyu.org](https://www.parkhyungkyu.org/) | 8082 | parkhk | XE (PHP 5.6) | (사)박형규목사기념사업회 |
| 9 | **해랑** | [haerangart.com](https://www.haerangart.com/) | 8083 | haerangart | 그누보드4 (PHP 5.6) | 해랑 예술 사이트 |
| 10 | **교육비평** | [educrit.org](https://www.educrit.org/) | 8084 | educrit | XE (PHP 5.6) | 교육비평 저널 |
| 11 | **길목** | [gilmok.org](https://www.gilmok.org/) | 8085 | gilmok | XE (PHP 5.6) | 길목 / 심심프로그램 (simsimprogram.org 포함) |
| 12 | **심원 아카이브** | [simwon.org](https://www.simwon.org/) | 8086 | simwon | XE (PHP 5.6) | 심원 안병무 아카이브 |
| 13 | **로로브레인** | [rorobrain.com](https://www.rorobrain.com/) | 8088 | rorobrain | 그누보드4 (PHP 5.6) | 로로브레인 (RoRo 이규성 운영) |
| 14 | **비북** | [b-book.co.kr](https://www.b-book.co.kr/) | 8089 | bbook | 그누보드4 (PHP 5.6) | 비북 출판 |

---

## 인프라 서비스

| 서비스 | 포트 | 컨테이너 | 설명 |
|---|---|---|---|
| **Nginx** (리버스 프록시) | 80, 443 | nginx | SSL 종단, 보안 헤더, WAF, 리버스 프록시 |
| **Certbot** | - | certbot | Let's Encrypt SSL 자동 갱신 (12시간 주기) |
| **Legacy MySQL** | 127.0.0.1:3307 | legacy-mysql | MySQL 5.7 (KT 서버 이관 DB, Docker) |
| **Host MySQL** | 127.0.0.1:3306 | Host 서비스 | MySQL 8.x (메인 DB, 비-Docker) |
| **PostgreSQL** | 5432 | pgsql | PostgreSQL (재정·시네마버킷리스트용, Docker) |

---

## 테스트 환경

| 사이트 | 도메인 | 포트 | 설명 |
|---|---|---|---|
| 재정 시스템 (테스트) | [test-finance.hyanglin.org](https://test-finance.hyanglin.org/) | 3001 | 재정 시스템 개발/테스트 인스턴스 |

---

## 포트 맵 요약

```
80   → Nginx (HTTP → HTTPS 리다이렉트)
443  → Nginx (SSL 종단)
3000 → 향린 재정 시스템 (Host PM2)
3001 → 재정 시스템 테스트 (Host PM2)
3101 → 향린 출석 관리 (Docker Next.js)
3306 → Host MySQL 8.x (127.0.0.1 바인딩)
3307 → Docker Legacy MySQL 5.7 (127.0.0.1 바인딩)
5432 → PostgreSQL (Docker)
8080 → 향린교회 (Docker PHP)
8081 → 이양노 갤러리 (Docker PHP)
8082 → 박형규 기념사업회 (Docker PHP)
8083 → 해랑 (Docker PHP)
8084 → 교육비평 (Docker PHP)
8085 → 길목 (Docker PHP)
8086 → 심원 아카이브 (Docker PHP)
8087 → 안병무도서관 (Docker PHP)
8088 → 로로브레인 (Docker PHP)
8089 → 비북 (Docker PHP)
8090 → 시네마 버킷리스트 phpMyAdmin 전용 (Docker PHP, 나머지 레거시 경로 410 차단 #103)
8091 → 법무법인오늘 (Docker PHP)
8092 → 시네마 버킷리스트 Next.js 메인 (Docker)
8093 → ahn-library-web (nginx 미연결, 프로덕션 미서빙)
```

---

## DNS 관리

도메인별 네임서버와 DNS 관리 웹 콘솔 주소입니다.

### DNSEver (무료 DNS 호스팅)
- **관리 콘솔**: [https://www.dnsever.com](https://www.dnsever.com)

| 도메인 | 네임서버 |
|---|---|
| hyanglin.org | ns384.dnsever.com |
| ahn-library.org | ns347.dnsever.com |
| ongallery.co.kr | ns327.dnsever.com |
| haerangart.com | ns327.dnsever.com |
| educrit.org | ns347.dnsever.com |
| gilmok.org | ns231.dnsever.com |
| rorobrain.com | ns366.dnsever.com |
| b-book.co.kr | ns301.dnsever.com |

### 가비아 (Gabia)
- **관리 콘솔**: [https://dns.gabia.com](https://dns.gabia.com)
- **도메인 관리**: [https://domain.gabia.com](https://domain.gabia.com)

| 도메인 | 네임서버 |
|---|---|
| parkhyungkyu.org | ns.gabia.net |
| simwon.org | ns.gabia.net |
| cinemabucketlist.com | ns1.gabia.co.kr |
| 법무법인오늘.com (xn--wh1b76ni4aba943jj2b.com) | ns.gabia.net |

> 모든 도메인의 A 레코드는 가비아 VPS IP `45.115.154.229`를 가리켜야 합니다.

---

## SSL 인증서 현황 (2026-10-20 조사 기준)

Let's Encrypt 인증서를 도메인별로 개별 발급하여 certbot 컨테이너가 12시간 주기로 자동 갱신한다.

### hyanglin.org 계열 (개별 인증서)

| 서비스 | Nginx 설정 | 인증서 경로 | CN | 만료일 | 비고 |
|---|---|---|---|---|---|
| 향린 메인 | `default.conf` | `live/www.hyanglin.org/` | `www.hyanglin.org` | 10/26 | ⚠️ 갱신 설정(`.conf.disabled`) 비활성 |
| 향린 재정 | `finance.conf` | `live/www.hyanglin.org-0001/` | `www.hyanglin.org` | 10/27 | ⚠️ CN은 `www.hyanglin.org`이나 SAN에 `finance.hyanglin.org` 포함되어 동작. 갱신 설정 경로 불일치 |
| 향린 출석 | `attn.conf` | `live/attn.hyanglin.org/` | `attn.hyanglin.org` | 1/6 | ✅ 정상 |
| 재정 테스트 | `test-finance.conf` | `live/test-finance.hyanglin.org/` | `test-finance.hyanglin.org` | 12/4 | ✅ 정상 |
| 신규 홈페이지 | `new.conf` | `live/new.hyanglin.org/` | `new.hyanglin.org` | 1/1 | ✅ 정상 |

### 외부 도메인 (개별 인증서, 자동 갱신 정상)

| 서비스 | 인증서 이름 | 도메인 | 만료일 |
|---|---|---|---|
| 안병무도서관 | `ahn-library.org-0001` | `ahn-library.org`, `www.ahn-library.org` | 12/22 |
| 비북 | `b-book.co.kr` | `b-book.co.kr`, `www.b-book.co.kr` | 12/22 |
| 시네마버킷리스트 | `cinemabucketlist.com` | `cinemabucketlist.com`, `www.cinemabucketlist.com` | 12/22 |
| 교육비평 | `educrit.org` | `educrit.org`, `www.educrit.org` | 12/21 |
| 길목 | `gilmok.org` | `gilmok.org`, `www.gilmok.org` | 12/21 |
| 해랑 | `haerangart.com` | `haerangart.com`, `www.haerangart.com` | 12/19 |
| 이양노 갤러리 | `ongallery.co.kr-0001` | `ongallery.co.kr`, `www.ongallery.co.kr` | 12/11 |
| 박형규 기념사업회 | `parkhyungkyu.org` | `parkhyungkyu.org`, `www.parkhyungkyu.org` | 12/19 |
| 로로브레인 | `rorobrain.com` | `rorobrain.com`, `www.rorobrain.com` | 12/22 |
| 심원 아카이브 | `simwon.org` | `simwon.org`, `www.simwon.org` | 12/21 |
| 법무법인오늘 | `xn--...com-0001` | `xn--wh1b76ni4aba943jj2b.com`, `www.xn--...` | 12/23 |

### 깨진 갱신 설정 (certbot이 건너뜀)

> [!WARNING]
> **향린 메인 + 재정 SSL이 만료 직전인 근본 원인:**
> 1. `www.hyanglin.org.conf`가 `.disabled`로 비활성 → 자동 갱신이 안 됨
> 2. `www.hyanglin.org-0001.conf`의 경로가 컨테이너 밖 절대경로 → 갱신 시도 자체가 실패
> 3. 12시간마다 `certbot renew`가 돌지만, 이 두 인증서는 매번 건너뛰고 있음

| 파일 | 원인 |
|---|---|
| `www.hyanglin.org.conf` | `.disabled`로 비활성화됨 → 향린 메인 갱신 불가 |
| `www.hyanglin.org-0001.conf` | Docker 볼륨 절대경로로 기록되어 컨테이너 내부 경로 불일치 |
| `ahn-library.org.conf` | 필수 파일 참조 누락 (구버전 잔재, `-0001`로 대체됨) |
| `ongallery.co.kr.conf` | 위와 동일 |
| `xn--wh1b76ni4aba943jj2b.com.conf` | 위와 동일 |

---

## 보안 현황 (2026-10-20 기준)

| 항목 | 상태 |
|---|---|
| SSL (HTTPS) | ⚠️ 전 도메인 적용. 향린 메인·재정 갱신 설정 수리 필요 (상세: SSL 인증서 현황 참조) |
| 보안 헤더 | ✅ X-Frame-Options, HSTS, XSS-Protection, nosniff |
| SQL Injection WAF | ✅ nginx에서 시그니처 패턴 차단 |
| 아카이브 POST 차단 | ✅ 7개 읽기전용 사이트 |
| DB 외부 접근 | ✅ MySQL 127.0.0.1 바인딩 |
| phpMyAdmin 차단 | ✅ nginx 403 |
| config.php 차단 | ✅ nginx 403 |
| fail2ban (SSH) | ✅ sshd jail 활성 |
