import assert from 'node:assert/strict';
import { test } from 'node:test';

import { createServer } from './server.mjs';

const LOOKUP = '/lookup?osm_ids=W44049500&format=jsonv2';

async function withServer(options, run) {
  const server = createServer(options);
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  try {
    await run(`http://127.0.0.1:${server.address().port}`);
  } finally {
    server.closeAllConnections();
    await new Promise((resolve) => server.close(resolve));
  }
}

test('health reports the mode', () =>
  withServer({}, async (base) => {
    const response = await fetch(`${base}/health`);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { status: 'ok', mode: 'ok' });
  }));

test('every supported campus returns valid coordinates', () =>
  withServer({}, async (base) => {
    for (const id of ['W798392118', 'W1022621905', 'W44049500']) {
      const response = await fetch(`${base}/lookup?osm_ids=${id}&format=jsonv2`);
      assert.equal(response.status, 200);
      const [place] = await response.json();
      assert.ok(Math.abs(Number(place.lat) - 9.04) < 0.1);
      assert.ok(Math.abs(Number(place.lon) - 38.76) < 0.1);
      assert.match(place.display_name, /^\[TEST\]/);
    }
  }));

for (const [name, path, status] of [
  ['missing ID', '/lookup?format=jsonv2', 400],
  ['invalid ID', '/lookup?osm_ids=abc&format=jsonv2', 400],
  ['several IDs', '/lookup?osm_ids=W1,W2&format=jsonv2', 400],
  ['unknown campus', '/lookup?osm_ids=W1&format=jsonv2', 404],
  ['wrong format', '/lookup?osm_ids=W44049500&format=xml', 400],
  ['extra parameter', `${LOOKUP}&q=dorm`, 400],
  ['repeated parameter', `${LOOKUP}&format=jsonv2`, 400],
  ['unknown route', '/search', 404],
]) {
  test(`rejects ${name}`, () =>
    withServer({}, async (base) => {
      const response = await fetch(`${base}${path}`);
      assert.equal(response.status, status);
      assert.equal(typeof (await response.json()).error, 'string');
    }));
}

test('rejects other methods', () =>
  withServer({}, async (base) => {
    const response = await fetch(`${base}${LOOKUP}`, { method: 'POST' });
    assert.equal(response.status, 405);
  }));

for (const [mode, status] of [['error', 500], ['busy', 429]]) {
  test(`${mode} mode returns ${status}`, () =>
    withServer({ mode }, async (base) => {
      assert.equal((await fetch(`${base}${LOOKUP}`)).status, status);
    }));
}

test('empty mode returns an empty list', () =>
  withServer({ mode: 'empty' }, async (base) => {
    assert.deepEqual(await (await fetch(`${base}${LOOKUP}`)).json(), []);
  }));

test('malformed mode returns broken JSON', () =>
  withServer({ mode: 'malformed' }, async (base) => {
    const response = await fetch(`${base}${LOOKUP}`);
    await assert.rejects(response.json());
  }));

test('slow mode delays the answer', () =>
  withServer({ mode: 'slow', delayMs: 2000 }, async (base) => {
    await assert.rejects(
      fetch(`${base}${LOOKUP}`, { signal: AbortSignal.timeout(100) }),
    );
  }));

test('an unknown mode is refused', () => {
  assert.throws(() => createServer({ mode: 'nope' }), /Unknown mode/);
});
