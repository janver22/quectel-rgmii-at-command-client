# Progress

## What Works (Existing / Tested by Repo Owner)

### AT Telnet Daemon
- [x] MicroPython daemon runs on Quectel RM520 modem
- [x] Exposes AT commands via telnet on port 5000
- [x] Multi-client support (all clients share modem connection)
- [x] IPv4 + IPv6 dual-stack (binds to `::`)
- [x] Automatic iptables/ip6tables firewall rules on startup
- [x] Systemd service stack with `BindsTo=` dependency model
- [x] Daemon runs at low priority (Nice=5)
- [x] Auto-restart on failure (2-second delay)

### QETH ETH_AT Python Client
- [x] Sends AT commands to modem's ETH_AT port
- [x] Parses multi-frame responses
- [x] CLI flags: `--modem-ip`, `--modem-port`, `--at-command`, `--debug`
- [x] Suppresses 0xe0 handshake frames by default

## What Was Added This Session

### QETH ETH_AT PowerShell Client
- [x] Created `quectel_eth_at_client/quectel_rgmii_at_client.ps1`
- [x] Identical protocol behavior to Python client
- [x] Time-based idle timeout (improvement over Python's fixed iteration counter)
- [x] Parameters: `-ModemIP`, `-ModemPort`, `-ATCommand`, `-Debug`
- [ ] **Not yet tested against real hardware** — needs validation

### Documentation
- [x] Created `CLAUDE.md` (project guidance for Claude Code)
- [x] Created `memory-bank/` with full context files

## Known Issues (from at_telnet_daemon/README.md)
The AT Telnet Daemon README documents 6 known issues — these have not been investigated or fixed yet.

## Upcoming / In Discussion

### Android App (not started)
User wants an Android version of the QETH ETH_AT client. No framework or scope decisions have been made yet. See `activeContext.md` for the list of open questions to resolve before starting.

## Decisions Log

| Date | Decision | Reason |
|------|----------|--------|
| 2026-04-01 | PowerShell chosen over Batch for Windows client | Batch has no TCP socket API |
| 2026-04-01 | Time-based timeout in PS1 client | Fixed iteration count is unreliable across system loads |
| 2026-04-01 | `ReadTimeout=500ms` instead of busy-poll | Reduces CPU usage during receive wait |
| 2026-04-01 | Android app exploration started | User wants cross-platform reach; framework TBD |

## File Inventory (Key Files Only)

```
quectel_eth_at_client/
├── quectel_rgmii_at_client.py      # Python QETH client (original)
├── quectel_rgmii_at_client.ps1     # PowerShell QETH client (new, session 1)
├── direct-port.py                  # Simplified test client (has import bug)
└── quectel_reference_c/
    └── RGMII_AT_Client.c           # Quectel's original C reference

at_telnet_daemon/
├── at-telnet/
│   ├── modem-multiclient.py        # Main MicroPython daemon
│   ├── socat-armel-static          # Static socat binary (ARM)
│   ├── picocom                     # Debug terminal (ARM binary)
│   └── systemd_units/              # 4 service files
└── micropython/
    ├── micropython                  # MicroPython runtime binary (ARM)
    └── *.py                        # CPython compatibility shims

memory-bank/                        # AI context files (this folder)
CLAUDE.md                           # Claude Code project guidance
```
