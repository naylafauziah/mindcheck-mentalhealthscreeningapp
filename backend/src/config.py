# FILE: backend/src/config.py
import os

# 1. Tentukan Base Directory (Folder dimana config.py ini berada, yaitu 'backend/src')
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

# 2. Path ke Dataset
# Logika: Dari 'src', mundur satu langkah (..) ke 'backend', masuk ke 'data'
DATA_FILE_PATH = os.path.join(BASE_DIR, '../data/data_ann_5symptom.csv')

# 3. Path ke Model
# Logika: Dari 'src', mundur satu langkah (..) ke 'backend', masuk ke 'ml_model'
MODEL_SAVE_PATH = os.path.join(BASE_DIR, '../ml_model/model.h5')

# 4. Validasi Folder (Opsional tapi bagus)
# Membuat folder tujuan otomatis jika belum ada, agar tidak error saat save
model_dir = os.path.dirname(MODEL_SAVE_PATH)
if not os.path.exists(model_dir):
    os.makedirs(model_dir)
