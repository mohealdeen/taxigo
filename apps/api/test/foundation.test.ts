import assert from 'node:assert/strict';
import { test } from 'node:test';

import { createApp } from '../src/app';
import { readConfig } from '../src/config';

test('local HTTP API serves health, readiness, demo data and OpenAPI', async () => {
  const app = await createApp(readConfig({ TAXIGO_DEMO_ENABLED: 'true' }), true);
  try {
    await app.listen(0, '127.0.0.1');
    const base = await app.getUrl();
    const health = await fetch(`${base}/v1/health`);
    assert.equal(health.status, 200);
    assert.deepEqual(await health.json(), { status: 'ok', service: 'taxigo-api' });
    const ready = await fetch(`${base}/v1/ready`);
    assert.deepEqual(await ready.json(), {
      status: 'ready',
      dependencies: { postgres: 'not_configured', redis: 'not_configured' },
    });
    const overview = await (await fetch(`${base}/v1/demo/overview`)).json();
    assert.equal(overview.mode, 'simulation');
    assert.ok(overview.rides.length > 0);
    const docs = await (await fetch(`${base}/docs-json`)).json();
    assert.ok(docs.paths['/v1/demo/overview']);
  } finally {
    await app.close();
  }
});

test('configured unavailable dependencies cause HTTP 503', async () => {
  const config = readConfig({
    DATABASE_URL: 'postgresql://127.0.0.1:1/taxigo',
    REDIS_URL: 'redis://127.0.0.1:1',
  });
  const app = await createApp(config, true);
  try {
    await app.listen(0, '127.0.0.1');
    const ready = await fetch(`${await app.getUrl()}/v1/ready`);
    assert.equal(ready.status, 503);
    assert.deepEqual(await ready.json(), {
      status: 'degraded',
      dependencies: { postgres: 'down', redis: 'down' },
    });
  } finally {
    await app.close();
  }
});

test('production disables development endpoints even when explicitly requested', async () => {
  const config = readConfig({ NODE_ENV: 'production', TAXIGO_DEMO_ENABLED: 'true' });
  assert.equal(config.demoEnabled, false);
  assert.throws(() => readConfig({ API_PORT: 'abc' }), /API_PORT/);
  const app = await createApp(config, true);
  try {
    await app.listen(0, '127.0.0.1');
    const base = await app.getUrl();
    assert.equal((await fetch(`${base}/v1/demo/overview`)).status, 404);
    assert.equal((await fetch(`${base}/docs-json`)).status, 404);
  } finally {
    await app.close();
  }
});
