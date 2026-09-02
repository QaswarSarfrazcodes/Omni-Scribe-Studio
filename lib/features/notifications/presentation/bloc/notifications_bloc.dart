import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_theme.dart';

class NotificationItem extends Equatable {
  final String id;
  final String projectId;
  final IconData icon;
  final String title;
  final String body;
  final String time;
  final bool isUnread;
  final Color accentColor;

  const NotificationItem({
    required this.id,
    required this.projectId,
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.isUnread,
    this.accentColor = FreshMint.accentDeep,
  });

  NotificationItem copyWith({bool? isUnread}) {
    return NotificationItem(
      id: id,
      projectId: projectId,
      icon: icon,
      title: title,
      body: body,
      time: time,
      isUnread: isUnread ?? this.isUnread,
      accentColor: accentColor,
    );
  }

  @override
  List<Object?> get props => [id, projectId, icon, title, body, time, isUnread, accentColor];
}

// --- Events ---
abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => [];
}

class NotificationsFetchRequested extends NotificationsEvent {
  const NotificationsFetchRequested();
}

class NotificationsMarkAllReadRequested extends NotificationsEvent {
  const NotificationsMarkAllReadRequested();
}

class NotificationTapped extends NotificationsEvent {
  final String id;
  const NotificationTapped(this.id);
  @override
  List<Object?> get props => [id];
}

// --- States ---
abstract class NotificationsState extends Equatable {
  const NotificationsState();
  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<NotificationItem> items;
  const NotificationsLoaded(this.items);

  int get unreadCount => items.where((n) => n.isUnread).length;

  @override
  List<Object?> get props => [items];
}

// --- Bloc ---
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  static final List<NotificationItem> _defaultItems = [
    const NotificationItem(
      id: 'notif-1',
      projectId: 'demo-1',
      icon: Icons.check_circle_rounded,
      title: 'Blog & Socials Ready 🎉',
      body: 'Your video "AI Agent Systems" has been forged into 3 social drafts.',
      time: '2h ago',
      isUnread: true,
      accentColor: FreshMint.success,
    ),
    const NotificationItem(
      id: 'notif-2',
      projectId: 'demo-1',
      icon: Icons.auto_awesome_rounded,
      title: '4K Cover Art Synthesized',
      body: 'Holographic Fresh Mint cover images are ready for your Medium post.',
      time: '4h ago',
      isUnread: true,
      accentColor: FreshMint.accentDeep,
    ),
    const NotificationItem(
      id: 'notif-3',
      projectId: 'demo-2',
      icon: Icons.card_giftcard_rounded,
      title: 'Referral Reward Unlocked',
      body: 'Marcus accepted your invite! 1 Month Pro credit applied to your studio.',
      time: '1d ago',
      isUnread: false,
      accentColor: FreshMint.warning,
    ),
  ];

  NotificationsBloc() : super(NotificationsLoaded(_defaultItems)) {
    on<NotificationsFetchRequested>((event, emit) {
      emit(NotificationsLoaded(_defaultItems));
    });

    on<NotificationsMarkAllReadRequested>((event, emit) {
      if (state is NotificationsLoaded) {
        final current = state as NotificationsLoaded;
        final updated = current.items.map((n) => n.copyWith(isUnread: false)).toList();
        emit(NotificationsLoaded(updated));
      }
    });

    on<NotificationTapped>((event, emit) {
      if (state is NotificationsLoaded) {
        final current = state as NotificationsLoaded;
        final updated = current.items.map((n) {
          if (n.id == event.id) return n.copyWith(isUnread: false);
          return n;
        }).toList();
        emit(NotificationsLoaded(updated));
      }
    });
  }
}
