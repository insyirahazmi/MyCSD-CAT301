"""Read the signed-in student's saved preferences from Supabase."""

import base64
import json
import os
from pathlib import Path
from uuid import UUID

import httpx
from dotenv import load_dotenv
from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

load_dotenv(Path(__file__).with_name(".env"))

router = APIRouter()
bearer = HTTPBearer(auto_error=False)


def settings():
    url = os.getenv("SUPABASE_URL", "").strip().rstrip("/")
    key = os.getenv("SUPABASE_PUBLISHABLE_KEY", "").strip()

    if not url or not key:
        raise HTTPException(
            status_code=503,
            detail="Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY in .env.",
        )
    # Accept a modern publishable key or a legacy anon key, never a service key.
    public_key = key.startswith("sb_publishable_")
    if not public_key:
        try:
            payload = key.split(".")[1]
            payload += "=" * (-len(payload) % 4)
            claims = json.loads(base64.urlsafe_b64decode(payload))
            public_key = claims.get("role") == "anon"
        except (ValueError, IndexError, TypeError, AttributeError):
            public_key = False

    if not url.startswith("https://") or not public_key:
        raise HTTPException(
            status_code=503,
            detail="Use your HTTPS Supabase URL and publishable (or anon) key.",
        )
    return url, key


def authenticated_user(client: httpx.Client) -> str:
    # Supabase Auth verifies the supplied user access token.
    response = client.get("/auth/v1/user")

    if response.status_code in (401, 403):
        raise HTTPException(status_code=401, detail="Please sign in again.")
    if response.status_code != 200:
        raise HTTPException(status_code=502, detail="Unable to verify user.")

    try:
        return str(UUID(response.json()["id"]))
    except (ValueError, TypeError, KeyError):
        raise HTTPException(status_code=502, detail="Invalid user response.")


def get_rows(client: httpx.Client, table: str, **params):
    # The caller's JWT is forwarded with the request, so RLS still applies.
    response = client.get(f"/rest/v1/{table}", params=params)

    if response.status_code == 401:
        raise HTTPException(status_code=401, detail="Please sign in again.")
    if response.status_code != 200:
        raise HTTPException(
            status_code=502,
            detail=f"Unable to read {table}. Check table permissions and columns.",
        )

    rows = response.json()
    if not isinstance(rows, list):
        raise HTTPException(status_code=502, detail="Invalid table response.")
    return rows


def selected_ids(client, table, column, survey_id):
    rows = get_rows(
        client,
        table,
        select=column,
        survey_id=f"eq.{survey_id}",
    )
    return sorted({str(row[column]) for row in rows})


def selected_names(client, table, column, reference, name_column, survey_id):
    # Convert database keys to names so they match the recommendation features.
    ids = selected_ids(client, table, column, survey_id)
    rows = get_rows(client, reference, select=f"{column},{name_column}")
    names = {str(row[column]): row[name_column] for row in rows}

    if any(item not in names for item in ids):
        raise HTTPException(
            status_code=409,
            detail="Some saved preference options are unavailable. Update your survey.",
        )

    return sorted({names[item] for item in ids})


def fetch_student_preferences(client: httpx.Client):
    user_id = authenticated_user(client)

    students = get_rows(
        client,
        "student",
        select="user_id,survey_completed",
        user_id=f"eq.{user_id}",
    )

    if not students:
        raise HTTPException(status_code=403, detail="A student account is required.")
    if not students[0]["survey_completed"]:
        raise HTTPException(status_code=409, detail="Complete the onboarding survey.")

    rows = get_rows(
        client,
        "user_preferences",
        select="survey_id,budget,day,mode",
        user_id=f"eq.{user_id}",
    )
    if len(rows) != 1:
        raise HTTPException(status_code=409, detail="A saved survey is required.")

    saved = rows[0]
    survey_id = saved["survey_id"]

    if saved["budget"] is None:
        raise HTTPException(status_code=409, detail="Select your maximum budget.")

    preferences = {
        "organisers": selected_ids(
            client, "preferred_orga", "orga_id", survey_id
        ),
        "activities": selected_names(
            client, "preferred_activity", "activity_id",
            "activity", "activity_name", survey_id
        ),
        "cores": selected_names(
            client, "preferred_core", "core_id",
            "core", "core_name", survey_id
        ),
        "levels": selected_names(
            client, "preferred_level", "level_id",
            "level", "level_name", survey_id
        ),
        "times": selected_names(
            client, "preferred_time", "time_id",
            "time", "time_name", survey_id
        ),
        "day": saved["day"],
        "mode": saved["mode"],
        "budget": float(saved["budget"]),
    }

    for category in ("organisers", "activities", "cores", "levels", "times"):
        if not preferences[category]:
            raise HTTPException(
                status_code=409,
                detail=f"Select at least one preference in {category}.",
            )

    return {"survey_id": survey_id, "preferences": preferences}


@router.get("/recommendations/me/preferences")
def my_preferences(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
):
    if credentials is None:
        raise HTTPException(
            status_code=401, detail="A student access token is required."
        )

    url, key = settings()
    headers = {
        "apikey": key,
        "Authorization": f"Bearer {credentials.credentials}",
    }

    try:
        # A separate request client for every logged-in student.
        with httpx.Client(base_url=url, headers=headers, timeout=15) as client:
            return fetch_student_preferences(client)
    except httpx.RequestError:
        raise HTTPException(status_code=502, detail="Unable to reach Supabase.")
    except (ValueError, KeyError, TypeError):
        raise HTTPException(status_code=502, detail="Unexpected Supabase response.")
