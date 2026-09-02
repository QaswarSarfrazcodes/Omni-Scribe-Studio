"""
OmniScribe Studio — Master Multi-Agent Orchestrator
Coordinates Whisper transcription, multi-agent drafting, quality reviews, and 4K cover generation.
"""

import uuid
import time
from typing import Dict, Any, Optional

from app.schemas.schemas import GenerationResponse, ChapterTimestamp
from app.services.media_service import MediaService
from app.services.whisper_service import WhisperService
from app.services.pollinations_service import PollinationsService
from app.services.ai_inference_service import AIInferenceService
from app.agents.critic_agent import CriticAgent
from app.agents.updater_agent import UpdaterAgent


class Orchestrator:
    def __init__(self):
        self.media_service = MediaService()
        self.whisper_service = WhisperService()
        self.pollinations_service = PollinationsService()
        self.inference_service = AIInferenceService()
        self.critic_agent = CriticAgent()
        self.updater_agent = UpdaterAgent(self.inference_service)

    async def generate_from_uploaded_file(
        self,
        file_path: str,
        tone: str = "Developer",
        start_trim: float = 0.0,
        end_trim: float = 1.0,
    ) -> GenerationResponse:
        """Processes uploaded video file through the end-to-end multi-agent pipeline."""
        start_time = time.time()
        project_id = f"proj-{uuid.uuid4().hex[:8]}"

        # 1. Extract audio
        audio_path = self.media_service.extract_audio_from_file(file_path, start_trim, end_trim)

        # 2. Transcribe & generate timestamps
        transcript, timestamps = self.whisper_service.transcribe(audio_path)

        # 3. Multi-agent drafting
        draft = self.inference_service.generate_omnichannel_content(transcript, tone)

        # 4. Critic quality review
        passed, critic_notes = self.critic_agent.review_draft(draft, tone)

        # 5. Synthesize 4K Cover Art
        image_prompt = draft.get("image_prompt", f"Modern high-tech graphics for {tone} presentation")
        cover_url = self.pollinations_service.generate_cover_url(image_prompt)

        # 6. Format Chapter Timestamps
        raw_timestamps = draft.get("timestamps", timestamps)
        chapter_models = [
            ChapterTimestamp(time=t.get("time", "00:00"), title=t.get("title", "Section"))
            for t in raw_timestamps
        ]

        # Calculate word count
        blog_text = draft.get("blog_markdown", "")
        word_count = len(blog_text.split())

        return GenerationResponse(
            id=project_id,
            title=draft.get("title", "OmniScribe Synthesized Guide"),
            video_url=file_path,
            blog_markdown=blog_text,
            linkedin_post=draft.get("linkedin_post", ""),
            twitter_thread=draft.get("twitter_thread", []),
            timestamps=chapter_models,
            image_prompt=image_prompt,
            cover_image_url=cover_url,
            tone=tone,
            duration_formatted="0:45",
            time_ago="Just now",
            word_count=f"{word_count:,} words",
            status="completed"
        )

    async def generate_from_url(
        self,
        video_url: str,
        tone: str = "Developer",
    ) -> GenerationResponse:
        """Processes YouTube / web video link."""
        project_id = f"yt-{uuid.uuid4().hex[:8]}"

        # 1. Download audio stream
        audio_path, video_title, duration_sec = self.media_service.download_youtube_audio(video_url)

        # 2. Transcribe
        transcript, timestamps = self.whisper_service.transcribe(audio_path)

        # 3. Draft omnichannel content
        draft = self.inference_service.generate_omnichannel_content(transcript, tone)

        # 4. Generate cover art
        image_prompt = draft.get("image_prompt", f"Cover art for {video_title}")
        cover_url = self.pollinations_service.generate_cover_url(image_prompt)

        raw_timestamps = draft.get("timestamps", timestamps)
        chapter_models = [
            ChapterTimestamp(time=t.get("time", "00:00"), title=t.get("title", "Section"))
            for t in raw_timestamps
        ]

        blog_text = draft.get("blog_markdown", "")
        word_count = len(blog_text.split())
        mins = duration_sec // 60
        secs = duration_sec % 60

        return GenerationResponse(
            id=project_id,
            title=draft.get("title", video_title),
            video_url=video_url,
            blog_markdown=blog_text,
            linkedin_post=draft.get("linkedin_post", ""),
            twitter_thread=draft.get("twitter_thread", []),
            timestamps=chapter_models,
            image_prompt=image_prompt,
            cover_image_url=cover_url,
            tone=tone,
            duration_formatted=f"{mins}:{secs:02d}",
            time_ago="Just now",
            word_count=f"{word_count:,} words",
            status="completed"
        )

    def refine_draft_field(
        self,
        project_id: str,
        target_field: str,
        current_content: str,
        user_message: str,
        history: list,
    ) -> Dict[str, str]:
        """Runs conversational refiner agent on selected draft field."""
        updated = self.updater_agent.refine(
            target_field=target_field,
            current_content=current_content,
            user_message=user_message,
            history=history,
        )
        return {
            "project_id": project_id,
            "target_field": target_field,
            "updated_text": updated,
            "critic_notes": f"Refined {target_field} according to: '{user_message}'"
        }
