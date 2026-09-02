"""
OmniScribe Studio — Health Check Endpoint
Used by Render.com and Flutter app to detect cold-starts and report readiness.
"""

from datetime import datetime
from fastapi import APIRouter
from app.core.config import settings
from app.schemas.schemas import HealthResponse

router = APIRouter()


@router.get("/health", response_model=HealthResponse)
async def health_check():
    """Uptime and health check endpoint."""
    return HealthResponse(
        status="awake",
        version=settings.VERSION,
        model_backend=settings.MODEL_BACKEND_TYPE,
        timestamp=datetime.utcnow().isoformat()
    )
