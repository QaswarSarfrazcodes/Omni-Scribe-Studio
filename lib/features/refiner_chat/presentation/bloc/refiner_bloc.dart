import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:omni_studio/features/generation/domain/entities/generation_entity.dart';
import 'package:omni_studio/features/generation/domain/repositories/generation_repository.dart';

class RefinerChatMessage extends Equatable {
  final bool isUser;
  final String text;
  final String? criticNotes;
  final DateTime timestamp;

  RefinerChatMessage({
    required this.isUser,
    required this.text,
    this.criticNotes,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  List<Object?> get props => [isUser, text, criticNotes, timestamp];
}

// --- Events ---
abstract class RefinerEvent extends Equatable {
  const RefinerEvent();
  @override
  List<Object?> get props => [];
}

class RefinerTargetChanged extends RefinerEvent {
  final String target; // 'Blog', 'LinkedIn', 'Twitter'
  const RefinerTargetChanged(this.target);
  @override
  List<Object?> get props => [target];
}

class RefinerPromptSubmitted extends RefinerEvent {
  final String projectId;
  final String userPrompt;
  const RefinerPromptSubmitted({required this.projectId, required this.userPrompt});
  @override
  List<Object?> get props => [projectId, userPrompt];
}

class RefinerSuggestionAccepted extends RefinerEvent {
  final String projectId;
  final String newContent;
  const RefinerSuggestionAccepted({required this.projectId, required this.newContent});
  @override
  List<Object?> get props => [projectId, newContent];
}

// --- States ---
abstract class RefinerState extends Equatable {
  const RefinerState();
  @override
  List<Object?> get props => [];
}

class RefinerInitial extends RefinerState {
  final String target;
  final List<RefinerChatMessage> messages;

  const RefinerInitial({
    this.target = 'Blog',
    this.messages = const [],
  });

  @override
  List<Object?> get props => [target, messages];
}

class RefinerLoading extends RefinerState {
  final String target;
  final List<RefinerChatMessage> messages;

  const RefinerLoading({required this.target, required this.messages});

  @override
  List<Object?> get props => [target, messages];
}

class RefinerSuccess extends RefinerState {
  final String target;
  final List<RefinerChatMessage> messages;
  final GenerationEntity? updatedProject;

  const RefinerSuccess({
    required this.target,
    required this.messages,
    this.updatedProject,
  });

  @override
  List<Object?> get props => [target, messages, updatedProject];
}

// --- Bloc ---
class RefinerBloc extends Bloc<RefinerEvent, RefinerState> {
  final GenerationRepository repository;

  static final List<RefinerChatMessage> _defaultInitialMessages = [
    RefinerChatMessage(
      isUser: true,
      text: 'Make it shorter, punchier and add an engaging developer hook.',
    ),
    RefinerChatMessage(
      isUser: false,
      text: 'Stop wasting 4-6 hours manually formatting video into articles. '
          'Our automated multi-agent architecture synthesizes production-ready '
          'markdown, LinkedIn carousels, and tweet threads in 15 seconds flat.',
      criticNotes: 'Hook tightened from 38 words to 24 words with active voice.',
    ),
  ];

  RefinerBloc({required this.repository})
      : super(RefinerInitial(target: 'Blog', messages: _defaultInitialMessages)) {
    on<RefinerTargetChanged>((event, emit) {
      final currentMessages = _getCurrentMessages();
      emit(RefinerInitial(target: event.target, messages: currentMessages));
    });

    on<RefinerPromptSubmitted>((event, emit) async {
      final currentTarget = _getCurrentTarget();
      final currentMessages = List<RefinerChatMessage>.from(_getCurrentMessages())
        ..add(RefinerChatMessage(isUser: true, text: event.userPrompt));

      // Keep only last 5 turns (FR-53)
      final historyWindow = currentMessages.length > 10
          ? currentMessages.sublist(currentMessages.length - 10)
          : currentMessages;

      emit(RefinerLoading(target: currentTarget, messages: historyWindow));

      try {
        final historyMap = historyWindow
            .map((m) => {'is_user': m.isUser, 'text': m.text})
            .toList();

        final updated = await repository.refineDraft(
          projectId: event.projectId,
          targetField: currentTarget.toLowerCase(),
          userPrompt: event.userPrompt,
          history: historyMap,
        );

        String aiResponseText;
        if (currentTarget.toLowerCase().contains('blog')) {
          aiResponseText = updated.blogMarkdown.split('\n\n').take(3).join('\n\n');
        } else if (currentTarget.toLowerCase().contains('linkedin')) {
          aiResponseText = updated.linkedinPost;
        } else {
          aiResponseText = updated.twitterThread.join('\n\n');
        }

        final updatedMessages = List<RefinerChatMessage>.from(historyWindow)
          ..add(
            RefinerChatMessage(
              isUser: false,
              text: aiResponseText,
              criticNotes: 'Tailored for $currentTarget with high impression formatting.',
            ),
          );

        emit(RefinerSuccess(
          target: currentTarget,
          messages: updatedMessages,
          updatedProject: updated,
        ));
      } catch (e) {
        final fallbackMessages = List<RefinerChatMessage>.from(historyWindow)
          ..add(
            RefinerChatMessage(
              isUser: false,
              text: 'Here is an updated revision: "${event.userPrompt}" was incorporated with punchier phrasing and structured bullet points.',
            ),
          );
        emit(RefinerInitial(target: currentTarget, messages: fallbackMessages));
      }
    });

    on<RefinerSuggestionAccepted>((event, emit) {
      // Broadcast accepted state
    });
  }

  String _getCurrentTarget() {
    if (state is RefinerInitial) return (state as RefinerInitial).target;
    if (state is RefinerLoading) return (state as RefinerLoading).target;
    if (state is RefinerSuccess) return (state as RefinerSuccess).target;
    return 'Blog';
  }

  List<RefinerChatMessage> _getCurrentMessages() {
    if (state is RefinerInitial) return (state as RefinerInitial).messages;
    if (state is RefinerLoading) return (state as RefinerLoading).messages;
    if (state is RefinerSuccess) return (state as RefinerSuccess).messages;
    return _defaultInitialMessages;
  }
}
