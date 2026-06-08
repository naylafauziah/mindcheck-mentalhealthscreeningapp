from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from ..services.auth_service import AuthService
from ..utils.schemas import RegisterSchema, LoginSchema
from marshmallow import ValidationError

auth_bp = Blueprint('auth', __name__)

register_schema = RegisterSchema()
login_schema = LoginSchema()

@auth_bp.route('/register', methods=['POST'])
def register():
    try:
        data = register_schema.load(request.get_json())
    except ValidationError as err:
        return jsonify({"message": "Validation failed", "errors": err.messages}), 400
    
    response, status = AuthService.register_user(
        data.get('name'), 
        data.get('email'), 
        data.get('password')
    )
    return jsonify(response), status

@auth_bp.route('/login', methods=['POST'])
def login():
    try:
        data = login_schema.load(request.get_json())
    except ValidationError as err:
        return jsonify({"message": "Validation failed", "errors": err.messages}), 400
    
    response, status = AuthService.login_user(
        data.get('email'), 
        data.get('password')
    )
    return jsonify(response), status

@auth_bp.route('/refresh', methods=['POST'])
@jwt_required(refresh=True)
def refresh():
    """Use a valid refresh token to get a new access token."""
    user_id = get_jwt_identity()
    response, status = AuthService.refresh_access_token(user_id)
    return jsonify(response), status

@auth_bp.route('/verify', methods=['GET'])
@jwt_required()
def verify():
    """Verify current access token validity and return user info."""
    user_id = get_jwt_identity()
    response, status = AuthService.verify_user(user_id)
    return jsonify(response), status
