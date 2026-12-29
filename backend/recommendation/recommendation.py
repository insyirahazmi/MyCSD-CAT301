"""MyCSD Module 4: content-based recommendation using cosine similarity.

Local prototype based on the group's example event workbook.
The demo routes use only sample events, not real Supabase user records.
"""

import json

import httpx
from datetime import datetime, timedelta, timezone
from decimal import Decimal
from math import sqrt
from pathlib import Path
from typing import Literal

from fastapi import Depends, FastAPI, HTTPException, Query
from fastapi.security import HTTPAuthorizationCredentials
from fastapi.middleware.cors import CORSMiddleware
from pydantic import AwareDatetime, BaseModel, Field, ValidationError

# Event times in the sample spreadsheet are Malaysia local time.
MYT = timezone(timedelta(hours=8))
DEMO_DATE = datetime(2026, 12, 18, tzinfo=MYT)

app = FastAPI(title="MyCSD Recommendation API")

# Allow Flutter Web on the local development computer.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_methods=["GET", "POST"],
    allow_headers=["Authorization", "Accept", "Content-Type"],
)


class Preferences(BaseModel):
    organisers: set[str] = Field(min_length=1, max_length=5)
    activities: set[str] = Field(min_length=1, max_length=5)
    cores: set[str] = Field(min_length=1, max_length=5)
    levels: set[str] = Field(min_length=1)
    times: set[str] = Field(min_length=1)
    day: Literal["Weekdays", "Weekends", "Any day"]
    mode: Literal["Physical", "Online", "Hybrid", "No preference"]
    budget: Decimal = Field(ge=0)


class Event(BaseModel):
    event_id: str
    event_name: str
    orga_id: str
    activity_name: str
    core_name: str
    level_name: str
    mode: str
    event_fee: Decimal = Field(ge=0)
    start_at: AwareDatetime
    end_at: AwareDatetime
    event_status: str
    registration_required: bool
    registration_deadline: AwareDatetime | None = None
    # Optional display information: not used for similarity scoring.
    venue: str | None = None
    event_desc: str | None = None


def normalise(value: str) -> str:
    return value.strip().casefold()


def feature(category: str, value: str) -> str:
    return f"{category}:{normalise(value)}"


def time_slot(start_at: datetime) -> str:
    """Determine the preferred time category using the event start time."""
    hour = start_at.astimezone(MYT).hour

    if 6 <= hour < 12:
        return "Morning"
    if 12 <= hour < 17:
        return "Afternoon"
    if 17 <= hour < 20:
        return "Evening"
    return "Night"


def student_features(preferences: Preferences) -> set[str]:
    """Represent the student's choices as a binary feature vector."""
    features = set()

    groups = {
        "organiser": preferences.organisers,
        "activity": preferences.activities,
        "core": preferences.cores,
        "level": preferences.levels,
        "time": preferences.times,
    }

    for category, values in groups.items():
        for value in values:
            features.add(feature(category, value))

    if preferences.day != "Any day":
        features.add(feature("day", preferences.day))

    if preferences.mode != "No preference":
        features.add(feature("mode", preferences.mode))

    return features


def event_features(event: Event, preferences: Preferences) -> set[str]:
    """Represent the event attributes in the same feature space."""
    local_start = event.start_at.astimezone(MYT)
    day = "Weekends" if local_start.weekday() >= 5 else "Weekdays"

    features = {
        feature("organiser", event.orga_id),
        feature("activity", event.activity_name),
        feature("core", event.core_name),
        feature("level", event.level_name),
        feature("time", time_slot(event.start_at)),
    }

    # Exclude unrestricted categories from BOTH vectors.
    if preferences.day != "Any day":
        features.add(feature("day", day))

    if preferences.mode != "No preference":
        features.add(feature("mode", event.mode))

    return features


def cosine_similarity(a: set[str], b: set[str]) -> float:
    """For binary vectors, dot product equals the count of common features."""
    if not a or not b:
        return 0.0
    dot_product = len(a & b)
    magnitude = sqrt(len(a)) * sqrt(len(b))
    return dot_product / magnitude


def eligible(event: Event, preferences: Preferences, now: datetime) -> bool:
    # The workbook uses 'approved' for available events.
    # A separate publication/visibility rule must be added if the final
    # event module distinguishes approved events from published events.
    if normalise(event.event_status) != "approved":
        return False
    if event.start_at <= now or event.end_at <= event.start_at:
        return False
    if event.event_fee > preferences.budget:
        return False
    if (
        event.registration_required
        and event.registration_deadline is not None
        and event.registration_deadline <= now
    ):
        return False
    return True


def recommend_events(
    preferences: Preferences,
    events: list[Event],
    now: datetime | None = None,
    limit: int = 5,
) -> list[dict]:
    """Filter eligible events and return the highest similarity scores."""
    now = now if now is not None else datetime.now(MYT)
    student = student_features(preferences)
    ranked = []

    for event in events:
        if not eligible(event, preferences, now):
            continue

        features = event_features(event, preferences)
        score = cosine_similarity(student, features)

        # Do not recommend events with no matching features.
        if score <= 0:
            continue

        ranked.append((score, event, sorted(student & features)))

    # Higher similarity first, earlier start time breaks equal scores.
    ranked.sort(key=lambda row: (-row[0], row[1].start_at, row[1].event_id))

    return [
        {
            "event_id": event.event_id,
            "event_name": event.event_name,
            "event_fee": float(event.event_fee),
            "similarity_score": round(score, 4),
            "start_at": event.start_at.isoformat(),
            "end_at": event.end_at.isoformat(),
            "core_name": event.core_name,
            "activity_name": event.activity_name,
            "level_name": event.level_name,
            "mode": event.mode,
            "venue": event.venue,
            "event_desc": event.event_desc,
            "registration_required": event.registration_required,
            "registration_deadline": (
                event.registration_deadline.isoformat()
                if event.registration_deadline is not None else None
            ),
            "matched_preferences": matches,
        }
        for score, event, matches in ranked[:limit]
    ]


def load_sample_events() -> list[Event]:
    path = Path(__file__).with_name("sample_events.json")
    with path.open(encoding="utf-8") as file:
        return [Event.model_validate(row) for row in json.load(file)]


def example_preferences() -> Preferences:
    return Preferences(
        organisers={"O001"},
        activities={"Workshop"},
        cores={"Intellectual"},
        levels={"University"},
        times={"Morning"},
        day="Weekdays",
        mode="Physical",
        budget=10,
    )


@app.get("/recommendations/demo")
def demo_recommendations():
    """Run against a fixed example profile and the 50 sample events."""
    results = recommend_events(
        example_preferences(), load_sample_events(), now=DEMO_DATE
    )
    return {"as_of": DEMO_DATE.isoformat(), "recommendations": results}


@app.post("/recommendations/preview")
def preview_recommendations(
    preferences: Preferences,
    limit: int = Query(default=5, ge=1, le=20),
):
    """Try different example preferences in the FastAPI documentation."""
    results = recommend_events(
        preferences, load_sample_events(), now=DEMO_DATE, limit=limit
    )
    return {"as_of": DEMO_DATE.isoformat(), "recommendations": results}

# Add the authenticated Supabase student-preference endpoint.
from supabase_preferences import (
    bearer,
    fetch_student_preferences,
    get_rows,
    router as preferences_router,
    settings,
)
app.include_router(preferences_router)


# Live recommendation using the group's EVENT table.
def fetch_live_events(
    client: httpx.Client,
    preferences: Preferences,
    now: datetime,
) -> list[Event]:
    """Read approved, upcoming events using the student's own Supabase token."""
    columns = (
        "event_id,event_name,orga_id,activity_id,core_id,level_id,"
        "mode,event_fee,start_at,end_at,event_status,"
        "registration_required,registration_deadline,venue,event_desc"
    )

    rows = []
    page_size = 100
    offset = 0

    # Use pagination so we can rank more than a single API response page.
    while True:
        page = get_rows(
            client,
            "event",
            select=columns,
            event_status="eq.approved",
            start_at=f"gt.{now.isoformat()}",
            event_fee=f"lte.{preferences.budget}",
            order="event_id.asc",
            limit=page_size,
            offset=offset,
        )
        if not page:
            break
        rows.extend(page)
        if len(page) < page_size:
            break
        offset += len(page)

    # A new database may not contain any events yet.
    if not rows:
        return []

    lookup_tables = {
        "activity": ("activity_id", "activity_name"),
        "core": ("core_id", "core_name"),
        "level": ("level_id", "level_name"),
    }

    lookups = {}
    for table, (id_column, name_column) in lookup_tables.items():
        options = get_rows(client, table, select=f"{id_column},{name_column}")
        lookups[table] = {
            str(option[id_column]): option[name_column]
            for option in options
        }

    events = []
    for row in rows:
        # Convert foreign keys to the same names used by student preferences.
        event_data = dict(row)
        for table, (id_column, name_column) in lookup_tables.items():
            value = lookups[table].get(str(row[id_column]))
            if not value:
                raise HTTPException(
                    status_code=502,
                    detail=f"Unable to resolve an event's {table}. Check lookup permissions.",
                )
            event_data[name_column] = value

        events.append(Event.model_validate(event_data))

    return events


def add_organiser_names(
    client: httpx.Client,
    events: list[Event],
    results: list[dict],
) -> None:
    """Add names to the ranked events only, using the student's RLS access."""
    if not results:
        return
    event_organisers = {event.event_id: event.orga_id for event in events}
    organiser_ids = sorted({
        event_organisers[item["event_id"]] for item in results
    })

    try:
        rows = get_rows(
            client, "organiser",
            select="orga_id,orga_name",
            orga_id="in.(" + ",".join(organiser_ids) + ")",
        )
        names = {str(row["orga_id"]): row["orga_name"] for row in rows}
    except (HTTPException, httpx.RequestError, ValueError, KeyError, TypeError):
        # Display enrichment must not prevent recommendations if organiser
        # names are unavailable under the current permission settings.
        names = {}

    for item in results:
        item["organiser_name"] = names.get(event_organisers[item["event_id"]])


@app.get("/recommendations/me")
def my_recommendations(
    limit: int = Query(default=5, ge=1, le=20),
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
):
    """Recommend actual database events to the authenticated student."""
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
        # Use the logged-in student's access token, preserving Supabase RLS.
        with httpx.Client(base_url=url, headers=headers, timeout=15) as client:
            saved = fetch_student_preferences(client)
            try:
                preferences = Preferences.model_validate(saved["preferences"])
            except ValidationError as exc:
                raise HTTPException(
                    status_code=409,
                    detail="Saved preferences do not match the recommendation format.",
                ) from exc

            now = datetime.now(MYT)
            events = fetch_live_events(client, preferences, now)
            results = recommend_events(preferences, events, now=now, limit=limit)
            add_organiser_names(client, events, results)

            return {
                "as_of": now.isoformat(),
                "survey_id": saved["survey_id"],
                "events_considered": len(events),
                "recommendations": results,
            }

    except httpx.RequestError as exc:
        raise HTTPException(
            status_code=502, detail="Unable to reach Supabase."
        ) from exc
    except (ValueError, KeyError, TypeError) as exc:
        raise HTTPException(
            status_code=502, detail="Unexpected Supabase event data."
        ) from exc