class ApiEndpoints {
  static const String baseUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://localhost:8000',
  );

  static const String generateFromUpload = '$baseUrl/api/v1/generate-from-upload';
  static const String generateFromUrl = '$baseUrl/api/v1/generate-from-url';
  static const String refine = '$baseUrl/api/v1/refine';
  static const String health = '$baseUrl/api/v1/health';

  // --- Groq Cloud AI Engine ---
  static const String defaultGroqApiKey = String.fromEnvironment(
    'GROQ_API_KEY',
    defaultValue: '',
  );
  static const String groqChatEndpoint = 'https://api.groq.com/openai/v1/chat/completions';
  static const String groqAudioEndpoint = 'https://api.groq.com/openai/v1/audio/transcriptions';
  static const String groqModelLlama70B = 'llama-3.3-70b-versatile';
  static const String groqModelLlama8B = 'llama-3.1-8b-instant';
  static const String groqWhisperModel = 'whisper-large-v3';

  // --- Google Gemini AI Engine ---
  static const String defaultGeminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );
  static const String geminiApiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta/models';
  static const String geminiModelFlash2 = 'gemini-2.0-flash';
  static const String geminiModelFlash15 = 'gemini-1.5-flash';
  static const String geminiModelPro15 = 'gemini-1.5-pro';

  // --- Pollinations AI 4K Image Engine ---
  static String pollinationsImageUrl(
    String prompt, {
    int width = 1280,
    int height = 720,
    int? seed,
    String style = 'cinematic',
  }) {
    final stylePrefix = _styleKeywords(style);
    final enrichedPrompt = '$prompt, $stylePrefix, 4k ultra high resolution, clean studio aesthetic';
    final sanitized = Uri.encodeComponent(enrichedPrompt);
    final seedParam = seed != null ? '&seed=$seed' : '';
    return 'https://image.pollinations.ai/prompt/$sanitized?width=$width&height=$height&nologo=true$seedParam';
  }

  static String _styleKeywords(String style) {
    switch (style.toLowerCase()) {
      case 'cyberpunk':
        return 'cyberpunk neon hologram, futuristic UI, synthwave lighting, highly detailed';
      case 'minimal 3d':
        return 'minimalist 3D render, soft claymorphism, pastel mint lighting, octane render';
      case 'watercolor':
        return 'artistic watercolor illustration, organic fluid strokes, elegant pastel tones';
      case 'editorial':
        return 'luxury editorial magazine photography, studio lighting, award winning';
      case 'cinematic':
      default:
        return 'cinematic photorealistic, bokeh studio lighting, high end creative tech visual';
    }
  }
}
