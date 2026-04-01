# Project Brief

## Repository
`quectel-modem-tools` — Tools for interacting with Quectel RM520-series modems equipped with RGMII Ethernet adapters.

## Core Problem
Quectel RM520 modems expose an AT command interface via a serial device (`/dev/smd11`) on their embedded Linux system. Accessing this interface remotely requires either:
1. A daemon running on the modem itself that bridges AT commands over TCP, or
2. A client that speaks Quectel's proprietary Ethernet AT (ETH_AT) protocol directly to the modem's IP.

## Two Solutions in This Repo

### 1. AT Telnet Daemon (primary, recommended)
A MicroPython daemon that runs **on the modem** and exposes AT commands over a telnet interface on TCP port 5000. Multiple clients can connect simultaneously and all share the same modem connection.

### 2. QETH ETH_AT Client (secondary, legacy)
Python and PowerShell clients that run on a **host machine** and communicate with the modem's built-in Ethernet AT port (default `192.168.225.1:1555`) using a proprietary binary framing protocol.

## Target Hardware
- Quectel RM520N-GL (and similar RM520 variants)
- RGMII Ethernet adapter (M.2 to Ethernet)
- Modem runs ARM Linux (Quectel firmware)

## Target Users
Developers and network engineers who need scripted or remote access to modem AT commands without a physical serial connection.
