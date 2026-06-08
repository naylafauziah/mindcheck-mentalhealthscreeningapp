from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from ..models.db_models import Question, Intervention, DiagnosisResult, Symptom
from ..services.diagnosis_service import DiagnosisService
from ..services.auth_service import AuthService
from ..utils.schemas import DiagnosisSchema, UpdateProfileSchema
from marshmallow import ValidationError
from .. import db

main_bp = Blueprint('main', __name__)

diagnosis_schema = DiagnosisSchema()
update_profile_schema = UpdateProfileSchema()

@main_bp.route('/users/profile', methods=['PATCH'])
@jwt_required()
def update_profile():
    user_id = get_jwt_identity()
    try:
        data = update_profile_schema.load(request.get_json())
    except ValidationError as err:
        return jsonify({"message": "Validation failed", "errors": err.messages}), 400
    
    response, status = AuthService.update_profile(int(user_id), data['name'], data['email'])
    return jsonify(response), status

@main_bp.route('/questions', methods=['GET'])
def get_questions():
    questions = Question.query.all()
    return jsonify([{"question_id": q.question_id, "question_text": q.question_text} for q in questions]), 200

@main_bp.route('/diagnosis', methods=['POST'])
@jwt_required()
def diagnosis():
    user_id = get_jwt_identity()
    try:
        data = diagnosis_schema.load(request.get_json())
    except ValidationError as err:
        return jsonify({"message": "Validation failed", "errors": err.messages}), 400
    
    response, status = DiagnosisService.predict(int(user_id), data['answers'])
    return jsonify(response), status

@main_bp.route('/history', methods=['GET'])
@jwt_required()
def get_history():
    user_id = get_jwt_identity()
    history = DiagnosisResult.query.filter_by(user_id=int(user_id)).order_by(DiagnosisResult.created_at.desc()).all()
    
    return jsonify([h.to_dict() for h in history]), 200

@main_bp.route('/education', methods=['GET'])
def get_education():
    # Mengambil semua intervensi sebagai konten edukasi (lengkap)
    interventions = Intervention.query.all()
    return jsonify([{
        "intervention_id": i.intervention_id,
        "symptom": i.symptom.display_name if i.symptom else None,
        "symptom_description": i.symptom.description if i.symptom else None,
        "title": i.title,
        "description": i.description,
        "education": i.education,
        "tips": i.tips or [],
    } for i in interventions]), 200

@main_bp.route('/intervention/<symptom_name>', methods=['GET'])
def get_intervention(symptom_name):
    symptom = Symptom.query.filter_by(name=symptom_name).first()
    if not symptom:
        return jsonify({"message": f"Symptom {symptom_name} not found"}), 404
    
    intervention = Intervention.query.filter_by(symptom_id=symptom.symptom_id).first()
    if not intervention:
        return jsonify({"message": "No intervention found for this symptom"}), 404
    
    return jsonify(intervention.to_dict()), 200
