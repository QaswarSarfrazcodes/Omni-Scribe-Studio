"""
OmniScribe Studio — Cover Art Generation Service
Generates 1280x720 4K cover images using Flux.1 Schnell through Pollinations AI.
"""

import random
import urllib.parse
from typing import Optional


class PollinationsService:
    @staticmethod
    def generate_cover_url(
        prompt: str,
        seed: Optional[int] = None,
        width: int = 1280,
        height: int = 720,
    ) -> str:
        """Generates a direct URL for Flux.1-schnell image synthesis."""
        used_seed = seed if seed is not None else random.randint(100000, 999999)
        enhanced_prompt = f"{prompt}, modern glowing neon mint and emerald accents, text-free, 4k digital art, wallpaper, ultra-detailed"
        encoded = urllib.parse.quote(enhanced_prompt)
        return f"https://image.pollinations.ai/prompt/{encoded}?width={width}&height={height}&seed={used_seed}&nologo=true"
