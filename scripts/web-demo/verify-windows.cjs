const assert = require('node:assert/strict');
const { execFile, spawn, spawnSync } = require('node:child_process');
const { promisify } = require('node:util');
const { setTimeout: delay } = require('node:timers/promises');

const queryProcess = promisify(execFile);

async function waitFor(check, description, milliseconds = 30000) {
  const end = Date.now() + milliseconds;
  while (Date.now() < end) {
    const value = await check();
    if (value) return value;
    await delay(500);
  }
  throw new Error(description);
}

async function verify(root) {
  assert.equal(process.platform, 'win32');
  const child = spawn(process.env.ComSpec || 'cmd.exe', ['/d', '/c', 'START-TAXIGO.bat'], {
    cwd: root,
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  let output = '';
  let spawnError;
  child.on('error', error => { spawnError = error; });
  child.stdout.on('data', data => {
    output += data.toString();
    process.stdout.write(data);
  });
  child.stderr.on('data', data => process.stderr.write(data));
  try {
    const base = await waitFor(() => {
      if (spawnError) throw spawnError;
      if (child.exitCode !== null) throw new Error(`The Windows launcher exited with ${child.exitCode}`);
      return output.match(/http:\/\/127\.0\.0\.1:[0-9]+/)?.[0];
    }, 'The Windows launcher did not report a local server address.');

    for (const app of ['passenger', 'driver']) {
      const page = await fetch(`${base}/${app}/`);
      assert.equal(page.status, 200, `${app} home page`);
      assert.ok((await page.text()).includes(`<base href="/${app}/">`), `${app} route base`);
      const wasm = await fetch(`${base}/${app}/canvaskit/canvaskit.wasm`, { method: 'HEAD' });
      assert.equal(wasm.status, 200, `${app} CanvasKit asset`);
      assert.equal(wasm.headers.get('content-type'), 'application/wasm', `${app} CanvasKit MIME type`);
      const appScript = await fetch(`${base}/${app}/main.dart.js`, { method: 'HEAD' });
      assert.equal(appScript.status, 200, `${app} application script`);
    }
    const admin = await fetch(base);
    assert.equal(admin.status, 200, 'Admin home page');
    assert.match(await admin.text(), /Operations overview/);
    const response = await fetch(`${base}/api/overview`);
    assert.equal(response.status, 200, 'Admin simulation endpoint');
    const overview = await response.json();
    assert.equal(overview.mode, 'simulation');
    assert.ok(overview.rides.length > 0, 'Admin simulation rides');

    await waitFor(async () => {
      const { stdout } = await queryProcess('pwsh.exe', [
        '-NoProfile', '-NonInteractive', '-Command',
        "Get-CimInstance Win32_Process -Filter `"Name = 'chrome.exe'`" | ForEach-Object { $_.CommandLine }",
      ], { timeout: 10000 });
      return stdout.split(/\r?\n/).some(line =>
        line.includes('--new-window') &&
        [`${base}/passenger/`, `${base}/driver/`, `${base}/`].every(url =>
          line.split(/[\s"]+/).includes(url)
        )
      );
    }, 'Chrome did not receive the three application tabs.');
    console.log('Windows ZIP started successfully and opened all three applications in Chrome.');
  } finally {
    if (child.pid && child.exitCode === null) {
      spawnSync('taskkill.exe', ['/PID', String(child.pid), '/T', '/F'], { stdio: 'ignore' });
    }
  }
}

verify(process.argv[2]).catch(error => {
  const message = error.message.replaceAll('%', '%25').replaceAll('\n', '%0A').replaceAll('\r', '%0D');
  console.error(`::error title=Windows demo verification::${message}`);
  console.error(error);
  process.exitCode = 1;
});
