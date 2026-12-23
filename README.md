# Ubuntu Docker 이미지

포괄적인 개발 환경이 포함된 멀티 아키텍처 Ubuntu Docker 이미지입니다.

## 개요

이 저장소는 개발에 최적화된 프로덕션 준비 Ubuntu Docker 이미지를 제공하며, 다음 기능을 포함합니다:

- **멀티 아키텍처 지원**: amd64, arm/v7, arm64/v8, ppc64le, riscv64, s390x
- **다양한 Ubuntu 버전**: 12.04부터 24.04 LTS까지
- **완전한 개발 툴체인**: gcc, clang, cmake, Python 등
- **GUI 데스크톱 환경**: XRDP를 통한 원격 접속 지원 XFCE4
- **한국어 지원**: 폰트 및 입력기 포함
- **특화 변형**: 웹 서버, VPN, 레거시 SDK 지원

## 빠른 시작

### Pull 및 실행

```bash
# 최신 Ubuntu 개발 환경
docker pull hwport/ubuntu:latest
docker run -d -p 2222:22 -p 3389:3389 hwport/ubuntu:latest

# 데스크톱이 포함된 Ubuntu 24.04
docker pull hwport/ubuntu:24.04
docker run -d -p 2222:22 -p 3389:3389 \
  -e XRDP_DESKTOP=yes \
  hwport/ubuntu:24.04

# Apache 웹 서버
docker pull hwport/ubuntu:www-latest
docker run -d -p 80:80 -p 443:443 hwport/ubuntu:www-latest
```

### 사용자 계정 생성

#### 방법 1: 환경 변수를 통한 자동 생성 (권장)

컨테이너 최초 구동 시 `INIT_USER` 환경 변수를 설정하면 사용자가 자동으로 생성됩니다:

```bash
docker run -d -p 2222:22 -p 3389:3389 \
  -e INIT_USER=dev \
  -e INIT_USER_PASSWORD=password \
  -e XRDP_DESKTOP=yes \
  hwport/ubuntu:24.04
```

이미 해당 사용자가 존재하는 경우 중복 생성하지 않으므로 컨테이너 재시작 시에도 안전합니다.

#### 방법 2: docker exec를 통한 수동 생성

컨테이너 시작 후 직접 사용자를 생성할 수도 있습니다:

```bash
# 사용자 생성
docker exec -i -t <container-name> \
  useradd -c "Developer" -d "/home/dev" \
  -g "users" -G "users,adm,sudo,audio,input" \
  -s "/bin/bash" -m dev

# 비밀번호 설정
docker exec -i -t <container-name> \
  sh -c "echo \"dev:password\" | chpasswd"
```

### 데스크톱 연결

- **SSH**: `ssh -p 2222 dev@localhost`
- **XRDP**: 모든 RDP 클라이언트로 `localhost:3389`에 연결
- **웹 터미널**: `http://localhost:4200`로 이동 (SHELLINABOX=yes인 경우)

## 사용 가능한 이미지

### 기본 개발 이미지

| 태그 | 설명 | 아키텍처 |
|-----|-------------|--------------|
| `latest` | 최신 Ubuntu LTS | Multi-arch |
| `24.04` | Ubuntu 24.04 Noble | Multi-arch |
| `22.04` | Ubuntu 22.04 Jammy | Multi-arch |
| `20.04` | Ubuntu 20.04 Focal | Multi-arch |
| `18.04` | Ubuntu 18.04 Bionic | Multi-arch |
| `16.04` | Ubuntu 16.04 Xenial | Multi-arch |
| `14.04` | Ubuntu 14.04 Trusty | Multi-arch |
| `12.04` | Ubuntu 12.04 Precise | Multi-arch |

### 웹 서버 이미지

| 태그 | 설명 |
|-----|-------------|
| `www-latest` | Apache + PHP-FPM (최신) |
| `www-24.04` | Apache + PHP-FPM (24.04) |
| `www-22.04` | Apache + PHP-FPM (22.04) |
| `www-20.04` | Apache + PHP-FPM (20.04) |

### 특수 목적 이미지

| 태그 | 설명 |
|-----|-------------|
| `strongswan` | IPsec VPN 서버 (strongSwan) |
| `cron` | Cron 서비스 컨테이너 |
| `xrdp` | 원격 데스크톱 서버 |

## 기능

### 개발 도구

- **컴파일러**: gcc, g++, clang/LLVM
- **빌드 시스템**: make, cmake, meson, ninja, autotools
- **버전 관리**: git, svn, cvs
- **디버거**: gdb, strace
- **빌드 가속**: ccache, distcc
- **패키지 관리자**: apt, pip

### 커널 및 임베디드 개발

- Linux 커널 헤더
- 디바이스 트리 컴파일러
- U-Boot 도구
- 크로스 컴파일 지원
- Verilog 도구 (iverilog, gtkwave)

### 데스크톱 환경 (18.04+)

- **WM**: 플러그인이 포함된 XFCE4
- **원격 접속**: XRDP, SSH, Shellinabox
- **애플리케이션**: Firefox, LibreOffice, GIMP, VLC
- **EDA**: KiCad, LibreCAD
- **한국어 지원**: 나눔 폰트, ibus-hangul

### 플랫폼별 기능

- **amd64**: NVIDIA CUDA 툴킷, Android Studio
- **amd64/arm64**: KiCad, LibreOffice, Firefox
- **모든 플랫폼**: 표준 개발 도구

### NVIDIA GPU 사용 (amd64)

이미지에는 NVIDIA 드라이버가 포함되어 있지 않습니다. 실행 환경의 GPU 세대(구형 Maxwell ~ 신형
Blackwell)에 맞는 드라이버는 호스트의 [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/index.html)이
컨테이너에 주입하므로, 드라이버 버전을 하드코딩하지 않고도 모든 GPU에서 동작합니다.
(`docker-compose.yml`의 `NVIDIA_VISIBLE_DEVICES=all`, `NVIDIA_DRIVER_CAPABILITIES=all` 참고)

호스트 드라이버 주입을 쓸 수 없는 환경에서 드라이버를 이미지에 임베드해야 한다면 빌드 시 브랜치를
선택하세요:

```bash
docker build --build-arg HWPORT_NVIDIA_DRIVER_BRANCH=580 -t hwport/ubuntu:24.04 .
# 580 : Maxwell~Blackwell 전 세대 지원 (구형 세대를 지원하는 마지막 브랜치)
# 590+: Maxwell/Pascal/Volta 미지원, 반드시 해당 릴리스 저장소에 존재하는 브랜치 사용
```

### T-PROXY / 방화벽 구성 (22.04, 24.04, 26.04)

투명 프록시(T-PROXY)를 구성할 수 있도록 `iproute2`, `iptables`, `nftables`, `ipset`, `conntrack`,
`tcpdump`, `firewalld`를 제공합니다. 정책 라우팅과 netfilter 규칙은 이미지가 설정하지 않으며
사용자가 직접 관리합니다.

**컨테이너 설정** (`docker-compose.yml`의 주석 참고, `privileged` 불필요)

- `cap_add`: `NET_ADMIN`
- `sysctls`: `ip_forward`, `rp_filter`, IPv6 관련 항목. 컨테이너 내부에서는 `/proc/sys`가 읽기 전용이므로 실행 시 지정해야 합니다.
- IPv6: `enable_ipv6: true`인 사용자 정의 네트워크 (기본 bridge는 Docker 데몬에서 IPv6를 켜지 않으면 IPv4 전용)
- `network_mode: host`는 규칙이 호스트에 직접 적용되므로 권장하지 않습니다.

**호스트 커널 모듈** (자동으로 로드되지 않으면 호스트에서 미리 로드)

```bash
sudo modprobe -a xt_TPROXY xt_socket xt_owner   # iptables
sudo modprobe -a nft_tproxy nft_socket          # nftables
```

**규칙 작성 시 주의사항**

- `ip rule`, `ip route`, netfilter 규칙은 컨테이너를 재시작하면 사라지므로 다시 적용해야 합니다.
- `nft flush ruleset`, `iptables -t nat -F`는 사용자 정의 네트워크의 Docker 내장 DNS(`127.0.0.11`)를 끊습니다. 전용 테이블/체인만 비우세요.
- DNS를 가로챌 때는 `127.0.0.0/8`과 `::1`을 제외하세요.
- `TPROXY`는 `PREROUTING`에서만 동작합니다. 컨테이너 자체 트래픽은 `OUTPUT`에서 마킹해 `lo`로 되돌리고, 프록시가 보내는 트래픽은 `SO_MARK`나 UID로 제외해 루프를 막으세요.
- IPv6는 `ip -6 rule`, `ip -6 route`를 별도로 설정하고 ICMPv6는 가로채지 마세요.

**firewalld** (`FIREWALLD=yes`, 기본은 꺼짐)

- 기본 `public` 존은 SSH만 허용합니다. XRDP와 Shellinabox를 쓰려면 포트를 여세요. 설정을 보존하려면 `/etc/firewalld`를 볼륨으로 연결하세요.
  ```bash
  firewall-cmd --permanent --add-port=3389/tcp --add-port=4200/tcp && firewall-cmd --reload
  ```
- T-PROXY와 함께 쓸 때는 프록시 포트가 아니라 **원래 목적지 포트**(예: `443/tcp`, `443/udp`)를 허용하세요.
- IPv6 T-PROXY 패킷이 차단되면 `/etc/firewalld/firewalld.conf`에서 `IPv6_rpfilter=no`로 설정하세요.
- `FirewallBackend=nftables`(기본값)를 유지하세요. iptables 백엔드나 direct 규칙은 직접 만든 iptables 규칙에 영향을 줄 수 있습니다.

## 환경 변수

환경 변수로 컨테이너 동작 구성:

```bash
docker run -d \
  -e TZ=Asia/Seoul \
  -e LANG=ko_KR.UTF-8 \
  -e INIT_USER=dev \
  -e INIT_USER_PASSWORD=password \
  -e XRDP_DESKTOP=yes \
  -e SHELLINABOX=yes \
  -e CLAMAV=yes \
  hwport/ubuntu:24.04
```

### 시스템 설정

| 환경 변수 | 기본값 | 설명 |
|---|---|---|
| `TZ` | - | 시간대 설정. 컨테이너 시작 시 `/etc/localtime` 및 `/etc/timezone`에 반영됩니다. (예: `Asia/Seoul`, `US/Eastern`, `Europe/London`) |
| `LANG` | `en_US.UTF-8` | 시스템 언어 |
| `TERM` | `xterm` | 터미널 타입 |
| `LC_ALL` | `C` | 로케일 정렬 |
| `EDITOR` | `vim` | 기본 에디터 |

### 초기 사용자 생성

| 환경 변수 | 기본값 | 설명 |
|---|---|---|
| `INIT_USER` | - | 생성할 사용자명. 설정하지 않으면 사용자를 자동 생성하지 않습니다. |
| `INIT_USER_PASSWORD` | - | 사용자 패스워드. 설정하지 않으면 패스워드 없이 생성됩니다. |
| `INIT_USER_COMMENT` | `Developer` | 사용자 설명 (GECOS 필드) |
| `INIT_USER_GROUP` | `users` | 기본 그룹 |
| `INIT_USER_GROUPS` | `users,adm,sudo,audio,input` | 보조 그룹 (sudo 포함) |
| `INIT_USER_SHELL` | `/bin/bash` | 기본 셸 |

컨테이너 최초 구동 시 해당 사용자가 존재하지 않는 경우에만 생성합니다. 컨테이너를 재시작해도 기존 사용자는 유지됩니다.

### 서비스 제어

| 환경 변수 | 기본값 | 설명 |
|---|---|---|
| `XRDP_DESKTOP` | - | `yes`로 설정 시 XRDP 원격 데스크톱 서비스 시작 |
| `SHELLINABOX` | - | `yes`로 설정 시 웹 기반 터미널 (Shell In A Box) 시작 |
| `CLAMAV` | - | `yes`로 설정 시 ClamAV 안티바이러스 업데이트 시작 |
| `FIREWALLD` | - | `yes`로 설정 시 firewalld 시작 (22.04, 24.04, 26.04). `NET_ADMIN` 권한 필요 |

## 포트

### 기본 개발 이미지

- `22/tcp`: SSH 서버
- `3389/tcp`: XRDP 원격 데스크톱
- `4200/tcp`: Shellinabox 웹 터미널

### 웹 서버 이미지

- `80/tcp`: HTTP
- `443/tcp`: HTTPS

### VPN 이미지

- `500/udp`: IKE
- `4500/udp`: NAT-T

## 소스에서 빌드

### 전제 조건

```bash
# Docker Buildx 설치
cd scripts
./__buildx_install.sh
```

### 이미지 빌드

```bash
# 이미지 디렉토리로 이동
cd 24.04

# 빌드 및 레지스트리에 푸시
./__buildx.sh

# 또는 로컬 사용 전용 빌드
docker buildx build --platform linux/amd64 -t ubuntu:24.04-local .
```

### 로컬 테스트

```bash
# 테스트 컨테이너 시작
./__up.sh

# 로그 보기
docker logs mzdev-test

# 컨테이너 중지
./__down.sh
```

## 사용 사례

### 소프트웨어 개발

GUI 도구가 포함된 완전한 개발 환경, 다음에 적합:
- 크로스 플랫폼 개발
- 임베디드 시스템 프로그래밍
- 커널 모듈 개발
- CI/CD 빌드 환경

### 웹 호스팅

PHP-FPM이 포함된 Apache 웹 서버 이미지, 다음에 적합:
- PHP 애플리케이션 호스팅
- 개발/스테이징 환경
- SSL/TLS가 활성화된 웹사이트

### 원격 근무

XRDP가 활성화된 데스크톱, 다음에 적합:
- 원격 개발
- GUI 액세스가 가능한 헤드리스 서버
- 가상 워크스테이션

### VPN 게이트웨이

StrongSwan IPsec 서버, 다음에 적합:
- 사이트 간 VPN
- 원격 액세스 VPN
- 보안 터널링

## Docker Compose 예제

```yaml
version: "2.1"
services:
  dev:
    image: hwport/ubuntu:24.04
    container_name: my-dev-env
    hostname: devbox
    stdin_open: true
    tty: true
    privileged: true
    environment:
      - container=docker
      - TZ=Asia/Seoul
      - TERM=xterm
      - LC_ALL=C
      - LANG=ko_KR.UTF-8
      - EDITOR=vim
      - INIT_USER=dev
      - INIT_USER_PASSWORD=password
#      - INIT_USER_COMMENT=Developer
#      - INIT_USER_GROUP=users
#      - INIT_USER_GROUPS=users,adm,sudo,audio,input
#      - INIT_USER_SHELL=/bin/bash
      - XRDP_DESKTOP=yes
      - SHELLINABOX=yes
    ports:
      - "2222:22"
      - "3389:3389"
      - "4200:4200"
    restart: unless-stopped
```

## 보안 고려사항

- 기본 비밀번호를 즉시 변경하세요
- 가능한 경우 비밀번호 대신 SSH 키를 사용하세요
- 최신 보안 패치로 이미지를 업데이트하세요
- 최소 필요 권한으로 컨테이너를 실행하세요
- 필요한 포트만 호스트에 바인딩하세요

## 라이선스

Copyright (C) 2024 HWPORT.COM
All rights reserved.

## 관리자

**조재혁 (JaeHyuk Cho)**
이메일: minzkn@minzkn.com
웹: https://www.minzkn.com/

## 기여

이슈 및 풀 리퀘스트를 환영합니다. 주요 변경사항의 경우, 먼저 이슈를 열어 제안 사항을 논의해 주세요.

## 지원

이슈, 질문 또는 제안 사항:
- 저장소에 이슈 열기
- 관리자에게 직접 연락

---

**참고**: 이 이미지들은 개발 및 테스트에 최적화되어 있습니다. 프로덕션 배포의 경우, 보안 요구사항에 따라 구성을 검토하고 맞춤 설정하세요.
