"""
OmniScribe Studio — Updater Agent
Executes conversational refinement requested by the creator.
"""

from typing import List, Dict, Any
from app.services.ai_inference_service import AIInferenceService


class UpdaterAgent:
    def __init__(self, inference_service: AIInferenceService):
        self.inference = inference_service

    def refine(
        self,
        target_field: str,
        current_content: str,
        user_message: str,
        history: List[Dict[str, Any]],
    ) -> str:
        """Executes targeted field refinement."""
        return self.inference.refine_content_field(
            target_field=target_field,
            current_content=current_content,
            user_message=user_message,
            history=history,
        )
