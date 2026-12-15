param(
    [Parameter(Mandatory=$true)][string]$Servidor,
    [Parameter(Mandatory=$true)][string]$Usuario
)
$ErrorActionPreference = 'Stop'
if ($Servidor -notmatch '^[a-zA-Z0-9][a-zA-Z0-9.-]*$' -or $Usuario -notmatch '^[a-zA-Z0-9_][a-zA-Z0-9_.-]*$') {
    throw 'Servidor o usuario invalido; usa un hostname o IPv4 y un usuario SSH.'
}
$project = Split-Path -Parent $PSScriptRoot
$dir = Join-Path $project 'evidencias'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$file = Join-Path $dir ('ssh-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.txt')
ssh -o ConnectTimeout=15 "$Usuario@$Servidor" 'set -e; date -Is; uname -a; cat /etc/os-release; docker --version; docker compose version' 2>&1 | Tee-Object -FilePath $file
if ($LASTEXITCODE -ne 0) { throw 'No se completo la evidencia SSH.' }
