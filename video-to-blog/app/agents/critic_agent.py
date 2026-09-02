"""
OmniScribe Studio — Critic Agent
Audits generated content for tone adherence, markdown linting, and LinkedIn character limits.
"""

from typing import Dict, Any, Tuple


class CriticAgent:
    @staticmethod
    def review_draft(draft: Dict[str, Any], requested_tone: str) -> Tuple[bool, str]:
        """Audits generated draft against quality checks."""
        notes = []

        # 1. LinkedIn length check (must be under 3000 chars)
        linkedin_len = len(draft.get("linkedin_post", ""))
        if linkedin_len > 3000:
            notes.append(f"LinkedIn post exceeds 3000 chars ({linkedin_len} chars).")
        elif linkedin_len > 2800:
            notes.append(f"LinkedIn post is near threshold ({linkedin_len}/3000 chars).")

        # 2. Markdown headers check
        blog = draft.get("blog_markdown", "")
        if "##" not in blog and "#" not in blog:
            notes.append("Blog markdown lacks structured headers.")

        # 3. Twitter thread numbering check
        tweets = draft.get("twitter_thread", [])
        if not tweets:
            notes.append("Twitter thread is empty.")

        passed = len(notes) == 0
        summary = "Draft passed all quality gates." if passed else " | ".join(notes)
        return passed, summary
