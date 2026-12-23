#
#   Copyright (C) 2024 HWPORT.COM
#   All rights reserved.
#
#   Maintainers
#     JaeHyuk Cho ( <mailto:minzkn@minzkn.com> )
#

# reference : https://docs.docker.com/engine/reference/builder/
# FROM [--platform=<platform>] <image> [AS <name>]
# FROM [--platform=<platform>] <image>[:<tag>] [AS <name>]
# FROM [--platform=<platform>] <image>[@<digest>] [AS <name>]
# RUN <command> (shell form, the command is run in a shell, which by default is /bin/sh -c on Linux or cmd /S /C on Windows)
# RUN ["executable", "param1", "param2"] (exec form)
# RUN --mount=[type=<TYPE>][,option=<value>[,option=<value>]...]
# CMD ["executable","param1","param2"] (exec form, this is the preferred form)
# CMD ["param1","param2"] (as default parameters to ENTRYPOINT)
# CMD command param1 param2 (shell form)
# LABEL <key>=<value> <key>=<value> <key>=<value> ...
# EXPOSE <port> [<port>/<protocol>...]
# ENV <key>=<value> ...
# ADD [--chown=<user>:<group>] [--checksum=<checksum>] <src>... <dest>
# ADD [--chown=<user>:<group>] ["<src>",... "<dest>"]
# COPY [--chown=<user>:<group>] <src>... <dest>
# COPY [--chown=<user>:<group>] ["<src>",... "<dest>"]
# ENTRYPOINT ["executable", "param1", "param2"]
# ENTRYPOINT command param1 param2
# VOLUME ["/data"]
# USER <user>[:<group>]
# USER <UID>[:<GID>]
# WORKDIR /path/to/workdir
# ARG <name>[=<default value>]
# ONBUILD <INSTRUCTION>
# STOPSIGNAL signal
# HEALTHCHECK [OPTIONS] CMD command (check container health by running a command inside the container)
#     --interval=DURATION (default: 30s)
#     --timeout=DURATION (default: 30s)
#     --start-period=DURATION (default: 0s)
#     --retries=N (default: 3)
# HEALTHCHECK NONE (disable any healthcheck inherited from the base image)
# SHELL ["executable", "parameters"]

# ----

FROM ubuntu:24.04

ARG HWPORT_NAMESPACE=hwport
ARG HWPORT_IMAGE_NAME=ubuntu
ARG HWPORT_IMAGE_TAG=24.04
ARG HWPORT_VERSION=1.1
ARG HWPORT_URL=https://www.minzkn.com/
ARG DEBIAN_FRONTEND=noninteractive
ARG TERM=xterm
ARG LC_ALL=C
ARG LANG=en_US.UTF-8
ARG EDITOR=vim
ARG HWPORT_NVIDIA_DRIVER_BRANCH=

ARG BUILDPLATFORM
ARG BUILDOS
ARG BUILDARCH
ARG BUILDVARIANT
ARG TARGETPLATFORM
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

ENV \
  container="docker" \
  TERM="${TERM}" \
  LC_ALL="${LC_ALL}" \
  LANG="${LANG}" \
  EDITOR="${EDITOR}"

LABEL \
  maintainer="JaeHyuk Cho <minzkn@minzkn.com>" \
  description="HWPORT ${HWPORT_IMAGE_NAME}:${HWPORT_IMAGE_TAG} dev environment" \
  name="${HWPORT_NAMESPACE}/${HWPORT_IMAGE_NAME}:${HWPORT_IMAGE_TAG}" \
  url="${HWPORT_URL}" \
  vendor="${HWPORT_NAMESPACE}" \
  version="${HWPORT_VERSION}" \
  build.platform="${BUILDPLATFORM}" \
  build.os="${BUILDOS}" \
  build.arch="${BUILDARCH}" \
  build.variant="${BUILDVARIANT}" \
  target.platform="${TARGETPLATFORM}" \
  target.os="${TARGETOS}" \
  target.arch="${TARGETARCH}" \
  target.variant="${TARGETVARIANT}"

WORKDIR /
COPY --chown=root:root ["entrypoint.sh", "/entrypoint.sh"]
COPY --chown=root:root ["autostart", "/etc/skel/.config/autostart"]
RUN (userdel -r ubuntu || true) \
  && sed -i -e 's/^Types: deb$/Types: deb deb-src/g' /etc/apt/sources.list.d/ubuntu.sources \
  && apt-get update -y --list-cleanup \
  && apt-get --fix-broken install -y \
  && DEBCONF_NOWARNINGS="yes" apt-get upgrade -y
RUN (apt-get install -y unminimize || true) && yes | unminimize
RUN apt-get install -y \
  software-properties-common \
  tzdata debconf-utils locales \
  ca-certificates gnupg2 ubuntu-keyring \
  openssh-server \
  && locale-gen en_US.UTF-8 \
  && locale-gen ko_KR.UTF-8 \
  && update-locale LANG=en_US.UTF-8 LANGUAGE=en_US \
  && mkdir -p /run/sshd \
  && sed -ri 's/^session\s+required\s+pam_loginuid.so$/session optional pam_loginuid.so/' /etc/pam.d/sshd \
  && cp -f /etc/ssh/sshd_config /etc/ssh/sshd_config.org \
  && echo "AllowTcpForwarding yes" >> /etc/ssh/sshd_config \
  && echo "GatewayPorts yes" >> /etc/ssh/sshd_config \
  && echo "ClientAliveInterval 60" >> /etc/ssh/sshd_config \
  && echo "ClientAliveCountMax 3" >> /etc/ssh/sshd_config \
  && add-apt-repository -y ppa:mozillateam/ppa \
  && echo 'Package: *' > /etc/apt/preferences.d/mozilla-firefox \
  && echo 'Pin: release o=LP-PPA-mozillateam' >> /etc/apt/preferences.d/mozilla-firefox \
  && echo 'Pin-Priority: 1001' >> /etc/apt/preferences.d/mozilla-firefox \
  && echo 'Unattended-Upgrade::Allowed-Origins:: "LP-PPA-mozillateam:${distro_codename}";' > /etc/apt/apt.conf.d/51unattended-upgrades-firefox
# Architecture availability matrix for conditional packages (packages.ubuntu.com, Ubuntu 24.04 noble):
#
#   Package                  amd64  arm64  armhf  ppc64el  riscv64  s390x
#   ─────────────────────────────────────────────────────────────────────────
#   wine64                     ✓      ✓      ✗      ✗        ✗        ✗
#   mesa-drm-shim              ✓      ✓      ✓      ✓        ✗        ✓
#   libreoffice                ✓      ✓      ✓      ✓        ✓        ✓
#   kicad                      ✓      ✓      ✓      ✓        ✓        ✗   (gained riscv64 in noble)
#   firefox (mozillateam PPA)  ✓      ✓      ✗      ✗        ✗        ✓   (armhf/ppc64el dropped from noble PPA)
#   nvidia-cuda-toolkit        ✓      ✗      ✗      ✗        ✗        ✗
# NVIDIA: 드라이버는 이미지에 임베드하지 않는다 (기본값). 호스트의 nvidia-container-toolkit이
# 실행 환경 GPU(구형 Maxwell ~ 신형 Blackwell)에 맞는 드라이버를 컨테이너에 주입하므로
# 드라이버 버전을 하드코딩하지 않고도 모든 GPU 세대에서 동작한다.
# 드라이버 임베드가 필요한 환경이라면 빌드 시 선택한다:
#   --build-arg HWPORT_NVIDIA_DRIVER_BRANCH=580
# 580 = Maxwell/Pascal/Volta ... Blackwell 전 세대 지원 (구형 세대를 지원하는 마지막 브랜치).
# 590+ = Maxwell/Pascal/Volta 미지원. 반드시 해당 릴리스 저장소에 존재하는 브랜치를 사용할 것.
RUN apt-get update -y --list-cleanup \
  && apt-get install -y \
  sudo \
  ssh \
  sed \
  bash \
  file \
  time \
  aria2 \
  minicom \
  build-essential \
  binutils \
  cppcheck \
  gcc \
  g++ \
  libc-dev \
  musl-dev \
  gdb \
  perl \
  make \
  pkg-config \
  mtools m4 autoconf autotools-dev automake autopoint libtool libtool-bin intltool \
  cmake \
  meson \
  ninja-build \
  live-build \
  bison \
  flex \
  gawk \
  grep \
  gettext \
  patch patchelf \
  bc \
  linux-headers-generic \
  clang clangd clang-tools llvm bear \
  libreadline-dev \
  libelf-dev \
  libpcap-dev \
  dwarves \
  linux-tools-common \
  linux-tools-generic \
  device-tree-compiler \
  gperf \
  strace \
  bubblewrap \
  vim \
  net-tools bridge-utils \
  ccache \
  distcc \
  git subversion cvs gh \
  screen \
  tmux \
  genromfs \
  rsync \
  uuid-dev \
  libncurses-dev ncurses-term \
  openssl ssl-cert \
  tar gzip bzip2 xz-utils unzip zlib1g-dev cpio lzip pigz p7zip-full zstd \
  libbrotli-dev libzstd-dev \
  man-db \
  cscope \
  universal-ctags \
  docker.io \
  docker-compose-v2 \
  docker-buildx \
  shellinabox \
  ftp \
  xmlto \
  help2man \
  libboost-dev \
  python3-dev python-dev-is-python3 python3-pip python3-pycryptodome python3-pyelftools python3-sphinx python3-sphinx-rtd-theme \
  npm \
  libssl-dev libcurl4-openssl-dev curl wget \
  libssh-dev \
  sshfs \
  $(if [ "${TARGETARCH}" != "riscv64" ]; then echo "ripgrep"; fi) \
  iproute2 \
  iptables nftables ipset conntrack \
  firewalld \
  nmap \
  whois \
  dnsutils \
  inetutils-ping \
  tcpdump \
  jq \
  dpkg-dev \
  pipewire \
  pipewire-pulse \
  wireplumber \
  pipewire-module-xrdp \
  libconfig-dev \
  libmbedtls-dev \
  libmnl-dev \
  libnuma-dev \
  libnl-genl-3-dev \
  libnl-3-dev \
  liblzma-dev \
  libarchive-zip-perl \
  libfdt-dev \
  libpci-dev \
  libyaml-dev \
  libgmp-dev \
  cron \
  logrotate \
  kmod \
  parted \
  udev \
  u-boot-tools \
  dosfstools \
  mediainfo \
  exfatprogs \
  expect expect-dev \
  parallel \
  sqlite3 \
  doxygen \
  asciidoc \
  android-sdk-libsparse-utils \
  xfce4 \
  xfce4-terminal \
  xfce4-clipman-plugin \
  xfce4-cpugraph-plugin \
  xfce4-netload-plugin \
  xfce4-screenshooter \
  xfce4-taskmanager \
  xfce4-xkb-plugin \
  xfce4-goodies \
  libfontenc1 \
  libxfont2 \
  xfonts-encodings \
  xfonts-utils \
  xfonts-base \
  xfonts-75dpi \
  xorgxrdp \
  xprintidle \
  xrdp \
  dbus-x11 \
  language-selector-common language-selector-gnome language-pack-ko fonts-noto-cjk-extra fonts-noto-cjk hunspell-ko \
  fonts-nanum \
  fonts-nanum-eco \
  fonts-nanum-extra \
  fonts-naver-d2coding \
  ibus \
  ibus-hangul \
  im-config \
  zenity \
  gvfs-backends smbclient \
  ssh-askpass-gnome \
  flameshot \
  putty \
  remmina \
  virt-manager \
  librecad \
  gimp \
  ffmpeg \
  vlc \
  iverilog gtkwave \
  clamav \
  mesa-va-drivers mesa-vdpau-drivers mesa-vulkan-drivers mesa-common-dev mesa-utils \
  xpdf \
  mingw-w64 mingw-w64-tools \
  $(if [ "${TARGETARCH}" = "amd64" -o "${TARGETARCH}" = "arm64" ]; then echo "wine64"; fi) \
  $(if [ "${TARGETARCH}" != "riscv64" ]; then echo "mesa-drm-shim"; fi) \
  libreoffice \
  $(if [ "${TARGETARCH}" != "s390x" ]; then echo "kicad"; fi) \
  $(if [ "${TARGETARCH}" = "amd64" -o "${TARGETARCH}" = "arm64" -o "${TARGETARCH}" = "s390x" ]; then echo "firefox"; fi) \
  $(if [ "${TARGETARCH}" = "amd64" ]; then echo "nvidia-cuda-toolkit"; fi) \
  $(if [ "${TARGETARCH}" = "amd64" ] && [ -n "${HWPORT_NVIDIA_DRIVER_BRANCH}" ]; then echo "libnvidia-compute-${HWPORT_NVIDIA_DRIVER_BRANCH}-server libnvidia-encode-${HWPORT_NVIDIA_DRIVER_BRANCH}-server libnvidia-decode-${HWPORT_NVIDIA_DRIVER_BRANCH}-server xserver-xorg-video-nvidia-${HWPORT_NVIDIA_DRIVER_BRANCH}-server"; fi) \
  && printf '#!/bin/sh\n# xrdp X session start script (custom for HWPORT)\n\nif [ -r /etc/profile ]; then\n  . /etc/profile\nfi\nif [ -r "${HOME}/.profile" ]; then\n  . "${HOME}/.profile"\nfi\n\n# Fix XAUTHORITY mismatch: Xorg is started with -auth .Xauthority (= $HOME/.Xauthority)\n# but the session environment may point XAUTHORITY at a non-existent sockdir path,\n# which makes every X client (browser, xfce4, dbus-launch) fail with\n# "Authorization required, but no authorization protocol specified".\nif [ -f "${HOME}/.Xauthority" ] && { [ -z "${XAUTHORITY}" ] || [ ! -r "${XAUTHORITY}" ]; }; then\n  export XAUTHORITY="${HOME}/.Xauthority"\nfi\n\nuid=$(id -u)\nexport XDG_RUNTIME_DIR="/tmp/runtime-${uid}"\nmkdir -p "${XDG_RUNTIME_DIR}"\nchmod 0700 "${XDG_RUNTIME_DIR}"\nunset DBUS_SESSION_BUS_ADDRESS SESSION_MANAGER\n\nif [ -x /usr/bin/startxfce4 ]; then\n  exec dbus-launch --exit-with-session /usr/bin/startxfce4\nfi\nif [ -x /usr/bin/xfce4-session ]; then\n  exec dbus-launch --exit-with-session /usr/bin/xfce4-session\nfi\nexec /bin/sh /etc/X11/Xsession\n' > /etc/xrdp/startwm.sh \
  && echo "test -x /usr/bin/xfce4-session && exec /usr/bin/xfce4-session" >> /etc/skel/.Xsession \
  && sed -ri 's/^session\s+required\s+pam_loginuid.so$/session optional pam_loginuid.so/' /etc/pam.d/xrdp-sesman \
  && mkdir -p /etc/skel/.config/autostart \
  && if [ -f /etc/xdg/autostart/pipewire-xrdp.desktop ]; then \
    cp /etc/xdg/autostart/pipewire-xrdp.desktop /etc/skel/.config/autostart/; \
  fi \
  && if [ -f /usr/share/im-config/initializer ]; then sed -i 's|if \[ -e /usr/bin/systemd-cat \] ; then|if [ -e /usr/bin/systemd-cat ] \&\& [ -d "/run/systemd/journal" ] ; then|' /usr/share/im-config/initializer; fi
#RUN if [ "${TARGETARCH}" = "amd64" -o "${TARGETARCH}" = "arm64" ]; then npm install -g opencode-ai @openai/codex; fi
#RUN curl -fsSL https://claude.ai/install.sh | bash
RUN apt-get autoclean -y \
  && apt-get clean -y \
  && apt-get autoremove -y --purge \
  && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /root/.npm

EXPOSE 22/tcp 3389/tcp 4200/tcp
STOPSIGNAL SIGTERM
HEALTHCHECK NONE
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D"]

# End of Dockerfile
