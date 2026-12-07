Write-Host "Starting AegisZT Zero Trust Network Security Demo..." -ForegroundColor Cyan

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendPy = Join-Path $root "backend\.venv\Scripts\python.exe"

if (-not (Test-Path $backendPy)) {
    Write-Error "Backend virtual environment not found at $backendPy"
    exit 1
}

Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$root\backend'; & '$backendPy' -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$root\frontend'; npm run dev"

Write-Host ""
Write-Host "Backend API & Swagger Docs : http://127.0.0.1:8000/docs" -ForegroundColor Green
Write-Host "Frontend Dashboard         : http://127.0.0.1:5173" -ForegroundColor Green
