"""
OmniScribe Studio — Refiner Endpoints
Handles conversational refinement using the multi-agent Critic and Updater loop.
"""

from fastapi import APIRouter, HTTPException
from app.schemas.schemas import RefineRequest, RefineResponse
from app.agents.orchestrator import Orchestrator

router = APIRouter()
orchestrator = Orchestrator()


@router.post("/refine", response_model=RefineResponse)
async def refine_draft(req: RefineRequest):
    """Refines a specific draft field using multi-turn conversational agents."""
    try:
        result = orchestrator.refine_draft_field(
            project_id=req.project_id,
            target_field=req.target_field,
            current_content="",
            user_message=req.user_message,
            history=req.history,
        )
        return RefineResponse(**result)
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Refinement failed: {str(e)}")
