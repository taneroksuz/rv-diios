# Programs the FPGA board, synthesizes first with -Synthesis. Runs from any
# directory; all generated files go to build\fpga\<tool>\.
#
#   .\fpga\run.ps1 vivado|quartus [-Synthesis]
#
# Environment: SYNTHESIS=1 is the same as -Synthesis. VIVADO, QUARTUS and
# JTAGCONFIG override the tool commands, VIVADO_HW_TARGET selects the Vivado
# hardware target.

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

if ($env:SYNTHESIS -eq "1") { $Synthesis = $true }
$Vivado     = if ($env:VIVADO)     { $env:VIVADO }     else { "vivado" }
$Quartus    = if ($env:QUARTUS)    { $env:QUARTUS }    else { "quartus" }
$JtagConfig = if ($env:JTAGCONFIG) { $env:JTAGCONFIG } else { "jtagconfig" }

$Fpga  = $PSScriptRoot
$Build = Join-Path (Split-Path -Parent $Fpga) "build\fpga\$Tool"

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
}
