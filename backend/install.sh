#!/usr/bin/env bash
set -Eeuo pipefail
umask 022
cd "$(dirname "$0")"
domain=k3.azuriumstore.web.id
site=/etc/nginx/sites-enabled/k3.azuriumstore.web.id.conf
unit=/etc/systemd/system/k3-backend.service
cert=/etc/letsencrypt/live/$domain
hook=/etc/letsencrypt/renewal-hooks/deploy/k3-nginx
die(){ echo "K3: $*" >&2; exit 1; }
[[ $EUID == 0 ]] || die 'Jalankan dengan sudo.'
exec 9>/run/lock/k3-install.lock
flock -n 9 || die 'Pemasangan lain sedang berjalan.'
for cmd in nginx systemctl node curl certbot ss; do
  command -v "$cmd" >/dev/null || die "$cmd belum tersedia. Tidak ada konfigurasi yang diubah."
done
NODE=$(readlink -f "$(command -v node)")
[[ $NODE == /usr/bin/node || $NODE == /usr/local/bin/node ]] || die 'Periksa lokasi Node.js sistem.'
node -e "require('node:sqlite');if(Number(process.versions.node.split('.')[0])<24)process.exit(1)" || die 'Perlu Node.js 24 dengan SQLite.'
[[ -d /etc/nginx/sites-enabled ]] || die 'Direktori Nginx tidak sesuai.'
systemctl is-active --quiet nginx || die 'Nginx tidak aktif.'
[[ -z $(ss -H -ltn 'sport = :3088') ]] || die 'Port 3088 sudah dipakai.'
[[ $(getent ahostsv4 "$domain" | awk '{print $1}' | sort -u) == 129.226.88.24 ]] || die 'DNS belum cocok.'
resume=no
if [[ -e /opt/k3 || -L /opt/k3 ]]; then
  [[ -d /opt/k3 && ! -L /opt/k3 && $(stat -c %u /opt/k3) == 0 ]] || die 'Folder K3 tidak cocok.'
  for f in server.mjs kebijakan-privasi.html levels.json content_version.json; do
    [[ ! -L /opt/k3/$f ]] && cmp -s "$f" "/opt/k3/$f" || die "Berkas K3 berbeda: $f. Tidak ditimpa."
  done
  [[ -f /opt/k3/acme/.well-known/acme-challenge/k3-check ]] || die 'Penanda pemasangan lama tidak ditemukan.'
  resume=yes
  echo 'Pemasangan sebelumnya dikenali. Berkas dan database K3 dipertahankan.'
elif [[ -e /var/lib/private/k3-backend || -e /var/lib/k3-backend || -L /var/lib/k3-backend ]]; then
  die 'Database lama tanpa folder K3. Periksa dahulu.'
fi
for item in "$site" "$unit" "$hook" "$cert" "/etc/letsencrypt/renewal/$domain.conf"; do
  [[ ! -e "$item" && ! -L "$item" ]] || die "Sudah ada $item, periksa sebelum melanjutkan."
done
if systemctl cat k3-backend.service >/dev/null 2>&1; then die 'Service K3 sudah ada.'; fi
nginx -t
active=$(nginx -T 2>/dev/null)
[[ $active != *"$domain"* ]] || die 'Nama domain sudah ada di Nginx.'
[[ $active == *'/etc/nginx/sites-enabled/'* ]] || die 'Konfigurasi Nginx tidak memuat sites-enabled.'
unset active
echo 'Pemeriksaan awal lulus. Hanya pasang layanan awal K3, verifikasi HTTPS dan muat ulang Nginx.'
echo 'Certbot memakai webroot dan mendaftarkan sertifikat dengan email studio sesuai ketentuan Let’s Encrypt.'
read -r -p 'Ketik PASANG untuk melanjutkan: ' answer
[[ $answer == PASANG ]] || exit 0
rollback(){
  trap - ERR INT TERM
  set +e
  echo 'Pemasangan gagal. Menonaktifkan konfigurasi baru K3 saja.'
  unlink "$site" 2>/dev/null
  nginx -t && systemctl reload nginx
  systemctl disable --now k3-backend.service 2>/dev/null
  unlink "$unit" 2>/dev/null
  unlink "$hook" 2>/dev/null
  systemctl daemon-reload
  echo 'Data dan sertifikat tetap disimpan. Periksa /opt/k3 sebelum mencoba lagi.'
  exit 1
}
trap rollback ERR INT TERM
if [[ $resume == no ]]; then
install -d -m 755 /opt/k3 /opt/k3/acme/.well-known/acme-challenge
install -m 644 server.mjs kebijakan-privasi.html levels.json content_version.json /opt/k3/
echo k3-ok >/opt/k3/acme/.well-known/acme-challenge/k3-check
fi
wait_url(){
  local expected=$1 response='' attempt
  shift
  for attempt in {1..15}; do
    if response=$(curl --noproxy '*' --max-time 3 -fsS "$@" 2>&1) && [[ $response == *"$expected"* ]]; then
      return 0
    fi
    sleep 1
  done
  echo "K3 gagal memeriksa ${!#} setelah 15 percobaan." >&2
  if [[ $response == curl:* ]]; then echo "$response" >&2; fi
  nginx -T 2>/dev/null | grep -F 'server_name k3.azuriumstore.web.id;' >&2 || echo 'Host K3 tidak termuat di Nginx.' >&2
  return 1
}
cat >"$unit" <<UNIT
[Unit]
Description=Kosa Kata Kita API
After=network.target
[Service]
DynamicUser=yes
StateDirectory=k3-backend
StateDirectoryMode=0700
WorkingDirectory=/opt/k3
ExecStart=$NODE /opt/k3/server.mjs
Restart=on-failure
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
PrivateDevices=true
ProtectHome=true
ProtectSystem=strict
UMask=0077
MemoryMax=192M
[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now k3-backend.service
wait_url '"status":"ok"' http://127.0.0.1:3088/health
cat >"$site" <<'NGINX'
server {
    listen 80;
    server_name k3.azuriumstore.web.id;
    access_log off;
    location ^~ /.well-known/acme-challenge/ { root /opt/k3/acme; }
    location / { return 301 https://k3.azuriumstore.web.id$request_uri; }
}
NGINX
nginx -t
systemctl reload nginx
wait_url k3-ok --resolve "$domain:80:127.0.0.1" "http://$domain/.well-known/acme-challenge/k3-check"
certbot certonly --webroot -w /opt/k3/acme --cert-name "$domain" -d "$domain" --non-interactive --agree-tos --email azuriumstudio@gmail.com --keep-until-expiring
test -r "$cert/fullchain.pem"
cat >>"$site" <<'NGINX'
server {
    listen 443 ssl;
    server_name k3.azuriumstore.web.id;
    ssl_certificate /etc/letsencrypt/live/k3.azuriumstore.web.id/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/k3.azuriumstore.web.id/privkey.pem;
    access_log off;
    client_max_body_size 32k;
    location / {
        proxy_pass http://127.0.0.1:3088;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto https;
        proxy_set_header X-Forwarded-For $remote_addr;
    }
}
NGINX
nginx -t
systemctl reload nginx
wait_url '"status":"ok"' --resolve "$domain:443:127.0.0.1" "https://$domain/health"
[[ -d /etc/letsencrypt/renewal-hooks/deploy ]] || install -d /etc/letsencrypt/renewal-hooks/deploy
cat >"$hook" <<'HOOK'
#!/bin/sh
[ "$RENEWED_LINEAGE" = /etc/letsencrypt/live/k3.azuriumstore.web.id ] || exit 0
nginx -t && systemctl reload nginx
HOOK
chmod 755 "$hook"
trap - ERR INT TERM
echo 'K3 siap diperiksa di https://k3.azuriumstore.web.id/health'
echo 'Periksa jadwal pembaruan sertifikat:'
systemctl list-timers --all | grep -i certbot || echo 'Timer Certbot belum terdeteksi, periksa cron atau timer.'
