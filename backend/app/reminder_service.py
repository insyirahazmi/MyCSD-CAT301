
from datetime import datetime, time, timedelta, timezone
from app.supabase_client import supabase

# Malaysian time zone (UTC+8).
MYT = timezone(timedelta(hours=8))


# Calculate reminder time.
def calculate_reminder_time(event_datetime):
    event_time = datetime.fromisoformat(
        event_datetime.replace("Z", "+00:00")
    ).astimezone(MYT)

    reminder_time = datetime.combine(
        event_time.date(),
        time(8, 0),
        tzinfo=MYT
    )

    if reminder_time >= event_time:
        reminder_time = event_time - timedelta(hours=1)

    return reminder_time


# Retrieve bookmarked events.
def get_bookmarked_events():
    response = supabase.table("bookmark").select(
        """
        user_id,
        event_id,
        event:event_id (
            event_name,
            start_at,
            end_at,
            registration_required,
            registration_deadline,
            event_status
        )
        """
    ).execute()

    return response.data


# Retrieve confirmed registrations.
def get_registered_events():
    response = supabase.table("event_registration").select(
        """
        user_id,
        event_id,
        registration_status,
        event:event_id (
            event_name,
            start_at,
            end_at,
            registration_required,
            registration_deadline,
            event_status
        )
        """
    ).eq("registration_status", "confirmed").execute()

    return response.data


# Generate eligible reminders.
def generate_reminders():
    bookmarks = get_bookmarked_events()
    registrations = get_registered_events()

    reminders = []
    now = datetime.now(MYT)

    registered_pairs = {
        (row["user_id"], row["event_id"])
        for row in registrations
    }

    # 1. Event day reminders.
    for row in registrations:
        event = row["event"]

        if not event or event["event_status"] != "approved":
            continue

        start = datetime.fromisoformat(
            event["start_at"].replace("Z", "+00:00")
        ).astimezone(MYT)

        if start <= now:
            continue

        reminders.append({
            "user_id": row["user_id"],
            "event_id": row["event_id"],
            "notification_type": "event_day",
            "title": "Event Day Reminder",
            "message": (
                f"{event['event_name']} is happening on "
                f"{start.strftime('%d %b %Y at %I:%M %p')}."
            ),
            "schedule_at": calculate_reminder_time(
                event["start_at"]
            ).isoformat(),
            "status": "pending"
        })

    # 2. Registration deadline reminders.
    for row in bookmarks:
        event = row["event"]

        if not event or event["event_status"] != "approved":
            continue

        if not event["registration_required"]:
            continue

        if not event["registration_deadline"]:
            continue

        pair = (row["user_id"], row["event_id"])

        if pair in registered_pairs:
            continue

        deadline = datetime.fromisoformat(
            event["registration_deadline"].replace("Z", "+00:00")
        ).astimezone(MYT)

        if deadline <= now:
            continue

        reminders.append({
            "user_id": row["user_id"],
            "event_id": row["event_id"],
            "notification_type": "registration_deadline",
            "title": "Registration Deadline Reminder",
            "message": (
                f"Registration for {event['event_name']} "
                f"closes on {deadline.strftime('%d %b %Y at %I:%M %p')}."
            ),
            "schedule_at": calculate_reminder_time(
                event["registration_deadline"]
            ).isoformat(),
            "status": "pending"
        })

    return reminders

# Synchronise reminders with current event records.
def save_reminders():
    reminders = generate_reminders()

    existing = supabase.table("notification").select(
        "*"
    ).execute().data

    def reminder_key(row):
        return (
            row["user_id"],
            row["event_id"],
            row["notification_type"]
        )

    existing_map = {
        reminder_key(row): row
        for row in existing
    }

    eligible_keys = {
        reminder_key(row)
        for row in reminders
    }

    # Create or update eligible reminders.
    for reminder in reminders:
        old = existing_map.get(reminder_key(reminder))

        if old is None:
            supabase.table("notification").upsert(
                reminder,
                on_conflict="user_id,event_id,notification_type",
                ignore_duplicates=True
            ).execute()

        elif old["status"] in ["pending", "cancelled"]:
            supabase.table("notification").update({
                "title": reminder["title"],
                "message": reminder["message"],
                "schedule_at": reminder["schedule_at"],
                "status": "pending"
            }).eq(
                "notification_id", old["notification_id"]
            ).in_(
                "status", ["pending", "cancelled"]
            ).execute()

    # Cancel reminders that are no longer eligible.
    for old in existing:
        if (
            old["status"] == "pending"
            and reminder_key(old) not in eligible_keys
        ):
            supabase.table("notification").update({
                "status": "cancelled"
            }).eq(
                "notification_id", old["notification_id"]
            ).eq("status", "pending").execute()

    print("Reminder synchronisation successful!")
    print("Total eligible reminders:", len(reminders))

# Test reminder storage.
if __name__ == "__main__":
    save_reminders()