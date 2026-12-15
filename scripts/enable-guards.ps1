# Copy reviewed hooks locally. Never replace hooks or change core.hooksPath.
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    $branch = git branch --show-current
    if ($LASTEXITCODE -or !$branch -or $branch -in 'main','master') { throw 'Use a development branch.' }
    $custom = git config --get core.hooksPath
    if ($LASTEXITCODE -ne 1) { throw 'Review the existing hook configuration before installing guards.' }
    $dir = git rev-parse --git-path hooks
    if ($LASTEXITCODE -or !(Test-Path -LiteralPath $dir)) { throw 'Cannot find Git hooks directory.' }
    foreach ($name in 'pre-commit','pre-push') {
        $file = Join-Path $dir $name
        $source = Join-Path $PSScriptRoot "hooks\$name"
        if (Test-Path -LiteralPath $file) {
            if ((Get-FileHash $file).Hash -ne (Get-FileHash $source).Hash) {
                throw "Preserving existing $name. Compare the hooks manually."
            }
        } else {
            [IO.File]::Copy((Resolve-Path $source).Path, (Join-Path (Resolve-Path $dir).Path $name), $false)
        }
        Write-Output "$name guard present"
    }
} finally {
    Pop-Location
}
