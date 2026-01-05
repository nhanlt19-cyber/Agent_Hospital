# Quick Start - Chạy trên Ubuntu (Ollama Server)

Hướng dẫn nhanh để chạy dự án trên máy Ubuntu đang chạy Ollama.

## Bước 1: Kiểm tra Ollama

```bash
# Kiểm tra Ollama đang chạy
sudo systemctl status ollama

# Kiểm tra model
ollama list

# Nếu chưa có model, tải về
ollama pull llama3.1:latest
```

## Bước 2: Cài đặt Python và dependencies

```bash
# Cài đặt Python và pip (nếu chưa có)
sudo apt update
sudo apt install python3 python3-pip python3-venv -y

# Tạo virtual environment
python3 -m venv venv
source venv/bin/activate

# Cài đặt thư viện
pip install --upgrade pip
pip install -r requirements.txt
```

## Bước 3: Kiểm tra kết nối

```bash
python3 test_ollama_connection.py
```

## Bước 4: Chạy dự án

```bash
cd src
chmod +x scripts/run_ollama_ubuntu.sh
bash scripts/run_ollama_ubuntu.sh
```

Hoặc chạy trực tiếp:

```bash
cd src

python3 run.py \
    --scenario Scenario.Consultation \
    --patient_database ./data/patients.json \
    --doctor Agent.Doctor.Ollama \
    --doctor_ollama_api_base http://localhost:11434 \
    --doctor_ollama_model_name llama3.1:latest \
    --patient Agent.Patient.Ollama \
    --patient_ollama_api_base http://localhost:11434 \
    --patient_ollama_model_name llama3.1:latest \
    --reporter Agent.Reporter.Ollama \
    --reporter_ollama_api_base http://localhost:11434 \
    --reporter_ollama_model_name llama3.1:latest \
    --save_path ./outputs/dialog_history_ollama/dialog_history_ollama.jsonl \
    --max_conversation_turn 10
```

## Chạy Web Interface

```bash
cd src
python3 app.py
```

Truy cập: `http://localhost:7860`

## Xem kết quả

```bash
cat src/outputs/dialog_history_ollama/dialog_history_ollama.jsonl
```

## Xem hướng dẫn chi tiết

Xem file [HUONG_DAN_CAI_DAT_UBUNTU.md](HUONG_DAN_CAI_DAT_UBUNTU.md) để biết thêm chi tiết.

