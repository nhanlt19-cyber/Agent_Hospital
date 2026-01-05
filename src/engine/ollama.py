import os
import requests
import json
from utils.register import register_class
from .base_engine import Engine
import time


@register_class(alias="Engine.Ollama")
class OllamaEngine(Engine):
    def __init__(self, ollama_api_base=None, ollama_model_name=None, temperature=0.0, max_tokens=1024, top_p=1):
        ollama_api_base = ollama_api_base if ollama_api_base is not None else os.environ.get('OLLAMA_API_BASE', 'http://10.0.12.81:11434')
        ollama_model_name = ollama_model_name if ollama_model_name is not None else os.environ.get('OLLAMA_MODEL_NAME', 'llama3.1:latest')
        
        # Remove trailing slash if present
        self.api_base = ollama_api_base.rstrip('/')
        self.model_name = ollama_model_name
        self.temperature = temperature
        self.max_tokens = max_tokens
        self.top_p = top_p

    def get_response(self, messages):
        """
        Convert messages format from OpenAI format to Ollama format and get response
        """
        # Convert messages format
        # OpenAI format: [{"role": "system", "content": "..."}, {"role": "user", "content": "..."}, {"role": "assistant", "content": "..."}]
        # Ollama format: {"model": "...", "messages": [{"role": "system", "content": "..."}, ...], "stream": False}
        
        ollama_messages = []
        system_content = ""
        
        for msg in messages:
            role = msg.get("role", "user")
            content = msg.get("content", "")
            
            if role == "system":
                system_content += content + "\n"
            else:
                # Map OpenAI roles to Ollama roles
                ollama_role = "assistant" if role == "assistant" else "user"
                ollama_messages.append({"role": ollama_role, "content": content})
        
        # Add system message if exists
        if system_content:
            ollama_messages.insert(0, {"role": "system", "content": system_content.strip()})
        
        # Prepare request payload
        payload = {
            "model": self.model_name,
            "messages": ollama_messages,
            "stream": False,
            "options": {
                "temperature": self.temperature,
                "num_predict": self.max_tokens,
                "top_p": self.top_p
            }
        }
        
        # Make request to Ollama API
        url = f"{self.api_base}/api/chat"
        i = 0
        while i < 5:
            try:
                response = requests.post(url, json=payload, timeout=300)
                response.raise_for_status()
                result = response.json()
                
                if "message" in result and "content" in result["message"]:
                    return result["message"]["content"]
                else:
                    raise Exception(f"Unexpected response format: {result}")
                    
            except requests.exceptions.RequestException as e:
                print(f"Ollama API error (attempt {i+1}/5): {e}")
                i += 1
                if i < 5:
                    time.sleep(5)
                else:
                    raise Exception(f"Failed to get response from Ollama after 5 attempts: {e}")
            except Exception as e:
                print(f"Error (attempt {i+1}/5): {e}")
                i += 1
                if i < 5:
                    time.sleep(5)
                else:
                    raise Exception(f"Failed to get response from Ollama after 5 attempts: {e}")
        
        raise Exception("Failed to get response from Ollama")

