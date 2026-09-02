"""
OmniScribe Studio — YouTube Transcript Scraper
Scrapes transcripts and metadata from YouTube videos to build fine-tuning datasets.
"""

import os
import json
import argparse
from typing import List, Dict, Any

try:
    from youtube_transcript_api import YouTubeTranscriptApi
    import yt_dlp
except ImportError:
    pass


def extract_video_id(url: str) -> str:
    """Extract standard 11-char YouTube ID from URL."""
    if "youtu.be" in url:
        return url.split("/")[-1].split("?")[0]
    if "watch?v=" in url:
        return url.split("watch?v=")[-1].split("&")[0]
    return url


def fetch_transcript(video_id: str) -> List[Dict[str, Any]]:
    """Fetch subtitle segments with timestamps."""
    try:
        api = YouTubeTranscriptApi()
        transcript = api.get_transcript(video_id, languages=['en'])
        return transcript
    except Exception as e:
        print(f"[Warning] Transcript API failed for {video_id}: {e}")
        return []


def download_audio_and_metadata(video_url: str, output_dir: str = "downloads") -> Dict[str, Any]:
    """Download video metadata and audio track using yt-dlp."""
    os.makedirs(output_dir, exist_ok=True)
    ydl_opts = {
        'format': 'bestaudio/best',
        'outtmpl': os.path.join(output_dir, '%(id)s.%(ext)s'),
        'postprocessors': [{
            'key': 'FFmpegExtractAudio',
            'preferredcodec': 'mp3',
            'preferredquality': '192',
        }],
        'quiet': True,
        'no_warnings': True,
    }

    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(video_url, download=False)
            return {
                "id": info.get("id"),
                "title": info.get("title"),
                "description": info.get("description"),
                "duration": info.get("duration"),
                "channel": info.get("uploader"),
                "tags": info.get("tags", []),
            }
    except Exception as e:
        print(f"[Error] yt-dlp extraction failed: {e}")
        return {"id": extract_video_id(video_url), "title": "Unknown Video"}


def main():
    parser = argparse.ArgumentParser(description="Scrape YouTube video for OmniScribe training dataset")
    parser.add_argument("--urls", nargs="+", help="YouTube video URLs or IDs", required=False)
    parser.add_argument("--output", default="dataset_pipeline/raw_transcripts.json", help="Output JSON path")
    args = parser.parse_args()

    sample_urls = args.urls or [
        "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "https://www.youtube.com/watch?v=kqtD5dpn9C8",
    ]

    os.makedirs(os.path.dirname(args.output) or ".", exist_ok=True)
    scraped_data = []

    for url in sample_urls:
        vid = extract_video_id(url)
        print(f"[Scraping] Processing {vid}...")
        meta = download_audio_and_metadata(url)
        transcript = fetch_transcript(vid)
        scraped_data.append({
            "video_id": vid,
            "metadata": meta,
            "transcript_segments": transcript,
            "full_text": " ".join([seg.get("text", "") for seg in transcript])
        })

    with open(args.output, "w", encoding="utf-8") as f:
        json.dump(scraped_data, f, indent=2, ensure_ascii=False)

    print(f"[Success] Saved {len(scraped_data)} video transcripts to {args.output}")


if __name__ == "__main__":
    main()
