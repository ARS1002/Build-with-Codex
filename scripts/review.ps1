[CmdletBinding()]
param([string]$Base = 'origin/main')
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    $common = git merge-base -- $Base HEAD
    if ($LASTEXITCODE) { throw 'No shared base. Check your local remote-tracking branches.' }
    git status --short --branch
    git log --oneline "$common..HEAD"
    git diff --stat $common --
    if ($LASTEXITCODE) { throw 'Cannot read working tree changes.' }
    git diff --check $common --
    if ($LASTEXITCODE) { throw 'Check whitespace in the working tree.' }
    git diff --cached --check
    if ($LASTEXITCODE) { throw 'Check whitespace in staged files.' }
    & "$PSScriptRoot\security.ps1"
    node --test
    if ($LASTEXITCODE) { throw 'Tests failed.' }
    Write-Output 'Read the full diff and inspect untracked files separately before sharing.'
} finally {
    Pop-Location
}
