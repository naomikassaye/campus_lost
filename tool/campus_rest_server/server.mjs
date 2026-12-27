import { readFileSync } from 'node:fs';
import http from 'node:http';
import { pathToFileURL } from 'node:url';

export const MODES = ['ok', 'empty', 'error', 'busy', 'slow', 'malformed'];

const fixtures = JSON.parse(
  readFileSync(new URL('./fixtures.json', import.meta.url), 'utf8'),
);

const OSM_ID = /^[NWR][1-9]\d{0,18}$/;

function send(response, status, body, raw = false) {
  response.writeHead(status, {
    'content-type': 'application/json; charset=utf-8',
    'cache-control': 'no-store',
  });
  response.end(raw ? body : JSON.stringify(body));
}

function handle(request, response, { mode, delayMs }) {
  if (request.method !== 'GET') {
    response.setHeader('allow', 'GET');
    return send(response, 405, { error: 'Only GET is supported.' });
  }

  let url;
  try {
    url = new URL(request.url, 'http://localhost');
  } catch {
    return send(response, 400, { error: 'Malformed request URL.' });
  }

  if (url.pathname === '/health') {
    return send(response, 200, { status: 'ok', mode });
  }
  if (url.pathname !== '/lookup') {
    return send(response, 404, { error: 'Unknown route.' });
  }

  const names = [...url.searchParams.keys()];
  if (names.some((name) => name !== 'osm_ids' && name !== 'format')) {
    return send(response, 400, { error: 'Unexpected query parameter.' });
  }
  if (names.length !== new Set(names).size) {
    return send(response, 400, { error: 'Repeated query parameter.' });
  }
  if (url.searchParams.get('format') !== 'jsonv2') {
    return send(response, 400, { error: 'format must be jsonv2.' });
  }

  const id = url.searchParams.get('osm_ids');
  if (!id || !OSM_ID.test(id)) {
    return send(response, 400, { error: 'Invalid campus ID.' });
  }

  switch (mode) {
    case 'empty':
      return send(response, 200, []);
    case 'error':
      return send(response, 500, { error: 'Simulated server error.' });
    case 'busy':
      return send(response, 429, { error: 'Simulated rate limit.' });
    case 'malformed':
      return send(response, 200, '[{"lat":', true);
  }

  if (!Object.hasOwn(fixtures, id)) {
    return send(response, 404, { error: 'Unknown campus.' });
  }
  const reply = () => send(response, 200, [fixtures[id]]);

  if (mode === 'slow') {
    const timer = setTimeout(reply, delayMs);
    response.on('close', () => clearTimeout(timer));
    return;
  }
  return reply();
}

export function createServer({ mode = 'ok', delayMs = 15000, log } = {}) {
  if (!MODES.includes(mode)) {
    throw new Error(`Unknown mode "${mode}". Use one of: ${MODES.join(', ')}`);
  }
  return http.createServer((request, response) => {
    response.on('finish', () =>
      log?.(`${request.method} ${request.url} -> ${response.statusCode}`),
    );
    handle(request, response, { mode, delayMs });
  });
}

function option(name, fallback) {
  const prefix = `--${name}=`;
  const found = process.argv.find((argument) => argument.startsWith(prefix));
  return found ? found.slice(prefix.length) : fallback;
}

function main() {
  const port = Number(option('port', '8787'));
  const mode = option('mode', 'ok');
  const delayMs = Number(option('delay-ms', '15000'));

  if (!Number.isInteger(port) || port < 0 || port > 65535) {
    throw new Error('--port must be a number from 0 to 65535.');
  }

  const server = createServer({ mode, delayMs, log: console.log });
  server.on('error', (error) => {
    console.error(
      error.code === 'EADDRINUSE'
        ? `Port ${port} is already in use. Stop the other process first.`
        : error.message,
    );
    process.exit(1);
  });
  
  server.listen(port, '127.0.0.1', () => {
    console.log(
      `Campus REST server listening on http://127.0.0.1:${server.address().port} (mode=${mode})`,
    );
  });
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  main();
}
