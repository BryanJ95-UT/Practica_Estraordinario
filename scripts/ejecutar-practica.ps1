param([switch]$SoloPruebas)
$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
$transcriptStarted = $false
try {
    New-Item -ItemType Directory -Path evidencias -Force | Out-Null
    $evidence = Join-Path (Get-Location) ('evidencias/practica-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.txt')
    Start-Transcript -Path $evidence | Out-Null
    $transcriptStarted = $true
    $files = @()
    if (-not $SoloPruebas) {
        $files += '/casos/21_caso_a.sql','/casos/22_caso_b.sql','/casos/23_caso_c.sql'
        # Evita duplicar las demostraciones; la opción SoloPruebas permite repetir validaciones.
        $count = docker compose exec -T postgres psql -U mecagest_owner -d mecagest -Atc 'SELECT count(*) FROM taller.cita;'
        if ($LASTEXITCODE -ne 0) { throw 'No se pudo consultar PostgreSQL.' }
        if ([int]($count | Select-Object -Last 1) -ne 0) { throw 'Ya hay citas. Usa -SoloPruebas si los casos ya se ejecutaron. No se borran datos.' }
    }
    $files += '/tests/01_integridad.sql','/tests/02_permisos.sql','/consultas/evidencias.sql'
    foreach ($file in $files) {
        Write-Host "Ejecutando $file"
        docker compose exec -T postgres psql -U mecagest_owner -d mecagest -v ON_ERROR_STOP=1 -f $file
        if ($LASTEXITCODE -ne 0) { throw "Fallo en $file. Revisa la evidencia antes de continuar." }
    }
    # Una conexión TCP como cliente comprueba la autenticación, sin imprimir la clave.
    docker compose exec -T postgres sh -c 'PGPASSWORD="$MECAGEST_TEST_PASSWORD" psql -h 127.0.0.1 -U demo_cliente -d mecagest -v ON_ERROR_STOP=1 -c "SELECT current_user, count(*) FROM taller.servicio;"'
    if ($LASTEXITCODE -ne 0) { throw 'Fallo de autenticacion TCP como demo_cliente.' }
    docker compose exec -T postgres sh -c 'PGPASSWORD="$MECAGEST_TEST_PASSWORD" psql -h 127.0.0.1 -U demo_cliente -d mecagest -v ON_ERROR_STOP=1 -c "UPDATE taller.inventario_refaccion SET existencias=0;"'
    if ($LASTEXITCODE -ne 1) { throw 'No se obtuvo la denegacion esperada al cliente (psql exit 1).' }
    Write-Host 'OK: autenticacion TCP y denegacion al cliente. El error de permisos anterior es intencional.'
    Write-Host "Evidencia guardada en $evidence"
} finally {
    if ($transcriptStarted) { Stop-Transcript | Out-Null }
    Pop-Location
}
