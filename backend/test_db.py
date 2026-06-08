from app import create_app, db
from app.models.db_models import User
import sys

def test_db():
    app = create_app()
    with app.app_context():
        try:
            # Try to query a user
            User.query.first()
            print("DB connection and query successful")
        except Exception as e:
            print(f"DB Error: {e}")
            sys.exit(1)

if __name__ == "__main__":
    print("Starting test...")
    test_db()
    print("Test finished.")
