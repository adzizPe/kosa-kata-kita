import { readFileSync } from 'node:fs';
import { sign } from 'node:crypto';
import { pathToFileURL } from 'node:url';

export const email = 'k3-play-billing@kosa-kata-kita-k3.iam.gserviceaccount.com';
const endpoint = 'https://oauth2.googleapis.com/token';
const google = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.games.k3';
const encode = value => Buffer.from(JSON.stringify(value)).toString('base64url');
export async function access(key, request = fetch) {
  const iat = Math.floor(Date.now()/1000);
  const body = encode({alg:'RS256',typ:'JWT'})+'.'+encode({
    iss:email,scope:'https://www.googleapis.com/auth/androidpublisher',
    aud:endpoint,iat,exp:iat+600
  });
  const assertion = body+'.'+sign('RSA-SHA256',Buffer.from(body),key).toString('base64url');
  const response = await request(endpoint,{method:'POST',redirect:'error',signal:AbortSignal.timeout(15000),
    body:new URLSearchParams({grant_type:'urn:ietf:params:oauth:grant-type:jwt-bearer',assertion})});
  if (!response.ok) throw new Error('OAuth HTTP '+response.status);
  const {access_token:token} = await response.json();
  if (!token) throw new Error('OAuth gagal');
  return token;
}
export async function check(token, request = fetch) {
  const results = [];
  for (const id of ['k3_koin_25','k3_koin_60','k3_bebas_48j','k3_mahkota']) {
    const sub = id === 'k3_mahkota';
    const res = await request(google+'/'+(sub?'subscriptions':'oneTimeProducts')+'/'+id,
      {headers:{Authorization:'Bearer '+token},redirect:'error',signal:AbortSignal.timeout(15000)});
    if (!res.ok) {results.push([id,'HTTP '+res.status]); continue;}
    const data = await res.json();
    const options = sub ? data.basePlans : data.purchaseOptions;
    const active = data.productId === id && options?.some(p => p.state === 'ACTIVE' &&
      (sub ? p.basePlanId === 'mingguan' && p.autoRenewingBasePlanType?.billingPeriodDuration === 'P1W' : !!p.buyOption));
    results.push([id,active?'AKTIF':'PERIKSA OPSI']);
  }
  return results;
}
if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const result = await check(await access(readFileSync('/etc/k3-backend/play.pem')));
    for (const row of result) console.log(...row);
    if(result.some(r => r[1] !== 'AKTIF')) process.exitCode=1;
    console.log('Hanya pemeriksaan katalog. Tidak ada transaksi.');
  } catch(e) {
    console.error(/^OAuth HTTP [0-9]+$/.test(e.message)?e.message:'Periksa kunci, jam dan koneksi VPS.');
    process.exitCode=1;
  }
}
