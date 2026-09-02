import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/generation_entity.dart';
import '../../domain/repositories/generation_repository.dart';

enum GenerationStage { uploading, analyzing, writing, designingCover, done }

// --- Events ---
abstract class GenerationEvent extends Equatable {
  const GenerationEvent();
  @override
  List<Object?> get props => [];
}

class GenerationStartedFromUpload extends GenerationEvent {
  final String videoPath;
  final String tone;
  final double? startTrim;
  final double? endTrim;
  final String? modelId;
  final String? coverStyle;

  const GenerationStartedFromUpload({
    required this.videoPath,
    required this.tone,
    this.startTrim,
    this.endTrim,
    this.modelId,
    this.coverStyle,
  });

  @override
  List<Object?> get props => [videoPath, tone, startTrim, endTrim, modelId, coverStyle];
}

class GenerationStartedFromUrl extends GenerationEvent {
  final String videoUrl;
  final String tone;
  final String? modelId;
  final String? coverStyle;

  const GenerationStartedFromUrl({
    required this.videoUrl,
    required this.tone,
    this.modelId,
    this.coverStyle,
  });

  @override
  List<Object?> get props => [videoUrl, tone, modelId, coverStyle];
}

class GenerationStageAdvanced extends GenerationEvent {
  final GenerationStage stage;
  final double progress;
  const GenerationStageAdvanced(this.stage, this.progress);
  @override
  List<Object?> get props => [stage, progress];
}

class GenerationRetryRequested extends GenerationEvent {
  const GenerationRetryRequested();
}

class GenerationCancelled extends GenerationEvent {
  const GenerationCancelled();
}

// --- States ---
abstract class GenerationState extends Equatable {
  const GenerationState();
  @override
  List<Object?> get props => [];
}

class GenerationInitial extends GenerationState {}

class GenerationInProgress extends GenerationState {
  final GenerationStage stage;
  final double progress;
  final bool isWakingUp;
  final String activeModelName;

  const GenerationInProgress({
    required this.stage,
    required this.progress,
    this.isWakingUp = false,
    this.activeModelName = 'Gemini 2.0 Flash',
  });

  @override
  List<Object?> get props => [stage, progress, isWakingUp, activeModelName];
}

class GenerationSuccess extends GenerationState {
  final GenerationEntity project;
  const GenerationSuccess(this.project);
  @override
  List<Object?> get props => [project];
}

class GenerationFailure extends GenerationState {
  final String message;
  const GenerationFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// --- Bloc ---
class GenerationBloc extends Bloc<GenerationEvent, GenerationState> {
  final GenerationRepository repository;
  Timer? _progressTimer;
  String? _lastUploadPath;
  String? _lastUrl;
  String _lastTone = 'Developer';
  String? _lastModelId;
  String? _lastCoverStyle;

  GenerationBloc({required this.repository}) : super(GenerationInitial()) {
    on<GenerationStartedFromUpload>((event, emit) async {
      _lastUploadPath = event.videoPath;
      _lastUrl = null;
      _lastTone = event.tone;
      _lastModelId = event.modelId;
      _lastCoverStyle = event.coverStyle;

      await _executeGenerationPipeline(
        emit: emit,
        modelLabel: event.modelId ?? 'AI Multimodal Engine',
        action: () => repository.generateFromUpload(
          filePath: event.videoPath,
          tone: event.tone,
          startTrim: event.startTrim,
          endTrim: event.endTrim,
          modelId: event.modelId,
          coverStyle: event.coverStyle,
        ),
      );
    });

    on<GenerationStartedFromUrl>((event, emit) async {
      _lastUrl = event.videoUrl;
      _lastUploadPath = null;
      _lastTone = event.tone;
      _lastModelId = event.modelId;
      _lastCoverStyle = event.coverStyle;

      await _executeGenerationPipeline(
        emit: emit,
        modelLabel: event.modelId ?? 'AI Multimodal Engine',
        action: () => repository.generateFromUrl(
          videoUrl: event.videoUrl,
          tone: event.tone,
          modelId: event.modelId,
          coverStyle: event.coverStyle,
        ),
      );
    });

    on<GenerationStageAdvanced>((event, emit) {
      if (state is GenerationInProgress) {
        final current = state as GenerationInProgress;
        emit(GenerationInProgress(
          stage: event.stage,
          progress: event.progress,
          activeModelName: current.activeModelName,
        ));
      }
    });

    on<GenerationRetryRequested>((event, emit) async {
      if (_lastUploadPath != null) {
        add(GenerationStartedFromUpload(
          videoPath: _lastUploadPath!,
          tone: _lastTone,
          modelId: _lastModelId,
          coverStyle: _lastCoverStyle,
        ));
      } else if (_lastUrl != null) {
        add(GenerationStartedFromUrl(
          videoUrl: _lastUrl!,
          tone: _lastTone,
          modelId: _lastModelId,
          coverStyle: _lastCoverStyle,
        ));
      } else {
        add(const GenerationStartedFromUrl(
          videoUrl: 'https://youtube.com/watch?v=demo',
          tone: 'Developer',
        ));
      }
    });

    on<GenerationCancelled>((event, emit) {
      _progressTimer?.cancel();
      emit(GenerationInitial());
    });
  }

  Future<void> _executeGenerationPipeline({
    required Emitter<GenerationState> emit,
    required String modelLabel,
    required Future<GenerationEntity> Function() action,
  }) async {
    _progressTimer?.cancel();
    emit(GenerationInProgress(
      stage: GenerationStage.uploading,
      progress: 0.18,
      isWakingUp: true,
      activeModelName: modelLabel,
    ));

    var currentStage = GenerationStage.uploading;
    var progress = 0.18;

    _progressTimer = Timer.periodic(const Duration(milliseconds: 950), (timer) {
      if (currentStage == GenerationStage.uploading) {
        currentStage = GenerationStage.analyzing;
        progress = 0.48;
      } else if (currentStage == GenerationStage.analyzing) {
        currentStage = GenerationStage.writing;
        progress = 0.76;
      } else if (currentStage == GenerationStage.writing) {
        currentStage = GenerationStage.designingCover;
        progress = 0.93;
      } else {
        timer.cancel();
      }
      add(GenerationStageAdvanced(currentStage, progress));
    });

    try {
      final project = await action().timeout(
        const Duration(seconds: 40),
        onTimeout: () {
          throw TimeoutException('Inference timeout after 40s');
        },
      );
      _progressTimer?.cancel();
      emit(GenerationInProgress(
        stage: GenerationStage.done,
        progress: 1.0,
        activeModelName: modelLabel,
      ));
      await Future.delayed(const Duration(milliseconds: 350));
      emit(GenerationSuccess(project));
    } catch (e) {
      _progressTimer?.cancel();
      emit(GenerationFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _progressTimer?.cancel();
    return super.close();
  }
}
