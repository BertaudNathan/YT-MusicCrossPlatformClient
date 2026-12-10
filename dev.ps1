<#
.SYNOPSIS
    Lance le serveur FastAPI puis compile et lance l'app Flutter sur une plateforme.

.DESCRIPTION
    1. Démarre le serveur (uv + uvicorn --reload, configuration lue dans server/.env) dans
       une fenêtre séparée, sauf s'il répond déjà sur /v1/health.
    2. Attend qu'il réponde.
    3. Lance `flutter run` en debug (hot reload) sur la plateforme demandée, Windows par
       défaut, avec l'adresse du serveur local.
    4. Arrête le serveur à la fermeture de l'app, s'il a été démarré par ce script.

.EXAMPLE
    .\dev.ps1                 # serveur + app Windows en debug
    .\dev.ps1 -Android        # premier appareil ou émulateur Android connecté
    .\dev.ps1 -Web -Release   # Chrome, build release
    .\dev.ps1 -NoServer       # app seule
#>
[CmdletBinding()]
param(
    [switch]$Windows,
    [switch]$Android,
    [switch]$Web,
    [switch]$Linux,
    [switch]$MacOS,
    [switch]$IOS,
    # Compile en mode release au lieu de debug (pas de hot reload).
    [switch]$Release,
    # Ne lance pas le serveur.
    [switch]$NoServer,
    [int]$Port = 8000
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$healthUrl = "http://127.0.0.1:$Port/v1/health"

function Get-TargetPlatform {
    $chosen = @{
        windows = $Windows; android = $Android; web = $Web
        linux = $Linux; macos = $MacOS; ios = $IOS
    }.GetEnumerator() | Where-Object { $_.Value.IsPresent } | ForEach-Object { $_.Key }
    $chosen = @($chosen)
    if ($chosen.Count -gt 1) {
        throw "Une seule plateforme à la fois (reçu : $($chosen -join ', '))."
    }
    if ($chosen.Count -eq 0) { return 'windows' }
    return $chosen[0]
}

function Assert-Command([string]$Name, [string]$Hint) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Commande '$Name' introuvable. $Hint"
    }
}

function Test-ServerHealthy {
    try {
        $response = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2
        return $response.status -eq 'ok'
    } catch {
        return $false
    }
}

function Start-DevServer {
    $serverDir = Join-Path $root 'server'
    # Journal d'accès conforme RGPD (ADR 0005) plutôt que celui d'uvicorn, qui garde l'IP.
    $arguments = @(
        'run', 'uvicorn', 'ytmusic_server.api.main:app', '--reload',
        '--no-server-header', '--no-access-log', '--log-config', 'logging.json',
        '--host', '127.0.0.1', '--port', "$Port"
    )
    if (Test-Path (Join-Path $serverDir '.env')) {
        $arguments += @('--env-file', '.env')
    } else {
        Write-Warning ("server/.env absent : la connexion Google répondra 503. Copier " +
            "server/.env.example en server/.env et y mettre le client OAuth (ADR 0003).")
    }
    # Sur Windows, Start-Process ouvre une fenêtre dédiée aux journaux du serveur.
    return Start-Process -FilePath 'uv' -ArgumentList $arguments `
        -WorkingDirectory $serverDir -PassThru
}

function Wait-ServerHealthy([System.Diagnostics.Process]$Process, [int]$TimeoutSec = 60) {
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        if (Test-ServerHealthy) { return }
        if ($Process.HasExited) {
            throw "Le serveur s'est arrêté (code $($Process.ExitCode)). Voir sa fenêtre."
        }
        Start-Sleep -Milliseconds 500
    }
    throw "Le serveur ne répond pas sur $healthUrl après $TimeoutSec s."
}

function Stop-ProcessTree([System.Diagnostics.Process]$Process) {
    if ($null -eq $Process -or $Process.HasExited) { return }
    # uvicorn --reload lance des processus enfants : on arrête tout l'arbre.
    if ($env:OS -eq 'Windows_NT') {
        & taskkill.exe /PID $Process.Id /T /F | Out-Null
    } else {
        Stop-Process -Id $Process.Id -Force
    }
}

function Get-MobileDeviceId([string]$Platform) {
    $devices = flutter devices --machine | ConvertFrom-Json
    $match = $devices | Where-Object { $_.targetPlatform -like "$Platform*" } |
        Select-Object -First 1
    if ($null -eq $match) {
        throw ("Aucun appareil $Platform connecté. Branchez un appareil ou lancez un " +
            "émulateur : flutter emulators, puis flutter emulators --launch <id>.")
    }
    return $match.id
}

function Get-DeviceId([string]$Platform) {
    switch ($Platform) {
        'web' { return 'chrome' }
        { $_ -in 'android', 'ios' } { return Get-MobileDeviceId $Platform }
        default { return $Platform }
    }
}

function Invoke-FlutterRun([string]$Platform) {
    $device = Get-DeviceId $Platform
    # Valeur par défaut de l'app : http://127.0.0.1:8000 (api_client.dart).
    $arguments = @('run', '-d', $device, "--dart-define=API_BASE_URL=http://127.0.0.1:$Port")
    if ($Release) { $arguments += '--release' }
    Write-Host "Lancement de l'app ($Platform, appareil '$device')..." -ForegroundColor Cyan
    Push-Location (Join-Path $root 'app')
    try {
        & flutter @arguments
        if ($LASTEXITCODE -ne 0) { throw "flutter run a échoué (code $LASTEXITCODE)." }
    } finally {
        Pop-Location
    }
}

function Start-ServerIfNeeded {
    if ($NoServer) { return $null }
    if (Test-ServerHealthy) {
        Write-Host "Serveur déjà actif sur le port $Port : réutilisé." -ForegroundColor Yellow
        return $null
    }
    Assert-Command 'uv' 'Installer uv : https://docs.astral.sh/uv/'
    Write-Host "Démarrage du serveur sur le port $Port..." -ForegroundColor Cyan
    $process = Start-DevServer
    Wait-ServerHealthy $process
    Write-Host "Serveur prêt : http://127.0.0.1:$Port (journaux dans sa fenêtre)" -ForegroundColor Green
    return $process
}

$platform = Get-TargetPlatform
Assert-Command 'flutter' 'Installer Flutter (stable) et l''ajouter au PATH.'
$server = $null
try {
    $server = Start-ServerIfNeeded
    Invoke-FlutterRun $platform
} finally {
    if ($null -ne $server) {
        Write-Host 'Arrêt du serveur...' -ForegroundColor Cyan
        Stop-ProcessTree $server
    }
}
