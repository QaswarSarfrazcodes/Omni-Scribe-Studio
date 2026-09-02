import 'dart:convert';
import 'package:dio/dio.dart';
import '../network/api_endpoints.dart';
import '../../features/generation/domain/entities/generation_entity.dart';

class GeminiAIService {
  final Dio _dio;

  GeminiAIService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 40),
                receiveTimeout: const Duration(seconds: 40),
                sendTimeout: const Duration(seconds: 40),
                headers: {
                  'Content-Type': 'application/json',
                },
              ),
            );

  Future<GenerationEntity?> generateContent({
    required String transcriptOrTopic,
    required String tone,
    String modelName = ApiEndpoints.geminiModelFlash2,
    String? customApiKey,
    String? sourceUrl,
    String coverStyle = 'cinematic',
  }) async {
    final apiKey = (customApiKey != null && customApiKey.trim().isNotEmpty)
        ? customApiKey.trim()
        : ApiEndpoints.defaultGeminiApiKey;

    if (apiKey.isEmpty) {
      return null;
    }

    try {
      final endpoint = '${ApiEndpoints.geminiApiBaseUrl}/$modelName:generateContent?key=$apiKey';

      const systemInstruction = '''You are OmniScribe AI, an elite multimodal content repurposer and technical author.
Analyze the input video topic/transcript and convert it into a complete high-converting omnichannel release.
You MUST output STRICT, VALID JSON ONLY, without markdown code fences or conversational text.
JSON Structure:
{
  "title": "SEO-friendly title under 70 characters",
  "blog_markdown": "In-depth markdown blog post with ## and ### headings, code blocks with languages if relevant, bulleted insights, and key takeaways (600-900 words)",
  "linkedin_post": "Hook line, 4 emoji bullet insights, CTA, exactly 4 hashtags, under 3000 chars",
  "twitter_thread": ["1/4 🧵 Hook and thread promise", "2/4 Core technical architecture", "3/4 Implementation insight", "4/4 Summary & call to action"],
  "timestamps": [{"time": "00:00", "title": "Introduction"}, {"time": "01:30", "title": "Core Architecture"}],
  "image_prompt": "Abstract cinematic 4K prompt for cover thumbnail without logos or text"
}''';

      final userPrompt = '''Tone: $tone
Input Video Content / Transcript:
$transcriptOrTopic''';

      final payload = {
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': '$systemInstruction\n\n$userPrompt'}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.3,
          'responseMimeType': 'application/json',
        }
      };

      final response = await _dio.post(endpoint, data: payload);

      if (response.statusCode == 200 && response.data != null) {
        final candidates = response.data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            final rawText = parts[0]['text']?.toString() ?? '';
            final parsedJson = _cleanAndParseJson(rawText);

            if (parsedJson != null) {
              final rawTimestamps = parsedJson['timestamps'] as List? ?? [];
              final timestamps = rawTimestamps.map((item) {
                if (item is Map) {
                  return {
                    'time': item['time']?.toString() ?? '00:00',
                    'title': item['title']?.toString() ?? 'Chapter Section',
                  };
                }
                return {'time': '00:00', 'title': 'Section'};
              }).toList();

              final rawTwitter = parsedJson['twitter_thread'] as List? ?? [];
              final twitter = rawTwitter.map((e) => e.toString()).toList();

              final prompt = parsedJson['image_prompt']?.toString() ??
                  'Modern futuristic software architecture with emerald mint glowing lights';
              final coverUrl = ApiEndpoints.pollinationsImageUrl(
                prompt,
                seed: DateTime.now().millisecondsSinceEpoch,
                style: coverStyle,
              );

              final blog = parsedJson['blog_markdown']?.toString() ?? '';
              final words = blog.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

              return GenerationEntity(
                id: 'gemini-${DateTime.now().millisecondsSinceEpoch % 10000}',
                title: parsedJson['title']?.toString() ?? 'OmniScribe AI Synthesis',
                videoUrl: sourceUrl ?? 'video_source.mp4',
                blogMarkdown: blog,
                linkedinPost: parsedJson['linkedin_post']?.toString() ?? '',
                twitterThread: twitter.isNotEmpty ? twitter : ['1/1 Content thread generated.'],
                timestamps: timestamps.isNotEmpty
                    ? timestamps
                    : [
                        {'time': '00:00', 'title': 'Introduction'},
                        {'time': '01:15', 'title': 'Technical Insights'},
                        {'time': '03:00', 'title': 'Action Plan & Conclusion'}
                      ],
                coverImageUrl: coverUrl,
                imagePrompt: prompt,
                tone: tone,
                durationFormatted: '0:45',
                timeAgo: 'Just now',
                wordCount: '$words words',
                status: 'completed',
              );
            }
          }
        }
      }
    } catch (_) {
      // Fallback gracefully if API rate limited or key expired
    }
    return null;
  }

  Future<String?> refineDraftField({
    required String targetField,
    required String currentContent,
    required String userPrompt,
    required List<Map<String, dynamic>> history,
    String? customApiKey,
  }) async {
    final apiKey = (customApiKey != null && customApiKey.trim().isNotEmpty)
        ? customApiKey.trim()
        : ApiEndpoints.defaultGeminiApiKey;

    if (apiKey.isEmpty) return null;

    try {
      final endpoint =
          '${ApiEndpoints.geminiApiBaseUrl}/${ApiEndpoints.geminiModelFlash2}:generateContent?key=$apiKey';

      final prompt = '''You are OmniScribe's Autonomous Draft Editor.
Target Field: $targetField
Current Content:
$currentContent

User Revision Instruction:
$userPrompt

Apply the requested revision strictly. Output ONLY the updated content for $targetField with no conversational fluff or markdown json wrappers.''';

      final payload = {
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.4,
        }
      };

      final response = await _dio.post(endpoint, data: payload);
      if (response.statusCode == 200 && response.data != null) {
        final candidates = response.data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final text = candidates[0]['content']['parts'][0]['text']?.toString() ?? '';
          return text.trim();
        }
      }
    } catch (_) {}
    return null;
  }

  Map<String, dynamic>? _cleanAndParseJson(String rawText) {
    try {
      var cleaned = rawText.trim();
      if (cleaned.startsWith('```json')) {
        cleaned = cleaned.substring(7);
      } else if (cleaned.startsWith('```')) {
        cleaned = cleaned.substring(3);
      }
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3);
      }
      cleaned = cleaned.trim();
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
