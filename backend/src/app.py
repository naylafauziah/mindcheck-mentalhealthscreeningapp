import os
import numpy as np
import tensorflow as tf
from flask import Flask, request, jsonify
from flask_cors import CORS
from tensorflow.keras.models import load_model

# --- KONFIGURASI PATH ---
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_PATH = os.path.join(BASE_DIR, '../models/mental_health_ann_model.h5')

# --- KAMUS INTERVENSI (SOLUSI) ---
INTERVENSI = {
    'Gejala Somatik': "Lakukan relaksasi otot progresif, perbaiki pola tidur (7-8 jam), dan kurangi konsumsi kafein. Konsultasi ke dokter jika keluhan fisik berlanjut.",
    'Gejala Cemas': "Praktikkan teknik pernapasan 4-7-8 (tarik 4s, tahan 7s, buang 8s). Batasi paparan berita negatif dan fokus pada hal yang bisa dikendalikan.",
    'Gejala Depresi': "Jangan isolasi diri, ceritakan perasaan pada orang terpercaya. Lakukan aktivitas fisik ringan (jalan kaki) dan pertimbangkan bantuan profesional.",
    'Gejala Kognitif': "Pecah tugas besar menjadi langkah kecil (micro-tasks). Gunakan teknik Pomodoro. Hindari multitasking berlebihan.",
    'Gejala Penurunan Energi': "Pastikan asupan nutrisi seimbang & hidrasi cukup. Coba 'Grounding' (berjalan tanpa alas kaki) di pagi hari & berjemur."
}

# --- LABEL TARGET (HARUS URUT SESUAI TRAINING) ---
GEJALA_LABELS = [
    'Gejala Somatik', 
    'Gejala Cemas', 
    'Gejala Depresi', 
    'Gejala Kognitif', 
    'Gejala Penurunan Energi'
]

app = Flask(__name__)
CORS(app) # Izinkan akses dari Flutter/Postman

# Load Model saat server nyala (agar cepat)
model = None
if os.path.exists(MODEL_PATH):
    print(f"✅ Memuat model dari: {MODEL_PATH}")
    model = load_model(MODEL_PATH)
else:
    print("❌ Error: File model tidak ditemukan! Jalankan train.py dulu.")

@app.route('/', methods=['GET'])
def index():
    return jsonify({"message": "Mental Health API is Running!"})

@app.route('/predict', methods=['POST'])
def predict():
    if not model:
        return jsonify({"error": "Model belum dimuat"}), 500

    try:
        data = request.json
        answers = data.get('answers') # Harap kirim array [1, 0, 1, ...]

        # Validasi Input
        if not answers or len(answers) != 20:
            return jsonify({"error": "Harap kirimkan tepat 20 jawaban (angka 1 atau 0)."}), 400

        # --- LOGIKA 1: RULE BASED (Klasifikasi Umum) ---
        # Hitung skor total secara manual (pasti akurat)
        skor_total = int(np.sum(answers))
        
        status_umum = ""
        pesan_umum = ""
        
        # Aturan: Jika >= 6, maka Distres
        if skor_total >= 6:
            status_umum = "Anda lagi tidak baik-baik saja"
            pesan_umum = "Terdeteksi indikasi gangguan mental emosional. Disarankan untuk menindaklanjuti gejala di bawah ini."
        else:
            status_umum = "Anda baik-baik saja"
            pesan_umum = "Kondisi mental Anda stabil. Pertahankan gaya hidup sehat Anda."

        # --- LOGIKA 2: ANN PREDICTION (Deteksi 5 Gejala) ---
        # Bentuk ulang array jadi (1, 20) untuk input model
        input_data = np.array([answers]).astype(float)
        
        # Prediksi probabilitas (output: [0.1, 0.9, ...])
        predictions = model.predict(input_data)[0]
        
        detail_gejala = []
        rekomendasi_list = []

        # Loop 5 output gejala
        for i, prob in enumerate(predictions):
            # Threshold 0.5 (Jika yakin > 50%, anggap gejala ada)
            if prob > 0.5:
                nama_gejala = GEJALA_LABELS[i]
                confidence = f"{prob * 100:.1f}%"
                
                # Masukkan ke list detail
                detail_gejala.append({
                    "gejala": nama_gejala,
                    "confidence": confidence
                })
                
                # Masukkan saran intervensi
                if nama_gejala in INTERVENSI:
                    rekomendasi_list.append({
                        "gejala": nama_gejala,
                        "solusi": INTERVENSI[nama_gejala]
                    })

        # Susun Response JSON
        response = {
            "skor_total": skor_total,
            "status_umum": status_umum,
            "pesan": pesan_umum,
            "detail_gejala": detail_gejala,
            "rekomendasi": rekomendasi_list
        }

        return jsonify(response), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    # Port 5000 adalah default Flask
    app.run(host='0.0.0.0', port=5000, debug=True)