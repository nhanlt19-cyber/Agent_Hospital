#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Script để kiểm tra kết nối đến Ollama server
"""

import requests
import json

import os

# Sử dụng localhost nếu chạy trên cùng máy với Ollama
# Hoặc IP từ biến môi trường nếu có
OLLAMA_API_BASE = os.environ.get('OLLAMA_API_BASE', 'http://localhost:11434')
MODEL_NAME = os.environ.get('OLLAMA_MODEL_NAME', 'llama3.1:latest')

def test_ollama_connection():
    """Kiểm tra kết nối đến Ollama server"""
    print("=" * 60)
    print("Kiểm tra kết nối đến Ollama Server")
    print("=" * 60)
    
    # Test 1: Kiểm tra API tags
    print("\n1. Kiểm tra API tags...")
    try:
        response = requests.get(f"{OLLAMA_API_BASE}/api/tags", timeout=10)
        if response.status_code == 200:
            models = response.json()
            print(f"✓ Kết nối thành công!")
            print(f"  Các model có sẵn:")
            if 'models' in models:
                for model in models['models']:
                    print(f"    - {model.get('name', 'Unknown')}")
            else:
                print(f"    Response: {models}")
        else:
            print(f"✗ Lỗi: HTTP {response.status_code}")
            return False
    except requests.exceptions.ConnectionError:
        print(f"✗ Không thể kết nối đến {OLLAMA_API_BASE}")
        print("  Kiểm tra:")
        print("    - Ollama server đang chạy?")
        print("    - IP và port đúng chưa?")
        print("    - Firewall có chặn không?")
        return False
    except Exception as e:
        print(f"✗ Lỗi: {e}")
        return False
    
    # Test 2: Kiểm tra model có sẵn không
    print(f"\n2. Kiểm tra model '{MODEL_NAME}'...")
    try:
        # Kiểm tra model có trong danh sách không
        response = requests.get(f"{OLLAMA_API_BASE}/api/tags", timeout=10)
        models = response.json()
        model_found = False
        if 'models' in models:
            for model in models['models']:
                if MODEL_NAME in model.get('name', ''):
                    model_found = True
                    print(f"✓ Model '{MODEL_NAME}' có sẵn")
                    break
        
        if not model_found:
            print(f"⚠ Model '{MODEL_NAME}' không tìm thấy trong danh sách")
            print("  Chạy lệnh sau trên server để tải model:")
            print(f"    ollama pull {MODEL_NAME}")
    except Exception as e:
        print(f"✗ Lỗi khi kiểm tra model: {e}")
    
    # Test 3: Test chat API
    print(f"\n3. Test chat API với model '{MODEL_NAME}'...")
    try:
        payload = {
            "model": MODEL_NAME,
            "messages": [
                {"role": "user", "content": "Xin chào! Bạn có thể trả lời bằng tiếng Việt không?"}
            ],
            "stream": False
        }
        response = requests.post(
            f"{OLLAMA_API_BASE}/api/chat",
            json=payload,
            timeout=60
        )
        if response.status_code == 200:
            result = response.json()
            if "message" in result and "content" in result["message"]:
                print("✓ Chat API hoạt động tốt!")
                print(f"  Response: {result['message']['content'][:100]}...")
            else:
                print(f"⚠ Response không đúng format: {result}")
        else:
            print(f"✗ Lỗi HTTP {response.status_code}: {response.text}")
    except requests.exceptions.Timeout:
        print("✗ Timeout - Model có thể đang xử lý chậm hoặc chưa được load")
    except Exception as e:
        print(f"✗ Lỗi: {e}")
    
    print("\n" + "=" * 60)
    print("Hoàn tất kiểm tra!")
    print("=" * 60)
    return True

if __name__ == "__main__":
    test_ollama_connection()

