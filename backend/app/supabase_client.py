import os
from pathlib import Path
from dotenv import load_dotenv
from supabase import create_client

# Load credentials from the backend .env file.
load_dotenv(Path(__file__).resolve().parent.parent / ".env")

url = os.getenv("SUPABASE_URL")
key = os.getenv("SUPABASE_SERVICE_ROLE_KEY")

# Check whether credentials are available.
if not url or not key:
    raise ValueError("Supabase credentials are missing.")

# Create the Supabase client.
supabase = create_client(url, key)
