# Hướng Dẫn Triển Khai Dự Án AI Hospital với Ollama

## Tổng Quan

Dự án này đã được cập nhật để sử dụng Ollama thay vì OpenAI API. Ollama server được cài đặt trên máy Ubuntu với IP `10.0.12.81` và model `llama3.1:latest`.

## Yêu Cầu Hệ Thống

- Python 3.7+
- Ollama server đã cài đặt và chạy trên máy Ubuntu (IP: 10.0.12.81, Port: 11434)
- Model `llama3.1:latest` đã được tải về trên Ollama server
- Kết nối mạng giữa máy laptop và máy Ubuntu server

## Các Bước Triển Khai

### Bước 1: Kiểm Tra Ollama Server

Trên máy Ubuntu server (10.0.12.81), kiểm tra Ollama đang chạy:

```bash
# Kiểm tra Ollama service
sudo systemctl status ollama

# Hoặc kiểm tra port 11434
curl http://localhost:11434/api/tags
```

Đảm bảo Ollama đang lắng nghe trên tất cả interfaces (0.0.0.0) hoặc ít nhất là trên IP 10.0.12.81:

```bash
# Kiểm tra Ollama có thể truy cập từ bên ngoài
# Từ máy laptop, chạy:
curl http://10.0.12.81:11434/api/tags
```

Nếu không truy cập được, cấu hình Ollama để lắng nghe trên tất cả interfaces:

```bash
# Trên máy Ubuntu server
export OLLAMA_HOST=0.0.0.0:11434
# Hoặc thêm vào ~/.bashrc hoặc ~/.zshrc
echo 'export OLLAMA_HOST=0.0.0.0:11434' >> ~/.bashrc
source ~/.bashrc

# Khởi động lại Ollama
sudo systemctl restart ollama
```

### Bước 2: Cài Đặt Dependencies

Trên máy laptop (hoặc máy sẽ chạy ứng dụng):

```bash
# Clone hoặc tải dự án về
cd Agent_Hospital

# Tạo virtual environment (khuyến nghị)
python -m venv venv

# Kích hoạt virtual environment
# Trên Windows:
venv\Scripts\activate
# Trên Linux/Mac:
source venv/bin/activate

# Cài đặt các thư viện cần thiết
pip install -r requirements.txt
```

### Bước 3: Kiểm Tra Kết Nối Đến Ollama

Từ máy laptop, kiểm tra có thể kết nối đến Ollama server:

```bash
# Kiểm tra kết nối
curl http://10.0.12.81:11434/api/tags

# Hoặc test với Python
python -c "import requests; r = requests.get('http://10.0.12.81:11434/api/tags'); print(r.json())"
```

### Bước 4: Chạy Dự Án

#### Cách 1: Sử dụng Script (Linux/Mac)

```bash
cd src
chmod +x scripts/run_ollama.sh
bash scripts/run_ollama.sh
```

#### Cách 2: Chạy Trực Tiếp với Python

```bash
cd src

python run.py \
    --scenario Scenario.Consultation \
    --patient_database ./data/patients.json \
    --doctor Agent.Doctor.Ollama \
    --doctor_ollama_api_base http://10.0.12.81:11434 \
    --doctor_ollama_model_name llama3.1:latest \
    --doctor_temperature 0.0 \
    --doctor_max_tokens 2048 \
    --patient Agent.Patient.Ollama \
    --patient_ollama_api_base http://10.0.12.81:11434 \
    --patient_ollama_model_name llama3.1:latest \
    --patient_temperature 0.0 \
    --patient_max_tokens 2048 \
    --reporter Agent.Reporter.Ollama \
    --reporter_ollama_api_base http://10.0.12.81:11434 \
    --reporter_ollama_model_name llama3.1:latest \
    --reporter_temperature 0.0 \
    --reporter_max_tokens 2048 \
    --save_path ./outputs/dialog_history_ollama/dialog_history_ollama.jsonl \
    --max_conversation_turn 10
```

#### Cách 3: Chạy với Collaborative Consultation (Nhiều bác sĩ)

```bash
cd src

python run.py \
    --scenario Scenario.CollaborativeConsultation \
    --patient_database ./data/patients.json \
    --doctor_database ./data/collaborative_doctors/doctors.json \
    --host Agent.Host.Ollama \
    --host_ollama_api_base http://10.0.12.81:11434 \
    --host_ollama_model_name llama3.1:latest \
    --save_path ./outputs/collaboration_history_ollama/collaboration_history.jsonl \
    --max_conversation_turn 10 \
    --max_attempt_vote 3
```

**Lưu ý:** Cần cập nhật file `./data/collaborative_doctors/doctors.json` để sử dụng `Agent.Doctor.Ollama` thay vì `Agent.Doctor.GPT`.

### Bước 5: Chạy Web Interface (Gradio)

Để chạy giao diện web có thể truy cập từ IP:

```bash
cd src

python app.py
```

Ứng dụng sẽ chạy trên `http://0.0.0.0:7860`. Từ máy laptop, truy cập:
- Nếu chạy trên cùng máy: `http://localhost:7860`
- Nếu chạy trên server khác: `http://<IP_SERVER>:7860`

## Cấu Hình Nâng Cao

### Thay Đổi IP và Port Ollama

Nếu Ollama chạy trên IP/port khác, cập nhật trong các tham số:

```bash
--doctor_ollama_api_base http://<IP>:<PORT>
--patient_ollama_api_base http://<IP>:<PORT>
--reporter_ollama_api_base http://<IP>:<PORT>
--host_ollama_api_base http://<IP>:<PORT>
```

### Thay Đổi Model

Nếu muốn sử dụng model khác:

```bash
--doctor_ollama_model_name <model_name>
--patient_ollama_model_name <model_name>
--reporter_ollama_model_name <model_name>
--host_ollama_model_name <model_name>
```

### Sử Dụng Biến Môi Trường

Có thể đặt các giá trị mặc định qua biến môi trường:

```bash
# Windows PowerShell
$env:OLLAMA_API_BASE="http://10.0.12.81:11434"
$env:OLLAMA_MODEL_NAME="llama3.1:latest"

# Linux/Mac
export OLLAMA_API_BASE=http://10.0.12.81:11434
export OLLAMA_MODEL_NAME=llama3.1:latest
```

Sau đó chạy script mà không cần chỉ định các tham số này.

## Xử Lý Lỗi Thường Gặp

### Lỗi: Connection Refused

**Nguyên nhân:** Ollama server không lắng nghe trên interface công khai hoặc firewall chặn.

**Giải pháp:**
1. Kiểm tra Ollama đang chạy: `sudo systemctl status ollama`
2. Cấu hình Ollama lắng nghe trên 0.0.0.0: `export OLLAMA_HOST=0.0.0.0:11434`
3. Kiểm tra firewall: `sudo ufw allow 11434/tcp`

### Lỗi: Model Not Found

**Nguyên nhân:** Model chưa được tải về trên Ollama server.

**Giải pháp:**
```bash
# Trên máy Ubuntu server
ollama pull llama3.1:latest
```

### Lỗi: Timeout

**Nguyên nhân:** Model xử lý chậm hoặc kết nối mạng không ổn định.

**Giải pháp:**
1. Tăng timeout trong code (đã được set mặc định 300s)
2. Kiểm tra tốc độ mạng giữa laptop và server
3. Giảm `max_tokens` để giảm thời gian xử lý

### Lỗi: Module Not Found

**Nguyên nhân:** Thiếu thư viện Python.

**Giải pháp:**
```bash
pip install -r requirements.txt
```

## Cấu Trúc File Đã Thay Đổi

1. **src/engine/ollama.py** - Engine mới cho Ollama
2. **src/agents/doctor.py** - Thêm `Agent.Doctor.Ollama`
3. **src/agents/host.py** - Thêm `Agent.Host.Ollama`
4. **src/agents/reporter.py** - Thêm `Agent.Reporter.Ollama`
5. **src/agents/patient.py** - Thêm `Agent.Patient.Ollama`
6. **src/app.py** - Cập nhật để cho phép truy cập từ IP bên ngoài
7. **requirements.txt** - Thêm thư viện `requests`
8. **src/scripts/run_ollama.sh** - Script mẫu để chạy với Ollama

## Kiểm Tra Kết Quả

Sau khi chạy, kết quả sẽ được lưu tại:
- `./src/outputs/dialog_history_ollama/dialog_history_ollama.jsonl` (cho Consultation)
- `./src/outputs/collaboration_history_ollama/collaboration_history.jsonl` (cho Collaborative Consultation)

## Hỗ Trợ

Nếu gặp vấn đề, kiểm tra:
1. Logs của Ollama server: `journalctl -u ollama -f`
2. Logs của ứng dụng Python
3. Kết nối mạng giữa các máy

## Ghi Chú

- Model `llama3.1:latest` có thể tốn nhiều tài nguyên. Đảm bảo server có đủ RAM và GPU (nếu có).
- Thời gian xử lý có thể chậm hơn so với OpenAI API do phụ thuộc vào phần cứng server.
- Để tăng tốc độ, có thể sử dụng GPU với Ollama: `OLLAMA_NUM_GPU=1 ollama serve`

