const assert = require('node:assert/strict');
const { after, before, test } = require('node:test');
const { createServer } = require('../server');

let server;
let baseUrl;

before(async () => {
  server = createServer();
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  baseUrl = `http://127.0.0.1:${port}`;
});

after(async () => {
  await new Promise((resolve, reject) => {
    server.close((error) => (error ? reject(error) : resolve()));
  });
});

test('returns a clearly identified demo balance in minor units', async () => {
  const response = await fetch(`${baseUrl}/api/v1/demo/balance`);
  const body = await response.json();

  assert.equal(response.status, 200);
  assert.equal(response.headers.get('cache-control'), 'no-store');
  assert.deepEqual(body, {
    mode: 'demo',
    isDemo: true,
    balance: {
      amountMinor: 4_500_000_000,
      currency: 'USD',
    },
  });
});

test('does not allow modifying the demo balance', async () => {
  const response = await fetch(`${baseUrl}/api/v1/demo/balance`, {
    method: 'POST',
  });

  assert.equal(response.status, 405);
  assert.equal(response.headers.get('allow'), 'GET');
});

test('reports API health and unknown routes', async () => {
  const health = await fetch(`${baseUrl}/health`);
  const missing = await fetch(`${baseUrl}/unknown`);

  assert.deepEqual(await health.json(), { status: 'ok' });
  assert.equal(missing.status, 404);
});
