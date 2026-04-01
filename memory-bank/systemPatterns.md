# System Patterns

## AT Telnet Daemon Architecture

### I/O Pipeline (on modem)
```
Telnet clients (port 5000)
        ↓ write
modem-multiclient.py  ← select.poll loop
        ↓ serial write via /dev/ttyOUT
socat virtual port pair (/dev/ttyIN ↔ /dev/ttyOUT)
        ↓ cat bridge
/dev/smd11  (modem AT command character device)
        ↓ response bytes
output handler thread ← reads /dev/ttyOUT
        ↓ broadcast
All connected telnet clients
```

### Why socat?
MicroPython's `os.open()` cannot directly open the modem character device `/dev/smd11`. The workaround is two socat instances that create a virtual serial port pair, bridged to `smd11` via `cat`.

### Multi-client Behavior
All connected telnet clients share a single modem connection. Every client sees all output — there is no session isolation between clients.

### Firewall
On startup, the daemon automatically adds `iptables`/`ip6tables` rules to block access on `rmnet+` interfaces, so the telnet port is only reachable via the RGMII Ethernet interface.

---

## ETH_AT Protocol (QETH Client)

### Frame Format
```
[header: 1 byte][length_msb: 1 byte][length_lsb: 1 byte][payload: N bytes]

Send header:    0xa4
Receive header: 0xa0 (AT response data)
                0xe0 (RGMII_ATC_READY handshake — suppress by default)
```

### Length Field
Big-endian 16-bit integer. Counts payload bytes only (not the 3-byte header).

### Payload
AT command encoded as UTF-8 + `\r\n` terminator.

### Multi-frame Reads
A single TCP read may contain multiple frames. Clients must walk the buffer frame-by-frame using `pos += 3 + length` until the buffer is exhausted.

### Timeout Strategy
Original Python uses a fixed iteration counter (1000 × 10ms = 10 sec).
PowerShell rewrite uses a time-based idle deadline (10 sec from last received byte) — more reliable across variable system loads.

---

## systemd Service Stack

Four services run on the modem, all using `BindsTo=` so any failure tears down the stack:

| Service | Role |
|---------|------|
| `socat-smd11.service` | Creates virtual serial port pair |
| `socat-smd11-to-ttyIN.service` | Bridges smd11 reads → ttyIN |
| `socat-smd11-from-ttyIN.service` | Bridges ttyIN writes → smd11 |
| `at-telnet-daemon.service` | MicroPython daemon (Nice=5, auto-restart 2s) |

---

## MicroPython Compatibility Layer

`at_telnet_daemon/micropython/` contains CPython shims compiled into the `micropython` binary:
- `serial.py` — PySerial-like interface
- `logging.py` — standard logging
- `errno.py`, `fcntl.py`, `ffilib.py`, `stat.py`, `time.py`, `os_compat.py` — POSIX compatibility

These are **not installed at runtime** — they are baked into the binary.
