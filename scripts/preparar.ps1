$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$envPath = Join-Path $project '.env'
if (Test-Path -LiteralPath $envPath) {
    Write-Host '.env ya existe; se conserva.'
    exit 0
}
function New-LocalSecret {
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    return ([BitConverter]::ToString($bytes)).Replace('-', '').ToLowerInvariant()
}
$lines = @(
    "POSTGRES_PASSWORD=$(New-LocalSecret)"
    "PGADMIN_PASSWORD=$(New-LocalSecret)"
    "MECAGEST_TEST_PASSWORD=$(New-LocalSecret)"
    'PGADMIN_EMAIL=admin@example.com'
    'POSTGRES_PORT=5432'
    'PGADMIN_PORT=5050'
)
[IO.File]::WriteAllLines($envPath, $lines, (New-Object Text.UTF8Encoding($false)))
Write-Host '.env creado con claves aleatorias. No lo publiques.'
