
![人工智能医院演示](assets/demo.png)
![人工智能医院演示](assets/collaboration_framework_zh.png)
### AI医院: Multi-Agent 医学智能体
与患者进行多轮对话，提出相关和探索性的问题，推荐适当的医学检查，并在收集足够的信息后做出诊断。设置检查员，他们专门负责与患者互动并提供相关的医学检查结果，确保医生能够获得患者必要的客观信息以做出准确诊断。此外，主治医生负责在整个会话后评估医生的表现。
模拟患者与多名医生之间的互动，包括体检结果的收集和最终诊断。
## 环境设置
运行以下命令以设置您的环境：
```
pip install -r requirements.txt
```

## 使用 Ollama (推荐)

本项目已支持使用 Ollama 替代 OpenAI API。

### 安装和运行

- **在 Ubuntu 服务器上运行 (Ollama 在同一台机器)**: 请参考 [HUONG_DAN_CAI_DAT_UBUNTU.md](HUONG_DAN_CAI_DAT_UBUNTU.md)
- **从其他机器访问 Ollama 服务器**: 请参考 [HUONG_DAN_TRIEN_KHAI.md](HUONG_DAN_TRIEN_KHAI.md)

### 快速开始 với Ollama

1. **Kiểm tra kết nối đến Ollama server:**
```bash
python test_ollama_connection.py
```

2. **Chạy với Ollama (Windows):**
```bash
cd src
scripts\run_ollama.bat
```

3. **Chạy với Ollama (Linux/Mac):**
```bash
cd src
bash scripts/run_ollama.sh
```

4. **Chạy trực tiếp với Python:**
```bash
cd src
python run.py \
    --scenario Scenario.Consultation \
    --patient_database ./data/patients.json \
    --doctor Agent.Doctor.Ollama \
    --doctor_ollama_api_base http://10.0.12.81:11434 \
    --doctor_ollama_model_name llama3.1:latest \
    --patient Agent.Patient.Ollama \
    --patient_ollama_api_base http://10.0.12.81:11434 \
    --patient_ollama_model_name llama3.1:latest \
    --reporter Agent.Reporter.Ollama \
    --reporter_ollama_api_base http://10.0.12.81:11434 \
    --reporter_ollama_model_name llama3.1:latest \
    --save_path ./outputs/dialog_history_ollama/dialog_history_ollama.jsonl \
    --max_conversation_turn 10
```

## 使用 OpenAI API (原版)

进入源目录：
```
cd ./src
```
api_key配置
```
export OPENAI_API_KEY=''
export DASHSCOPE_API_KEY=''
```

执行脚本：
```
 python -u run.py \
--model_name Baichuan \
--dataset_name MedQA \
--dataset_dir ./datasets/MedQA/ \
--start_pos 0 \
--end_pos -1 \
--output_files_folder ./outputs/MedQA/ \
--max_attempt_vote 3
```

### 评估性能
要评估性能，请进入源目录并执行：
```
cd ./src
bash scripts/eval.sh
```
