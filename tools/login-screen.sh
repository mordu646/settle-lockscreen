#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: 2026 mordu

# Usage: sudo tools/login-screen.sh install CLIP
#        sudo tools/login-screen.sh remove
# Sets up the login screen as docs/login-screen.md describes, or takes all of
# it away again. "install" needs settle-lockscreen-login.zip from
# "tools/pack.sh login". A copy of the extension in the home of the user who
# runs sudo is set aside by "install" and put back by "remove".
# ROOT=DIR works on a directory tree instead of the system, for tests.

set -eu

uuid=settle-lockscreen@uofm-matt.github.io
unit=settle-lockscreen-login.service
root=${ROOT:-}
zip=$(dirname "$0")/../settle-lockscreen-login.zip
ext=$root/usr/share/gnome-shell/extensions/$uuid
share=$root/usr/local/share/settle-lockscreen
tmpfiles=$root/etc/tmpfiles.d/settle-lockscreen.conf
dconf=$root/etc/dconf/db/gdm.d/90-settle-lockscreen

usage() {
    echo 'Usage: sudo tools/login-screen.sh install CLIP | remove' >&2
    exit 2
}

# as the user behind sudo, so nothing in their home ends up owned by root
as_user() {
    if [ -n "$root" ]; then
        "$@"
    else
        runuser -u "$SUDO_USER" -- "$@"
    fi
}

move_copy() {
    if as_user test -d "$1"; then
        as_user mkdir -p "$(dirname "$2")"
        as_user mv -T "$1" "$2"
        echo "moved $1 to $2"
    fi
}

# only what "install" made
remove_files() {
    if [ -z "$root" ]; then
        systemctl --global disable "$unit" 2>/dev/null || true
    fi
    rm -rf "$ext" "$share"
    rm -f "$root/etc/systemd/user/$unit" "$tmpfiles" "$dconf"
    if [ -z "$root" ]; then
        rm -rf /run/settle-lockscreen-login
        dconf update
    fi
}

case $#:${1:-} in
2:install | 1:remove) ;;
*) usage ;;
esac

if [ -z "$root" ]; then
    if [ "$(id -u)" != 0 ] || [ "${SUDO_USER:-root}" = root ]; then
        echo 'Run this with sudo, from your own account' >&2
        exit 1
    fi
    home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    home=$root/home
fi
own=$home/.local/share/gnome-shell/extensions/$uuid
aside=$home/.local/share/settle-lockscreen-user-copy

if [ "$1" = remove ]; then
    remove_files
    if ! as_user test -e "$own"; then
        move_copy "$aside" "$own"
    fi
    echo 'Removed. Log out for the change to show.'
    exit 0
fi

clip=$2
[ -f "$clip" ] || { echo "No clip at $clip" >&2; exit 1; }
[ -f "$zip" ] || { echo 'Run "tools/pack.sh login" first' >&2; exit 1; }
if as_user test -e "$own" && as_user test -e "$aside"; then
    echo "Both $own and $aside exist; remove one of them first" >&2
    exit 1
fi
for tool in unzip glib-compile-schemas ffmpeg dconf; do
    command -v "$tool" >/dev/null || { echo "$tool is missing" >&2; exit 1; }
done
# dconf does not merge a list across files
if grep -rqs '^enabled-extensions' "$root/etc/dconf/db/gdm.d" \
    --exclude="${dconf##*/}"; then
    echo 'Another file in /etc/dconf/db/gdm.d sets enabled-extensions' >&2
    exit 1
fi

# a failure half-way leaves the login screen as it was
trap 'echo "Failed, undoing" >&2; remove_files' EXIT
remove_files
umask 022

mkdir -p "$ext" "$share" "${tmpfiles%/*}" "${dconf%/*}" \
    "$root/etc/systemd/user"
unzip -q "$zip" -d "$ext"
glib-compile-schemas --strict "$ext/schemas"
cp "$clip" "$share/clip.mp4"
ffmpeg -v error -y -i "$share/clip.mp4" -frames:v 1 -q:v 2 \
    "$share/first-frame.jpg" </dev/null
chmod -R u=rwX,go=rX "$ext" "$share"

mv "$ext/$unit" "$root/etc/systemd/user/$unit"
echo 'd /run/settle-lockscreen-login 2775 root gdm -' >"$tmpfiles"
cat >"$dconf" <<EOF
[org/gnome/shell]
enabled-extensions=['$uuid']
disable-user-extensions=false

[org/gnome/desktop/background]
picture-uri='file:///usr/local/share/settle-lockscreen/first-frame.jpg'
picture-uri-dark='file:///usr/local/share/settle-lockscreen/first-frame.jpg'
EOF

if [ -z "$root" ]; then
    restorecon -R "$ext" "$share" "$tmpfiles" "$dconf" \
        "/etc/systemd/user/$unit" 2>/dev/null || true
    systemd-tmpfiles --create "$tmpfiles"
    systemctl --global enable "$unit"
    dconf update
fi
trap - EXIT
move_copy "$own" "$aside"
echo 'Installed. Restart to see it.'
