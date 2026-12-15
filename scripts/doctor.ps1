# Windows diagnostics. No profile creation, package installs or container starts.
[CmdletBinding()]
param([switch]$RequireDocker)
$ErrorActionPreference = 'Stop'
$problems = [Collections.Generic.List[string]]::new()

function Test-WorkstationStep([string]$Name, [scriptblock]$Check, [bool]$Optional = $false) {
    try {
        $global:LASTEXITCODE = 0
        & $Check
        if ($LASTEXITCODE) { throw "Exit $LASTEXITCODE" }
        Write-Output "PASS  $Name"
    } catch {
        if ($Optional) { Write-Warning "$Name unavailable. $_" }
        else { $problems.Add($Name); Write-Warning "FAIL  $Name. $_" }
    }
}

Push-Location (Split-Path $PSScriptRoot -Parent)
$originalPath = $env:Path
try {
    $env:Path = (($env:Path -split ';') | Where-Object { $_ -and $_ -notmatch 'OpenAI\.Codex|\\\.codex\\' }) -join ';'
    foreach ($app in 'git.exe','node.exe','npm.cmd','pnpm.cmd','code.cmd','python.exe') {
        Test-WorkstationStep $app {
            $path = (Get-Command $app -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
            Write-Output $path
            & $path --version
        }
    }
    Test-WorkstationStep 'Node LTS >= 22' {
        node -e "console.log(process.release.lts); if(!process.release.lts || parseInt(process.versions.node)<22) process.exit(1)"
    }
    Test-WorkstationStep 'Git checkout and identity' {
        git status --short --branch
        if ($LASTEXITCODE) { throw 'Not in a repository' }
        foreach ($key in 'user.name','user.email') {
            if (!(git config --get $key)) { throw "Missing $key" }
        }
        git check-ignore -q .local/journal.json
        if ($LASTEXITCODE) { throw 'Journal is not ignored' }
        if ((git branch --show-current) -eq 'main') { Write-Warning 'Switch branches before editing.' }
    }
    Test-WorkstationStep 'Project extensions' {
        $list = code.cmd --profile Build-with-Codex --list-extensions
        if ($LASTEXITCODE) { throw 'Check the Build-with-Codex profile' }
        foreach ($id in (Get-Content .vscode/extensions.json -Raw | ConvertFrom-Json).recommendations) {
            if ($list -notcontains $id) { throw "Missing $id" }
        }
    }
    Test-WorkstationStep 'SQLite' { python.exe -I scripts/check-db.py }
    Test-WorkstationStep 'Gitleaks staged scan' { & "$PSScriptRoot\security.ps1" -StagedOnly }
    Test-WorkstationStep 'WSL 2 distributions' {
        $distros = (wsl.exe --list --verbose) -replace '\x00',''
        $distros
        if ($LASTEXITCODE -or !($distros -match '\s2\s*$')) { throw 'No WSL 2 distribution detected' }
    } (!$RequireDocker)
    Test-WorkstationStep 'Docker server and Compose' {
        docker.exe version --format '{{.Server.Version}} {{.Server.Os}}/{{.Server.Arch}}'
        if ($LASTEXITCODE) { throw 'Check Docker Desktop and context' }
        docker.exe compose version
    } (!$RequireDocker)
    Test-WorkstationStep 'Repository tests through pnpm' { pnpm.cmd test }
    if ($problems.Count) { throw "Failed checks: $($problems -join ', ')" }
} finally {
    $env:Path = $originalPath
    Pop-Location
}
