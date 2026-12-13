#requires -Version 7.0
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $node = (Get-Command node -CommandType Application -TotalCount 1 -ErrorAction Stop).Source
    $uv = Get-Command uv -CommandType Application -TotalCount 1 -ErrorAction SilentlyContinue
    if (-not $env:CHATGPT2API_UV -and $uv) {
        $env:CHATGPT2API_UV = $uv.Source
    }
    if ($env:CHATGPT2API_UV) {
        Write-Host "[uv] $env:CHATGPT2API_UV"
        if (-not $env:UV_CACHE_DIR) {
            $cache = & $env:CHATGPT2API_UV cache dir 2>$null
            if ($LASTEXITCODE -eq 0 -and $cache) { $env:UV_CACHE_DIR = "$cache" }
        }
        if (-not $env:CHATGPT2API_PYTHON) {
            foreach ($version in '3.13', '3.14', '3.15') {
                $python = & $env:CHATGPT2API_UV python find --no-python-downloads $version 2>$null
                if ($LASTEXITCODE -eq 0 -and $python -and (Test-Path -LiteralPath "$python" -PathType Leaf)) {
                    $env:CHATGPT2API_PYTHON = "$python"
                    break
                }
            }
        }
    }
    if ($env:CHATGPT2API_PYTHON) {
        Write-Host "[Python] $env:CHATGPT2API_PYTHON"
    }
    & $node scripts/launch.mjs @args
    exit $LASTEXITCODE
} finally {
    Pop-Location
}