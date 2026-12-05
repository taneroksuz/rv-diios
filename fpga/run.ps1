# Programs the FPGA board, synthesizes first with -Synthesis. Runs from any
# directory; all generated files go to build\fpga\<tool>\. Quartus and Vivado
# cannot keep their projects on a network drive such as the WSL share
# \\wsl.localhost\..., so for a checkout there they go to
# %LOCALAPPDATA%\<project>\fpga\<tool>\ instead. FPGA_BUILD overrides the
# directory.
#
#   .\fpga\run.ps1 vivado|quartus [-Synthesis]
#
# Environment: VIVADO, QUARTUS and JTAGCONFIG override the tool commands,
# VIVADO_HW_TARGET selects the Vivado hardware target.

param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet("vivado", "quartus")]
    [string]$Tool,
    [switch]$Synthesis
)

$ErrorActionPreference = "Stop"

function Invoke-Tool {
    & $args[0] @($args | Select-Object -Skip 1)
    if ($LASTEXITCODE -ne 0) {
        throw "$($args[0]) failed with exit code $LASTEXITCODE"
    }
}

$Vivado     = if ($env:VIVADO)     { $env:VIVADO }     else { "vivado" }
$Quartus    = if ($env:QUARTUS)    { $env:QUARTUS }    else { "quartus" }
$JtagConfig = if ($env:JTAGCONFIG) { $env:JTAGCONFIG } else { "jtagconfig" }

function Test-NetworkPath([string]$Path) {
    if ($Path.StartsWith("\\")) {
        return $true
    }
    $Drive = New-Object System.IO.DriveInfo ([IO.Path]::GetPathRoot($Path))
    return $Drive.DriveType -eq [IO.DriveType]::Network
}

$Fpga  = Convert-Path $PSScriptRoot
$Root  = Split-Path -Parent $Fpga
$Build = if ($env:FPGA_BUILD) {
    $env:FPGA_BUILD
} elseif (Test-NetworkPath $Root) {
    Join-Path $env:LOCALAPPDATA "$(Split-Path -Leaf $Root)\fpga\$Tool"
} else {
    Join-Path $Root "build\fpga\$Tool"
}
$PreviousBuild = $env:FPGA_BUILD
$env:FPGA_BUILD = $Build
Write-Host "build directory: $Build"

New-Item -ItemType Directory -Force -Path $Build | Out-Null
Push-Location $Build
try {
    switch ($Tool) {
        "vivado" {
            if ($Synthesis) {
                Invoke-Tool $Vivado -nojournal -mode batch -source (Join-Path $Fpga "vivado\synthesis.tcl")
            }
            Invoke-Tool $Vivado -nojournal -mode batch -source (Join-Path $Fpga "vivado\program.tcl")
        }
        "quartus" {
            if ($Synthesis) {
                Invoke-Tool "${Quartus}_sh" -t (Join-Path $Fpga "quartus\synthesis.tcl")
            }
            $Sof = Join-Path $Build "top.sof"
            if (-not (Test-Path $Sof)) {
                throw "$Sof does not exist, run with -Synthesis first"
            }
            Get-Process -Name jtagd -ErrorAction SilentlyContinue | Stop-Process -Force
            Invoke-Tool $JtagConfig
            Invoke-Tool "${Quartus}_pgm" -m jtag -o "p;$Sof"
        }
    }
}
finally {
    Pop-Location
    $env:FPGA_BUILD = $PreviousBuild
}
