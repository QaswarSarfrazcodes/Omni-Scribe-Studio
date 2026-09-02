"""
OmniScribe Studio — QLoRA Fine-Tuning Script
Fine-tunes Qwen-2.5-7B-Instruct or LLaMA-3.1-8B-Instruct using Unsloth + HuggingFace TRL.
Runs in ~30 mins on Google Colab T4 / A100 or local RTX 3060 / 4090.
"""

import os
import torch
import argparse
from typing import Dict, Any

def train(
    base_model_name: str = "unsloth/Qwen2.5-7B-Instruct-bnb-4bit",
    dataset_file: str = "dataset_pipeline/omniscribe_sft_train.jsonl",
    output_dir: str = "models/omniscribe-qwen2.5-7b-lora",
    max_seq_length: int = 4096,
    epochs: int = 3,
    batch_size: int = 2,
    learning_rate: float = 2e-4,
):
    print("=" * 60)
    print(f"🚀 Initializing OmniScribe-LLM Fine-Tuning Pipeline")
    print(f"Base Model: {base_model_name}")
    print(f"Dataset:    {dataset_file}")
    print(f"Output:     {output_dir}")
    print(f"PyTorch Version: {torch.__version__} | CUDA: {torch.cuda.is_available()}")
    print("=" * 60)

    try:
        from unsloth import FastLanguageModel
        from trl import SFTTrainer
        from transformers import TrainingArguments
        from datasets import load_dataset
    except ImportError:
        print("\n[Notice] Unsloth / TRL not installed in current environment.")
        print("To run this training script on GPU / Colab, install requirements:")
        print("pip install \"unsloth[colab-new] @ git+https://github.com/unslothai/unsloth.git\"")
        print("pip install --no-deps trl peft accelerate bitsandbytes")
        return

    # 1. Load 4-bit Quantized Base Model
    model, tokenizer = FastLanguageModel.from_pretrained(
        model_name=base_model_name,
        max_seq_length=max_seq_length,
        dtype=None,  # Auto detection (bfloat16 on Ampere, float16 on older)
        load_in_4bit=True,
    )

    # 2. Add LoRA Adapters
    model = FastLanguageModel.get_peft_model(
        model,
        r=16,
        target_modules=[
            "q_proj", "k_proj", "v_proj", "o_proj",
            "gate_proj", "up_proj", "down_proj"
        ],
        lora_alpha=32,
        lora_dropout=0.0,
        bias="none",
        use_gradient_checkpointing="unsloth",
        random_state=42,
    )

    # 3. Load & Format Dataset
    dataset = load_dataset("json", data_files=dataset_file, split="train")

    def format_chatml(batch):
        formatted_texts = []
        for convos in batch["conversations"]:
            rendered = tokenizer.apply_chat_template(
                convos,
                tokenize=False,
                add_generation_prompt=False
            )
            formatted_texts.append(rendered)
        return {"text": formatted_texts}

    dataset = dataset.map(format_chatml, batched=True)

    # 4. Configure Trainer
    training_args = TrainingArguments(
        output_dir=output_dir,
        per_device_train_batch_size=batch_size,
        gradient_accumulation_steps=4,
        warmup_ratio=0.05,
        num_train_epochs=epochs,
        learning_rate=learning_rate,
        fp16=not torch.cuda.is_bf16_supported(),
        bf16=torch.cuda.is_bf16_supported(),
        logging_steps=10,
        optim="adamw_8bit",
        weight_decay=0.01,
        lr_scheduler_type="cosine",
        seed=42,
        save_strategy="epoch",
    )

    trainer = SFTTrainer(
        model=model,
        tokenizer=tokenizer,
        train_dataset=dataset,
        dataset_text_field="text",
        max_seq_length=max_seq_length,
        dataset_num_proc=2,
        packing=False,
        args=training_args,
    )

    # 5. Train
    print("\n⚡ Starting SFT Training Loop...")
    trainer_stats = trainer.train()
    print(f"\n✅ Training Complete! Total runtime: {trainer_stats.metrics.get('train_runtime', 0):.2f}s")

    # 6. Save LoRA Adapters & Tokenizer
    model.save_pretrained(output_dir)
    tokenizer.save_pretrained(output_dir)
    print(f"📦 LoRA Adapters saved to: {output_dir}")

    # 7. Optional: Export to 16-bit or GGUF for Ollama / vLLM
    print("📦 Exporting to Ollama / vLLM GGUF format (q4_k_m)...")
    try:
        model.save_pretrained_gguf(
            f"{output_dir}-gguf",
            tokenizer,
            quantization_method="q4_k_m"
        )
        print(f"✅ GGUF model ready for Ollama at: {output_dir}-gguf")
    except Exception as e:
        print(f"[Info] GGUF direct export requires llama.cpp: {e}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="OmniScribe-LLM QLoRA Trainer")
    parser.add_argument("--base_model", default="unsloth/Qwen2.5-7B-Instruct-bnb-4bit")
    parser.add_argument("--dataset", default="dataset_pipeline/omniscribe_sft_train.jsonl")
    parser.add_argument("--output", default="models/omniscribe-qwen2.5-7b-lora")
    parser.add_argument("--epochs", type=int, default=3)
    parser.add_argument("--batch_size", type=int, default=2)
    parser.add_argument("--lr", type=float, default=2e-4)
    args = parser.parse_args()

    train(
        base_model_name=args.base_model,
        dataset_file=args.dataset,
        output_dir=args.output,
        epochs=args.epochs,
        batch_size=args.batch_size,
        learning_rate=args.lr,
    )
