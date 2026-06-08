import json

def seed_db():
    from app import create_app, db
    from app.models.db_models import Symptom, Question, Intervention, User
    
    app = create_app()
    with app.app_context():
        # 1. Reset Database
        print("Resetting database...")
        db.drop_all()
        db.create_all()

        # 2. Add Symptoms
        print("Adding symptoms...")
        symptoms_data = [
            {"name": "somatik", "display_name": "Gejala Somatik", "description": "Gejala yang berhubungan dengan fisik seperti sakit kepala, gangguan pencernaan, dan kelelahan fisik."},
            {"name": "cemas", "display_name": "Gejala Cemas", "description": "Perasaan khawatir, was-was, atau cemas yang berlebihan dan sulit dikendalikan."},
            {"name": "depresi", "display_name": "Gejala Depresi", "description": "Perasaan sedih, tidak bahagia, kehilangan minat, hingga pikiran untuk menyakiti diri."},
            {"name": "kognitif", "display_name": "Gejala Kognitif", "description": "Kesulitan dalam konsentrasi, fokus, dan pengambilan keputusan."},
            {"name": "penurunan_energi", "display_name": "Penurunan Energi", "description": "Merasa cepat lelah, tidak bertenaga, dan penurunan aktivitas harian."}
        ]
        
        symptom_map = {}
        for s in symptoms_data:
            symptom = Symptom(**s)
            db.session.add(symptom)
            db.session.flush() # Get ID
            symptom_map[s["name"]] = symptom.id

        # 3. Add Questions
        print("Adding questions...")
        questions_text = [
            "Apakah kamu sering merasa pusing atau sakit kepala?",
            "Apakah kamu merasa jadi malas makan atau nggak selera makan?",
            "Apakah tidurmu sering terganggu atau tidak nyenyak?",
            "Apakah kamu gampang merasa takut atau was-was?",
            "Apakah kamu sering merasa cemas, tegang, atau kepikiran terus?",
            "Apakah tanganmu suka gemetaran sendiri?",
            "Apakah perutmu sering bermasalah (seperti diare atau sembelit)?",
            "Apakah kamu merasa sulit untuk fokus atau konsentrasi?",
            "Apakah kamu merasa sedih atau nggak bahagia belakangan ini?",
            "Apakah kamu jadi lebih sering menangis dari biasanya?",
            "Apakah kamu merasa sulit menikmati hal-hal yang biasa kamu lakukan?",
            "Apakah kamu merasa susah saat harus memilih atau memutuskan sesuatu?",
            "Apakah tugas sekolah atau kegiatan harianmu jadi berantakan/nggak terurus?",
            "Apakah kamu merasa seperti nggak berguna atau nggak punya peran apa-apa?",
            "Apakah kamu jadi nggak tertarik lagi sama hal-hal yang dulu kamu sukai?",
            "Apakah kamu merasa dirimu tidak berharga atau minder?",
            "Apakah pernah muncul pikiran untuk menyakiti diri sendiri atau nggak mau hidup lagi?",
            "Apakah kamu merasa capek terus-menerus sepanjang hari?",
            "Apakah perutmu sering terasa nggak enak atau mual?",
            "Apakah kamu gampang merasa lelah padahal nggak banyak beraktivitas?"
        ]

        # Mapping questions to symptoms (based on first subscale they belong to)
        mapping = {
            1: "somatik", 2: "somatik", 3: "cemas", 4: "cemas", 5: "cemas",
            6: "depresi", 7: "somatik", 8: "kognitif", 9: "depresi", 10: "depresi",
            11: "penurunan_energi", 12: "kognitif", 13: "kognitif", 14: "depresi",
            15: "depresi", 16: "depresi", 17: "depresi", 18: "penurunan_energi",
            19: "somatik", 20: "penurunan_energi"
        }

        for i, text in enumerate(questions_text, 1):
            s_name = mapping.get(i)
            q = Question(
                question_text=text,
                symptom_id=symptom_map[s_name]
            )
            db.session.add(q)

        # 4. Add Interventions
        print("Adding interventions...")
        interventions = [
            {
                "symptom_name": "somatik",
                "title": "Pertolongan Pertama untuk Tubuhmu",
                "description": "Cara menenangkan tubuh saat merasa tidak nyaman secara fisik.",
                "tips": ["Minum air putih dan tarik napas dalam 5 kali", "Coba posisi rebahan yang nyaman selama 10 menit", "Lepaskan ketegangan di bahu dan rahang"],
                "education": "Tubuhmu sering memberi sinyal saat kamu stres. Jangan diabaikan, beri dirimu waktu untuk istirahat sejenak.",
                "priority": 1
            },
            {
                "symptom_name": "cemas",
                "title": "Jinakkan Rasa Cemas",
                "description": "Teknik praktis untuk menenangkan pikiran yang cemas dan gelisah.",
                "tips": [
                    "🌬️ Teknik napas 4-7-8: Tarik napas 4 detik → tahan 7 detik → hembuskan perlahan 8 detik. Ulangi 3-4 kali saat rasa cemas datang.",
                    "📝 Tulis semua yang sedang kamu pikirkan di kertas selama 5 menit, lalu tutup buku itu — ini membantu mengeluarkan pikiran dari kepala.",
                    "📵 Buat jeda dari media sosial minimal 1 jam sehari untuk mengurangi pemicu kecemasan dari luar.",
                    "🎵 Dengarkan musik atau suara alam yang menenangkan saat rasa cemas mulai muncul.",
                    "🗣️ Ceritakan satu hal yang sedang membuatmu khawatir ke orang yang kamu percaya — berbagi beban bisa sangat meringankan."
                ],
                "education": "Rasa cemas adalah sinyal dari tubuhmu bahwa ada sesuatu yang perlu diperhatikan. Kamu bisa belajar mengelolanya dengan latihan yang konsisten — semakin sering dilatih, semakin mudah kamu menenangkan diri.",
                "priority": 1
            },
            {
                "symptom_name": "depresi",
                "title": "Langkah Kecil untuk Harimu",
                "description": "Membangun kembali mood dengan aktivitas yang ringan.",
                "tips": ["Hubungi satu teman yang paling bikin kamu nyaman", "Keluar rumah sebentar untuk cari udara segar", "Tulis satu hal kecil yang kamu syukuri hari ini"],
                "education": "Kamu tidak harus menghadapi ini sendirian. Perasaan sedih itu valid, dan mencari bantuan adalah tanda kekuatan, bukan kelemahan.",
                "priority": 2
            },
            {
                "symptom_name": "kognitif",
                "title": "Hack Fokusmu",
                "description": "Cara agar otak tidak terasa 'penuh' dan lebih produktif.",
                "tips": ["Pecah tugas besar jadi langkah-langkah kecil (micro-tasks)", "Gunakan timer 25 menit untuk belajar, lalu istirahat 5 menit", "Jauhkan HP saat sedang mengerjakan tugas penting"],
                "education": "Otakmu butuh jeda. Jangan paksa untuk terus bekerja; istirahat justru membantu otak memproses informasi lebih baik.",
                "priority": 1
            },
            {
                "symptom_name": "penurunan_energi",
                "title": "Isi Ulang Baterai Dirimu",
                "description": "Cara mengembalikan semangat tanpa harus memaksakan diri.",
                "tips": ["Lakukan peregangan ringan di tempat tidur", "Makan camilan sehat atau buah", "Tidur lebih awal 30 menit dari biasanya"],
                "education": "Kelelahan mental itu nyata. Jangan merasa bersalah jika kamu butuh waktu lebih untuk memulihkan energi.",
                "priority": 1
            }
        ]

        for item in interventions:
            s_name = item.pop("symptom_name")
            inv = Intervention(
                symptom_id=symptom_map[s_name],
                **item
            )
            db.session.add(inv)

        db.session.commit()
        print("Database seeded successfully!")

if __name__ == "__main__":
    print("Main script started")
    try:
        seed_db()
        print("Main script finished successfully")
    except Exception as e:
        print(f"Error in main: {e}")
        import traceback
        traceback.print_exc()
