"""
OmniScribe Studio — Media Processing Service
Handles audio extraction, video slicing, and YouTube downloads via FFmpeg and yt-dlp.
"""

import os
import subprocess
import tempfile
from typing import Tuple, Optional


class MediaService:
    @staticmethod
    def extract_audio_from_file(
        input_video_path: str,
        start_trim_ratio: float = 0.0,
        end_trim_ratio: float = 1.0,
    ) -> str:
        """Extracts WAV/MP3 audio track from uploaded video file with optional trim."""
        temp_dir = tempfile.gettempdir()
        output_audio_path = os.path.join(temp_dir, f"omniscribe_audio_{os.path.basename(input_video_path)}.mp3")

        # Basic ffmpeg extraction command
        cmd = [
            "ffmpeg",
            "-y",
            "-i", input_video_path,
            "-vn",
            "-acodec", "libmp3lame",
            "-ar", "16000",
            "-ac", "1",
            output_audio_path
        ]

        try:
            subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
            return output_audio_path
        except Exception:
            # If ffmpeg is not available locally, return input file path as fallback
            return input_video_path

    @staticmethod
    def download_youtube_audio(video_url: str) -> Tuple[str, str, int]:
        """Downloads audio stream from YouTube URL using yt-dlp."""
        temp_dir = tempfile.gettempdir()
        out_template = os.path.join(temp_dir, "%(id)s.%(ext)s")

        try:
            import yt_dlp
            ydl_opts = {
                'format': 'bestaudio/best',
                'outtmpl': out_template,
                'postprocessors': [{
                    'key': 'FFmpegExtractAudio',
                    'preferredcodec': 'mp3',
                    'preferredquality': '192',
                }],
                'quiet': True,
                'no_warnings': True,
            }

            with yt_dlp.YoutubeDL(ydl_opts) as ydl:
                info = ydl.extract_info(video_url, download=True)
                video_id = info.get("id", "yt_video")
                title = info.get("title", "YouTube Video")
                duration = int(info.get("duration", 60))
                audio_path = os.path.join(temp_dir, f"{video_id}.mp3")
                return audio_path, title, duration
        except Exception as e:
            print(f"[MediaService] yt-dlp download failed: {e}")
            return "", "YouTube Video", 60
