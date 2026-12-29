import time
from app.reminder_service import save_reminders
from app.notification_sender import send_due_notifications

CHECK_INTERVAL = 60

if __name__ == "__main__":
    print("MyCSD reminder worker started.")

    try:
        while True:
            try:
                save_reminders()
                send_due_notifications()

            except Exception as e:
                print("Reminder worker error:", type(e).__name__)

            time.sleep(CHECK_INTERVAL)

    except KeyboardInterrupt:
        print("Reminder worker stopped.")