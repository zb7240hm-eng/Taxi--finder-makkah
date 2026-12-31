import os
import re
import asyncio
from telethon import TelegramClient, events
from telethon.sessions import StringSession

API_ID = int(os.environ["API_ID"])
API_HASH = os.environ["API_HASH"]
SESSION_STRING = os.environ["SESSION_STRING"]
BOT_TOKEN = os.environ["BOT_TOKEN"]
TARGET_CHAT_ID = int(os.environ["TARGET_CHAT_ID"])

user_client = TelegramClient(
    StringSession(SESSION_STRING),
    API_ID,
    API_HASH
)

bot_client = TelegramClient(
    "taxi_bot",
    API_ID,
    API_HASH
)

KEYWORDS = [
    "такси", "водитель", "трансфер", "поездка",
    "нужна машина", "нужен водитель", "ищу машину",
    "мекка", "медина", "джидда", "таиф",
    "рияд", "катар", "аэропорт",
    "taxi", "transfer", "driver",
    "такси керек", "машина керак",
    "мошин", "ронанда", "сафар"
]

arabic_pattern = re.compile(r"[\u0600-\u06FF]")

@user_client.on(events.NewMessage)
async def find_passengers(event):
    if not event.is_group:
        return

    message = event.raw_text or ""
    if not message:
        return

    if arabic_pattern.search(message):
        return

    if not any(word in message.lower() for word in KEYWORDS):
        return

    chat = await event.get_chat()
    title = getattr(chat, "title", "Telegram группа")

    username = getattr(chat, "username", None)
    link = f"https://t.me/{username}" if username else "Ссылка недоступна"

    result = (
        "🚕 TAXI FINDER MAKKAH\n\n"
        f"📍 Группа: {title}\n"
        f"💬 Заявка:\n{message}\n\n"
        f"🔗 {link}"
    )

    await bot_client.send_message(TARGET_CHAT_ID, result)


async def main():
    await bot_client.start(bot_token=BOT_TOKEN)
    await user_client.start()
    print("TAXI FINDER MAKKAH запущен!")
    await user_client.run_until_disconnected()


asyncio.run(main())
