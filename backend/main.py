from fastapi import FastAPI, HTTPException
import requests
from dotenv import load_dotenv
import os
from database import engine, SessionLocal, Base
from models import ChatHistory
from schemas import ChatRequest, ChatResponse
from datetime import datetime
from fastapi.responses import JSONResponse

load_dotenv()

app = FastAPI()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
GEMINI_URL = os.getenv("GEMINI_URL")

# Create table if not exists
Base.metadata.create_all(bind=engine)

@app.post("/chat", response_model=ChatResponse)
def chat_endpoint(req: ChatRequest):
    prompt = f"""
Kamu adalah teman yang sedang ngobrol santai. Berikan response yang natural dan personal untuk masalah tidur.

User: {req.message}

Berikan saran yang:
- Natural seperti teman ngobrol
- Tidak menggunakan bullet points
- Menggunakan bahasa sehari-hari
- Memberikan saran praktis
- Menambahkan emoji yang relevan
- Mengajukan pertanyaan lanjutan

JANGAN gunakan template atau format yang sama.
"""
    payload = {
        "contents": [
            {
                "parts": [
                    {"text": prompt}
                ]
            }
        ],
        "generationConfig": {
            "temperature": 0.95,
            "topK": 60,
            "topP": 0.99,
            "maxOutputTokens": 300
        }
    }
    try:
        r = requests.post(
            f"{GEMINI_URL}?key={GEMINI_API_KEY}",
            json=payload,
            headers={"Content-Type": "application/json"}
        )
        if r.status_code == 200:
            data = r.json()
            text = (
                data.get("candidates", [{}])[0]
                .get("content", {})
                .get("parts", [{}])[0]
                .get("text", "")
            )
            if not text:
                raise Exception("Empty response from Gemini")
            # Simpan ke database
            db = SessionLocal()
            try:
                chat = ChatHistory(user_message=req.message, ai_response=text)
                db.add(chat)
                db.commit()
            finally:
                db.close()
            return ChatResponse(response=text)
        else:
            raise Exception(f"Gemini API error: {r.status_code} {r.text}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
