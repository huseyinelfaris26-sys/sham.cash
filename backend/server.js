const http = require('node:http');

const DEMO_BALANCE_MINOR_UNITS = 4_500_000_000;
const DEMO_CURRENCY = 'USD';

function sendJson(response, statusCode, payload, headers = {}) {
  response.writeHead(statusCode, {
    'Cache-Control': 'no-store',
    'Content-Type': 'application/json; charset=utf-8',
    'X-Content-Type-Options': 'nosniff',
    ...headers,
  });
  response.end(JSON.stringify(payload));
}

function createServer() {
  return http.createServer((request, response) => {
    const url = new URL(request.url || '/', 'http://localhost');

    if (url.pathname === '/health' && request.method === 'GET') {
      sendJson(response, 200, { status: 'ok' });
      return;
    }

    if (url.pathname === '/api/v1/demo/balance') {
      if (request.method !== 'GET') {
        sendJson(response, 405, { error: 'method_not_allowed' }, { Allow: 'GET' });
        return;
      }

      sendJson(response, 200, {
        mode: 'demo',
        isDemo: true,
        balance: {
          amountMinor: DEMO_BALANCE_MINOR_UNITS,
          currency: DEMO_CURRENCY,
        },
      });
      return;
    }

    sendJson(response, 404, { error: 'not_found' });
  });
}

if (require.main === module) {
  const port = Number(process.env.PORT || 5000);
  const server = createServer();
  server.listen(port, '0.0.0.0', () => {
    console.log(`Demo API listening on port ${port}`);
  });
}

module.exports = { createServer };
