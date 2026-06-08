from .. import db, bcrypt
from ..models.db_models import User
from flask_jwt_extended import create_access_token, create_refresh_token

class AuthService:
    @staticmethod
    def register_user(name, email, password):
        if User.query.filter_by(email=email).first():
            return {"message": "Email already exists"}, 400
        
        hashed_password = bcrypt.generate_password_hash(password).decode('utf-8')
        new_user = User(name=name, email=email, password=hashed_password)
        db.session.add(new_user)
        db.session.commit()
        
        return {"message": "User registered successfully"}, 201

    @staticmethod
    def login_user(email, password):
        user = User.query.filter_by(email=email).first()
        if user and bcrypt.check_password_hash(user.password, password):
            access_token = create_access_token(identity=str(user.user_id))
            refresh_token = create_refresh_token(identity=str(user.user_id))
            return {
                "message": "Login successful",
                "access_token": access_token,
                "refresh_token": refresh_token,
                "user": user.to_dict()
            }, 200
        
        return {"message": "Invalid email or password"}, 401

    @staticmethod
    def refresh_access_token(user_id):
        """Generate a new access token using the identity from a valid refresh token."""
        user = User.query.get(int(user_id))
        if not user:
            return {"message": "User not found"}, 404
        
        new_access_token = create_access_token(identity=str(user.user_id))
        return {
            "access_token": new_access_token,
            "user": user.to_dict()
        }, 200

    @staticmethod
    def verify_user(user_id):
        """Verify that the access token is valid and return user info."""
        user = User.query.get(int(user_id))
        if not user:
            return {"message": "User not found"}, 404
        
        return {"user": user.to_dict()}, 200

    @staticmethod
    def update_profile(user_id, name, email):
        user = User.query.get(int(user_id))
        if not user:
            return {"message": "User not found"}, 404
        
        if email != user.email:
            existing_user = User.query.filter_by(email=email).first()
            if existing_user:
                return {"message": "Email sudah digunakan"}, 400
        
        user.name = name
        user.email = email
        db.session.commit()
        
        return user.to_dict(), 200
