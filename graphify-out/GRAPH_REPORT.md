# Graph Report - hyanglin-legacy  (2026-12-17)

## Corpus Check
- 120 files · ~224,732 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 41 file(s) not represented in the graph (top: .conf 30, (none) 3, .diff 3)
- WARNING: 41 of 187 files seen (22%) have no supported extractor and are missing from this graph entirely. It may look complete while representing only part of the codebase.

## Summary
- 983 nodes · 1116 edges · 98 communities (40 shown, 58 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 6 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `68b67e23`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- json
- reports/lib.php
- bbook/contents/lib.php
- cnblaw/contents/lib.php
- package.json
- 🏗️ 신규 서버 환경 및 아키텍처 가이드 (Legacy Developer Guide)
- 🔄 레거시 개발 패턴 vs 현대 웹 아키텍처 — 무엇이, 왜 달라졌나?
- Project Core Rules & Architecture (SSOT)
- 향린교회 레거시 데이터 다각도 분석 리포트 (전체 데이터)
- fail2ban 초보자 가이드
- member-list.php
- 🛠️ Docker 기반 레거시 격리 및 보안 베스트 프랙티스
- 📱 텔레그램 실시간 장애 알림 완벽 구축 가이드 (Step-by-Step)
- legacy-mysql
- 🏗️ 가비아 프로덕션 서버 운영 레퍼런스
- 🕸️ 쉽게 이해하는 XSS(크로스 사이트 스크립팅) 가이드
- 레거시 홈페이지 서버 현황 (Legacy Homepage Server Status)
- 레거시 데이터 이관 정합성 검증 체크리스트
- 향린교회 웹사이트 현대적 UX/UI 개편 제안서 (`new-design.md`)
- 🌐 가비아 프로덕션 서버 사이트 목록
- 향린교회 레거시 카운터 로그 분석 보고서
- 3. [별첨] 암호(Password) 접속을 허용하도록 설정하기
- 2. 연동 단계별 상세 절차
- 2. 사용자 직접 검증(UAT) 시나리오
- 커밋 스킬 (세션 파일 한정)
- 🏥 프로덕션 서버 헬스 체크 스킬
- 🛠️ 5단계 검증 기준 (Evaluation Criteria - 총점 100점)
- 3. 필수 커스텀 스킬 (AI Skills 제안)
- 📚 구 홈페이지(`bbs_old`) 전체 문서게시판 전수 목록
- reports/work_schedule.php
- .bin/health-check.sh
- get_list
- 다크 모드 테마 구축 및 가독성 전문가 스킬 (`darkmode`)
- DNS 관리 현황
- 2. 주요 장애 및 원인
- migrate_bbs_old_db.php
- Task 001 - Micro-tasking Todo List
- 레거시 서버 게시판(문서) 데이터 현황 분석
- flash.js
- test2.php
- conv_content
- set_session
- get_file
- backup-db.sh
- 2. 현재 진행 중인 서브 태스크: Task 001
- harness-check.sh
- local-security-guard.sh
- setup-hooks.sh
- init-letsencrypt.sh
- insert_point
- cleanup-releases.sh
- gabia-ip.sh
- get-inbound-rule.sh
- cpu_monitor.sh
- daily_report.sh
- disk_alert.sh
- docker_prune.sh
- setup_cron.sh
- auto-block-crawlers.sh

## God Nodes (most connected - your core abstractions)
1. `🏗️ 가비아 프로덕션 서버 운영 레퍼런스` - 13 edges
2. `🔄 레거시 개발 패턴 vs 현대 웹 아키텍처 — 무엇이, 왜 달라졌나?` - 13 edges
3. `fail2ban 초보자 가이드` - 12 edges
4. `📱 텔레그램 실시간 장애 알림 완벽 구축 가이드 (Step-by-Step)` - 11 edges
5. `Project Core Rules & Architecture (SSOT)` - 11 edges
6. `향린교회 레거시 데이터 다각도 분석 리포트 (전체 데이터)` - 11 edges
7. `🛠️ Docker 기반 레거시 격리 및 보안 베스트 프랙티스` - 10 edges
8. `레거시 데이터 이관 정합성 검증 체크리스트` - 10 edges
9. `레거시 홈페이지 서버 현황 (Legacy Homepage Server Status)` - 9 edges
10. `🌐 가비아 프로덕션 서버 사이트 목록` - 9 edges

## Surprising Connections (you probably didn't know these)
- `cut_str()` --calls--> `if()`  [INFERRED]
  patches/ahn-library/lib/common.lib.php → patches/cinemabucketlist/movies/movies.php
- `extractData()` --calls--> `convertHtmlToMarkdown()`  [EXTRACTED]
  tasks/task001/src/extract-jsonl.js → tasks/task001/src/utils/html2md.js
- `extractData()` --calls--> `sanitizeText()`  [EXTRACTED]
  tasks/task001/src/extract-jsonl.js → tasks/task001/src/utils/sanitizer.js

## Import Cycles
- None detected.

## Communities (98 total, 58 thin omitted)

### Community 0 - "json"
Cohesion: 0.08
Nodes (14): generate_fallback_desc(), get_cookies_via_playwright(), get_public_ip(), register_inbound_rule(), main(), run(), main(), parse_settings_conf() (+6 more)

### Community 1 - "reports/lib.php"
Cohesion: 0.06
Nodes (25): add_division(), check_blockip(), destroyZBSessionID(), error(), error_life(), foot(), get_face(), get_private_icon() (+17 more)

### Community 2 - "bbook/contents/lib.php"
Cohesion: 0.06
Nodes (25): add_division(), check_blockip(), destroyZBSessionID(), error(), error_life(), foot(), get_face(), get_private_icon() (+17 more)

### Community 3 - "cnblaw/contents/lib.php"
Cohesion: 0.06
Nodes (25): add_division(), check_blockip(), destroyZBSessionID(), error(), error_life(), foot(), get_face(), get_private_icon() (+17 more)

### Community 4 - "package.json"
Cohesion: 0.06
Nodes (32): author, dependencies, dotenv@^17.4.2, mysql2@^3.22.3, puppeteer-core@^25.1.0, turndown@^7.2.4, description, keywords (+24 more)

### Community 5 - "🏗️ 신규 서버 환경 및 아키텍처 가이드 (Legacy Developer Guide)"
Cohesion: 0.05
Nodes (37): 1. 🔄 레거시 vs 신규 서버 환경 비교, 2.1 EOL(End of Life) PHP 5.6 런타임의 안전한 격리, 2.2 보안 샌드박싱 (Security Sandboxing), 2.3 표준화된 환경 구축 및 이동성 (Portability), 2.4 자원 사용량 제어 (Resource Constraints), 2. 🐳 Docker를 사용하는 이유 (왜 도커인가?), 3.1 왜 PHP 8.x 환경에서는 레거시 사이트가 동작하지 않는가? (Breaking Changes), 3.2 PHP 8.x 지원을 위한 소스 코드 수정 여부 및 마이그레이션 전략 (+29 more)

### Community 6 - "🔄 레거시 개발 패턴 vs 현대 웹 아키텍처 — 무엇이, 왜 달라졌나?"
Cohesion: 0.05
Nodes (40): 10. 정리 — 레거시 개발자를 위한 학습 로드맵, 1-1. 향린 전산(재정 시스템)은 왜 Docker가 아닌가?, 1. 전체 구조 비교 (한눈에 보기), 2. 서버 환경: 호스트 직접 설치 → Docker 컨테이너, 3. 웹 서버: Apache → Nginx 리버스 프록시, 4. 보안: HTTP 평문 → HTTPS 필수 + 자동 갱신, 5. 코드 구조: 스파게티 PHP → 컴포넌트 기반 프론트엔드, 6. 데이터베이스: 직접 쿼리 → ORM / 타입 안전 (+32 more)

### Community 7 - "Project Core Rules & Architecture (SSOT)"
Cohesion: 0.06
Nodes (35): 10. 텔레그램 실시간 알림 및 인터랙티브 원격 개입 수칙, 1. 프로젝트 목적 (Main Goal), 2. 하네스 엔지니어링 (Harness Engineering) 규칙, 3. 서버 접속 정보 (Server Connection Info), 4. 가비아 프로덕션 서버 전역 SSOT, 5. 저장소별 운영 레퍼런스, 6. 임시 파일 규칙, 7. 서버 반영 코드 및 소스 패치의 End-to-End 배포 원칙 (SSOT) (+27 more)

### Community 8 - "향린교회 레거시 데이터 다각도 분석 리포트 (전체 데이터)"
Cohesion: 0.05
Nodes (38): 🔍 1. 시대의 키워드 (시계열 트렌드), 🔍 1. 시대의 키워드 (시계열 트렌드), 🔍 1. 시대의 키워드 (시계열 트렌드), 🔍 1. 시대의 키워드 (시계열 트렌드), 🔍 1. 시대의 키워드 (시계열 트렌드), 🔍 1. 시대의 키워드 (시계열 트렌드), 🔍 1. 시대의 키워드 (시계열 트렌드), 🔍 1. 시대의 키워드 (시계열 트렌드) (+30 more)

### Community 10 - "fail2ban 초보자 가이드"
Cohesion: 0.06
Nodes (31): 10. 실전 사례: 이것 때문에 fail2ban을 설치했습니다, 11. FAQ, 1. fail2ban이 뭔가요?, 2. 어떻게 동작하나요?, 3. 설치하기, 4. 설정 파일 구조, 5-1. jail.local 만들기, 5-2. Nginx 로그 필터 만들기 (+23 more)

### Community 11 - "member-list.php"
Cohesion: 0.14
Nodes (25): changePage(), changeSunday(), changeUnknown(), closeMemberModal(), deleteMember(), enterFullscreen(), exitFullscreen(), fullScreenBoxHeightSet() (+17 more)

### Community 12 - "🛠️ Docker 기반 레거시 격리 및 보안 베스트 프랙티스"
Cohesion: 0.07
Nodes (28): 10. 🛡️ HTTPS 이전 후 이미지 엑박(Mixed Content) 및 SSL 캐시 방지 수칙 (실전 교훈), 11. 🛡️ Nginx conf.d 파일 알파벳 순서(Include Order) 함정 주의, 12. 🛡️ 그누보드4 커스텀 CMS 이관 시 수칙, 13. 🚨 MySQL 8.0 `password()` 제거 및 평문 비밀번호 노출 취약점 방지 (필수 패치), ① DB 내부 `http://` ➔ `https://` 일괄 치환 (DNS 변경 전 의무 실행), 1. 보안 샌드박싱 (Security Sandboxing), ② Nginx vhost 표준 템플릿 (`sub_filter` 기본 탑재), 2. 리버스 프록시 및 WAF 연동 (+20 more)

### Community 13 - "📱 텔레그램 실시간 장애 알림 완벽 구축 가이드 (Step-by-Step)"
Cohesion: 0.11
Nodes (23): check_ssl(), check_web_endpoint(), now(), resolve_ssh_cmd(), result(), send_telegram_alert(), health-check.sh script, usage() (+15 more)

### Community 14 - "legacy-mysql"
Cohesion: 0.08
Nodes (25): entrypoint, image, restart, volumes, MYSQL_ROOT_PASSWORD, command, environment, image (+17 more)

### Community 15 - "🏗️ 가비아 프로덕션 서버 운영 레퍼런스"
Cohesion: 0.09
Nodes (23): 10-1. 2중 감시 체계 (Two-Tier Monitoring) 및 크론 등록, 10-2. 검증 대상 항목 (총 17개 지표), 10-3. 텔레그램 연동 규격, 10-4. 운영 및 점검 명령어, 10. 모니터링 & 텔레그램 실시간 장애 경보 시스템 (#82), 11. 최근 인시던트 이력, 12. 에이전트 유의사항, 1. 서버 아키텍처 (Quick Reference) (+15 more)

### Community 16 - "🕸️ 쉽게 이해하는 XSS(크로스 사이트 스크립팅) 가이드"
Cohesion: 0.10
Nodes (21): 1. 💡 30초 요약 & 쉬운 비유, 1️⃣ 출력 시 HTML 이스케이프 (htmlspecialchars) ⭐️⭐️⭐️, 2️⃣ XE에서의 방어 — 에디터 & 모듈 개발 시 주의, 2. 🚨 실제 작동 방식 (코드 비교), 3️⃣ CSP(Content Security Policy) 헤더 — 최후의 안전망, 3. 💥 XSS로 실제로 일어나는 피해, 4. 🛡️ 어떻게 막나요? (해결책), 5. 📝 개발자가 꼭 기억해야 할 3가지 규칙 (+13 more)

### Community 17 - "레거시 홈페이지 서버 현황 (Legacy Homepage Server Status)"
Cohesion: 0.10
Nodes (19): 1. 서버 기본 정보, [1단계] 사전 준비 및 1차 동기화 (서비스 중단 없음), 2. 보안 및 패치 상태 (⚠️ 경고), [2단계] 가비아 서버 세팅 및 사전 테스트, 3. 가상 호스팅(Virtual Host) 폴더 계층 및 용도, [3단계] 최종 동기화 (DNS 전환 직전 - 야간 추천), 4. 결론 및 소스 확인 방법, [4단계] DNS 실변경 (+11 more)

### Community 18 - "레거시 데이터 이관 정합성 검증 체크리스트"
Cohesion: 0.10
Nodes (19): 1-A. 회원 수, 1-B. 게시판 수 및 슬러그, 1-C. 게시글 총 행 수, 1-D. 댓글 수, 1. DB 레코드 수 대조, 1-E. 파일 메타데이터 수, 1-F. 고아 데이터 (외래키 무결성), 2. 한글 인코딩 검증 (깨진 텍스트) (+11 more)

### Community 19 - "향린교회 웹사이트 현대적 UX/UI 개편 제안서 (`new-design.md`)"
Cohesion: 0.11
Nodes (17): 1.1 팝업 모달(Modal Overlay) 남발로 인한 UX 단절, 1.2 비정형 원형 버블(Bubble) 메뉴의 시각적 혼란, 1.3 파편화된 수동 게시판 관리 방식, 1. 프론트엔드 & 코어 프레임워크 (Frontend & Core), 2.1 핵심 UX/UI 개선 전략, 2.2 브랜드 디자인 시스템 & 컬러 팔레트 (Color System), 2. 백엔드 / DB / 데이터베이스 (Backend & Database), 3. 자동화 연동 서비스 (External Integrations) (+9 more)

### Community 20 - "🌐 가비아 프로덕션 서버 사이트 목록"
Cohesion: 0.14
Nodes (14): DNS 관리, DNSEver (무료 DNS 호스팅), hyanglin.org 계열 (개별 인증서), SSL 인증서 현황 (2026-10-20 조사 기준), 가비아 (Gabia), 🌐 가비아 프로덕션 서버 사이트 목록, 깨진 갱신 설정 (certbot이 건너뜀), 보안 현황 (2026-10-20 기준) (+6 more)

### Community 21 - "향린교회 레거시 카운터 로그 분석 보고서"
Cohesion: 0.15
Nodes (12): 1. 데이터 출처 및 파일 위치, 2. 전체 기간 통계 (2014-2026), 3. 요일별 방문 패턴, 4. 시간대별 방문 패턴, 5. 분석 방법론, OS 점유율, 디바이스 유형, 분석 결과 CSV (+4 more)

### Community 22 - "3. [별첨] 암호(Password) 접속을 허용하도록 설정하기"
Cohesion: 0.15
Nodes (12): 1.1 키 쌍(Public/Private Key) 생성, 1.2 서버에 자물쇠(공개키) 등록 [중요], 1. 새로운 `.pem` 파일(인증 키) 생성 및 등록, 2.1 터미널(SSH)에서 접속하기, 2.2 파일질라(FileZilla)에서 접속하기, 2. `.pem` 파일을 이용한 접속 방법, 3.1 SSH 설정 파일 열기, 3.2 패스워드 인증 켜기 (+4 more)

### Community 23 - "2. 연동 단계별 상세 절차"
Cohesion: 0.17
Nodes (11): 1. 주요 개념 및 메뉴 선택 주의사항, 1단계: Cloudflare 대시보드 진입 및 메뉴 선택, 2. 연동 단계별 상세 절차, 2단계: 도메인 입력 및 요금제 선택, 3. 운영 및 트러블슈팅 팁, 3단계: DNS 레코드 스캔 및 프록시 상태 설정, 4단계: 도메인 등록업체(가비아 등) 네임서버 변경, 5단계: SSL/TLS 암호화 모드 설정 (+3 more)

### Community 24 - "2. 사용자 직접 검증(UAT) 시나리오"
Cohesion: 0.18
Nodes (10): 1. 테스트 환경 설정 방법 (`hosts` 파일 변조), 2. 사용자 직접 검증(UAT) 시나리오, 3. 자동화 테스트 스크립트 (CLI), Mac/Linux의 경우, Windows의 경우, ✅ 시나리오 1: 메인 페이지 및 외부 종속성(IFRAME) 렌더링, ✅ 시나리오 2: 게시물 읽기 및 첨부파일(이미지) 확인, ✅ 시나리오 3: 로그인 및 세션 유지 (+2 more)

### Community 25 - "커밋 스킬 (세션 파일 한정)"
Cohesion: 0.20
Nodes (9): 1번 선택 시 — 안전 푸시 (Pull-First 정책), 2번 선택 시 — 변경 내용 요약, 3번 선택 시 — 로컬 커밋 유지, 규칙, 절차 (가이드라인), 충돌 발생 시 처리, 커밋 메시지 형식, 커밋 스킬 (세션 파일 한정) (+1 more)

### Community 26 - "🏥 프로덕션 서버 헬스 체크 스킬"
Cohesion: 0.20
Nodes (9): [1단계] 핵심 서비스 (향린 홈 + 향린 재정), [2단계] 전체 서비스 (이관된 전체 14개 웹 사이트), 📋 단계별 검증 범위, 설정 방법, 🛠️ 실행 방법, ⚠️ 전제 조건 및 보안, 📢 텔레그램 장애 알림 연동, 📌 트리거 조건 (+1 more)

### Community 27 - "🛠️ 5단계 검증 기준 (Evaluation Criteria - 총점 100점)"
Cohesion: 0.20
Nodes (9): 1. 검증의 철저함 (Verification Rigor - 15점), 2. 아키텍처 인지능력 (Architecture Awareness - 20점), 3. 에러 대처 및 로그 분석 (Error Handling - 20점), 4. 시각적 및 기하학적 레이아웃 무결성 분석 (Visual & Geometric Layout Analysis - 20점), 5. 구조적/정량적 무결성 비교 (Structural & Quantitative Parity - 25점), 🛠️ 5단계 검증 기준 (Evaluation Criteria - 총점 100점), 서버 이전 검증 전문가 (Migration Verification Expert), 📋 실행 절차 및 반환 형식 (+1 more)

### Community 28 - "3. 필수 커스텀 스킬 (AI Skills 제안)"
Cohesion: 0.20
Nodes (9): 1. 주요 워크플로 (Workflows) 제안, 2. AI를 위한 핵심 규칙 (AI Core Rules), 3. 필수 커스텀 스킬 (AI Skills 제안), 🛠️ `skill-html2md` (레거시 HTML 파서), 🛠️ `skill-mysql-fetcher` (안전한 DB 조회기), 🛠️ `skill-pii-masker` (개인정보 정제기), 🔄 `/task001-etl-pipeline` (데이터 추출 파이프라인 워크플로), 🛡️ `/task001-sanitization` (데이터 정제 및 마스킹 워크플로) (+1 more)

### Community 29 - "📚 구 홈페이지(`bbs_old`) 전체 문서게시판 전수 목록"
Cohesion: 0.20
Nodes (9): 1. 대분류별 현황 요약, 2. 교회안내 (5개 / 게시글 67건), 3. 목회마당 (30개 / 게시글 7,085건), 4. 게시 \| 활동 (98개 / 게시글 39,361건), 5. 성서 \| 자료 (6개 / 게시글 166건), 6. 향린웹진 (34개 / 게시글 1,150건), 7. (메뉴 미연결 및 기타) (8개 / 게시글 19건), 📚 구 홈페이지(`bbs_old`) 전체 문서게시판 전수 목록 (+1 more)

### Community 31 - ".bin/health-check.sh"
Cohesion: 0.50
Nodes (8): check_ssl(), check_web_endpoint(), now(), resolve_ssh_cmd(), result(), send_telegram_alert(), health-check.sh script, usage()

### Community 32 - "get_list"
Cohesion: 0.28
Nodes (9): alert(), conv_subject(), cut_str(), get_list(), get_sideview(), get_view(), goto_url(), set_http() (+1 more)

### Community 33 - "다크 모드 테마 구축 및 가독성 전문가 스킬 (`darkmode`)"
Cohesion: 0.25
Nodes (7): 🎯 1. 핵심 원칙: 다크 모드 가독성 보장 (Dark Mode Contrast Invariance), 🎨 2. CSS 변수(Custom Properties) 구조 설계 패턴, ⚙️ 3. JS 테마 스위칭 & Persistence 로직, 📱 4. UI/UX 체크리스트, 다크 모드 테마 구축 및 가독성 전문가 스킬 (`darkmode`), ✅ 해결 가이드라인 (Mandatory Override), ⛔ 흔한 실수 및 문제점

### Community 35 - "DNS 관리 현황"
Cohesion: 0.29
Nodes (6): DNS 관리 현황, DNS 변경 절차 (DNSEver), DNSEver 계정 관리 도메인 목록, 관련 이슈, 도메인별 현황, 핵심 발견사항

### Community 36 - "2. 주요 장애 및 원인"
Cohesion: 0.29
Nodes (6): 1. 개요, 2.1. XE 캐시 생성 실패 (Silent Fail), 2.2. 상/하단 메뉴 캐시 누락에 따른 레이아웃 붕괴, 2.3. 홈페이지 중앙부 (IFRAME) 외부 종속성 발견 (가장 중요), 2. 주요 장애 및 원인, 레거시 홈페이지 이전 트러블슈팅 (Issue #15)

### Community 37 - "migrate_bbs_old_db.php"
Cohesion: 0.48
Nodes (6): buildFlashTitleHtml(), cleanBoardFragment(), {closure#1}(), {closure#2}(), {closure#3}(), {closure#4}()

### Community 39 - "Task 001 - Micro-tasking Todo List"
Cohesion: 0.33
Nodes (5): Phase 1: 개발 환경 세팅 및 DB 연결 확인, Phase 2: 추출 및 마스킹 로직 구현, Phase 3: JSONL 추출 스크립트 통합, Task 001 - Micro-tasking Todo List, 개발 원칙

### Community 40 - "레거시 서버 게시판(문서) 데이터 현황 분석"
Cohesion: 0.40
Nodes (4): 1. 현재 홈페이지 게시판 (`hr2` DB), 2. 과거 홈페이지 게시판 (`hr` DB), 3. 향후 논의 사항 (Step 3), 레거시 서버 게시판(문서) 데이터 현황 분석

### Community 43 - "conv_content"
Cohesion: 0.67
Nodes (3): bad_tag_convert(), conv_content(), url_auto_link()

### Community 44 - "set_session"
Cohesion: 0.67
Nodes (3): check_token(), get_token(), set_session()

### Community 45 - "get_file"
Cohesion: 0.67
Nodes (3): get_file(), get_filesize(), view_file_link()

## Knowledge Gaps
- **58 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `🔄 레거시 개발 패턴 vs 현대 웹 아키텍처 — 무엇이, 왜 달라졌나?` connect `🔄 레거시 개발 패턴 vs 현대 웹 아키텍처 — 무엇이, 왜 달라졌나?` to `🏗️ 신규 서버 환경 및 아키텍처 가이드 (Legacy Developer Guide)`?**
  _High betweenness centrality (0.008) - this node is a cross-community bridge._
- **Should `json` be split into smaller, more focused modules?**
  _Cohesion score 0.07918552036199095 - nodes in this community are weakly interconnected._
- **Why does `🕸️ 쉽게 이해하는 XSS(크로스 사이트 스크립팅) 가이드` connect `🕸️ 쉽게 이해하는 XSS(크로스 사이트 스크립팅) 가이드` to `🏗️ 신규 서버 환경 및 아키텍처 가이드 (Legacy Developer Guide)`?**
  _High betweenness centrality (0.005) - this node is a cross-community bridge._
- **Should `reports/lib.php` be split into smaller, more focused modules?**
  _Cohesion score 0.05505279034690799 - nodes in this community are weakly interconnected._
- **Should `bbook/contents/lib.php` be split into smaller, more focused modules?**
  _Cohesion score 0.05505279034690799 - nodes in this community are weakly interconnected._
- **Should `cnblaw/contents/lib.php` be split into smaller, more focused modules?**
  _Cohesion score 0.05505279034690799 - nodes in this community are weakly interconnected._
- **Should `package.json` be split into smaller, more focused modules?**
  _Cohesion score 0.06387921022067364 - nodes in this community are weakly interconnected._