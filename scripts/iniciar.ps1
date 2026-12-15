$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    & "$PSScriptRoot/preparar.ps1"
    docker compose config --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Configuracion Compose invalida.' }
    docker compose up -d --wait
    if ($LASTEXITCODE -ne 0) { throw 'No fue posible iniciar los servicios. Revisa Docker Desktop.' }
    docker compose exec -T postgres psql -U mecagest_owner -d mecagest -v ON_ERROR_STOP=1 -c 'SELECT version(); SELECT count(*) AS tablas FROM information_schema.tables WHERE table_schema=''taller'' AND table_type=''BASE TABLE'';'
    if ($LASTEXITCODE -ne 0) { throw 'La inicializacion SQL no termino correctamente. Revisa docker compose logs postgres.' }
    Write-Host 'pgAdmin disponible en http://localhost:5050 (salvo cambio en .env).'
} finally { Pop-Location }
