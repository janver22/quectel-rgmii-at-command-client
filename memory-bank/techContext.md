# Tech Context

## Languages and Runtimes

| Language | Where Used |
|----------|------------|
| Python 3 (CPython) | QETH ETH_AT client scripts (host machine) |
| MicroPython (Unix port) | AT Telnet Daemon (runs on modem) |
| PowerShell 5.1+ | Windows-native QETH client (host machine) |
| C | Quectel reference implementation (read-only reference) |

## Pre-built Binaries (ARM, not to be edited)

| Binary | Purpose |
|--------|---------|
| `at_telnet_daemon/micropython/micropython` | MicroPython runtime (ARM EABI) |
| `at_telnet_daemon/at-telnet/socat-armel-static` | Static socat for serial port emulation |
| `at_telnet_daemon/at-telnet/picocom` | Terminal emulator for manual debugging |

## No Build System / No Package Manager
- No Makefile, CMake, pyproject.toml, or setup.py
- No external Python dependencies — stdlib only
- PowerShell script uses only built-in .NET classes

## Deployment Method
ADB (Android Debug Bridge) push to modem, then systemd service management:
```bash
adb push micropython /usrdata/micropython
adb push at-telnet /usrdata/at-telnet
adb shell chmod +x /usrdata/micropython/micropython \
    /usrdata/at-telnet/modem-multiclient.py \
    /usrdata/at-telnet/socat-armel-static \
    /usrdata/at-telnet/picocom
adb shell mount -o remount,rw /
adb shell cp /usrdata/at-telnet/systemd_units/*.service /lib/systemd/system
adb shell systemctl daemon-reload
# then: symlink services and systemctl start
```
Full sequence in `at_telnet_daemon/README.md`.

## Host Requirements
- ADB installed (for deployment)
- Python 3 (for QETH Python client)
- PowerShell 5.1+ (for QETH PowerShell client — built into Windows 7 SP1+)
- Network access to modem's RGMII Ethernet interface

## Modem Network Defaults
- Modem IP: `192.168.225.1`
- ETH_AT port: `1555`
- Telnet daemon port: `5000`

## Key Modem Internals
- AT interface device: `/dev/smd11`
- Daemon install path: `/usrdata/at-telnet/`
- MicroPython install path: `/usrdata/micropython/`
- Service files: `/lib/systemd/system/`
