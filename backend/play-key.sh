#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ $EUID == 0 && -f /opt/k3/server.mjs ]] || exit 1
dir=/etc/k3-backend
[[ ! -L $dir ]] || exit 1
if [[ ! -d $dir ]]; then install -d -m 700 "$dir"; fi
[[ $(stat -c '%u:%a' "$dir") == 0:700 ]] || exit 1
cd "$dir"
exec 9>key.lock
flock -n 9
if [[ ! -e play.pem && ! -e play.crt && ! -e play.json ]]; then
  openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj '/CN=service-account' \
    -addext 'basicConstraints=critical,CA:FALSE' -keyout play.pem -out play.crt
fi
[[ -f play.pem && -f play.crt && ! -L play.pem && ! -L play.crt ]]
chmod 600 play.pem
openssl x509 -in play.crt -noout -enddate -checkend 86400
cmp <(openssl pkey -in play.pem -pubout) <(openssl x509 -in play.crt -pubkey -noout)
openssl x509 -in play.crt -out public.crt
install -m 644 public.crt /opt/k3/k3-play-public.crt
echo 'Sertifikat publik K3 siap. Simpan tanggal kedaluwarsa untuk rotasi.'
