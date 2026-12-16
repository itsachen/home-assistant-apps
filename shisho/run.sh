#!/bin/sh
set -e

option() {
    jq -r --arg name "$1" '.[$name] // empty' /data/options.json
}

PUID=$(option puid)
PGID=$(option pgid)

# Mount each SMB share at /mnt/<last part of its path>. Stop if one fails, so
# that Shisho never scans an empty folder in place of the library.
mount_share() {
    target="/mnt/${1##*/}"
    if mountpoint -q "$target"; then
        echo "Can't mount $1: another share is already mounted at $target" >&2
        return 1
    fi
    mkdir -p "$target"
    echo "Mounting $1 at $target"
    PASSWD=$(option cifspassword) mount.cifs "$1" "$target" -o "$mount_options"
}

mount_options="uid=$PUID,gid=$PGID,iocharset=utf8,noserverino"
username=$(option cifsusername)
domain=$(option cifsdomain)
if [ -n "$username" ]; then
    mount_options="$mount_options,username=$username${domain:+,domain=$domain}"
else
    mount_options="$mount_options,guest"
fi

option networkdisks | tr ',' '\n' | sed 's/^[[:space:]]*//; s/[[:space:]]*$//; s,/*$,,' > /tmp/shares
while IFS= read -r share; do
    [ -z "$share" ] || mount_share "$share"
done < /tmp/shares

# Shisho needs a stable secret to sign logins. Create it once and keep it in
# /data, which is private to this app and included in its backups.
if [ ! -s /data/jwt_secret ]; then
    (umask 077 && head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > /data/jwt_secret)
fi
JWT_SECRET=$(cat /data/jwt_secret)
export JWT_SECRET

# Serves the Home Assistant sidebar page (see ingress.conf).
nginx

# The image's own entrypoint can't run Shisho as root (uid 0), which is the
# default here because Home Assistant's media and share folders belong to root.
chown -R "$PUID:$PGID" /config
echo "Starting Shisho as $PUID:$PGID"
exec su-exec "$PUID:$PGID" /app/shisho
