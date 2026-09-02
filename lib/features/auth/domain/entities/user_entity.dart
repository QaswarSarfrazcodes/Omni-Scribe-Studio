import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final bool isAdmin;
  final bool isPro;
  final int credits;

  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.isAdmin = false,
    this.isPro = true,
    this.credits = 50,
  });

  UserEntity copyWith({
    String? id,
    String? email,
    String? fullName,
    String? avatarUrl,
    bool? isAdmin,
    bool? isPro,
    int? credits,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isAdmin: isAdmin ?? this.isAdmin,
      isPro: isPro ?? this.isPro,
      credits: credits ?? this.credits,
    );
  }

  @override
  List<Object?> get props => [id, email, fullName, avatarUrl, isAdmin, isPro, credits];
}
