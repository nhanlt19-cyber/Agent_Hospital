# Script PowerShell để thêm test_ollama_connection.py vào Git

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Kiểm tra và thêm file vào Git" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Kiểm tra file có tồn tại không
if (Test-Path "test_ollama_connection.py") {
    Write-Host "✓ File test_ollama_connection.py tồn tại" -ForegroundColor Green
} else {
    Write-Host "✗ File test_ollama_connection.py không tồn tại!" -ForegroundColor Red
    exit 1
}

# Kiểm tra có phải git repository không
try {
    $gitStatus = git status 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Đây không phải là git repository!" -ForegroundColor Red
        Write-Host "Chạy: git init" -ForegroundColor Yellow
        exit 1
    }
    Write-Host "✓ Đây là git repository" -ForegroundColor Green
} catch {
    Write-Host "✗ Lỗi khi kiểm tra git: $_" -ForegroundColor Red
    exit 1
}

# Kiểm tra file có bị ignore không
$ignoreCheck = git check-ignore -v test_ollama_connection.py 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "⚠ File đang bị ignore bởi .gitignore" -ForegroundColor Yellow
    Write-Host "  Rule: $ignoreCheck" -ForegroundColor Yellow
    Write-Host "  Cần thêm exception vào .gitignore: !test_ollama_connection.py" -ForegroundColor Yellow
} else {
    Write-Host "✓ File không bị ignore" -ForegroundColor Green
}

# Kiểm tra trạng thái file
Write-Host "`nKiểm tra trạng thái file:" -ForegroundColor Cyan
git status --porcelain test_ollama_connection.py

# Add file vào git
Write-Host "`nThêm file vào git..." -ForegroundColor Cyan
git add test_ollama_connection.py

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ File đã được add vào git" -ForegroundColor Green
    
    # Kiểm tra lại trạng thái
    Write-Host "`nTrạng thái sau khi add:" -ForegroundColor Cyan
    git status test_ollama_connection.py
    
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "Bước tiếp theo:" -ForegroundColor Yellow
    Write-Host "1. Commit: git commit -m 'Add test_ollama_connection.py'" -ForegroundColor White
    Write-Host "2. Push: git push origin main" -ForegroundColor White
    Write-Host "========================================" -ForegroundColor Cyan
} else {
    Write-Host "✗ Lỗi khi add file vào git" -ForegroundColor Red
    exit 1
}

