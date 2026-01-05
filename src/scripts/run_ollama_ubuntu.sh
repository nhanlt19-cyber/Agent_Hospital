#!/bin/bash

# Script để chạy dự án với Ollama trên Ubuntu
# Ollama server: localhost:11434
# Model: llama3.1:latest

echo "=========================================="
echo "Chạy dự án AI Hospital với Ollama"
echo "=========================================="

# Lấy đường dẫn thư mục script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."

# Kiểm tra virtual environment
if [ ! -d "../venv" ]; then
    echo "⚠ Cảnh báo: Virtual environment chưa được tạo"
    echo "Chạy: python3 -m venv venv && source venv/bin/activate"
    exit 1
fi

# Kích hoạt virtual environment
source ../venv/bin/activate

# Kiểm tra Ollama đang chạy
echo "Kiểm tra Ollama server..."
if ! curl -s http://localhost:11434/api/tags > /dev/null; then
    echo "✗ Lỗi: Không thể kết nối đến Ollama server"
    echo "Kiểm tra: sudo systemctl status ollama"
    exit 1
fi
echo "✓ Ollama server đang chạy"

# Kiểm tra model
echo "Kiểm tra model llama3.1:latest..."
if ! ollama list | grep -q "llama3.1:latest"; then
    echo "⚠ Cảnh báo: Model llama3.1:latest chưa được tải"
    echo "Chạy: ollama pull llama3.1:latest"
    read -p "Bạn có muốn tải model ngay bây giờ? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        ollama pull llama3.1:latest
    else
        echo "Vui lòng tải model trước khi tiếp tục"
        exit 1
    fi
fi
echo "✓ Model đã sẵn sàng"

# Tạo thư mục output nếu chưa có
mkdir -p outputs/dialog_history_ollama
mkdir -p outputs/collaboration_history_ollama

# Chạy consultation scenario với Ollama
echo ""
echo "Bắt đầu chạy dự án..."
echo "=========================================="

python3 run.py \
    --scenario Scenario.Consultation \
    --patient_database ./data/patients.json \
    --doctor Agent.Doctor.Ollama \
    --doctor_ollama_api_base http://localhost:11434 \
    --doctor_ollama_model_name llama3.1:latest \
    --doctor_temperature 0.0 \
    --doctor_max_tokens 2048 \
    --patient Agent.Patient.Ollama \
    --patient_ollama_api_base http://localhost:11434 \
    --patient_ollama_model_name llama3.1:latest \
    --patient_temperature 0.0 \
    --patient_max_tokens 2048 \
    --reporter Agent.Reporter.Ollama \
    --reporter_ollama_api_base http://localhost:11434 \
    --reporter_ollama_model_name llama3.1:latest \
    --reporter_temperature 0.0 \
    --reporter_max_tokens 2048 \
    --save_path ./outputs/dialog_history_ollama/dialog_history_ollama.jsonl \
    --max_conversation_turn 10

echo ""
echo "=========================================="
echo "Hoàn tất!"
echo "Kết quả được lưu tại: ./outputs/dialog_history_ollama/dialog_history_ollama.jsonl"
echo "=========================================="

