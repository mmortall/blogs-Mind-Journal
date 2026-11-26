param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments)

$ErrorActionPreference = "Stop"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

# One shared REST client: router/src of the central all-knowledge-platform checkout,
# found like .ai/knowledge.ps1 finds it. A platform checkout (or its worktree) uses itself.
$platformRoot = if (Test-Path -LiteralPath (Join-Path $repoRoot "router\src\knowledge_router\kaneo_cli.py")) {
    $repoRoot
} elseif (-not [string]::IsNullOrWhiteSpace($env:KNOWLEDGE_ROOT_PLATFORM)) {
    $env:KNOWLEDGE_ROOT_PLATFORM
} else {
    "C:\Projects\all-knowledge-platform"
}
$runtimeRoot = Join-Path $platformRoot "router\src"
if (-not (Test-Path -LiteralPath (Join-Path $runtimeRoot "knowledge_router\kaneo_cli.py"))) {
    throw "Shared Kaneo client not found under $runtimeRoot. Clone all-knowledge-platform there or set KNOWLEDGE_ROOT_PLATFORM to its checkout path."
}

# REST credentials belong to each machine, never to Git.
foreach ($name in @("KANEO_API_KEY", "CF_ACCESS_CLIENT_ID", "CF_ACCESS_CLIENT_SECRET")) {
    if (-not [Environment]::GetEnvironmentVariable($name, "Process")) {
        $value = [Environment]::GetEnvironmentVariable($name, "User")
        if (-not $value) { $value = [Environment]::GetEnvironmentVariable($name, "Machine") }
        if ($value) { [Environment]::SetEnvironmentVariable($name, $value, "Process") }
    }
}

# Client uses only the standard library; no local Kaneo server is involved.
$python = $env:KANEO_PYTHON
$pythonArgs = @()
if (-not $python) {
    $candidates = @()
    foreach ($relative in @(".conda-env\python.exe", ".venv\Scripts\python.exe", ".venv/bin/python")) {
        $candidate = Join-Path $repoRoot $relative
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            $candidates += @{ Path = $candidate; Args = @() }
        }
    }
    foreach ($name in @("py", "python3", "python")) {
        $command = Get-Command $name -ErrorAction SilentlyContinue
        if ($command) {
            $candidateArgs = @()
            if ($name -eq "py") { $candidateArgs = @("-3") }
            $candidates += @{ Path = $command.Source; Args = $candidateArgs }
        }
    }
    foreach ($candidate in $candidates) {
        $candidateArgs = $candidate.Args
        & $candidate.Path @candidateArgs -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)'
        if ($LASTEXITCODE -eq 0) {
            $python = $candidate.Path
            $pythonArgs = $candidateArgs
            break
        }
    }
}
if (-not $python) { throw "Python 3.11+ required for bundled REST client. Set KANEO_PYTHON; no local Kaneo server is needed." }
& $python @pythonArgs -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)'
if ($LASTEXITCODE -ne 0) { throw "Bundled REST client requires Python 3.11+. Set KANEO_PYTHON to compatible interpreter." }

$previousPath = $env:PYTHONPATH
# Windows PowerShell 5.1 turns each stderr line of a native command into an ErrorRecord
# when the host captures stderr; under "Stop" the first progress line would abort the
# wrapper with exit 1. The client's exit code is the only failure signal.
$previousPreference = $ErrorActionPreference
try {
    $env:PYTHONPATH = $runtimeRoot
    $ErrorActionPreference = "Continue"
    & $python @pythonArgs -m knowledge_router.kaneo_cli --repo-root $repoRoot @Arguments
    $resultCode = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $previousPreference
    $env:PYTHONPATH = $previousPath
}
exit $resultCode
