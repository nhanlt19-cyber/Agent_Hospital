# Hướng Dẫn Cài Đặt và Chạy Dự Án trên Ubuntu (Ollama Server)

## Tổng Quan

Hướng dẫn này sẽ giúp bạn cài đặt và chạy dự án AI Hospital trên chính máy Ubuntu đang chạy Ollama server.

## Yêu Cầu

- Ubuntu 18.04+ hoặc tương đương
- Python 3.7+
- Ollama đã được cài đặt và đang chạy
- Model `llama3.1:latest` đã được tải về

## Các Bước Cài Đặt

### Bước 1: Kiểm Tra Ollama

Kiểm tra Ollama đã được cài đặt và đang chạy:

```bash
# Kiểm tra Ollama service
sudo systemctl status ollama

# Kiểm tra Ollama API
curl http://localhost:11434/api/tags

# Kiểm tra model đã được tải
ollama list
```

Nếu chưa có model `llama3.1:latest`, tải về:

```bash
ollama pull llama3.1:latest
```

### Bước 2: Cài Đặt Python và pip

```bash
# Cập nhật package list
sudo apt update

# Cài đặt Python 3 và pip (nếu chưa có)
sudo apt install python3 python3-pip python3-venv -y

# Kiểm tra phiên bản
python3 --version
pip3 --version
```

### Bước 3: Clone/Tải Dự Án

```bash
# Nếu có Git
git clone <repository_url>
cd Agent_Hospital

# Hoặc giải nén file nếu tải về dạng ZIP
# unzip Agent_Hospital.zip
# cd Agent_Hospital
```

### Bước 4: Tạo Virtual Environment

```bash
# Tạo virtual environment
python3 -m venv venv

# Kích hoạt virtual environment
source venv/bin/activate

# Bạn sẽ thấy (venv) ở đầu dòng lệnh
```

### Bước 5: Cài Đặt Dependencies

```bash
# Cài đặt các thư viện cần thiết
pip install --upgrade pip
pip install -r requirements.txt
```

Nếu gặp lỗi với một số package, có thể cần cài đặt thêm:

```bash
# Cài đặt các dependencies hệ thống
sudo apt install python3-dev build-essential -y

# Nếu cần fuzzywuzzy
sudo apt install python3-levenshtein -y
```

### Bước 6: Kiểm Tra Kết Nối Ollama

```bash
# Chạy script kiểm tra
python3 test_ollama_connection.py
```

Script sẽ kiểm tra:
- Kết nối đến Ollama API
- Model có sẵn
- Test chat API

### Bước 7: Tạo Thư Mục Output

```bash
cd src
mkdir -p outputs/dialog_history_ollama
mkdir -p outputs/collaboration_history_ollama
```

## Chạy Dự Án

### Cách 1: Sử dụng Script (Khuyến nghị)

```bash
cd src
chmod +x scripts/run_ollama_ubuntu.sh
bash scripts/run_ollama_ubuntu.sh
```

### Cách 2: Chạy Trực Tiếp với Python

#### Chạy Consultation Scenario (1 bác sĩ):

```bash
cd src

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
```

#### Chạy với Parallel Processing (Nhanh hơn):

```bash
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
    --max_conversation_turn 10 \
    --parallel \
    --max_workers 4
```

#### Chạy Collaborative Consultation (Nhiều bác sĩ):

Trước tiên, cần cập nhật file `./data/collaborative_doctors/doctors.json` để sử dụng Ollama:

```bash
# Xem file hiện tại
cat ./data/collaborative_doctors/doctors.json
```

Sau đó chạy:

```bash
python3 run.py \
    --scenario Scenario.CollaborativeConsultation \
    --patient_database ./data/patients.json \
    --doctor_database ./data/collaborative_doctors/doctors.json \
    --host Agent.Host.Ollama \
    --host_ollama_api_base http://localhost:11434 \
    --host_ollama_model_name llama3.1:latest \
    --patient Agent.Patient.Ollama \
    --patient_ollama_api_base http://localhost:11434 \
    --patient_ollama_model_name llama3.1:latest \
    --reporter Agent.Reporter.Ollama \
    --reporter_ollama_api_base http://localhost:11434 \
    --reporter_ollama_model_name llama3.1:latest \
    --save_path ./outputs/collaboration_history_ollama/collaboration_history.jsonl \
    --max_conversation_turn 10 \
    --max_attempt_vote 3
```

### Cách 3: Chạy Web Interface (Gradio)

```bash
cd src

python3 app.py
```

Sau đó truy cập:
- Local: `http://localhost:7860`
- Từ máy khác trong cùng mạng: `http://<IP_UBUNTU>:7860`

Để cho phép truy cập từ bên ngoài, có thể chỉ định IP:

```bash
# Chạy trên IP cụ thể
python3 -c "import gradio as gr; demo = gr.Blocks(); demo.launch(server_name='0.0.0.0', server_port=7860)"
```

Hoặc chỉnh sửa `app.py` để thay đổi cấu hình.

## Chạy Nền (Background)

Để chạy dự án ở chế độ nền:

```bash
# Sử dụng nohup
nohup python3 run.py [các tham số] > output.log 2>&1 &

# Hoặc sử dụng screen
screen -S ai_hospital
python3 run.py [các tham số]
# Nhấn Ctrl+A sau đó D để detach
# Để attach lại: screen -r ai_hospital

# Hoặc sử dụng tmux
tmux new -s ai_hospital
python3 run.py [các tham số]
# Nhấn Ctrl+B sau đó D để detach
# Để attach lại: tmux attach -t ai_hospital
```

## Tạo Systemd Service (Tùy chọn)

Để chạy tự động khi khởi động hệ thống:

```bash
sudo nano /etc/systemd/system/ai-hospital.service
```

Thêm nội dung:

```ini
[Unit]
Description=AI Hospital Service
After=network.target ollama.service

[Service]
Type=simple
User=your_username
WorkingDirectory=/path/to/Agent_Hospital/src
Environment="PATH=/path/to/Agent_Hospital/venv/bin"
ExecStart=/path/to/Agent_Hospital/venv/bin/python3 run.py \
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
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Kích hoạt service:

```bash
sudo systemctl daemon-reload
sudo systemctl enable ai-hospital.service
sudo systemctl start ai-hospital.service
sudo systemctl status ai-hospital.service
```

## Xử Lý Lỗi Thường Gặp

### Lỗi: ModuleNotFoundError

```bash
# Đảm bảo virtual environment đã được kích hoạt
source venv/bin/activate

# Cài đặt lại dependencies
pip install -r requirements.txt
```

### Lỗi: Permission Denied

```bash
# Cấp quyền thực thi cho scripts
chmod +x scripts/*.sh
chmod +x test_ollama_connection.py
```

### Lỗi: Ollama Connection Refused

```bash
# Kiểm tra Ollama đang chạy
sudo systemctl status ollama

# Khởi động lại Ollama nếu cần
sudo systemctl restart ollama

# Kiểm tra port
sudo netstat -tlnp | grep 11434
```

### Lỗi: Out of Memory

Nếu gặp lỗi hết RAM:

```bash
# Giảm số lượng workers
--max_workers 2

# Hoặc giảm max_tokens
--doctor_max_tokens 1024
--patient_max_tokens 1024
--reporter_max_tokens 1024
```

### Lỗi: Model Not Found

```bash
# Tải lại model
ollama pull llama3.1:latest

# Kiểm tra model đã được tải
ollama list
```

## Tối Ưu Hiệu Suất

### Sử dụng GPU (Nếu có)

```bash
# Kiểm tra GPU
nvidia-smi

# Cấu hình Ollama sử dụng GPU
export OLLAMA_NUM_GPU=1
sudo systemctl restart ollama
```

### Giảm Tải cho CPU

```bash
# Giảm số lượng workers
--max_workers 2

# Giảm max_tokens để giảm thời gian xử lý
--doctor_max_tokens 1024
```

### Monitoring

```bash
# Xem log của Ollama
sudo journalctl -u ollama -f

# Xem sử dụng tài nguyên
htop
# hoặc
top
```

## Kiểm Tra Kết Quả

Sau khi chạy, kết quả sẽ được lưu tại:

```bash
# Xem kết quả
cat src/outputs/dialog_history_ollama/dialog_history_ollama.jsonl

# Hoặc với format đẹp hơn
python3 -m json.tool src/outputs/dialog_history_ollama/dialog_history_ollama.jsonl | less
```

## Dừng Chạy

```bash
# Tìm process đang chạy
ps aux | grep "run.py"

# Dừng process
kill <PID>

# Hoặc dừng tất cả Python processes (cẩn thận!)
pkill -f "run.py"
```

## Ghi Chú

- Đảm bảo Ollama đang chạy trước khi chạy dự án
- Model `llama3.1:latest` cần RAM tối thiểu 8GB (khuyến nghị 16GB+)
- Thời gian xử lý phụ thuộc vào phần cứng máy
- Có thể chạy nhiều instance song song với các port khác nhau

## Hỗ Trợ

Nếu gặp vấn đề:
1. Kiểm tra log: `tail -f output.log`
2. Kiểm tra Ollama: `sudo journalctl -u ollama -n 50`
3. Kiểm tra Python: `python3 --version` và `pip3 list`

