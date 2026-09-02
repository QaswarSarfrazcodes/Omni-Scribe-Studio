import '../../../../core/services/mock_data_service.dart';
import '../../domain/entities/generation_entity.dart';
import '../../domain/repositories/generation_repository.dart';
import '../datasources/generation_remote_data_source.dart';

class GenerationRepositoryImpl implements GenerationRepository {
  final GenerationRemoteDataSource remoteDataSource;
  final List<GenerationEntity> _inMemoryProjects = List.from(MockDataService.initialProjects);

  GenerationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<GenerationEntity> generateFromUpload({
    required String filePath,
    required String tone,
    double? startTrim,
    double? endTrim,
    String? modelId,
    String? coverStyle,
  }) async {
    final project = await remoteDataSource.generateFromUpload(
      filePath: filePath,
      tone: tone,
      startTrim: startTrim,
      endTrim: endTrim,
      modelId: modelId,
      coverStyle: coverStyle,
    );
    _inMemoryProjects.insert(0, project);
    return project;
  }

  @override
  Future<GenerationEntity> generateFromUrl({
    required String videoUrl,
    required String tone,
    String? modelId,
    String? coverStyle,
  }) async {
    final project = await remoteDataSource.generateFromUrl(
      videoUrl: videoUrl,
      tone: tone,
      modelId: modelId,
      coverStyle: coverStyle,
    );
    _inMemoryProjects.insert(0, project);
    return project;
  }

  @override
  Future<GenerationEntity> refineDraft({
    required String projectId,
    required String targetField,
    required String userPrompt,
    required List<Map<String, dynamic>> history,
  }) async {
    final updated = await remoteDataSource.refineDraft(
      projectId: projectId,
      targetField: targetField,
      userPrompt: userPrompt,
      history: history,
    );
    final idx = _inMemoryProjects.indexWhere((p) => p.id == projectId);
    if (idx != -1) {
      _inMemoryProjects[idx] = updated;
    } else {
      _inMemoryProjects.insert(0, updated);
    }
    return updated;
  }

  @override
  Future<String> regenerateCoverImage({required String imagePrompt, String? style}) {
    return remoteDataSource.regenerateCoverImage(imagePrompt: imagePrompt, style: style);
  }

  @override
  Future<List<GenerationEntity>> getProjects() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return List.unmodifiable(_inMemoryProjects);
  }

  @override
  Future<GenerationEntity?> getProjectById(String id) async {
    try {
      return _inMemoryProjects.firstWhere((p) => p.id == id);
    } catch (_) {
      if (_inMemoryProjects.isNotEmpty) {
        return _inMemoryProjects.first.copyWith(id: id);
      }
      return null;
    }
  }

  @override
  Future<void> deleteProject(String id) async {
    _inMemoryProjects.removeWhere((p) => p.id == id);
  }
}
