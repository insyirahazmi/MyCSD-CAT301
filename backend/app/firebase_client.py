import os
import firebase_admin
from firebase_admin import credentials
from dotenv import load_dotenv

load_dotenv()

# Retrieve the Firebase credentials file path.
key_path = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")

# Initialize Firebase.
if not firebase_admin._apps:
    cred = credentials.Certificate(key_path)
    firebase_admin.initialize_app(cred)

# Test Firebase initialization.
if __name__ == "__main__":
    print("Firebase initialized successfully!")
    print("Project ID:", firebase_admin.get_app().project_id)
    firebase_admin.get_app().credential.get_access_token()
    print("Firebase authentication successful!")