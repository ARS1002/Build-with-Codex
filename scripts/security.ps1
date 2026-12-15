[CmdletBinding()]
param([switch]$StagedOnly)

$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    $tool = Get-Command gitleaks.exe -ErrorAction SilentlyContinue
    $exe = if ($tool) { $tool.Source } else { "$env:LOCALAPPDATA\Programs\Gitleaks\gitleaks.exe" }
    if (!(Test-Path -LiteralPath $exe)) { throw 'Run .\scripts\setup.ps1 -InstallTools first.' }
    if (!$StagedOnly) {
        & $exe git --redact=100 --no-banner --log-opts=--all .
        if ($LASTEXITCODE) { throw 'Git history scan failed. Review the redacted result.' }
    }
    & $exe git --pre-commit --staged --redact=100 --no-banner .
    if ($LASTEXITCODE) { throw 'Index scan failed. Review staged changes.' }
} finally {
    Pop-Location
}
