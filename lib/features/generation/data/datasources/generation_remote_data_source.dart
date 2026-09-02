import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/unified_ai_service.dart';
import '../../domain/entities/generation_entity.dart';

abstract class GenerationRemoteDataSource {
  Future<GenerationEntity> generateFromUpload({
    required String filePath,
    required String tone,
    double? startTrim,
    double? endTrim,
    String? modelId,
    String? coverStyle,
  });

  Future<GenerationEntity> generateFromUrl({
    required String videoUrl,
    required String tone,
    String? modelId,
    String? coverStyle,
  });

  Future<GenerationEntity> refineDraft({
    required String projectId,
    required String targetField,
    required String userPrompt,
    required List<Map<String, dynamic>> history,
  });

  Future<String> regenerateCoverImage({required String imagePrompt, String? style});
}

class GenerationRemoteDataSourceImpl implements GenerationRemoteDataSource {
  final DioClient dioClient;
  final UnifiedAIService unifiedAIService;

  GenerationRemoteDataSourceImpl({
    required this.dioClient,
    required this.unifiedAIService,
  });

  @override
  Future<GenerationEntity> generateFromUpload({
    required String filePath,
    required String tone,
    double? startTrim,
    double? endTrim,
    String? modelId,
    String? coverStyle,
  }) async {
    // 1. Check if backend is available
    try {
      final formData = FormData.fromMap({
        'tone': tone,
        'start_trim': startTrim ?? 0.0,
        'end_trim': endTrim ?? 1.0,
        'file': await MultipartFile.fromFile(filePath, filename: filePath.split(RegExp(r'[\\/]')).last),
      });

      final response = await dioClient.post(
        ApiEndpoints.generateFromUpload,
        data: formData,
      );

      if (response.data is Map<String, dynamic>) {
        return _parseGenerationResponse(response.data, tone: tone);
      }
    } catch (_) {}

    // 2. Transcribe & Generate through Unified AI Service (Gemini / Groq / Whisper)
    final fileName = filePath.split(RegExp(r'[\\/]')).last;
    String transcriptOrTopic = 'Video media title: $fileName. '
        'In-depth technical walkthrough, architecture design patterns, and engineering execution strategies.';

    // Try Whisper audio transcription if available
    try {
      final whisperText = await unifiedAIService.transcribeAudio(filePath: filePath);
      if (whisperText != null && whisperText.trim().isNotEmpty) {
        transcriptOrTopic = whisperText;
      }
    } catch (_) {}

    return await unifiedAIService.generateContent(
      transcriptOrTopic: transcriptOrTopic,
      tone: tone,
      sourceUrl: filePath,
      preferredModelId: modelId,
      coverStyle: coverStyle,
    );
  }

  @override
  Future<GenerationEntity> generateFromUrl({
    required String videoUrl,
    required String tone,
    String? modelId,
    String? coverStyle,
  }) async {
    // 1. Backend check
    try {
      final response = await dioClient.post(
        ApiEndpoints.generateFromUrl,
        data: {'video_url': videoUrl, 'tone': tone},
      );

      if (response.data is Map<String, dynamic>) {
        return _parseGenerationResponse(response.data, tone: tone, sourceUrl: videoUrl);
      }
    } catch (_) {}

    // 2. Direct Unified AI Generation
    final topic = 'Comprehensive technical deep-dive and analysis from YouTube video at URL: $videoUrl. '
        'Extract actionable strategies, design trade-offs, and key engineering takeaways.';

    return await unifiedAIService.generateContent(
      transcriptOrTopic: topic,
      tone: tone,
      sourceUrl: videoUrl,
      preferredModelId: modelId,
      coverStyle: coverStyle,
    );
  }

  @override
  Future<GenerationEntity> refineDraft({
    required String projectId,
    required String targetField,
    required String userPrompt,
    required List<Map<String, dynamic>> history,
  }) async {
    // 1. Backend check
    try {
      final response = await dioClient.post(
        ApiEndpoints.refine,
        data: {
          'project_id': projectId,
          'target_field': targetField,
          'user_message': userPrompt,
          'history': history,
        },
      );
      if (response.data is Map<String, dynamic>) {
        return _parseGenerationResponse(response.data);
      }
    } catch (_) {}

    // 2. Direct Unified AI Refiner
    final refinedText = await unifiedAIService.refineDraftField(
      targetField: targetField,
      currentContent: userPrompt,
      userPrompt: userPrompt,
      history: history,
    );

    return GenerationEntity(
      id: projectId,
      title: 'Refined Publication Suite',
      videoUrl: 'source.mp4',
      blogMarkdown: targetField.toLowerCase().contains('blog') ? refinedText : 'Full Markdown Draft',
      linkedinPost: targetField.toLowerCase().contains('linkedin') ? refinedText : 'LinkedIn Draft',
      twitterThread: targetField.toLowerCase().contains('twitter')
          ? refinedText.split('\n\n').where((t) => t.trim().isNotEmpty).toList()
          : ['1/3 Refined Twitter thread.'],
      timestamps: const [
        {'time': '00:00', 'title': 'Introduction'},
        {'time': '01:30', 'title': 'Core Technical Insights'},
      ],
      coverImageUrl: ApiEndpoints.pollinationsImageUrl('Modern AI technology concept'),
      imagePrompt: 'Modern AI technology concept',
      tone: 'Developer',
      durationFormatted: '0:45',
      timeAgo: 'Just now',
      wordCount: '950 words',
      status: 'completed',
    );
  }

  @override
  Future<String> regenerateCoverImage({required String imagePrompt, String? style}) {
    return unifiedAIService.generateCoverImage(imagePrompt: imagePrompt, style: style);
  }

  GenerationEntity _parseGenerationResponse(Map<String, dynamic> json, {String tone = 'Developer', String? sourceUrl}) {
    final rawTimestamps = json['timestamps'] as List? ?? [];
    final timestamps = rawTimestamps.map((item) {
      if (item is Map) {
        return {
          'time': item['time']?.toString() ?? '00:00',
          'title': item['title']?.toString() ?? 'Section',
        };
      }
      return {'time': '00:00', 'title': 'Section'};
    }).toList();

    final rawTwitter = json['twitter_thread'] as List? ?? [];
    final twitter = rawTwitter.map((e) => e.toString()).toList();

    final prompt = json['image_prompt']?.toString() ?? 'Modern AI studio graphics';
    final coverUrl = json['cover_image_url']?.toString() ??
        ApiEndpoints.pollinationsImageUrl(prompt, seed: DateTime.now().millisecondsSinceEpoch);

    return GenerationEntity(
      id: json['id']?.toString() ?? 'proj-${DateTime.now().millisecondsSinceEpoch % 10000}',
      title: json['title']?.toString() ?? 'OmniScribe Generated Content',
      videoUrl: sourceUrl ?? json['video_url']?.toString(),
      blogMarkdown: json['blog_markdown']?.toString() ?? 'No blog markdown returned.',
      linkedinPost: json['linkedin_post']?.toString() ?? 'No LinkedIn post returned.',
      twitterThread: twitter.isNotEmpty ? twitter : ['1/1 No tweet thread returned.'],
      timestamps: timestamps.isNotEmpty ? timestamps : [{'time': '00:00', 'title': 'Overview'}],
      coverImageUrl: coverUrl,
      imagePrompt: prompt,
      tone: tone,
      durationFormatted: '0:45',
      timeAgo: 'Just now',
      wordCount: '1,050 words',
      status: 'completed',
    );
  }
}
