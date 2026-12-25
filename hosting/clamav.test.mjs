import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:net';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { scanBuffer } from './clamav.mjs';

async function fakeClamd(t, reply, { respond = true } = {}) {
  const directory = await mkdtemp(join(tmpdir(), 'clamav-test-'));
  const socketPath = join(directory, 'clamd.sock');
  const server = createServer(socket => {
    let request = Buffer.alloc(0);
    socket.on('data', chunk => {
      request = Buffer.concat([request, chunk]);
      if (respond && request.length >= 4 && request.subarray(-4).equals(Buffer.alloc(4))) {
        socket.end(Buffer.from(`${reply}\\0`));
      }
    });
  });
  await new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(socketPath, resolve);
  });
  t.after(async () => {
    await new Promise(resolve => server.close(resolve));
    await rm(directory, { recursive: true, force: true });
  });
  return socketPath;
}

test('ClamAV scanner reports clean files', async t => {
  const socketPath = await fakeClamd(t, 'stream: OK');
  assert.deepEqual(await scanBuffer(Buffer.from('safe upload'), { socketPath }), { status: 'clean' });
});

test('ClamAV scanner reports infected files and signature', async t => {
  const socketPath = await fakeClamd(t, 'stream: Eicar-Test-Signature FOUND');
  assert.deepEqual(await scanBuffer(Buffer.from('test upload'), { socketPath }), {
    status: 'infected',
    signature: 'Eicar-Test-Signature',
  });
});

test('ClamAV scanner rejects files above the configured limit before connecting', async () => {
  await assert.rejects(
    scanBuffer(Buffer.from('too large'), { socketPath: '/missing/clamd.sock', maxBytes: 4 }),
    { name: 'RangeError' },
  );
});

test('ClamAV scanner fails closed when the daemon is unavailable', async () => {
  await assert.rejects(
    scanBuffer(Buffer.from('upload'), { socketPath: '/missing/clamd.sock', timeoutMs: 500 }),
    /ClamAV daemon connection failed/,
  );
});

test('ClamAV scanner times out when the daemon does not respond', async t => {
  const socketPath = await fakeClamd(t, '', { respond: false });
  await assert.rejects(
    scanBuffer(Buffer.from('upload'), { socketPath, timeoutMs: 50 }),
    /ClamAV scan timed out/,
  );
});

test('ClamAV scanner rejects invalid and empty input', async () => {
  await assert.rejects(scanBuffer('not a buffer'), { name: 'TypeError' });
  await assert.rejects(scanBuffer(Buffer.alloc(0)), { name: 'TypeError' });
});
