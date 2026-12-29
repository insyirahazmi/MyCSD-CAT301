from datetime import datetime, timezone
from firebase_admin import messaging
from app import firebase_client
from app.supabase_client import supabase
from app.reminder_service import save_reminders


def send_due_notifications():
    now = datetime.now(timezone.utc).isoformat()

    # Retrieve pending notifications that are due.
    notifications = supabase.table("notification").select(
        "*"
    ).eq(
        "status", "pending"
    ).lte(
        "schedule_at", now
    ).execute().data

    if not notifications:
        print("No notifications due.")
        return

    for notification in notifications:

        # Retrieve the student's device tokens.
        tokens = supabase.table("device_token").select(
            "fcm_token"
        ).eq(
            "user_id", notification["user_id"]
        ).execute().data

        # Send push notifications to registered devices.
        for token in tokens:
            try:
                message = messaging.Message(
                    notification=messaging.Notification(
                        title=notification["title"],
                        body=notification["message"]
                    ),
                    token=token["fcm_token"]
                )

                messaging.send(message)
                print("Push notification sent successfully.")

            except Exception as e:
                print("Push notification failed:", type(e).__name__)

        # Make the notification available in the app.
        supabase.table("notification").update({
            "status": "sent",
            "sent_at": datetime.now(timezone.utc).isoformat()
        }).eq(
            "notification_id",
            notification["notification_id"]
        ).eq(
            "status", "pending"
        ).execute()

        print("In-app notification published.")


if __name__ == "__main__":
    save_reminders()
    send_due_notifications()