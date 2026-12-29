"""Local connection check; prompts for a test account without printing tokens."""

import getpass
import json
import sys

import httpx
from supabase_preferences import settings


def main():
    try:
        url, key = settings()
    except Exception:
        print("Create the .env file with your Supabase URL and publishable key.")
        return 1

    email = input("Test student email: ").strip()
    password = getpass.getpass("Test student password (hidden): ")

    try:
        response = httpx.post(
            f"{url}/auth/v1/token",
            params={"grant_type": "password"},
            headers={"apikey": key},
            json={"email": email, "password": password},
            timeout=15,
        )

        if response.status_code != 200:
            print("Login failed. Check your test account email and password.")
            return 1

        # Never print or save the access token.
        token = response.json()["access_token"]

        result = httpx.get(
            "http://127.0.0.1:8001/recommendations/me/preferences",
            headers={"Authorization": f"Bearer {token}"},
            timeout=30,
        )

        if result.status_code != 200:
            print("Preference request failed:", result.status_code)
            print(result.text)
            return 1

        print("Successfully retrieved your saved student preferences:")
        print(json.dumps(result.json(), indent=2))
        return 0

    except httpx.RequestError:
        print("Connection failed. Check Supabase and your running FastAPI server.")
        return 1
    except (ValueError, KeyError):
        print("Unexpected response from the authentication server.")
        return 1


if __name__ == "__main__":
    sys.exit(main())
