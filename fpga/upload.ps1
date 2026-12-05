# Sends a program to the boot loader of the programmed FPGA board over the
# UART and prints what the board answers. Runs from any directory and needs
# neither the RISC-V toolchain nor Python: the ELF file is converted to the
# same flat binary as "objcopy -O binary".
#
#   .\fpga\upload.ps1 -Serial COM3 [-Program coremark] [-SramSize 0x80000]
#                      [-Timeout 120]
#
# -Program is the name of build\riscv\<name>.riscv, compiled beforehand with
# "make programs" (e.g. in WSL). Only the first -SramSize bytes (hexadecimal)
# are sent. The answer of the board is printed until it has been silent for
# -Timeout seconds.

param(
    [string]$Program = "coremark",
    [string]$Serial,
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
        if ($Type -eq 1 -and $FileSize -gt 0) {
            $Segments += [pscustomobject]@{
                Offset  = [BitConverter]::ToUInt32($Elf, $Header + 4)
                Address = [BitConverter]::ToUInt32($Elf, $Header + 12)
                Size    = $FileSize
            }
        }
    }
    if ($Segments.Count -eq 0) {
        throw "no loadable segment"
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

$Port = New-Object System.IO.Ports.SerialPort $Serial, 115200, ([System.IO.Ports.Parity]::None), 8, ([System.IO.Ports.StopBits]::One)
$Port.Handshake = [System.IO.Ports.Handshake]::None
$Port.DtrEnable = $true
$Port.RtsEnable = $true
$Port.WriteTimeout = $Timeout * 1000
$Port.Encoding = [Text.Encoding]::ASCII
$Port.Open()
try {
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

    $Idle = [Diagnostics.Stopwatch]::StartNew()
    while ($Idle.Elapsed.TotalSeconds -lt $Timeout) {
        if ($Port.BytesToRead -gt 0) {
            [Console]::Write($Port.ReadExisting())
            $Idle.Restart()
        } else {
            Start-Sleep -Milliseconds 10
        }
    }
}
finally {
    $Port.Close()
}
