$ErrorActionPreference = "Stop"
$Root = (Resolve-Path (Join-Path $PSScriptRoot "../..")).Path
$Deploy = $PSScriptRoot
$EnvFile = Join-Path $Deploy ".env"

Write-Host "CensorShop local server — Windows 11" -ForegroundColor Cyan
try { docker version --format '{{.Server.Version}}' | Out-Null }
catch { throw "Docker Engine недоступен. Установи Docker Desktop, включи WSL2 backend и запусти Docker Desktop." }

if (-not (Test-Path $EnvFile)) {
    $bytes = New-Object byte[] 32
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
    $token = [Convert]::ToHexString($bytes).ToLowerInvariant()
    @"
MCP_HTTP_TENANT_ID=censorshop-android
MCP_HTTP_AUTH_TOKEN=$token
"@ | Set-Content -Path $EnvFile -Encoding ascii
    Write-Host "Создан локальный .env с новым токеном. Не отправляй его никому." -ForegroundColor Green
}

Push-Location $Deploy
try {
    docker compose -f docker-compose.yml config | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Проверка Docker Compose завершилась ошибкой." }
    docker compose -f docker-compose.yml up -d --build
    if ($LASTEXITCODE -ne 0) { throw "Не удалось собрать или запустить сервер." }
    Write-Host ""
    Write-Host "Контейнер запущен. Логи: docker compose -f deploy/windows/docker-compose.yml logs -f marketplace" -ForegroundColor Green
    Write-Host "MCP endpoint: http://<IP-ЭТОГО-ПК>:8000/mcp"
    Write-Host "Важно: это MCP, не REST /search. Для Android ещё нужен REST-адаптер."
    Write-Host "Не открывай порт 8000 в публичном профиле Windows Firewall."
} finally { Pop-Location }
