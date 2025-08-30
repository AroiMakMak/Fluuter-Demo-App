
from fastapi import FastAPI
from pydantic import BaseModel
import random, time

app = FastAPI(title="Mock Worker (ASR/Quality/NLP)")

class ASRRequest(BaseModel):
    audio_b64: str | None = None

class TextRequest(BaseModel):
    text: str

@app.get("/")
def root():
    return {"ok": True}

@app.post("/asr")
def asr(req: ASRRequest):
    # คืนประโยคเดโม่เพื่อไป matching ต่อ
    return {"ok": True, "transcript": "อยากทำงานวันนี้ 1 ชั่วโมง"}

@app.post("/quality")
def quality(req: TextRequest):
    q = round(4.0 + random.random(), 2)
    return {"ok": True, "quality": q, "passed": q >= 4.0}
