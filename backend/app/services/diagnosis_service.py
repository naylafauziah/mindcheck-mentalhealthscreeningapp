import numpy as np
# import tensorflow as tf # Moved to lazy load inside load_model
from ..models.db_models import DiagnosisResult, UserAnswer, Question
from .. import db
import os
from flask import current_app
import logging

logger = logging.getLogger(__name__)

from ..utils.srq20_rules import total_score, rule_based_symptoms

class DiagnosisService:
    _model = None

    _ordered_key_to_index = [
        ("somatik", 0),
        ("depresi", 2),
        ("cemas", 1),
        ("kognitif", 3),
        ("penurunan_energi", 4),
    ]

    @classmethod
    def load_model(cls):
        if cls._model is None:
            import tensorflow as tf
            model_path = current_app.config['MODEL_PATH']
            if os.path.exists(model_path):
                # Lazy load model only when needed
                logger.info(f"Loading model from {model_path}...")
                cls._model = tf.keras.models.load_model(model_path, compile=False)
                logger.info("Model loaded successfully.")
            else:
                raise FileNotFoundError(f"Model file not found at {model_path}")
        return cls._model

    @staticmethod
    def predict(user_id, answers):
        if len(answers) != 20:
            return {"message": "Invalid number of answers. Expected 20."}, 400

        try:
            cleaned_answers = [int(a) for a in answers]
        except Exception:
            return {"message": "Invalid answers. Expected an array of 0/1 integers."}, 400

        if any(a not in (0, 1) for a in cleaned_answers):
            return {"message": "Invalid answers. Expected an array of 0/1 integers."}, 400
        
        skor_total = total_score(cleaned_answers)
        
        # Sesuai flowchart: Jumlah jawaban 'Ya' >= 6 -> Tidak baik baik saja
        if skor_total >= 6:
            classification = "tidak baik baik saja"
            message = "Hasil deteksi menunjukkan kamu sedang tidak baik-baik saja. Jangan khawatir, kamu tidak sendiri."
        else:
            classification = "baik baik saja"
            message = "Hasil deteksi menunjukkan kamu baik-baik saja. Tetap jaga kesehatan mentalmu ya!"

        results = None
        source = "ann"

        try:
            model = DiagnosisService.load_model()
            input_data = np.array([cleaned_answers], dtype=float)
            prediction = model.predict(input_data, verbose=0)

            thresholds = current_app.config.get("SYMPTOM_THRESHOLDS", {}) or {}
            results = {}
            for key, output_index in DiagnosisService._ordered_key_to_index:
                th = float(thresholds.get(key, 0.5))
                results[key] = bool(prediction[0][output_index] >= th)
        except Exception as e:
            logger.error(f"ANN unavailable, falling back to SRQ-20 rule: {str(e)}")
            results = rule_based_symptoms(cleaned_answers)
            source = "rule"
            
        try:
            # 1. Simpan Diagnosis Result
            diagnosis = DiagnosisResult(
                user_id=user_id,
                total_score=skor_total,
                classification=classification,
                status_message=message,
                result_json=results
            )
            db.session.add(diagnosis)
            db.session.flush() # Ambil ID untuk UserAnswer

            # 2. Simpan User Answers (Opsional tapi bagus untuk audit)
            questions = Question.query.order_by(Question.question_id).all()
            for i, ans in enumerate(cleaned_answers):
                if i < len(questions):
                    user_ans = UserAnswer(
                        diagnosis_id=diagnosis.diagnosis_id,
                        question_id=questions[i].question_id,
                        answer=bool(ans)
                    )
                    db.session.add(user_ans)

            db.session.commit()
        except Exception as e:
            logger.error(f"Database store error: {str(e)}")
            db.session.rollback()

        return {
            "message": message,
            "gejala": results,
            "meta": {
                "total_score": skor_total,
                "classification": classification,
                "source": source
            }
        }, 200
