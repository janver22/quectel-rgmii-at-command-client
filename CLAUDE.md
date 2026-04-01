# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository provides tools for interacting with Quectel RM520 modems equipped with RGMII Ethernet adapters, specifically to expose the modem's AT command interface remotely. There are two components:

- **AT Telnet Daemon** (`at_telnet_daemon/`): The primary approach. A MicroPython daemon that runs on the modem itself, exposing AT commands over a telnet interface on TCP port 5000.
- **QETH ETH_AT Client** (`quectel_eth_at_client/`): A legacy Python client that connects directly to the modem's Ethernet AT port via a proprietary Quectel protocol. Marked as work-in-progress and less reliable.

## No Build or Test System

There is no build system, package manager, or automated test suite. The project has no external Python dependencies. Testing is done manually via ADB and telnet.

## Deployment

The daemon runs on the modem itself (ARM Linux). Deployment is via ADB:

```bash
adb push micropython /usrdata/micropython
adb push at-telnet /usrdata/at-telnet
adb shell chmod +x /usrdata/micropython/micropython /usrdata/at-telnet/modem-multiclient.py /usrdata/at-telnet/socat-armel-static /usrdata/at-telnet/picocom
adb shell mount -o remount,rw /
adb shell cp /usrdata/at-telnet/systemd_units/*.service /lib/systemd/system
adb shell systemctl daemon-reload
```

See `at_telnet_daemon/README.md` for the full installation sequence including service symlinking and startup commands.

## Architecture: AT Telnet Daemon

The daemon (`at_telnet_daemon/at-telnet/modem-multiclient.py`) runs via the bundled MicroPython binary (not system Python) on the modem. The I/O path is:

```
Telnet clients (port 5000)
        ↓
modem-multiclient.py  (select.poll loop + _thread for output)
        ↓
/dev/ttyIN → socat → /dev/smd11 (modem AT interface)
/dev/smd11 → socat → /dev/ttyOUT → broadcast to all clients
```

The `socat` and `cat` bridge is required because MicroPython's `os.open()` cannot directly open the modem's character device `/dev/smd11`. Two separate socat instances create virtual serial port pairs (`/dev/ttyIN`, `/dev/ttyOUT`).

**Four systemd services** manage the stack (in `systemd_units/`):
- `socat-smd11.service` — creates the virtual port pair
- `socat-smd11-to-ttyIN.service` — routes smd11 reads to ttyIN
- `socat-smd11-from-ttyIN.service` — routes ttyIN writes to smd11
- `at-telnet-daemon.service` — the MicroPython daemon (Nice=5, auto-restart)

All services use `BindsTo=` so they stop together if any dependency fails.

## Architecture: MicroPython Compatibility Layer

`at_telnet_daemon/micropython/` contains CPython-compatible shim modules that allow the daemon script to use familiar APIs:
- `serial.py` — PySerial-like interface
- `logging.py` — standard logging interface
- `errno.py`, `fcntl.py`, `ffilib.py`, `stat.py`, `time.py`, `os_compat.py` — POSIX compatibility

These are bundled into the `micropython` binary and are not installed at runtime.

## Architecture: QETH ETH_AT Client

`quectel_eth_at_client/quectel_rgmii_at_client.py` implements Quectel's proprietary Ethernet AT protocol:
- Connects to `192.168.225.1:1555` by default
- Frame format: `0xa4` header byte + 2-byte big-endian length + AT command + `\r\n`
- Receive frames start with `0xa0` or `0xe0`
- `quectel_reference_c/RGMII_AT_Client.c` is the original Quectel C reference

## Key Files

| File | Purpose |
|------|---------|
| `at_telnet_daemon/at-telnet/modem-multiclient.py` | Main daemon: telnet server, serial bridge, firewall setup |
| `at_telnet_daemon/micropython/micropython` | MicroPython ARM binary (compiled, not to be edited) |
| `at_telnet_daemon/at-telnet/socat-armel-static` | Static socat binary for ARM (compiled, not to be edited) |
| `at_telnet_daemon/at-telnet/systemd_units/` | systemd service files for modem-side deployment |
| `quectel_eth_at_client/quectel_rgmii_at_client.py` | Standalone Python 3 client for Quectel's ETH_AT protocol |
