#!/usr/bin/env bash
set -euo pipefail
umask 077
unit=k3-backend.service
dir=/etc/systemd/system/$unit.d
file=$dir/804.conf
key=/etc/k3-backend/play.pem
[[ -s $key && $(stat -c %u "$key") == 0 && -d /opt/k3 && -s /var/lib/k3-backend/k3.sqlite ]]
systemctl is-active --quiet "$unit"
nodebin=$(readlink -f "$(command -v node)")
[[ $nodebin == /usr/bin/node || $nodebin == /usr/local/bin/node ]]
node --check server.mjs
node play-check.mjs
echo 'Ketik AKTIFKAN untuk mengganti layanan K3. Hanya aktifkan hadiah setelah URL SSV Bantuan dan Roket tersimpan di AdMob.'
read -rp 'Konfirmasi: ' answer
[[ $answer == AKTIFKAN ]]
read -rp 'URL SSV Bantuan dan Roket sudah tersimpan? Ketik YA atau tekan Enter: ' answer
ads=false
if [[ $answer == YA ]]; then ads=true; fi
install -d -m 700 /var/backups/k3
stamp=$(date +%s)
backup=/var/backups/k3/$stamp
mkdir "$backup"
python3 - "$backup" <<'PY'
import sqlite3,sys
with sqlite3.connect('file:/var/lib/k3-backend/k3.sqlite?mode=ro',uri=True) as src, sqlite3.connect(sys.argv[1]+'/k3.sqlite') as dst:
    src.backup(dst)
    assert dst.execute("pragma quick_check").fetchone()[0]=='ok'
PY
install -d -m 755 "$dir" /opt/k3/releases
release=/opt/k3/releases/806-$stamp
mkdir -m 755 "$release"
install -m 644 server.mjs billing.mjs play-check.mjs game.mjs api.mjs boards.json levels.json content_version.json kebijakan-privasi.html "$release/"
cp -R node_modules "$release/"
chmod -R a+rX,go-w "$release/node_modules"
if [[ -f $file ]]; then cp "$file" "$backup/804.conf"; fi
rollback(){
 trap - ERR
 if [[ -f $backup/804.conf ]]; then cp "$backup/804.conf" "$file"; else rm -f -- "$file"; fi
 systemctl daemon-reload
 systemctl restart "$unit"
 echo "Aktivasi gagal. Konfigurasi sebelumnya dipulihkan. Cadangan ada di $backup"
 exit 1
}
trap rollback ERR
cat >"$file" <<EOF
[Service]
WorkingDirectory=$release
ExecStart=
ExecStart=$nodebin $release/server.mjs
LoadCredential=play.pem:$key
Environment=K3_SSV=$ads
EOF
chmod 644 "$file"
systemctl daemon-reload
systemctl restart "$unit"
for i in {1..15}; do
 if curl -fsS --max-time 2 http://127.0.0.1:3088/health 2>/dev/null | grep -q '"billing":true'; then break; fi
 sleep 1
done
curl -fsS --max-time 10 https://k3.azuriumstore.web.id/health | grep -q '"accounts":true,"billing":true,"ads":'$ads',"deviceWallet":true,"release":806'
test "$(curl -sS --max-time 8 -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' -d '{}' https://k3.azuriumstore.web.id/api/mpay/auth/device)" = 400
trap - ERR
echo "Layanan K3 aktif. SSV=$ads. Cadangan di $backup"
