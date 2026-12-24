# Sends a program to the boot loader of the programmed FPGA board over the
# boot UART (UART0) and, with -Console, prints what the board writes to its
# console UART (UART1). Runs from any directory and needs neither the RISC-V
# toolchain nor Python: the segments of the ELF file inside the RAM are
# converted to the same flat binary as "objcopy -O binary".
#
#   .\fpga\upload.ps1 -Serial COM3 [-Console COM4] [-Program coremark]
#                      [-SramSize 0x80000] [-Timeout 120]
#
# -Program is the name of build\riscv\<name>.riscv, compiled beforehand with
# "make programs" (e.g. in WSL). Segments in the first -SramSize bytes
# (hexadecimal) of the RAM at 0x80000000 are sent, preceded by their length as
# a 32-bit little-endian number. The console is printed until it has been
# silent for -Timeout seconds.

param(
    [string]$Program = "coremark",
    [string]$Serial,
    [string]$Console,
    [string]$SramSize = "0x80000",
    [int]$Timeout = 120
)

$ErrorActionPreference = "Stop"

function ConvertTo-Binary([byte[]]$Elf, [long]$Limit) {
    if ($Elf.Length -lt 52 -or $Elf[0] -ne 0x7F -or $Elf[1] -ne 0x45 -or $Elf[2] -ne 0x4C -or $Elf[3] -ne 0x46) {
        throw "not an ELF file"
    }
    if ($Elf[4] -ne 1 -or $Elf[5] -ne 1) {
        throw "not a 32-bit little-endian ELF file"
    }
    $PhOff = [BitConverter]::ToUInt32($Elf, 0x1C)
    $PhEntSize = [BitConverter]::ToUInt16($Elf, 0x2A)
    $PhNum = [BitConverter]::ToUInt16($Elf, 0x2C)
    $Segments = @()
    for ($i = 0; $i -lt $PhNum; $i++) {
        $Header = $PhOff + $i * $PhEntSize
        $Type = [BitConverter]::ToUInt32($Elf, $Header)
        $FileSize = [BitConverter]::ToUInt32($Elf, $Header + 16)
        $Address = [BitConverter]::ToUInt32($Elf, $Header + 12)
        if ($Type -eq 1 -and $FileSize -gt 0 -and $Address -ge 0x80000000L -and $Address -lt 0x80000000L + $Limit) {
            $Segments += [pscustomobject]@{
                Offset  = [BitConverter]::ToUInt32($Elf, $Header + 4)
                Address = $Address
                Size    = $FileSize
            }
        }
    }
    if ($Segments.Count -eq 0) {
        throw "no loadable segment in the RAM"
    }
    $Low = ($Segments | Measure-Object -Property Address -Minimum).Minimum
    $High = ($Segments | ForEach-Object { $_.Address + $_.Size } | Measure-Object -Maximum).Maximum
    $Length = [Math]::Min([long]($High - $Low), $Limit)
    $Binary = New-Object byte[] $Length
    foreach ($Segment in $Segments) {
        $Start = [long]($Segment.Address - $Low)
        $Count = [Math]::Min([long]$Segment.Size, $Length - $Start)
        if ($Count -gt 0) {
            [Array]::Copy($Elf, [long]$Segment.Offset, $Binary, $Start, $Count)
        }
    }
    return , $Binary
}

function Write-Bar([long]$Done, [long]$Total, [Diagnostics.Stopwatch]$Clock) {
    $Width = 40
    $Fraction = if ($Total -gt 0) { $Done / $Total } else { 1.0 }
    $Filled = [int][Math]::Floor($Width * $Fraction)
    $Elapsed = $Clock.Elapsed.TotalSeconds
    $Rate = if ($Elapsed -gt 0) { $Done / $Elapsed } else { 0 }
    $Eta = if ($Rate -gt 0) { ($Total - $Done) / $Rate } else { 0 }
    $Bar = ("=" * $Filled) + ("-" * ($Width - $Filled))
    $Format = "`r[{0}] {1,6:F1}% {2}/{3} B {4,7:F0} B/s ETA {5,3:F0}s"
    $Line = [string]::Format([Globalization.CultureInfo]::InvariantCulture, $Format, $Bar, ($Fraction * 100), $Done, $Total, $Rate, $Eta)
    [Console]::Write($Line)
}

if (-not $Serial) {
    $Ports = [System.IO.Ports.SerialPort]::GetPortNames() -join ", "
    throw "give the serial port with -Serial, available: $Ports"
}

$Root = Split-Path -Parent $PSScriptRoot
$Elf = Join-Path $Root "build\riscv\$Program.riscv"
if (-not (Test-Path $Elf)) {
    throw "$Elf does not exist, compile the programs first with 'make programs'"
}

$Binary = ConvertTo-Binary ([IO.File]::ReadAllBytes($Elf)) ([Convert]::ToInt64(($SramSize -replace "^0[xX]", ""), 16))
$Size = $Binary.Length

function Open-Port([string]$Name) {
    $Result = New-Object System.IO.Ports.SerialPort $Name, 115200, ([System.IO.Ports.Parity]::None), 8, ([System.IO.Ports.StopBits]::One)
    $Result.Handshake = [System.IO.Ports.Handshake]::None
    $Result.DtrEnable = $true
    $Result.RtsEnable = $true
    $Result.WriteTimeout = $Timeout * 1000
    $Result.Encoding = [Text.Encoding]::ASCII
    $Result.Open()
    return $Result
}

$Port = Open-Port $Serial
$Monitor = $null
try {
    if ($Console) {
        $Monitor = Open-Port $Console
        $Monitor.DiscardInBuffer()
    }
    $Port.Write([BitConverter]::GetBytes([uint32]$Size), 0, 4)
    $Chunk = 256
    $Clock = [Diagnostics.Stopwatch]::StartNew()
    $Sent = 0
    Write-Bar $Sent $Size $Clock
    while ($Sent -lt $Size) {
        $Count = [Math]::Min($Chunk, $Size - $Sent)
        $Port.Write($Binary, $Sent, $Count)
        while ($Port.BytesToWrite -gt 0) {
            Start-Sleep -Milliseconds 1
        }
        $Sent += $Count
        Write-Bar $Sent $Size $Clock
    }
    [Console]::WriteLine()

    if ($Monitor) {
        $Idle = [Diagnostics.Stopwatch]::StartNew()
        while ($Idle.Elapsed.TotalSeconds -lt $Timeout) {
            if ($Monitor.BytesToRead -gt 0) {
                [Console]::Write($Monitor.ReadExisting())
                $Idle.Restart()
            } else {
                Start-Sleep -Milliseconds 10
            }
        }
    }
}
finally {
    $Port.Close()
    if ($Monitor) {
        $Monitor.Close()
    }
}
