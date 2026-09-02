# ai_and_backend_setup.md — OmniScribe Studio
### AI & Backend Setup Guide (Zero-Cost Stack)

---

## 1. Google AI Studio (Gemini 2.0 Flash) Setup

1. Go to Google AI Studio → create a free API key (no billing account, no card).
2. Store it as `GEMINI_API_KEY` in the backend's `.env` — **never** in the Flutter app.
3. Use the **AI Studio** client mode, not Vertex AI:
```python
from google import genai
client = genai.Client(api_key=os.getenv("GEMINI_API_KEY"))  # vertexai=False
```
4. Free tier limits to design around: **15 requests/minute, 1,500 requests/day**, ~1M token context on Flash. Add `slowapi` per-IP throttling server-side so one user can't exhaust the shared daily quota.

## 2. Master Generation Prompt

Single-call JSON generation (matches NFR-01 — one inference call, not five):

```python
MASTER_PROMPT = """
You are OmniScribe Studio, an elite multimodal content repurposer and technical writer.
Analyze this video thoroughly (audio speech + visual content).
Tone: {tone}  # injected from profiles.default_tone

Output STRICT, VALID JSON only, no markdown fences, in this exact shape:
{
  "title": "SEO-friendly title, under 70 characters",
  "blog_markdown": "600-800 word markdown blog post using ## and ### headings, bold key terms, code blocks (```lang) if the video shows code",
  "linkedin_post": "Hook line, 4 emoji value-bullet insights, a call to action, exactly 4 hashtags, under 3000 characters",
  "twitter_thread": ["Tweet 1: hook + thread promise, include a 🧵", "Tweet 2: core insight", "Tweet 3: key takeaway", "Tweet 4: summary + CTA"],
  "timestamps": [{"time": "00:00", "title": "Introduction"}],
  "image_prompt": "Abstract, text-free, 4k aesthetic prompt for a blog cover thumbnail, no people, no logos"
}
"""
```

## 3. Pollinations AI Cover Art (replaces paid Imagen 3)

```python
import httpx, base64, urllib.parse

async def generate_thumbnail(prompt: str) -> str | None:
    encoded = urllib.parse.quote(f"{prompt}, text-free, cinematic, 4k, photorealistic")
    url = f"https://image.pollinations.ai/prompt/{encoded}?width=1280&height=720&nologo=true"
    try:
        async with httpx.AsyncClient(timeout=30) as http:
            res = await http.get(url)
            res.raise_for_status()
            return url  # Pollinations serves the image directly at this URL — store the URL, no need to base64/re-host for MVP
    except Exception:
        return None
```
Storing the direct Pollinations URL (rather than re-uploading to Supabase Storage) keeps Storage usage near-zero for MVP; revisit if Pollinations uptime becomes an issue.

## 4. Full `main.py` (FastAPI, zero-cost stack)

```python
import os, json
from fastapi import FastAPI, UploadFile, File, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.util import get_remote_address
from slowapi.errors import RateLimitExceeded
from pydantic import BaseModel
from google import genai
from google.genai import types
import firebase_admin
from firebase_admin import credentials, messaging
from supabase import create_client

limiter = Limiter(key_func=get_remote_address)
app = FastAPI(title="OmniScribe Studio Engine", version="1.0.0")
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

client = genai.Client(api_key=os.getenv("GEMINI_API_KEY"))
supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_SERVICE_ROLE_KEY"))
firebase_admin.initialize_app(credentials.Certificate(json.loads(os.getenv("FIREBASE_ADMIN_JSON"))))

MODEL_NAME = "gemini-2.0-flash"

@app.get("/api/v1/health")
async def health():
    return {"status": "awake"}

class UrlRequest(BaseModel):
    video_url: str
    tone: str = "developer"
    user_id: str

@app.post("/api/v1/generate-from-url")
@limiter.limit("10/minute")
async def generate_from_url(req: UrlRequest):
    try:
        prompt = MASTER_PROMPT.replace("{tone}", req.tone)
        contents = [
            types.Part.from_uri(file_uri=req.video_url, mime_type="video/*"),
            types.Part.from_text(text=prompt),
        ]
        response = client.models.generate_content(
            model=MODEL_NAME, contents=contents,
            config=types.GenerateContentConfig(response_mime_type="application/json"),
        )
        data = json.loads(response.text)
        data["cover_image_url"] = await generate_thumbnail(data.get("image_prompt", ""))
        return data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/api/v1/generate-from-upload")
@limiter.limit("10/minute")
async def generate_from_upload(file: UploadFile = File(...), tone: str = "developer"):
    video_bytes = await file.read()
    if len(video_bytes) > 200 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="File too large (max 200MB)")
    if file.content_type not in {"video/mp4", "video/quicktime", "video/webm"}:
        raise HTTPException(status_code=415, detail="Unsupported video format")
    try:
        prompt = MASTER_PROMPT.replace("{tone}", tone)
        contents = [
            types.Part.from_bytes(data=video_bytes, mime_type=file.content_type),
            types.Part.from_text(text=prompt),
        ]
        response = client.models.generate_content(
            model=MODEL_NAME, contents=contents,
            config=types.GenerateContentConfig(response_mime_type="application/json"),
        )
        data = json.loads(response.text)
        data["cover_image_url"] = await generate_thumbnail(data.get("image_prompt", ""))
        return data
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

class RefineRequest(BaseModel):
    project_id: str
    draft_field: str
    current_text: str
    user_message: str

@app.post("/api/v1/refine")
@limiter.limit("10/minute")
async def refine(req: RefineRequest):
    critic_prompt = f"Evaluate this content for clarity and give 3 concrete improvement notes:\n\n{req.current_text}"
    critic_res = client.models.generate_content(model=MODEL_NAME, contents=critic_prompt)

    updater_prompt = f"""Rewrite the following content based on this request: "{req.user_message}"
Critic notes: {critic_res.text}
Original content:
{req.current_text}
Return ONLY the rewritten content, no preamble."""
    updater_res = client.models.generate_content(model=MODEL_NAME, contents=updater_prompt)

    return {"updated_text": updater_res.text, "critic_notes": critic_res.text}

class NotifyRequest(BaseModel):
    fcm_token: str
    title: str
    body: str
    project_id: str

@app.post("/api/v1/notify")
async def notify(req: NotifyRequest):
    message = messaging.Message(
        notification=messaging.Notification(title=req.title, body=req.body),
        data={"project_id": req.project_id},
        token=req.fcm_token,
    )
    messaging.send(message)
    return {"sent": True}
```

## 5. Dockerfile (Render deploy)

```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

## 6. Deploying to Render.com (free tier, zero card)

1. Push backend code to a GitHub repo.
2. Render dashboard → New → Web Service → connect the repo.
3. Environment: Docker. Instance type: **Free**.
4. Add environment variables: `GEMINI_API_KEY`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `FIREBASE_ADMIN_JSON`.
5. Render auto-deploys on every push to `main`.
6. **Cold-start mitigation:** free instances spin down after 15 min idle. Either (a) accept the ~30-50s first-request delay and mask it with the app's "waking up the studio..." UI state, or (b) use a free external cron (e.g. cron-job.org, also zero-card) to ping `/api/v1/health` every 10 minutes during expected usage hours.

## 7. Supabase Project Setup

1. Create a free Supabase project (no card required for free tier).
2. Run the schema in `db.md` via the SQL editor or `supabase db push` from the CLI.
3. Enable Email + Google providers under Authentication → Providers.
4. Copy the `anon` public key into the Flutter app's config; copy the `service_role` key into the backend `.env` only.
5. Create the two Storage buckets (`videos` private, `covers` public) as defined in `db.md`.

## 8. Firebase Setup (Push Notifications)

1. Create a free Firebase project (Spark plan, no card).
2. Add Android + iOS + Web apps inside the Firebase console.
3. Run `flutterfire configure` in the Flutter project to generate `firebase_options.dart`.
4. Download the service account JSON for the backend; base64 or paste as `FIREBASE_ADMIN_JSON` env var.
5. On every app launch, save/update the device's FCM token into `profiles.fcm_token`.

## 9. Environment Variables Summary

**Backend `.env`:**
```
GEMINI_API_KEY=
SUPABASE_URL=
SUPABASE_SERVICE_ROLE_KEY=
FIREBASE_ADMIN_JSON=
```

**Flutter `.env` (via `flutter_dotenv`, anon-safe only):**
```
SUPABASE_URL=
SUPABASE_ANON_KEY=
BACKEND_BASE_URL=https://omniscribe-backend.onrender.com
```
