"""
OmniScribe Studio — Request & Response Schemas
Pydantic contracts matching TRD and API specifications.
"""

from typing import List, Dict, Optional, Any
from pydantic import BaseModel, Field


class ChapterTimestamp(BaseModel):
    time: str = Field(..., description="Timestamp in MM:SS format (e.g. 01:15)")
    title: str = Field(..., description="Chapter section title")


class GenerationResponse(BaseModel):
    id: str
    title: str
    video_url: Optional[str] = None
    blog_markdown: str
    linkedin_post: str
    twitter_thread: List[str]
    timestamps: List[ChapterTimestamp]
    image_prompt: str
    cover_image_url: str
    tone: str = "Developer"
    duration_formatted: str = "0:45"
    time_ago: str = "Just now"
    word_count: str = "1,050 words"
    status: str = "completed"


class UrlGenerationRequest(BaseModel):
    video_url: str = Field(..., description="YouTube or direct video URL")
    tone: str = Field("Developer", description="Developer, Casual, or Executive")
    user_id: Optional[str] = None


class RefineRequest(BaseModel):
    project_id: str
    target_field: str = Field("blog", description="blog, linkedin, or twitter")
    user_message: str
    history: List[Dict[str, Any]] = Field(default_factory=list)


class RefineResponse(BaseModel):
    project_id: str
    target_field: str
    updated_text: str
    critic_notes: Optional[str] = None


class CoverRegenerationRequest(BaseModel):
    image_prompt: str
    seed: Optional[int] = None


class CoverRegenerationResponse(BaseModel):
    image_prompt: str
    cover_image_url: str


class HealthResponse(BaseModel):
    status: str
    version: str
    model_backend: str
    timestamp: str
