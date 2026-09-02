"""
OmniScribe Studio — Cover Art Endpoints
Handles 4K cover image regeneration with custom seeds.
"""

from fastapi import APIRouter
from app.schemas.schemas import CoverRegenerationRequest, CoverRegenerationResponse
from app.services.pollinations_service import PollinationsService

router = APIRouter()


@router.post("/regenerate-cover", response_model=CoverRegenerationResponse)
async def regenerate_cover(req: CoverRegenerationRequest):
    """Regenerates a 1280x720 4K cover art image using Flux.1 Schnell."""
    url = PollinationsService.generate_cover_url(
        prompt=req.image_prompt,
        seed=req.seed,
    )
    return CoverRegenerationResponse(
        image_prompt=req.image_prompt,
        cover_image_url=url,
    )
