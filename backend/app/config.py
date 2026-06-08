import os
import json
from datetime import timedelta
from dotenv import load_dotenv

# Force load from .env even if environment variables exist
load_dotenv(override=True)

class Config:
    SECRET_KEY = os.getenv('SECRET_KEY', 'defaultsecretkey')
    JWT_SECRET_KEY = os.getenv('JWT_SECRET_KEY', 'defaultjwtsecretkey')
    SQLALCHEMY_DATABASE_URI = os.getenv('DATABASE_URL')

    # JWT Token Expiration
    JWT_ACCESS_TOKEN_EXPIRES = timedelta(hours=1)
    JWT_REFRESH_TOKEN_EXPIRES = timedelta(days=30)
    if not SQLALCHEMY_DATABASE_URI:
        # Default to SQLite for easier local development
        basedir = os.path.abspath(os.path.dirname(os.path.dirname(__file__)))
        SQLALCHEMY_DATABASE_URI = 'sqlite:///' + os.path.join(basedir, 'database.db')
    
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    MODEL_PATH = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'ml_model', 'model.h5')
    SYMPTOM_THRESHOLDS = {}
    _th = os.getenv('SYMPTOM_THRESHOLDS', '').strip()
    if _th:
        try:
            SYMPTOM_THRESHOLDS = json.loads(_th)
        except Exception:
            SYMPTOM_THRESHOLDS = {}
