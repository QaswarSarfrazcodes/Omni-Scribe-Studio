"""
OmniScribe Studio — Generation Endpoints
Handles multipart video upload and URL generation requests.
"""

import os
import tempfile
import shutil
from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from app.schemas.schemas import GenerationResponse, UrlGenerationRequest
from app.agents.orchestrator import Orchestrator

router = APIRouter()
orchestrator = Orchestrator()


@router.post("/generate-from-upload", response_model=GenerationResponse)
async def generate_from_upload(
    file: UploadFile = File(...),
    tone: str = Form("Developer"),
    start_trim: float = Form(0.0),
    end_trim: float = Form(1.0),
):
    """Processes uploaded MP4/MOV/audio file into omnichannel content."""
    temp_dir = tempfile.gettempdir()
    file_path = os.path.join(temp_dir, file.filename or "uploaded_media.mp4")

    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    try:
        result = await orchestrator.generate_from_uploaded_file(
            file_path=file_path,
            tone=tone,
            start_trim=start_trim,
            end_trim=end_trim,
        )
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Generation pipeline failed: {str(e)}")


@router.post("/generate-from-url", response_model=GenerationResponse)
async def generate_from_url(req: UrlGenerationRequest):
    """Processes YouTube or web video URL into omnichannel content."""
    if not req.video_url.startswith("http://") and not req.video_url.startswith("https://"):
        raise HTTPException(status_code=400, detail="Invalid video URL provided.")

    try:
        result = await orchestrator.generate_from_url(
            video_url=req.video_url,
            tone=req.tone,
        )
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"URL synthesis failed: {str(e)}")
