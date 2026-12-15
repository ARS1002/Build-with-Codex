# Run from Windows PowerShell 5.1 or later on a development branch.
[CmdletBinding()]
param([switch]$InstallTools, [switch]$Editor)

$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    $branch = git branch --show-current
    if ($LASTEXITCODE -or !$branch -or $branch -in 'main','master') {
        throw 'Switch to a development branch first.'
    }
    if ((git rev-parse --show-toplevel) -ne ($PWD.Path.Replace('\','/'))) {
        throw 'Run this script in its own checkout.'
    }
    node -e "if (!process.release.lts || parseInt(process.versions.node) < 22) process.exit(1)"
    if ($LASTEXITCODE) { throw 'Use an installed Node.js LTS release, version 22 or newer.' }

    $settings = @{
        'pull.ff' = 'only'
        'push.default' = 'simple'
        'core.longpaths' = 'true'
        'core.editor' = 'code --wait'
    }
    foreach ($key in $settings.Keys) {
        $old = git config --local --get $key
        if ($LASTEXITCODE -eq 1) {
            git config --local $key $settings[$key]
            if ($LASTEXITCODE) { throw "Could not set $key" }
        } elseif ($LASTEXITCODE -or $old -ne $settings[$key]) {
            Write-Warning "Review existing $key setting. Left unchanged."
        }
    }

    if ($InstallTools) {
        if (!(Get-Command pnpm.cmd,pnpm.exe -ErrorAction SilentlyContinue | Where-Object Source -NotMatch 'CodexPrimaryRuntime')) {
            $prefix = npm.cmd config get prefix
            if ($LASTEXITCODE -or $prefix -ne "$env:APPDATA\npm") { throw 'Check your user npm prefix.' }
            if (Get-ChildItem "$prefix\pnpm*","$prefix\pnpx*","$prefix\node_modules\pnpm" -ErrorAction SilentlyContinue) {
                throw 'Review existing pnpm installation before continuing.'
            }
            npm.cmd install --global pnpm@12.29.0 --prefix "$prefix" --ignore-scripts --no-audit --no-fund --registry=https://registry.npmjs.org
            if ($LASTEXITCODE) { throw 'pnpm installation failed.' }
        }

        $target = "$env:LOCALAPPDATA\Programs\Gitleaks"
        if (!(Get-Command gitleaks.exe -ErrorAction SilentlyContinue) -and !(Test-Path "$target\gitleaks.exe")) {
            if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { throw 'This download requires Windows x64.' }
            if (Test-Path $target) { throw 'Review existing Gitleaks directory before continuing.' }
            $uri = 'https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_windows_x64.zip'
            $hash = 'd29144deff3a68aa93ced33dddf84b7fdc26070add4aa0f4513094c8332afc4e'
            $zip = Join-Path $env:TEMP ("gitleaks-" + [guid]::NewGuid() + '.zip')
            try {
                $ProgressPreference = 'SilentlyContinue'
                Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $zip -TimeoutSec 120
                if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $hash) { throw 'Gitleaks checksum mismatch.' }
                Expand-Archive -LiteralPath $zip -DestinationPath $target
            } finally {
                if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip }
            }
        }
    }

    if ($Editor) {
        $profileName = 'Build-with-Codex'
        $present = code.cmd --profile $profileName --list-extensions
        if ($LASTEXITCODE -or "$present" -match 'not found') {
            throw 'Open code --new-window --profile Build-with-Codex . once, then retry.'
        }
        $ids = (Get-Content .vscode/extensions.json -Raw | ConvertFrom-Json).recommendations
        foreach ($id in $ids) {
            if ($present -notcontains $id) {
                code.cmd --profile $profileName --install-extension $id
                if ($LASTEXITCODE) { throw "Could not install $id" }
            }
        }
    }
    Write-Output "Setup finished on $branch. Run .\scripts\doctor.ps1 to check the workstation."
} finally {
    Pop-Location
}
