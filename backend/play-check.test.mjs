import test from 'node:test';
import assert from 'node:assert/strict';
import {generateKeyPairSync} from 'node:crypto';
import {access,check} from './play-check.mjs';
test('K3 membaca katalog tanpa transaksi dan menolak paket lain',async()=>{
 const {privateKey}=generateKeyPairSync('rsa',{modulusLength:2048});
 const token=await access(privateKey,async(url,opts)=>{
  assert.equal(url,'https://oauth2.googleapis.com/token');
  assert.ok(opts.body.has('assertion'));
  return Response.json({access_token:'test'});
 });
 const result=await check(token,async(url,opts)=>{
   assert.ok(url.includes('/applications/com.games.k3/'));
   assert.equal(opts.method,undefined);
   const productId=url.split('/').at(-1);
   if(productId==='k3_bebas_48j')return new Response(null,{status:403});
   return Response.json({productId,purchaseOptions:[{state:'ACTIVE',buyOption:{}}],
     basePlans:[{state:'ACTIVE',basePlanId:'mingguan',autoRenewingBasePlanType:{billingPeriodDuration:'P1M'}}]});
 });
 assert.deepEqual(result.map(r=>r[1]),['AKTIF','AKTIF','HTTP 403','PERIKSA OPSI']);
});
