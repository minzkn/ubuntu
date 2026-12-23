#!/bin/bash

#
#   Copyright (C) MINZKN.COM
#   All rights reserved.
#
#   Maintainers
#     JaeHyuk Cho <mailto:minzkn@minzkn.com>
#

#set -euo pipefail
set -eo pipefail

#HWPORT_USER_ID=$(id -u)
#HWPORT_GROUP_ID=$(id -g)

# === BEGIN : EDIT FOR YOU ===

#if grep -q '\<fuse\>' "/proc/misc"
#then
#  if [ ! -e "/dev/fuse" ]
#  then
#    /usr/bin/mknod "/dev/fuse" c 10 $(grep '\<fuse\>' "/proc/misc" | cut -f 1 -d' ')
#  fi
#fi
#
#if grep -q '\<kvm\>' "/proc/misc"
#then
#  if [ ! -e "/dev/kvm" ]
#  then
#    /usr/bin/mknod "/dev/kvm" c 10 $(grep '\<kvm\>' "/proc/misc" | cut -f 1 -d' ')
#  fi
#fi

# timezone configuration
if [ -n "${TZ}" ] && [ -f "/usr/share/zoneinfo/${TZ}" ]; then
    ln -snf "/usr/share/zoneinfo/${TZ}" /etc/localtime
    echo "${TZ}" > /etc/timezone
fi

# initial user creation
if [ -n "${INIT_USER}" ]; then
    if ! id "${INIT_USER}" &>/dev/null; then
        if [ -d "/home/${INIT_USER}" ]; then
            useradd \
                -c "${INIT_USER_COMMENT:-Developer}" \
                -d "/home/${INIT_USER}" \
                -g "${INIT_USER_GROUP:-users}" \
                -G "${INIT_USER_GROUPS:-users,adm,sudo,audio,input}" \
                -s "${INIT_USER_SHELL:-/bin/bash}" \
                -M "${INIT_USER}"
        else
            useradd \
                -c "${INIT_USER_COMMENT:-Developer}" \
                -d "/home/${INIT_USER}" \
                -g "${INIT_USER_GROUP:-users}" \
                -G "${INIT_USER_GROUPS:-users,adm,sudo,audio,input}" \
                -s "${INIT_USER_SHELL:-/bin/bash}" \
                -m "${INIT_USER}"
        fi
        if [ -n "${INIT_USER_PASSWORD}" ]; then
            echo "${INIT_USER}:${INIT_USER_PASSWORD}" | chpasswd
        fi
    fi
fi

[ -f "/var/run/crond.pid" ] && rm -f "/var/run/crond.pid"
/usr/sbin/service cron start
/usr/sbin/service dbus start
/usr/sbin/service polkit start 2>/dev/null || true

if [[ "${FIREWALLD}" = "yes" ]]
then
[ -f "/var/run/firewalld.pid" ] && rm -f "/var/run/firewalld.pid"
# firewalld 는 데몬화 시 부모 프로세스가 항상 0 으로 종료하므로 상태를 직접 확인한다.
# 실패하더라도 컨테이너 기동은 계속한다. (NET_ADMIN 권한 필요)
/usr/sbin/firewalld || true
FIREWALLD_STATE=1
for _ in {1..15}
do
    FIREWALLD_STATE=0
    timeout 5 /usr/bin/firewall-cmd --state &>/dev/null || FIREWALLD_STATE=$?
    # 0: running, 251: running but failed
    if [ "${FIREWALLD_STATE}" -eq 0 ] || [ "${FIREWALLD_STATE}" -eq 251 ]; then break; fi
    sleep 1
done
if [ "${FIREWALLD_STATE}" -ne 0 ]; then
    echo "Warning: firewalld is not running properly (NET_ADMIN capability required, see /var/log/firewalld)" >&2
fi
fi

if [[ "${CLAMAV}" = "yes" ]]
then
/usr/sbin/service clamav-freshclam start
fi

if [[ "${XRDP_DESKTOP}" = "yes" ]]
then
[ -f "/var/run/xrdp/xrdp-sesman.pid" ] && rm -f "/var/run/xrdp/xrdp-sesman.pid"
[ -f "/var/run/xrdp/xrdp.pid" ] && rm -f "/var/run/xrdp/xrdp.pid"
/usr/sbin/service xrdp start
fi

if [[ "${SHELLINABOX}" = "yes" ]]
then
/usr/sbin/service shellinabox start
fi

# === END   : EDIT FOR YOU ===

exec "$@"

# End of entrypoint.sh
