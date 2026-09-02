import '../entities/generation_entity.dart';

abstract class GenerationRepository {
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

  Future<String> regenerateCoverImage({
    required String imagePrompt,
    String? style,
  });

  Future<List<GenerationEntity>> getProjects();
  Future<GenerationEntity?> getProjectById(String id);
  Future<void> deleteProject(String id);
}
