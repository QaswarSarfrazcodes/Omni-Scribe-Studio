"""
OmniScribe Studio — Application Configuration
Loads environment variables and sets system limits.
"""

import os
from pydantic_settings import BaseSettings
from typing import List


class Settings(BaseSettings):
    PROJECT_NAME: str = "OmniScribe Studio Engine"
    API_V1_STR: str = "/api/v1"
    VERSION: str = "2.5.0"

    # AI Model Strategy: "groq", "gemini", "local_transformers", "vllm", "ollama"
    MODEL_BACKEND_TYPE: str = os.getenv("MODEL_BACKEND_TYPE", "groq")
    LOCAL_MODEL_PATH: str = os.getenv("LOCAL_MODEL_PATH", "models/omniscribe-qwen2.5-7b-lora")
    OLLAMA_HOST: str = os.getenv("OLLAMA_HOST", "http://localhost:11434")

    # Groq Cloud API
    GROQ_API_KEY: str = os.getenv("GROQ_API_KEY", "")
    GROQ_MODEL: str = os.getenv("GROQ_MODEL", "qwen/qwen3.8-27b")
    GROQ_WHISPER_MODEL: str = os.getenv("GROQ_WHISPER_MODEL", "whisper-large-v3")

    # Google AI Studio API Key & DeepSeek
    GEMINI_API_KEY: str = os.getenv("GEMINI_API_KEY", "")
    DEEPSEEK_API_KEY: str = os.getenv("DEEPSEEK_API_KEY", "")
    SUPABASE_URL: str = os.getenv("SUPABASE_URL", "")
    SUPABASE_SERVICE_ROLE_KEY: str = os.getenv("SUPABASE_SERVICE_ROLE_KEY", "")
    SUPABASE_ANON_KEY: str = os.getenv("SUPABASE_ANON_KEY", "")

    # Storage & Constraints
    MAX_FILE_SIZE_MB: int = 200
    MAX_RECORDING_SECONDS: int = 60
    CORS_ORIGINS: List[str] = ["*"]
    RATE_LIMIT_PER_MINUTE: str = "60/minute"

    class Config:
        case_sensitive = True
        env_file = ".env"
        extra = "allow"


settings = Settings()
