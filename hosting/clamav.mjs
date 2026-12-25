import { createConnection } from 'node:net';

const DEFAULT_SOCKET_PATH = '/run/clamav/clamd.ctl';
const DEFAULT_MAX_BYTES = 20 * 1024 * 1024;
const CHUNK_BYTES = 64 * 1024;

/**
 * Scan a bounded file buffer through ClamAV's local clamd Unix socket.
 * Failures are thrown so callers can fail closed and never publish an
 * unscanned upload.
 */
export function scanBuffer(buffer, {
  socketPath = process.env.CLAMAV_SOCKET_PATH || DEFAULT_SOCKET_PATH,
  maxBytes = DEFAULT_MAX_BYTES,
  timeoutMs = 15_000,
} = {}) {
  if (!Buffer.isBuffer(buffer)) {
    return Promise.reject(new TypeError('ClamAV input must be a Buffer'));
  }
  if (buffer.length === 0) {
    return Promise.reject(new TypeError('ClamAV cannot scan an empty buffer'));
  }
  if (!Number.isSafeInteger(maxBytes) || maxBytes < 1) {
    return Promise.reject(new TypeError('ClamAV maxBytes must be a positive safe integer'));
  }
  if (buffer.length > maxBytes) {
    return Promise.reject(new RangeError('File exceeds the configured ClamAV scan limit'));
  }
  if (typeof socketPath !== 'string' || socketPath.length === 0) {
    return Promise.reject(new TypeError('A ClamAV Unix socket path is required'));
  }
  if (!Number.isSafeInteger(timeoutMs) || timeoutMs < 1) {
    return Promise.reject(new TypeError('ClamAV timeoutMs must be a positive safe integer'));
  }

  return new Promise((resolve, reject) => {
    const socket = createConnection({ path: socketPath });
    let response = Buffer.alloc(0);
    let settled = false;

    const finish = (error, result) => {
      if (settled) return;
      settled = true;
      socket.destroy();
      if (error) reject(error);
      else resolve(result);
    };

    socket.setTimeout(timeoutMs, () => {
      finish(new Error('ClamAV scan timed out'));
    });
    socket.on('error', error => {
      finish(new Error(`ClamAV daemon connection failed: ${error.code || error.message}`));
    });
    socket.on('close', () => {
      if (!settled) finish(new Error('ClamAV daemon closed the connection without a scan result'));
    });
    socket.on('data', chunk => {
      response = Buffer.concat([response, chunk]);
      const terminator = response.indexOf(0);
      if (terminator === -1) return;

      const message = response.subarray(0, terminator).toString('utf8').trim();
      if (/^stream:\s+OK$/i.test(message)) {
        finish(null, { status: 'clean' });
        return;
      }
      const infected = /^stream:\s+(.+)\s+FOUND$/i.exec(message);
      if (infected) {
        finish(null, { status: 'infected', signature: infected[1] });
        return;
      }
      finish(new Error(`ClamAV returned an unexpected scan response: ${message || 'empty response'}`));
    });

    socket.on('connect', () => {
      socket.write(Buffer.from('zINSTREAM\\0', 'ascii'));
      for (let offset = 0; offset < buffer.length; offset += CHUNK_BYTES) {
        const chunk = buffer.subarray(offset, Math.min(offset + CHUNK_BYTES, buffer.length));
        const length = Buffer.allocUnsafe(4);
        length.writeUInt32BE(chunk.length, 0);
        socket.write(length);
        socket.write(chunk);
      }
      socket.write(Buffer.alloc(4));
    });
  });
}
