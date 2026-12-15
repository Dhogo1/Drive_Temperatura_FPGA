# -----------------------------------------------------------------------------
# compilar.ps1 - compila o projeto no Quartus pela linha de comando
#
# Uso (PowerShell, na raiz do repositorio):
#   .\scripts\compilar.ps1
#   .\scripts\compilar.ps1 -Gravar          # compila e grava a DE10-Lite via USB-Blaster
#   .\scripts\compilar.ps1 -QuartusBin "D:\intelFPGA_lite\25.1std\quartus\bin64"
#
# Se o PowerShell bloquear o script:
#   powershell -ExecutionPolicy Bypass -File .\scripts\compilar.ps1
# -----------------------------------------------------------------------------
param(
    [string]$QuartusBin = "C:\altera_lite\25.1std\quartus\bin64",
    [switch]$Gravar
)

$ErrorActionPreference = "Stop"
$Projeto = "Drive_Temperatura_FPGA"
$Raiz    = Split-Path -Parent $PSScriptRoot
$Pasta   = Join-Path $Raiz "quartus"

$QuartusSh  = Join-Path $QuartusBin "quartus_sh.exe"
$QuartusPgm = Join-Path $QuartusBin "quartus_pgm.exe"

if (-not (Test-Path $QuartusSh)) {
    Write-Error "quartus_sh.exe nao encontrado em '$QuartusBin'. Use -QuartusBin com o caminho da sua instalacao."
}

Push-Location $Pasta
try {
    Write-Host "== Compilando $Projeto ==" -ForegroundColor Cyan
    & $QuartusSh --flow compile $Projeto
    if ($LASTEXITCODE -ne 0) { throw "Compilacao falhou (codigo $LASTEXITCODE)." }

    Write-Host "`n== Resumo ==" -ForegroundColor Cyan
    Get-Content "output_files\$Projeto.flow.rpt" |
        Select-String "Flow Status|Total logic elements|Total registers|Total pins|Device"

    if ($Gravar) {
        Write-Host "`n== Gravando na placa ==" -ForegroundColor Cyan
        & $QuartusPgm -m jtag -o "p;output_files\$Projeto.sof"
        if ($LASTEXITCODE -ne 0) { throw "Gravacao falhou (placa conectada? driver USB-Blaster instalado?)." }
    }
}
finally {
    Pop-Location
}
