import test from 'node:test';
import assert from 'node:assert/strict';
import { createK3 } from './server.mjs';
const config = {database:':memory:', privacy:'play-store/kebijakan-privasi.html',
  levels:'assets/data/levels.json', metadata:'assets/data/content_version.json'};
test('server terpisah memeriksa katalog dan membatasi rute', async t => {
  const server = createK3(config);
  await new Promise(resolve => server.listen(0,'127.0.0.1',resolve));
  t.after(() => server.close());
  const get = (path,method='GET') => fetch('http://127.0.0.1:'+server.address().port+path,{method});
  assert.deepEqual(await (await get('/health')).json(),
    {service:'k3',status:'ok',levels:500,accounts:false,billing:false});
  for (const path of ['/privacy','/delete-account']) {
    assert.match(await (await get(path)).text(),/azuriumstudio@gmail.com/);
  }
  assert.equal((await get('/api/mpay/k3/billing/verify','POST')).status,503);
  assert.equal((await get('/api/mpay/auth/google','POST')).status,503);
  assert.equal((await get('/levels.json')).status,404);
  assert.equal((await get('/health','POST')).status,405);
});
