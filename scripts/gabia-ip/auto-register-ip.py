#!/usr/bin/env python3
"""
가비아 gCloud 방화벽 현재 공인 IP 자동 등록 스크립트 (Playwright 방식)

Playwright persistent context로 전용 브라우저 프로필을 관리합니다.
Chrome 쿠키 암호화 방식에 의존하지 않으므로 Chrome 버전 변경에 영향받지 않습니다.

최초 실행 시 가비아 gCloud 로그인을 위한 브라우저 창이 열립니다.
이후 실행부터는 저장된 세션으로 자동 동작합니다.
"""

import os
import sys
import socket
import json
import datetime
import requests

FG_ID = "fg_10074"  # 가비아 방화벽 그룹 ID
DEFAULT_PORT = 2222
PROFILE_DIR = os.path.expanduser("~/.config/gabia-ip/browser-profile")
GCLOUD_URL = "https://gcloud.gabia.com/security/firewall/fg_10074"


# =============================================================================
# 공인 IP 조회
# =============================================================================
def get_public_ip():
    """IPv4 공인 IP를 조회한다. myip(curl -4 ifconfig.me)과 동일한 결과를 보장.

    Python requests는 듀얼스택 환경에서 IPv6 경로를 탈 수 있어
    SSH 접속 시 사용되는 실제 IPv4와 다른 IP를 반환할 수 있다.
    curl -4로 IPv4 DNS 해석을 강제하여 정확한 IP를 얻는다.
    """
    import subprocess
    ipv4_services = [
        "https://api4.ipify.org",
        "https://ipv4.icanhazip.com",
        "https://ifconfig.me",
    ]
    for url in ipv4_services:
        try:
            result = subprocess.run(
                ["curl", "-4", "-s", "--max-time", "15", url],
                capture_output=True, text=True, timeout=20
            )
            ip = result.stdout.strip()
            if ip and ':' not in ip:
                return ip
        except Exception:
            continue
    raise RuntimeError("공인 IPv4 조회 실패 — 네트워크 연결을 확인하세요")


def generate_fallback_desc(ip):
    """
    사용자가 별도 이름을 지정하지 않았을 때,
    IP, 역방향 도메인, ISP/도시, 날짜 등의 추가 정보를 조합하여 상세 설명 생성
    """
    today = datetime.date.today().strftime('%Y%m%d')
    domain = ""
    try:
        domain = socket.gethostbyaddr(ip)[0]
    except Exception:
        pass

    isp_tag = ""
    try:
        info = requests.get(f"https://ipinfo.io/{ip}/json", timeout=2).json()
        org = info.get("org", "")
        city = info.get("city", "")
        org_upper = org.upper()
        if "KOREA TELECOM" in org_upper or "KT" in org_upper:
            isp = "KT"
        elif "SK TELECOM" in org_upper or "SK BROADBAND" in org_upper:
            isp = "SK"
        elif "LG POWERCOMM" in org_upper or "LGU" in org_upper or "LG UPLUS" in org_upper:
            isp = "LGU"
        else:
            isp = org.split()[-1] if org else ""

        tags = [t for t in [isp, city] if t]
        if tags:
            isp_tag = "_".join(tags)
    except Exception:
        pass

    extra_parts = []
    if domain and domain != ip:
        extra_parts.append(domain)
    if isp_tag:
        extra_parts.append(isp_tag)
    extra_parts.append(ip)
    extra_parts.append(today)

    detail = " ".join(extra_parts)
    return f"정원혁 ({detail})"


# =============================================================================
# Playwright를 통한 쿠키 추출 (Chrome 암호화 무관)
# =============================================================================
def get_cookies_via_playwright(force_login=False):
    """Playwright persistent context로 가비아 쿠키를 추출.

    force_login=False: 저장된 세션으로 headless 쿠키 추출 시도.
    force_login=True: 브라우저 창을 열어 수동 로그인 진행.
    """
    from playwright.sync_api import sync_playwright

    os.makedirs(PROFILE_DIR, exist_ok=True)

    with sync_playwright() as p:
        has_session = os.path.exists(os.path.join(PROFILE_DIR, "Default", "Cookies")) or \
                      os.path.exists(os.path.join(PROFILE_DIR, "Cookies"))

        if has_session and not force_login:
            # 세션 있음: headless로 쿠키 추출 (user_id 유무와 무관하게 반환)
            print("🔑 저장된 가비아 세션으로 쿠키 추출 중...")
            context = p.chromium.launch_persistent_context(
                PROFILE_DIR,
                headless=True,
                args=["--disable-gpu", "--no-sandbox"],
            )
            page = context.new_page()
            try:
                page.goto(GCLOUD_URL, wait_until="domcontentloaded", timeout=30000)
                # 리다이렉트가 완료될 때까지 추가 대기
                page.wait_for_timeout(3000)
            except Exception:
                pass

            # 세션 만료로 로그인 페이지로 리다이렉트된 경우
            if "accounts.gabia.com" in page.url:
                print("⚠️  세션이 만료되어 로그인 페이지로 이동했습니다. 브라우저에서 다시 로그인합니다.")
                context.close()
                # force_login 모드로 아래 코드 블록으로 fall-through
            else:
                # scope 쿠키가 JS로 설정될 때까지 최대 30초 대기
                # (cloudstate API 호출 → JS 처리 → 쿠키 설정까지 시간이 필요)
                for _ in range(30):
                    cookies = context.cookies()
                    cdict = {c["name"]: c["value"] for c in cookies if "gabia" in c.get("domain", "")}
                    if any(k.endswith('_scope') for k in cdict):
                        break
                    page.wait_for_timeout(1000)
                cookies = context.cookies()
                context.close()

                gabia_cookies = [c for c in cookies if "gabia" in c.get("domain", "")]
                if gabia_cookies:
                    session = requests.Session()
                    for c in gabia_cookies:
                        session.cookies.set(c["name"], c["value"],
                                            domain=c["domain"], path=c.get("path", "/"))
                    cookies_dict = {c["name"]: c["value"] for c in gabia_cookies}
                    return session, cookies_dict

                print("⚠️  저장된 세션에 가비아 쿠키가 없습니다. 브라우저에서 다시 로그인합니다.")

        # 세션 없음 또는 만료: 브라우저 창을 열어 수동 로그인
        print("🌐 가비아 gCloud 로그인을 위해 브라우저를 엽니다...")
        print("   로그인 완료 후 방화벽 페이지가 보이면 자동으로 진행됩니다.")
        print("")

        context = p.chromium.launch_persistent_context(
            PROFILE_DIR,
            headless=False,
            args=["--disable-gpu"],
            viewport={"width": 1280, "height": 800},
        )
        page = context.new_page()
        page.goto(GCLOUD_URL, wait_until="domcontentloaded", timeout=60000)

        # 사용자가 로그인할 때까지 대기
        # 주의: gasession 쿠키는 로그인 페이지 로드 시점에 이미 설정되므로
        # URL 변화(accounts→gcloud) 또는 CDVI 쿠키로 실제 로그인 완료를 감지한다.
        print("⏳ 로그인 대기 중... (gCloud 방화벽 페이지가 로드되면 자동 진행)")
        for _ in range(180):  # 최대 3분
            try:
                current_url = page.url
                # 로그인 성공 후 gcloud.gabia.com으로 리다이렉트되면 완료
                if "gcloud.gabia.com" in current_url and "accounts.gabia.com" not in current_url:
                    # CDVI 쿠키 확인 (실제 로그인 API 응답에서만 설정됨)
                    cookies = context.cookies()
                    cookies_dict = {c["name"]: c["value"] for c in cookies if "gabia" in c.get("domain", "")}
                    if cookies_dict.get("CDVI") or cookies_dict.get("user_id"):
                        break
            except Exception:
                pass
            page.wait_for_timeout(1000)
        else:
            print("❌ 로그인 시간 초과 (3분)")
            context.close()
            sys.exit(1)

        print("✅ 로그인 확인! 세션을 저장합니다.")

        # gCloud 방화벽 페이지를 다시 로드하여 user_id/scope 쿠키 생성 대기
        page.goto(GCLOUD_URL, wait_until="domcontentloaded", timeout=60000)
        # scope 쿠키가 JS로 설정될 때까지 최대 30초 대기
        for _ in range(30):
            all_cookies = context.cookies()
            cookies_dict = {c["name"]: c["value"] for c in all_cookies if "gabia" in c.get("domain", "")}
            if any(k.endswith('_scope') for k in cookies_dict):
                break
            page.wait_for_timeout(1000)

        # 전체 쿠키 추출
        all_cookies = context.cookies()
        gabia_cookies = [c for c in all_cookies if "gabia" in c.get("domain", "")]
        cookies_dict = {c["name"]: c["value"] for c in gabia_cookies}

        context.close()

        session = requests.Session()
        for c in gabia_cookies:
            session.cookies.set(c["name"], c["value"],
                                domain=c["domain"], path=c.get("path", "/"))
        return session, cookies_dict


# =============================================================================
# 방화벽 규칙 등록
# =============================================================================
def register_inbound_rule(port=DEFAULT_PORT, desc=None, ip=None):
    if not ip:
        ip = get_public_ip()
    target_cidr = f"{ip}/32"

    if not desc:
        desc = generate_fallback_desc(ip)

    print(f"🌐 대상 공인 IP: {target_cidr} (Port: {port})")
    print(f"📝 등록 설명(식별명): {desc}")

    session, cookies = get_cookies_via_playwright()

    # user_id / scope 추출: 1차로 쿠키에서, 없으면 cloudstate API에서 직접 조회
    user_id = cookies.get('user_id', '')
    # scope 쿠키: user_id_scope 또는 단독 scope 키 탐색
    scope = cookies.get(f'{user_id}_scope', '') if user_id else ''
    if not scope:
        # user_id 없이도 scope 패턴 탐색 (_scope로 끝나는 쿠키)
        for k, v in cookies.items():
            if k.endswith('_scope'):
                scope = v
                user_id = k.replace('_scope', '')
                break

    # 쿠키에 scope가 없으면 cloudstate API에서 직접 조회
    if not scope:
        print("🔍 scope 쿠키 없음. cloudstate API에서 조회 중...")
        try:
            cs_headers = {
                'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36',
                'Accept': 'application/json, text/plain, */*',
                'Referer': 'https://gcloud.gabia.com/',
            }
            cs_res = session.get('https://gcloudapi.gabia.com/cloud/api/cloudstate',
                                 headers=cs_headers, timeout=30)
            if cs_res.status_code == 200:
                cs_data = cs_res.json()
                scope = cs_data.get('scope', '')
                user_id = cs_data.get('user_id', user_id)
                if scope:
                    print(f"  ✅ cloudstate에서 scope 획득: {scope}")
        except Exception as e:
            print(f"  ⚠️  cloudstate 조회 실패: {e}")

    if user_id:
        print(f"👤 가비아 계정: {user_id} (Scope: {scope})")

    if not scope:
        print("⚠️  scope를 찾을 수 없습니다. 브라우저에서 다시 로그인합니다.")
        session, cookies = get_cookies_via_playwright(force_login=True)
        user_id = cookies.get('user_id', '')
        for k, v in cookies.items():
            if k.endswith('_scope'):
                scope = v
                if not user_id:
                    user_id = k.replace('_scope', '')
                break
        # 쿠키에서도 못 찾으면 cloudstate 재시도
        if not scope:
            try:
                cs_headers = {
                    'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36',
                    'Accept': 'application/json, text/plain, */*',
                    'Referer': 'https://gcloud.gabia.com/',
                }
                cs_res = session.get('https://gcloudapi.gabia.com/cloud/api/cloudstate',
                                     headers=cs_headers, timeout=30)
                if cs_res.status_code == 200:
                    cs_data = cs_res.json()
                    scope = cs_data.get('scope', '')
                    user_id = cs_data.get('user_id', user_id)
            except Exception:
                pass
        if not scope:
            print("❌ 로그인 후에도 scope를 찾을 수 없습니다.")
            sys.exit(1)
        print(f"👤 가비아 계정: {user_id} (Scope: {scope})")

    print("🎫 gCloud API 인증 토큰 발급 중...")

    headers = {
        'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36',
        'Origin': 'https://gcloud.gabia.com',
        'Referer': 'https://gcloud.gabia.com/',
        'Accept': 'application/json, text/plain, */*'
    }

    r = session.post('https://gcloudapi.gabia.com/cloud/api/token',
                     headers=headers, json={'service_scope': scope})
    if r.status_code != 201:
        print(f"⚠️  토큰 발급 실패 (Status {r.status_code}). 브라우저에서 다시 로그인합니다.")
        session, cookies = get_cookies_via_playwright(force_login=True)
        for k, v in cookies.items():
            if k.endswith('_scope'):
                scope = v
                break
        r = session.post('https://gcloudapi.gabia.com/cloud/api/token',
                         headers=headers, json={'service_scope': scope})
        if r.status_code != 201:
            print(f"❌ 재로그인 후에도 토큰 발급 실패 (Status {r.status_code}): {r.text}")
            sys.exit(1)

    token = r.json()['token']
    auth_headers = {
        'Authorization': f'Bearer {token}',
        'Accept': 'application/json, text/plain, */*',
        'Content-Type': 'application/json',
        'Origin': 'https://gcloud.gabia.com',
        'Referer': 'https://gcloud.gabia.com/'
    }

    print(f"📋 방화벽 그룹({FG_ID}) 정보 조회 중...")
    fg_res = session.get(
        f'https://gcloudapi.gabia.com/resource/api/v1/firewallgroups/{FG_ID}',
        headers=auth_headers)
    if fg_res.status_code != 200:
        print(f"❌ 방화벽 정보 조회 실패: {fg_res.text}")
        sys.exit(1)

    fg_data = fg_res.json()['firewallgroup']
    existing_inbound = fg_data['rules']['inbound_policies']

    # 기존 동일 IP/Port 검사 (판단 근거: IP만. 설명이 같아도 IP가 같으면 기존 규칙)
    existing_rule_index = None
    for idx, rule in enumerate(existing_inbound):
        if rule.get('ip_group') == target_cidr and int(rule.get('start_port', 0)) == port:
            existing_rule_index = idx
            break

    new_policies = []
    if existing_rule_index is not None:
        old_desc = existing_inbound[existing_rule_index].get('desc', '')
        print(f"ℹ️  동일 IP 규칙이 이미 존재합니다: "
              f"ID={existing_inbound[existing_rule_index].get('id')}, "
              f"IP={target_cidr}, Desc={old_desc}")
        if old_desc == desc:
            print("   설명도 동일하여 변경 없이 완료합니다.")
            return fg_data
        print(f"🔄 기존 규칙의 설명을 갱신합니다: '{old_desc}' -> '{desc}'")
        for idx, r_item in enumerate(existing_inbound):
            curr_desc = desc if idx == existing_rule_index else (r_item.get('desc', '') or '')
            new_policies.append({
                'chain': 'IN', 'service': r_item['service'],
                'protocol': r_item['protocol'],
                'start_port': int(r_item['start_port']),
                'end_port': int(r_item['end_port']),
                'ip_group': r_item['ip_group'], 'desc': curr_desc
            })
    else:
        for r_item in existing_inbound:
            new_policies.append({
                'chain': 'IN', 'service': r_item['service'],
                'protocol': r_item['protocol'],
                'start_port': int(r_item['start_port']),
                'end_port': int(r_item['end_port']),
                'ip_group': r_item['ip_group'],
                'desc': r_item.get('desc', '') or ''
            })
        new_policies.append({
            'chain': 'IN', 'service': 'SSH', 'protocol': 'TCP',
            'start_port': port, 'end_port': port,
            'ip_group': target_cidr, 'desc': desc
        })

    print(f"🚀 방화벽 인바운드 규칙 갱신 요청 중... (총 {len(new_policies)}개 규칙)")
    put_res = session.put(
        f'https://gcloudapi.gabia.com/resource/api/v1/firewallgroups/{FG_ID}',
        headers=auth_headers,
        json={'inbound_policies': new_policies}
    )

    if put_res.status_code == 200:
        print("🎉 가비아 방화벽 인바운드 규칙 반영 완료!")
        updated_fg = put_res.json()['firewallgroup']
        print(f"   현재 총 규칙 수: {len(updated_fg['rules']['inbound_policies'])}개")
        return updated_fg
    else:
        print(f"❌ 방화벽 규칙 등록 실패 (Status {put_res.status_code}): {put_res.text}")
        sys.exit(1)


if __name__ == '__main__':
    port = int(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1].isdigit() else DEFAULT_PORT
    desc = sys.argv[2] if len(sys.argv) > 2 else None
    register_inbound_rule(port=port, desc=desc)
