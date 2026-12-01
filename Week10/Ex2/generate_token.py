import os
import jwt

from datetime import datetime, timedelta, timezone
from dotenv import load_dotenv

load_dotenv()

JWT_SECRET = os.environ["JWT_SECRET"]

payload = {
    "sub": "user01",
    "exp": datetime.now(timezone.utc) + timedelta(hours=1)
}

token = jwt.encode(
    payload,
    JWT_SECRET,
    algorithm="HS256"
)

print(token)