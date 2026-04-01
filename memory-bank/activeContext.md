# Active Context

_Last updated: 2026-04-01_

## Current Session Work (Session 1 — 2026-04-01)

### What Was Done
1. **Created `CLAUDE.md`** — project-level guidance file for Claude Code instances.
2. **Created `quectel_eth_at_client/quectel_rgmii_at_client.ps1`** — Windows-native PowerShell version of the QETH ETH_AT client. No Python or external tools required. Works on PowerShell 5.1+ (built into Windows 7 SP1 and later).
3. **Created `memory-bank/`** — this memory bank for cross-tool/cross-session continuity.
4. **Explored Android app feasibility** — user wants an Android app that implements the same ETH_AT protocol. Discussion started but no framework or feature decisions were made yet.

### PowerShell Client: Key Design Decisions
- Uses `System.Net.Sockets.TcpClient` (built-in .NET, no external dependencies)
- **Time-based idle timeout** (10 sec since last byte received) instead of the Python original's fixed iteration counter
- `ReadTimeout = 500ms` on the stream — avoids busy-polling
- Parameters: `-ModemIP`, `-ModemPort`, `-ATCommand`, `-Debug` (consistent with Python CLI)
- `0xe0` handshake frames suppressed by default; shown with `-Debug`
- Multi-frame parsing: walks buffer with `pos += 3 + length`

## Current Focus / What to Work on Next

### Android App (next priority)
User wants to build an Android app for the QETH ETH_AT client. Decisions still needed:
- **Framework**: Native Kotlin, Flutter, or React Native?
- **Features**: Single command sender vs interactive terminal? Configurable IP/port? Saved command presets?
- **Connection method**: WiFi (Android on same LAN as modem), USB tethering, or flexible?
- **Distribution**: Sideload APK (personal use) or Play Store?

### Other Potential Work
- **Test the PowerShell client** against a real RM520 modem
- **Improve the AT Telnet Daemon** — the README lists 6 known issues worth addressing
- **Improve error handling in the Python QETH client** — currently minimal (noted in README)
- **Explore `direct-port.py`** — has a bug (`errno` used but not imported); could be cleaned up or removed

## Open Questions
- Does the PowerShell client handle partial frame reads correctly? (Current implementation drops remainder of a chunk if a frame boundary falls mid-read — could buffer across reads for robustness)
- Is IPv6 support needed in the QETH clients? (The AT Telnet Daemon already has IPv6 support)
- Android app framework and feature scope — needs user input before planning
