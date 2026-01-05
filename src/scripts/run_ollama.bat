@echo off
REM Script để chạy dự án với Ollama trên Windows
REM Ollama server: 10.0.12.81:11434
REM Model: llama3.1:latest

echo Chạy dự án với Ollama...

cd /d "%~dp0\.."

REM Chạy consultation scenario với Ollama
python run.py ^
    --scenario Scenario.Consultation ^
    --patient_database ./data/patients.json ^
    --doctor Agent.Doctor.Ollama ^
    --doctor_ollama_api_base http://10.0.12.81:11434 ^
    --doctor_ollama_model_name llama3.1:latest ^
    --doctor_temperature 0.0 ^
    --doctor_max_tokens 2048 ^
    --patient Agent.Patient.Ollama ^
    --patient_ollama_api_base http://10.0.12.81:11434 ^
    --patient_ollama_model_name llama3.1:latest ^
    --patient_temperature 0.0 ^
    --patient_max_tokens 2048 ^
    --reporter Agent.Reporter.Ollama ^
    --reporter_ollama_api_base http://10.0.12.81:11434 ^
    --reporter_ollama_model_name llama3.1:latest ^
    --reporter_temperature 0.0 ^
    --reporter_max_tokens 2048 ^
    --save_path ./outputs/dialog_history_ollama/dialog_history_ollama.jsonl ^
    --max_conversation_turn 10

pause

