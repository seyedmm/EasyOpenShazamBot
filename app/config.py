import os
from dotenv import load_dotenv
import json

# Load environment variables from .env file
load_dotenv()

class Config:
    DATABASE_URL = os.getenv("DATABASE_URL")
    SECRET = os.getenv("SECRET")
    TOKEN = os.getenv("TOKEN")

    # Control whether to allow downloading from generic/less popular sources
    IS_GENERIC_URL_OK = False

    # File size limits (in MB) - set to 0 to disable
    DOWNLOAD_VIDEO_SIZE_IN_MB = 20  # Max 20MB
    DOWNLOAD_VOICE_SIZE_IN_MB = 5
    DOWNLOAD_URL_SIZE_IN_MB = 40

    # Telegram API configurations
    BASE = "api.telegram.org"
    WEBHOOK_URL = os.getenv("WEBHOOK_URL", "")  # Example: https://yourdomain.com/webhook
    WEBHOOK_PATH = os.getenv("WEBHOOK_PATH", "")  # Example: /webhook
    
    # Path for storing session cookies (if needed)
    COOKIES_PATH = None
    
    # Telegram Admin User ID (for bot management)
    ADMIN = int(os.getenv("ADMIN", "1000000"))  # Replace with actual admin ID

    # Load default bot response texts from JSON
    with open(os.path.join("app", "data", "default_texts.json")) as f:
        DEFAULT_TEXTS = json.load(f)

config = Config()
