import 'package:equatable/equatable.dart';

class GenerationEntity extends Equatable {
  final String id;
  final String title;
  final String? videoUrl;
  final String blogMarkdown;
  final String linkedinPost;
  final List<String> twitterThread;
  final List<Map<String, String>> timestamps;
  final String coverImageUrl;
  final String imagePrompt;
  final String tone;
  final String durationFormatted;
  final String timeAgo;
  final String wordCount;
  final String status; // 'completed', 'processing', 'failed'
  final DateTime? createdAt;

  const GenerationEntity({
    required this.id,
    required this.title,
    this.videoUrl,
    required this.blogMarkdown,
    required this.linkedinPost,
    required this.twitterThread,
    required this.timestamps,
    required this.coverImageUrl,
    required this.imagePrompt,
    this.tone = 'Developer',
    this.durationFormatted = '0:45',
    this.timeAgo = 'Just now',
    this.wordCount = '1,240 words',
    this.status = 'completed',
    this.createdAt,
  });

  GenerationEntity copyWith({
    String? id,
    String? title,
    String? videoUrl,
    String? blogMarkdown,
    String? linkedinPost,
    List<String>? twitterThread,
    List<Map<String, String>>? timestamps,
    String? coverImageUrl,
    String? imagePrompt,
    String? tone,
    String? durationFormatted,
    String? timeAgo,
    String? wordCount,
    String? status,
    DateTime? createdAt,
  }) {
    return GenerationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      videoUrl: videoUrl ?? this.videoUrl,
      blogMarkdown: blogMarkdown ?? this.blogMarkdown,
      linkedinPost: linkedinPost ?? this.linkedinPost,
      twitterThread: twitterThread ?? this.twitterThread,
      timestamps: timestamps ?? this.timestamps,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      imagePrompt: imagePrompt ?? this.imagePrompt,
      tone: tone ?? this.tone,
      durationFormatted: durationFormatted ?? this.durationFormatted,
      timeAgo: timeAgo ?? this.timeAgo,
      wordCount: wordCount ?? this.wordCount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        videoUrl,
        blogMarkdown,
        linkedinPost,
        twitterThread,
        timestamps,
        coverImageUrl,
        imagePrompt,
        tone,
        durationFormatted,
        timeAgo,
        wordCount,
        status,
        createdAt,
      ];
}
