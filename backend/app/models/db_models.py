from .. import db
from datetime import datetime

# =====================================================
# 1. USERS
# =====================================================
class User(db.Model):
    __tablename__ = 'users'

    user_id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(50), nullable=False)
    email = db.Column(db.String(50), unique=True, nullable=False)
    password = db.Column(db.String(255), nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    # Relationship
    diagnoses = db.relationship('DiagnosisResult', backref='user', lazy=True)

    def to_dict(self):
        return {
            "user_id": self.user_id,
            "name": self.name,
            "email": self.email
        }


# =====================================================
# 2. SYMPTOMS (MASTER 🔥)
# =====================================================
class Symptom(db.Model):
    __tablename__ = 'symptoms'

    symptom_id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(50), unique=True, nullable=False)
    display_name = db.Column(db.String(100), nullable=False)
    description = db.Column(db.Text, nullable=True)

    # Relationship
    questions = db.relationship('Question', backref='symptom', lazy=True)
    interventions = db.relationship('Intervention', backref='symptom', lazy=True)

    def to_dict(self):
        return {
            "symptom_id": self.symptom_id,
            "name": self.name,
            "display_name": self.display_name,
            "description": self.description
        }


# =====================================================
# 3. QUESTIONS
# =====================================================
class Question(db.Model):
    __tablename__ = 'questions'

    question_id = db.Column(db.Integer, primary_key=True)
    question_text = db.Column(db.Text, nullable=False)

    symptom_id = db.Column(db.Integer, db.ForeignKey('symptoms.symptom_id'), nullable=False)

    def to_dict(self):
        return {
            "question_id": self.question_id,
            "question_text": self.question_text,
            "symptom_id": self.symptom_id
        }


# =====================================================
# 4. DIAGNOSIS RESULTS
# =====================================================
class DiagnosisResult(db.Model):
    __tablename__ = 'diagnosis_results'

    diagnosis_id = db.Column(db.Integer, primary_key=True)

    user_id = db.Column(db.Integer, db.ForeignKey('users.user_id'), nullable=False)

    total_score = db.Column(db.Integer, nullable=False)
    classification = db.Column(db.String(50), nullable=False)
    status_message = db.Column(db.String(255), nullable=False)

    # 🔥 hasil ANN + rule-based disimpan di JSON
    result_json = db.Column(db.JSON, nullable=False)

    created_at = db.Column(db.DateTime, default=datetime.utcnow)

    # Relationship
    answers = db.relationship('UserAnswer', backref='diagnosis', lazy=True, cascade="all, delete-orphan")

    def to_dict(self):
        return {
            "diagnosis_id": self.diagnosis_id,
            "total_score": self.total_score,
            "classification": self.classification,
            "status_message": self.status_message,
            "result": self.result_json,
            "created_at": self.created_at.isoformat() + "Z",
            "date": self.created_at.isoformat() + "Z"
        }


# =====================================================
# 5. USER ANSWERS
# =====================================================
class UserAnswer(db.Model):
    __tablename__ = 'user_answers'

    user_answer_id = db.Column(db.Integer, primary_key=True)

    diagnosis_id = db.Column(db.Integer, db.ForeignKey('diagnosis_results.diagnosis_id'), nullable=False)
    question_id = db.Column(db.Integer, db.ForeignKey('questions.question_id'), nullable=False)

    answer = db.Column(db.Boolean, nullable=False)

    def to_dict(self):
        return {
            "user_answer_id": self.user_answer_id,
            "question_id": self.question_id,
            "answer": self.answer
        }


# =====================================================
# 6. INTERVENTIONS (EDUKASI + SOLUSI)
# =====================================================
class Intervention(db.Model):
    __tablename__ = 'interventions'

    intervention_id = db.Column(db.Integer, primary_key=True)

    symptom_id = db.Column(db.Integer, db.ForeignKey('symptoms.symptom_id'), nullable=False)

    title = db.Column(db.String(255), nullable=False)
    description = db.Column(db.Text, nullable=False)

    # JSON untuk fleksibilitas
    tips = db.Column(db.JSON, default=list)
    education = db.Column(db.Text, nullable=True)

    priority = db.Column(db.Integer, default=0)

    def to_dict(self):
        return {
            "intervention_id": self.intervention_id,
            "symptom": self.symptom.display_name if self.symptom else None,
            "title": self.title,
            "description": self.description,
            "education": self.education,
            "tips": self.tips,
            "priority": self.priority
        }
