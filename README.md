# 향린교회 레거시 마이그레이션 프로젝트 (`hyanglin-legacy`)

이 프로젝트는 향린교회 레거시 웹 서비스 및 홈페이지 데이터 자산화, 서버 마이그레이션(KT 클라우드 → 가비아), 그리고 Docker / HTTPS 보안 통신 환경 구축을 담당하는 저장소입니다.

> [!IMPORTANT]
> **프로덕션 반영 및 패치 관리 원칙 (Workflow & SSOT)**:
> 이 저장소는 레거시 전체 소스(대용량 첨부파일 등)를 직접 빌드·배포하는 CI/CD 대신, **핵심 패치 기반 관리 체계**를 운영합니다.
> - **로컬 `patches/` 폴더가 단일 진실 원천(SSOT)**: 레이아웃, 스타일, 핵심 스크립트 등 우리가 개선·개조하는 파일들은 로컬 `patches/`에서 버전 관리됩니다.
> - **표준 워크플로**: `[1. 로컬 patches/ 수정]` ➔ `[2. 로컬 브라우저 시뮬레이션 검증]` ➔ `[3. 로컬 Git 커밋]` ➔ `[4. 검증된 패치만 서버 SCP 전송 및 적용]`
> - **로컬 Git 추적이 필수인 이유**: 서버에서만 직접 수정할 경우 서버 장애·컨테이너 재빌드·서버 이전 시 작업 내역이 유실됩니다. 또한 로컬 헤드리스 브라우저 검증 없이 실서버를 만지면 화면 깨짐 장애가 발생할 수 있습니다.
> - **브랜치 정책**: 별도 배포 파이프라인이 없으므로 `main` 단일 브랜치만 사용합니다.
> - **상세 운영 정보**: [docs/ops-reference.md](docs/ops-reference.md) 참조

---

## 🏗️ 서비스 및 시스템 아키텍처 (Architecture)

> 📖 **가비아 서버 전체 인프라 및 14개 서비스 구조 (최신 SSOT)**: [hyanglin-26/docs/gabia-server.md](../hyanglin-26/docs/gabia-server.md)  
> 디스크 3중 구조, 14개 도메인/포트 맵, Nginx L7 WAF 및 fail2ban 보안, MySQL 5.7/PostgreSQL 15 하이브리드 DB 구조, 2계층 텔레그램 장애 알림 등 전체 가비아 서버(`45.115.154.229`) 아키텍처는 위 문서를 참조하십시오.

신규 가비아 프로덕션 서버(`45.115.154.229`) 환경에서는 구형 PHP 메인 홈페이지와 신규 재정 웹 시스템이 명확하게 구분되어 서빙됩니다.

```
                  [사용자 브라우저 (HTTPS)]
                             │
                             ▼
             [Docker Nginx (Port 80 / 443)]
           (Let's Encrypt SSL / CSP Upgrade)
                             │
              ┌──────────────┴──────────────┐
              ▼                             ▼
   [향린교회 메인 홈페이지]        [향린 재정 관리 시스템]
  - 위치: /var/www/hyanglin-legacy - 위치: /var/www/hyanglin-finance/web
  - 연동: Docker (PHP 5.6 / XE)    - 연동: Host PM2 (Next.js)
  - 포트: 8080                      - 포트: 3000
  - 도메인: www.hyanglin.org        - 용도: 지출결의서 및 재정 관리
```

### 1. 서비스별 역할 구분

| 서비스명 | 구동 방식 / 위치 | 포트 | 바인딩 도메인 / 역할 |
|---|---|---|---|
| **향린교회 메인 홈페이지** | Docker (PHP 5.6 + XE) <br> `/var/www/hyanglin-legacy` | `8080` | `www.hyanglin.org`, `hyanglin.org`<br>성도 및 일반 방문자용 공식 메인 홈페이지 |
| **향린 재정 시스템** | Host PM2 (Next.js) <br> `/var/www/hyanglin-finance/web` | `3000` | 교인 재정 관리 및 지출결의서 전용 웹 시스템 |
| **Nginx & Certbot** | Docker Compose <br> `~/hyanglin-legacy` | `80`, `443` | SSL 암호화 종단, ACME 자동 갱신, CSP 보안 헤더 처리 |

---

## 🔒 보안 및 SSL (HTTPS) 설정

- **인증서**: Let's Encrypt 정식 SSL 인증서 적용 (`www.hyanglin.org`, `hyanglin.org`)
- **자동 갱신**: `certbot` 컨테이너가 12시간 주기 체크 후 자동 갱신
- **Mixed Content 방지**: Nginx 보안 헤더에 `Content-Security-Policy "upgrade-insecure-requests;";`가 탑재되어 본문 내 옛 `http://` 이미지 자원을 브라우저에서 `https://`로 자동 승격하여 로드합니다.

---

## 🛠️ 운영 및 배포 가이드

### 1. SSL 및 Nginx 서비스 재구동
```bash
cd ~/hyanglin-legacy
sudo docker compose down
sudo ./init-letsencrypt.sh
```

### 2. 메인 홈페이지(PHP/XE) 컨테이너 재구동
```bash
cd /var/www/hyanglin-legacy
sudo docker compose up -d
```

---

## 💾 DB 백업 운영 가이드

메인 홈페이지(XE) MySQL 데이터베이스가 매일 자동으로 백업됩니다.

| 항목 | 설정 |
|---|---|
| **스케줄** | 매일 새벽 3시 30분 (cron) |
| **대상** | Docker MySQL 5.7 전체 DB (`--all-databases`) |
| **저장 위치** | `backups/daily/` (gzip 압축) |
| **보존 기간** | 7일 (자동 삭제) |
| **알림** | 비활성화 (`ENABLE_EMAIL_NOTIFICATION=false`) |

### 수동 백업 실행
```bash
# 프로덕션 서버에서
/home/wonhyukc/hyanglin-legacy/scripts/backup-db.sh
```

### 백업 파일 복원
```bash
# 1. 백업 파일 압축 해제 및 복원
gunzip < backups/daily/hyanglin_db_backup_YYYYMMDD_HHMMSS.sql.gz | \
  sudo docker exec -i hyanglin-legacy-legacy-mysql-1 mysql -uroot -proot

# 2. 로그 확인
cat backups/backup.log
```

---

## 📌 주요 문서 레퍼런스
- [docs/gabia-server.md](file:///home/hyuk/prj/hyanglin-26/docs/gabia-server.md) — **가비아 서버 전체 아키텍처 및 서비스 구조 (SSOT)**
- [1prd.md](file:///home/hyuk/prj/hyanglin-legacy/1prd.md) — 프로젝트 단일 진실 원천 (SSOT)
- [AGENTS.md](file:///home/hyuk/prj/hyanglin-legacy/AGENTS.md) — AI 에이전트 지침 및 스킬 인벤토리
- [docs/sites.md](docs/sites.md) — **전체 사이트 목록** (도메인, 포트, 컨테이너, 보안 현황)
- [docs/ops-reference.md](docs/ops-reference.md) — 서버 운영 레퍼런스
- [docs/new-server-architecture.md](file:///home/hyuk/prj/hyanglin-legacy/docs/new-server-architecture.md) — 신규 서버 환경 및 아키텍처 가이드 (레거시 개발자용)
- [docs/legacy-homepage.md](file:///home/hyuk/prj/hyanglin-legacy/docs/legacy-homepage.md) — 레거시 서버 구조 상세 문서

