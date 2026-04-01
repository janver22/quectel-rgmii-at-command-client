# Quectel RGMII AT Command Client - Windows PowerShell
#
# Communicates with a Quectel RM5xx modem's Ethernet AT interface using
# the proprietary Quectel RGMII framing protocol over TCP.
#
# Usage:
#   .\quectel_rgmii_at_client.ps1
#   .\quectel_rgmii_at_client.ps1 -ATCommand "AT+QENG=`"servingcell`""
#   .\quectel_rgmii_at_client.ps1 -ModemIP 192.168.225.1 -ModemPort 1555 -ATCommand ATI -Debug
#
# If script execution is blocked, run once as admin or per-user:
#   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

param(
    [string]$ModemIP   = "192.168.225.1",
    [int]$ModemPort    = 1555,
    [string]$ATCommand = "ATI",
    [switch]$Debug
)

# ---------------------------------------------------------------------------
# Build send frame: [0xa4][len_msb][len_lsb][command_utf8 + CR + LF]
# ---------------------------------------------------------------------------
$encoding  = [System.Text.Encoding]::UTF8
$payload   = $encoding.GetBytes($ATCommand + "`r`n")
$payloadLen = $payload.Length

$frame    = [byte[]]::new(3 + $payloadLen)
$frame[0] = 0xa4
$frame[1] = [byte](($payloadLen -shr 8) -band 0xff)   # length MSB
$frame[2] = [byte]($payloadLen -band 0xff)             # length LSB
[Array]::Copy($payload, 0, $frame, 3, $payloadLen)

# ---------------------------------------------------------------------------
# Connect
# ---------------------------------------------------------------------------
$client = New-Object System.Net.Sockets.TcpClient
try {
    $client.Connect($ModemIP, $ModemPort)
} catch {
    Write-Error "Could not connect to ${ModemIP}:${ModemPort} - $_"
    exit 1
}

$stream = $client.GetStream()
$stream.ReadTimeout = 500   # ms per individual read attempt

Write-Host "SENDING: $ATCommand"

# ---------------------------------------------------------------------------
# Send frame
# ---------------------------------------------------------------------------
$stream.Write($frame, 0, $frame.Length)
$stream.Flush()

# ---------------------------------------------------------------------------
# Receive loop - 10-second idle timeout (time-based, not iteration-based)
# ---------------------------------------------------------------------------
$recvBuf      = [byte[]]::new(8192)
$idleDeadline = [System.DateTime]::UtcNow.AddSeconds(10)

while ([System.DateTime]::UtcNow -lt $idleDeadline) {
    # Read a chunk; ReadTimeout causes Read() to return 0 on timeout
    $bytesRead = 0
    try {
        $bytesRead = $stream.Read($recvBuf, 0, $recvBuf.Length)
    } catch [System.IO.IOException] {
        # ReadTimeout elapsed - no data this window, keep waiting
        continue
    }

    if ($bytesRead -eq 0) { continue }

    # Reset idle deadline each time we receive data
    $idleDeadline = [System.DateTime]::UtcNow.AddSeconds(10)

    # Parse all frames within this chunk
    $pos = 0
    while ($pos + 3 -le $bytesRead) {
        $header = $recvBuf[$pos]
        $length = ($recvBuf[$pos + 1] -shl 8) -bor ($recvBuf[$pos + 2] -band 0xff)

        if ($pos + 3 + $length -gt $bytesRead) {
            # Incomplete frame in this read - stop parsing remainder
            # (A more robust implementation would buffer across reads)
            break
        }

        if ($Debug) {
            Write-Host ("====================================> recv bytes: $bytesRead")
            Write-Host ("==> length=$length  head=0x{0:x2}" -f $header)
        }

        # 0xe0 = RGMII_ATC_READY handshake packet - suppress unless -Debug
        if ($header -ne 0xe0 -or $Debug) {
            $text = $encoding.GetString($recvBuf, $pos + 3, $length)
            Write-Host $text -NoNewline
        }

        $pos += 3 + $length
    }
}

$stream.Close()
$client.Close()
