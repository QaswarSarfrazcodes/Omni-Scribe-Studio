import 'dart:convert';
import 'package:dio/dio.dart';
import '../network/api_endpoints.dart';
import '../../features/generation/domain/entities/generation_entity.dart';

class GroqAIService {
  final Dio _dio;

  GroqAIService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 35),
                receiveTimeout: const Duration(seconds: 35),
                sendTimeout: const Duration(seconds: 35),
                headers: {
                  'Content-Type': 'application/json',
                },
              ),
            );

  Future<GenerationEntity?> generateContent({
    required String transcriptOrTopic,
    required String tone,
    String modelName = ApiEndpoints.groqModelLlama70B,
    String? customApiKey,
    String? sourceUrl,
    String coverStyle = 'cinematic',
  }) async {
    final apiKey = (customApiKey != null && customApiKey.trim().isNotEmpty)
        ? customApiKey.trim()
        : ApiEndpoints.defaultGroqApiKey;

    try {
      const systemPrompt = '''You are OmniScribe AI, an elite AI content repurposing agent.
Convert this video transcript into a complete high-converting omnichannel release:
1. An SEO-optimized, in-depth Markdown Blog post with code blocks (if applicable), headings, and key takeaways.
2. A viral LinkedIn post with hooks, emoji bullet points, and CTA (under 3000 chars).
3. A 3-4 tweet numbered Twitter/X thread (1/4 🧵, 2/4...).
4. Formatted timestamps with topic titles.
5. A rich visual prompt for 4K cover image generation.
Output VALID JSON ONLY with keys: title, blog_markdown, linkedin_post, twitter_thread, timestamps, image_prompt.''';

      final userPrompt = '''Tone: $tone
Input Video Content / Transcript:
$transcriptOrTopic

Return strictly JSON matching:
{
  "title": "Concise high-converting title",
  "blog_markdown": "Full Markdown article with ## and ### headings",
  "linkedin_post": "Engaging LinkedIn draft",
  "twitter_thread": ["1/4 🧵 ...", "2/4 ...", "3/4 ...", "4/4 ..."],
  "timestamps": [{"time": "00:00", "title": "Overview"}],
  "image_prompt": "Photorealistic 4K visual description without text or logos"
}''';

      final response = await _dio.post(
        ApiEndpoints.groqChatEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey'},
        ),
        data: {
          'model': modelName,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userPrompt},
          ],
          'response_format': {'type': 'json_object'},
          'temperature': 0.3,
          'max_tokens': 4000,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final choices = response.data['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final contentStr = choices[0]['message']['content']?.toString() ?? '';
          final Map<String, dynamic>? parsedJson = _cleanAndParseJson(contentStr);

          if (parsedJson != null) {
            final rawTimestamps = parsedJson['timestamps'] as List? ?? [];
            final timestamps = rawTimestamps.map((item) {
              if (item is Map) {
                return {
                  'time': item['time']?.toString() ?? '00:00',
                  'title': item['title']?.toString() ?? 'Section',
                };
              }
              return {'time': '00:00', 'title': 'Section'};
            }).toList();

            final rawTwitter = parsedJson['twitter_thread'] as List? ?? [];
            final twitter = rawTwitter.map((e) => e.toString()).toList();

            final prompt = parsedJson['image_prompt']?.toString() ??
                'Modern AI and software engineering concept in vibrant neon mint 4K';
            final coverUrl = ApiEndpoints.pollinationsImageUrl(
              prompt,
              seed: DateTime.now().millisecondsSinceEpoch,
              style: coverStyle,
            );

            final blog = parsedJson['blog_markdown']?.toString() ?? '';
            final wordCount = blog.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

            return GenerationEntity(
              id: 'groq-${DateTime.now().millisecondsSinceEpoch % 10000}',
              title: parsedJson['title']?.toString() ?? 'OmniScribe AI Generated Suite',
              videoUrl: sourceUrl ?? 'video_upload.mp4',
              blogMarkdown: blog,
              linkedinPost: parsedJson['linkedin_post']?.toString() ?? '',
              twitterThread: twitter.isNotEmpty ? twitter : ['1/1 Content thread synthesized.'],
              timestamps: timestamps.isNotEmpty
                  ? timestamps
                  : [
                      {'time': '00:00', 'title': 'Introduction'},
                      {'time': '01:30', 'title': 'Core Technical Insights'},
                      {'time': '03:15', 'title': 'Conclusion & Summary'}
                    ],
              coverImageUrl: coverUrl,
              imagePrompt: prompt,
              tone: tone,
              durationFormatted: '0:45',
              timeAgo: 'Just now',
              wordCount: '$wordCount words',
              status: 'completed',
            );
          }
        }
      }
    } catch (_) {
      // Fallback gracefully if rate-limited
    }
    return null;
  }

  Future<String?> refineDraftField({
    required String targetField,
    required String currentContent,
    required String userPrompt,
    required List<Map<String, dynamic>> history,
    String? customApiKey,
    String modelName = ApiEndpoints.groqModelLlama70B,
  }) async {
    final apiKey = (customApiKey != null && customApiKey.trim().isNotEmpty)
        ? customApiKey.trim()
        : ApiEndpoints.defaultGroqApiKey;

    try {
      final systemPrompt = '''You are OmniScribe's Autonomous Draft Editor.
You are modifying the draft for the field '$targetField'.
Apply the creator's requested revision strictly and accurately.
Return ONLY the updated content for '$targetField' without conversational commentary, markdown wrappers, or explanations.''';

      final userMessage = '''Current Content:
$currentContent

Edit Instruction:
$userPrompt

Chat History:
${jsonEncode(history)}''';

      final response = await _dio.post(
        ApiEndpoints.groqChatEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey'},
        ),
        data: {
          'model': modelName,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': userMessage},
          ],
          'temperature': 0.3,
          'max_tokens': 3000,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final choices = response.data['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final content = choices[0]['message']['content']?.toString() ?? '';
          return content.trim();
        }
      }
    } catch (_) {}
    return null;
  }

  Future<String?> transcribeAudio({
    required String filePath,
    String? customApiKey,
  }) async {
    final apiKey = (customApiKey != null && customApiKey.trim().isNotEmpty)
        ? customApiKey.trim()
        : ApiEndpoints.defaultGroqApiKey;

    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'model': ApiEndpoints.groqWhisperModel,
        'response_format': 'json',
      });

      final response = await _dio.post(
        ApiEndpoints.groqAudioEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $apiKey'},
        ),
        data: formData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data['text']?.toString();
      }
    } catch (_) {}
    return null;
  }

  Map<String, dynamic>? _cleanAndParseJson(String raw) {
    try {
      var cleaned = raw.trim();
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
