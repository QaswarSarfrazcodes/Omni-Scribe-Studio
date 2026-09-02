import 'package:flutter/material.dart';

enum AIProvider { googleGemini, groqCloud, openAi }

class AIModelOption {
  final String id;
  final String displayName;
  final AIProvider provider;
  final String description;
  final String speedTag;
  final String contextWindow;
  final IconData icon;
  final Color accentColor;
  final bool isDefault;
  final bool isPro;

  const AIModelOption({
    required this.id,
    required this.displayName,
    required this.provider,
    required this.description,
    required this.speedTag,
    required this.contextWindow,
    required this.icon,
    required this.accentColor,
    this.isDefault = false,
    this.isPro = false,
  });
}

class AIModelRegistry {
  static const List<AIModelOption> availableModels = [
    AIModelOption(
      id: 'llama-3.3-70b-versatile',
      displayName: 'Llama 3.3 70B (Groq)',
      provider: AIProvider.groqCloud,
      description: 'Ultra-fast 70B parameter powerhouse running on Groq LPUs with pre-configured developer key.',
      speedTag: '⚡ 850 tps',
      contextWindow: '128,000 tokens',
      icon: Icons.bolt_rounded,
      accentColor: Color(0xFF12805A),
      isDefault: true,
    ),
    AIModelOption(
      id: 'gemini-2.0-flash',
      displayName: 'Gemini 2.0 Flash',
      provider: AIProvider.googleGemini,
      description: 'Next-gen multimodal powerhouse with sub-second inference & 1M token context.',
      speedTag: '⚡ 1,200 tps',
      contextWindow: '1,000,000 tokens',
      icon: Icons.auto_awesome_rounded,
      accentColor: Color(0xFF1F9D63),
    ),
    AIModelOption(
      id: 'gemini-1.5-pro',
      displayName: 'Gemini 1.5 Pro',
      provider: AIProvider.googleGemini,
      description: 'Deep reasoning model for complex code explanations and exhaustive long-form blogs.',
      speedTag: '🧠 Deep Thought',
      contextWindow: '2,000,000 tokens',
      icon: Icons.psychology_rounded,
      accentColor: Color(0xFF0D9488),
      isPro: true,
    ),
    AIModelOption(
      id: 'llama-3.1-8b-instant',
      displayName: 'Llama 3.1 8B Instant',
      provider: AIProvider.groqCloud,
      description: 'Instantaneous response for quick social threads and punchy LinkedIn drafts.',
      speedTag: '🚀 Sub-second',
      contextWindow: '128,000 tokens',
      icon: Icons.speed_rounded,
      accentColor: Color(0xFF10B981),
    ),
  ];

  static AIModelOption get defaultModel =>
      availableModels.firstWhere((m) => m.isDefault, orElse: () => availableModels.first);

  static AIModelOption findById(String id) =>
      availableModels.firstWhere((m) => m.id == id, orElse: () => defaultModel);
}
