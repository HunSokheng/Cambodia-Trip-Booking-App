# ClamAV malware scanning

This guide configures ClamAV on Ubuntu, including Ubuntu under WSL 2, and
explains how the Node API can use the local scanner. ClamAV is an additional
malware-detection layer; it does not replace authorization, file validation,
private storage, backups, or endpoint protection.

## Current integration boundary

- `clamav.mjs` sends a bounded in-memory file buffer to the local ClamAV
  daemon using the `zINSTREAM` protocol over a Unix domain socket.
- Clean files return `{ status: 'clean' }`.
- Detected files return `{ status: 'infected', signature }`.
- A missing daemon, timeout, malformed response, or oversized file throws an
  error. Callers must fail closed and must not publish the file.
- The current API does not expose a multipart/file-upload endpoint. This
  module is a tested scanner building block; it does not claim that existing
  customer or admin uploads are already scanned.

## 1. Enable systemd in Ubuntu WSL 2

In Ubuntu, inspect `/etc/wsl.conf`:

```ini
[boot]
systemd=true
```

If the file already has other sections, preserve them and add only the
`[boot]` setting. From Windows PowerShell run:

```powershell
wsl --shutdown
```

Reopen Ubuntu and verify:

```bash
systemctl is-system-running
```

If systemd is already enabled, do not change the file.

## 2. Install ClamAV

```bash
sudo apt update
sudo apt install -y clamav clamav-daemon clamav-freshclam
```

Update signatures before starting the daemon:

```bash
sudo systemctl stop clamav-freshclam
sudo freshclam
```

Enable and start the services:

```bash
sudo systemctl enable --now clamav-freshclam
sudo systemctl enable --now clamav-daemon
```

Check service state and socket:

```bash
sudo systemctl --no-pager --full status clamav-daemon
sudo systemctl --no-pager --full status clamav-freshclam
sudo ls -l /run/clamav/clamd.ctl
```

The expected local socket is `/run/clamav/clamd.ctl`. If your Ubuntu package
uses a different `LocalSocket` path, use that exact path for the environment
setting below. Keep ClamAV on a Unix socket; do not expose TCP port 3310 to the
Internet or bind the daemon to a public interface.

## 3. Verify signatures and detection

```bash
sudo freshclam
clamscan --version
```

Create and scan the standard harmless EICAR antivirus test string:

```bash
printf '%s' 'X5O!P%@AP[4\\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*' > /tmp/eicar.com
clamscan /tmp/eicar.com
sudo clamdscan --fdpass /tmp/eicar.com
sudo rm -f /tmp/eicar.com
```

Both scanners should report the EICAR signature as detected. EICAR is a
non-malicious test pattern, not a real virus.

## 4. Configure the Node API

Set this only in the environment of a Node process running on the same Ubuntu
machine as ClamAV:

```bash
export CLAMAV_SOCKET_PATH=/run/clamav/clamd.ctl
```

The scanner defaults to a 20 MiB maximum buffer and a 15-second timeout.
Pass explicit limits when calling it:

```js
import { scanBuffer } from './clamav.mjs';

const result = await scanBuffer(fileBuffer, {
  maxBytes: 20 * 1024 * 1024,
  timeoutMs: 15_000,
});

if (result.status === 'infected') {
  // Reject the upload; keep it private for controlled quarantine handling.
} else {
  // Only now may the application promote the file to approved storage.
}
```

A scanner exception must also reject the upload. Never interpret a timeout,
missing socket, daemon error, or unknown response as clean. Keep temporary
uploads outside public/static directories, generate server-side filenames,
validate actual file content and allowed formats, and do not expose quarantine
files through public URLs.

The API currently accepts JSON requests and has no multipart upload route.
Do not add a public upload route until its authentication, authorization,
size limits, content validation, private temporary storage, scan lifecycle,
quarantine policy, and cleanup behavior have dedicated tests.

## 5. Important hosting limitation

Ubuntu WSL is a development/test environment. A ClamAV Unix socket inside
WSL is not reachable by a remote Render service. Setting
`CLAMAV_SOCKET_PATH` on Render will not connect it to the developer's WSL.

Production scanning requires ClamAV to run in the same trusted host/container
as the API, or a separately managed private scanning service with a secure
transport and network boundary. Do not expose the raw clamd TCP protocol to
the public Internet. Assess memory, CPU, disk, signature-update behavior, and
hosting cost before choosing a production deployment. No production service
or Render configuration is changed by this repository integration.

## 6. Troubleshooting

```bash
sudo journalctl -u clamav-daemon -n 100 --no-pager
sudo journalctl -u clamav-freshclam -n 100 --no-pager
sudo grep -E '^(LocalSocket|TCPSocket|StreamMaxLength|User)' /etc/clamav/clamd.conf
```

If the Node process cannot access the socket, inspect its owner/group and
permissions. Grant only the required local service account access; do not
make the socket world-writable.
