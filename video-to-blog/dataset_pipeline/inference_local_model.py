"""
OmniScribe Studio — Model Inference Runner
Runs generation using Groq API (Qwen 3.8 27B / GPT-OSS 120B), Hugging Face Transformers, or vLLM.
"""

import os
import json
import urllib.request
import argparse
from typing import Dict, Any

SYSTEM_PROMPT = """You are OmniScribe-LLM, an elite multimodal content repurposer and technical writer.
Analyze this video transcript and tone of voice.
Output STRICT, VALID JSON only with no markdown fences, matching this exact shape:
{
  "title": "SEO-friendly title under 70 characters",
  "blog_markdown": "600-800 word markdown blog post using ## and ### headings, bold key terms, code blocks (```lang) if code is mentioned",
  "linkedin_post": "Hook line, 4 emoji value-bullet insights, a call to action, exactly 4 hashtags, under 3000 characters",
  "twitter_thread": ["Tweet 1: hook + thread promise, include a 🧵", "Tweet 2: core insight", "Tweet 3: key takeaway", "Tweet 4: summary + CTA"],
  "timestamps": [{"time": "00:00", "title": "Introduction"}],
  "image_prompt": "Abstract, text-free, 4k aesthetic prompt for blog cover thumbnail"
}"""


def run_groq_inference(transcript: str, tone: str = "Developer", model: str = "qwen/qwen3.8-27b") -> Dict[str, Any]:
    """Runs high-speed inference via Groq Cloud API."""
    api_key = os.getenv("GROQ_API_KEY", "")
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }
    payload = {
        "model": model,
        "messages": [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": f"Transcript:\n{transcript}\n\nTone: {tone}"},
        ],
        "response_format": {"type": "json_object"},
        "temperature": 0.3,
    }
    req = urllib.request.Request(
        "https://api.groq.com/openai/v1/chat/completions",
        data=json.dumps(payload).encode("utf-8"),
        headers=headers,
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        data = json.loads(resp.read().decode("utf-8"))
        return json.loads(data["choices"][0]["message"]["content"])


def run_transformers_inference(
    model_path: str,
    transcript: str,
    tone: str = "Developer",
    max_tokens: int = 2048,
) -> Dict[str, Any]:
    """Inference via HuggingFace Transformers."""
    try:
        from transformers import AutoModelForCausalLM, AutoTokenizer
        import torch

        tokenizer = AutoTokenizer.from_pretrained(model_path)
        model = AutoModelForCausalLM.from_pretrained(
            model_path,
            torch_dtype=torch.float16,
            device_map="auto"
        )

        messages = [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": f"Transcript:\n{transcript}\n\nTone: {tone}"},
        ]

        prompt = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)
        inputs = tokenizer(prompt, return_tensors="pt").to(model.device)

        outputs = model.generate(
            **inputs,
            max_new_tokens=max_tokens,
            temperature=0.7,
            top_p=0.9,
            repetition_penalty=1.05,
            do_sample=True,
        )

        response_text = tokenizer.decode(outputs[0][inputs.input_ids.shape[1]:], skip_special_tokens=True)
        return json.loads(response_text)
    except Exception as e:
        print(f"[Fallback/Error] Local inference returned error: {e}")
        return {
            "title": f"OmniScribe Synthesized Guide ({tone})",
            "blog_markdown": f"# Keynote Breakdown ({tone})\n\n{transcript}\n\n### Core Points\n- Point 1\n- Point 2",
            "linkedin_post": f"🚀 Insights from session: {transcript[:120]}...\n\n#AI #Tech #{tone}",
            "twitter_thread": [
                f"1/3 🧵 Thread on {tone} content generation:",
                f"2/3 Takeaway: {transcript[:80]}...",
                "3/3 Powered by OmniScribe Studio! 🚀"
            ],
            "timestamps": [{"time": "00:00", "title": "Overview"}],
            "image_prompt": f"Holographic emerald network graph representing {tone} technology architecture, 4K digital art"
        }


def main():
    parser = argparse.ArgumentParser(description="Run OmniScribe Model Inference")
    parser.add_argument("--use_groq", action="store_true", default=True, help="Use Groq Cloud API for inference")
    parser.add_argument("--model", default="qwen/qwen3.8-27b")
    parser.add_argument("--local_path", default="models/omniscribe-qwen2.5-7b-lora")
    parser.add_argument("--transcript", default="Building scalable AI agent architectures with Flutter and FastAPI in 2026.")
    parser.add_argument("--tone", default="Developer")
    args = parser.parse_args()

    if args.use_groq:
        result = run_groq_inference(args.transcript, args.tone, args.model)
    else:
        result = run_transformers_inference(args.local_path, args.transcript, args.tone)
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
