<#
.SYNOPSIS
    Start Library Manager in a local Docker container (development mode).
.DESCRIPTION
    Builds the Docker image from the local source, prompts for your
    audiobooks folder, and runs the container with persistent data storage.
    Press Ctrl+C to stop the container.
.PARAMETER AudiobooksPath
    Optional: path to your audiobooks folder. If omitted, you'll be prompted.
.EXAMPLE
    .\scripts\start-dev.ps1
    .\scripts\start-dev.ps1 -AudiobooksPath "D:\Media\Audiobooks"
#>

param (
    [string]$AudiobooksPath = ""
)

$ErrorActionPreference = "Stop"
$ROOT_DIR = Resolve-Path "$PSScriptRoot\.."

# --- Check Docker ---
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Error "Docker not found. Please install Docker Desktop from https://www.docker.com/products/docker-desktop/"
    exit 1
}

& {
    $result = docker info --format "{{.OperatingSystem}}" 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $result) {
        Write-Error "Docker daemon is not running. Please start Docker Desktop and try again."
        exit 1
    }
    Write-Host "âœ“ Docker is running ($($result.Trim()))" -ForegroundColor Green
}

# --- Get audiobooks path ---
if (-not $AudiobooksPath) {
    $AudiobooksPath = Join-Path $ROOT_DIR "tmp" "Audiobooks"
    Write-Host "Using default audiobooks path: $AudiobooksPath" -ForegroundColor Cyan
}

$AudiobooksPath = $AudiobooksPath.Trim('"').Trim("'").Trim()

if (-not (Test-Path $AudiobooksPath -PathType Container)) {
    Write-Host "Creating audiobooks directory: $AudiobooksPath" -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $AudiobooksPath -Force | Out-Null
}

$AudiobooksPath = Resolve-Path $AudiobooksPath

# --- Ensure data directory ---
$DataDir = Join-Path $ROOT_DIR "data"
if (-not (Test-Path $DataDir)) {
    New-Item -ItemType Directory -Path $DataDir | Out-Null
    Write-Host "âœ“ Created data directory: $DataDir" -ForegroundColor Green
}

# --- Build image ---
Write-Host ""
Write-Host "â•â•â• Building Docker image (library-manager:dev) â•â•â•" -ForegroundColor Cyan
Write-Host ""

docker build -t library-manager:dev "$ROOT_DIR"
if ($LASTEXITCODE -ne 0) {
    Write-Error "Docker build failed."
    exit 1
}

# --- Clean up old container if exists ---
$old = docker ps -aq --filter "name=library-manager-dev" 2>&1
if ($old) {
    Write-Host "Removing old container..." -ForegroundColor Yellow
    docker rm -f library-manager-dev 2>&1 | Out-Null
}

# --- Run container ---
Write-Host ""
Write-Host "â•â•â• Starting container â•â•â•" -ForegroundColor Cyan
Write-Host "  Audiobooks: $AudiobooksPath  â†’  /audiobooks" -ForegroundColor Gray
Write-Host "  Data:        $DataDir  â†’  /data" -ForegroundColor Gray
Write-Host "  Web UI:      http://localhost:5757" -ForegroundColor Gray
Write-Host "  Press Ctrl+C to stop." -ForegroundColor Gray
Write-Host ""

docker run --rm --name library-manager-dev `
    -p 5757:5757 `
    -v "${AudiobooksPath}:/audiobooks" `
    -v "${DataDir}:/data" `
    -e TZ=America/Chicago `
    library-manager:dev

# --- On stop ---
Write-Host ""
Write-Host "Container stopped." -ForegroundColor Yellow
