#!/bin/bash

# Script bash để thêm test_ollama_connection.py vào Git

echo "========================================"
echo "Kiểm tra và thêm file vào Git"
echo "========================================"

# Kiểm tra file có tồn tại không
if [ -f "test_ollama_connection.py" ]; then
    echo "✓ File test_ollama_connection.py tồn tại"
else
    echo "✗ File test_ollama_connection.py không tồn tại!"
    exit 1
fi

# Kiểm tra có phải git repository không
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "✗ Đây không phải là git repository!"
    echo "Chạy: git init"
    exit 1
fi
echo "✓ Đây là git repository"

# Kiểm tra file có bị ignore không
if git check-ignore -v test_ollama_connection.py > /dev/null 2>&1; then
    echo "⚠ File đang bị ignore bởi .gitignore"
    echo "  Rule: $(git check-ignore -v test_ollama_connection.py)"
    echo "  Cần thêm exception vào .gitignore: !test_ollama_connection.py"
else
    echo "✓ File không bị ignore"
fi

# Kiểm tra trạng thái file
echo ""
echo "Kiểm tra trạng thái file:"
git status --porcelain test_ollama_connection.py

# Add file vào git
echo ""
echo "Thêm file vào git..."
git add test_ollama_connection.py

if [ $? -eq 0 ]; then
    echo "✓ File đã được add vào git"
    
    # Kiểm tra lại trạng thái
    echo ""
    echo "Trạng thái sau khi add:"
    git status test_ollama_connection.py
    
    echo ""
    echo "========================================"
    echo "Bước tiếp theo:"
    echo "1. Commit: git commit -m 'Add test_ollama_connection.py'"
    echo "2. Push: git push origin main"
    echo "========================================"
else
    echo "✗ Lỗi khi add file vào git"
    exit 1
fi

