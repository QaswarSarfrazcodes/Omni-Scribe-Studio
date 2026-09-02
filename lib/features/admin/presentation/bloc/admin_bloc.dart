import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// --- Events ---
abstract class AdminEvent extends Equatable {
  const AdminEvent();
  @override
  List<Object?> get props => [];
}

class AdminLoginRequested extends AdminEvent {
  final String email;
  final String password;
  const AdminLoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AdminDataFetchRequested extends AdminEvent {
  const AdminDataFetchRequested();
}

class AdminUsersSearchChanged extends AdminEvent {
  final String query;
  const AdminUsersSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}

class AdminLogFilterChanged extends AdminEvent {
  final String filter; // 'All', 'Success', 'Failed'
  const AdminLogFilterChanged(this.filter);
  @override
  List<Object?> get props => [filter];
}

// --- Models ---
class AdminUserItem extends Equatable {
  final String email;
  final String plan;
  final int generations;
  final String lastActive;
  final String status;

  const AdminUserItem({
    required this.email,
    required this.plan,
    required this.generations,
    required this.lastActive,
    required this.status,
  });

  @override
  List<Object?> get props => [email, plan, generations, lastActive, status];
}

class AdminGenLogItem extends Equatable {
  final String id;
  final String user;
  final String tone;
  final String duration;
  final String latency;
  final String status;
  final String time;

  const AdminGenLogItem({
    required this.id,
    required this.user,
    required this.tone,
    required this.duration,
    required this.latency,
    required this.status,
    required this.time,
  });

  @override
  List<Object?> get props => [id, user, tone, duration, latency, status, time];
}

// --- States ---
abstract class AdminState extends Equatable {
  const AdminState();
  @override
  List<Object?> get props => [];
}

class AdminInitial extends AdminState {}

class AdminAuthLoading extends AdminState {}

class AdminAuthenticated extends AdminState {
  final String adminEmail;
  const AdminAuthenticated(this.adminEmail);
  @override
  List<Object?> get props => [adminEmail];
}

class AdminAuthError extends AdminState {
  final String message;
  const AdminAuthError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminDashboardLoaded extends AdminState {
  final int totalGenerations;
  final int activeUsers;
  final double errorRate;
  final double avgLatencySeconds;
  final List<AdminUserItem> allUsers;
  final List<AdminUserItem> filteredUsers;
  final List<AdminGenLogItem> allLogs;
  final List<AdminGenLogItem> filteredLogs;
  final String currentLogFilter;

  const AdminDashboardLoaded({
    required this.totalGenerations,
    required this.activeUsers,
    required this.errorRate,
    required this.avgLatencySeconds,
    required this.allUsers,
    required this.filteredUsers,
    required this.allLogs,
    required this.filteredLogs,
    this.currentLogFilter = 'All',
  });

  @override
  List<Object?> get props => [
        totalGenerations,
        activeUsers,
        errorRate,
        avgLatencySeconds,
        allUsers,
        filteredUsers,
        allLogs,
        filteredLogs,
        currentLogFilter,
      ];
}

// --- Bloc ---
class AdminBloc extends Bloc<AdminEvent, AdminState> {
  static final List<AdminUserItem> _sampleUsers = [
    const AdminUserItem(email: 'qaswar.sarfraz@omniscribe.studio', plan: 'Admin / Pro', generations: 142, lastActive: '2m ago', status: 'Active'),
    const AdminUserItem(email: 'sarah.jenkins@designlab.io', plan: 'Pro Annual', generations: 84, lastActive: '12m ago', status: 'Active'),
    const AdminUserItem(email: 'marcus.vance@techmedia.co', plan: 'Pro Monthly', generations: 53, lastActive: '1h ago', status: 'Active'),
    const AdminUserItem(email: 'priya.sharma@creatorhub.in', plan: 'Free', generations: 18, lastActive: '3h ago', status: 'Active'),
    const AdminUserItem(email: 'devin.reed@devflow.org', plan: 'Pro Annual', generations: 112, lastActive: 'Yesterday', status: 'Active'),
    const AdminUserItem(email: 'elena.rostova@cloudscale.eu', plan: 'Free', generations: 5, lastActive: '2d ago', status: 'Inactive'),
  ];

  static final List<AdminGenLogItem> _sampleLogs = [
    const AdminGenLogItem(id: 'GEN-8821', user: 'qaswar.sarfraz@omniscribe.studio', tone: 'Developer', duration: '4:30', latency: '4.2s', status: 'Success', time: '2m ago'),
    const AdminGenLogItem(id: 'GEN-8820', user: 'sarah.jenkins@designlab.io', tone: 'Executive', duration: '8:15', latency: '6.8s', status: 'Success', time: '14m ago'),
    const AdminGenLogItem(id: 'GEN-8819', user: 'priya.sharma@creatorhub.in', tone: 'Casual', duration: '1:45', latency: '2.9s', status: 'Success', time: '32m ago'),
    const AdminGenLogItem(id: 'GEN-8818', user: 'marcus.vance@techmedia.co', tone: 'Developer', duration: '14:20', latency: '12.1s', status: 'Failed', time: '1h ago'),
    const AdminGenLogItem(id: 'GEN-8817', user: 'devin.reed@devflow.org', tone: 'Developer', duration: '3:10', latency: '3.4s', status: 'Success', time: '1h ago'),
  ];

  AdminBloc() : super(AdminInitial()) {
    on<AdminLoginRequested>((event, emit) async {
      emit(AdminAuthLoading());
      await Future.delayed(const Duration(milliseconds: 500));

      final email = event.email.toLowerCase().trim();
      final isAdmin = email.contains('admin') || email.contains('qaswar') || email == 'admin@omniscribe.studio';

      if (isAdmin && event.password.length >= 6) {
        emit(AdminAuthenticated(event.email));
        add(const AdminDataFetchRequested());
      } else {
        emit(const AdminAuthError('Access Denied: Account lacks admin permissions or invalid credentials.'));
      }
    });

    on<AdminDataFetchRequested>((event, emit) {
      emit(AdminDashboardLoaded(
        totalGenerations: 14820,
        activeUsers: 2340,
        errorRate: 0.4,
        avgLatencySeconds: 4.8,
        allUsers: _sampleUsers,
        filteredUsers: _sampleUsers,
        allLogs: _sampleLogs,
        filteredLogs: _sampleLogs,
      ));
    });

    on<AdminUsersSearchChanged>((event, emit) {
      if (state is AdminDashboardLoaded) {
        final current = state as AdminDashboardLoaded;
        final q = event.query.toLowerCase().trim();
        final filtered = q.isEmpty
            ? current.allUsers
            : current.allUsers.where((u) => u.email.toLowerCase().contains(q) || u.plan.toLowerCase().contains(q)).toList();

        emit(AdminDashboardLoaded(
          totalGenerations: current.totalGenerations,
          activeUsers: current.activeUsers,
          errorRate: current.errorRate,
          avgLatencySeconds: current.avgLatencySeconds,
          allUsers: current.allUsers,
          filteredUsers: filtered,
          allLogs: current.allLogs,
          filteredLogs: current.filteredLogs,
          currentLogFilter: current.currentLogFilter,
        ));
      }
    });

    on<AdminLogFilterChanged>((event, emit) {
      if (state is AdminDashboardLoaded) {
        final current = state as AdminDashboardLoaded;
        final f = event.filter;
        final filtered = f == 'All'
            ? current.allLogs
            : current.allLogs.where((l) => l.status.toLowerCase() == f.toLowerCase()).toList();

        emit(AdminDashboardLoaded(
          totalGenerations: current.totalGenerations,
          activeUsers: current.activeUsers,
          errorRate: current.errorRate,
          avgLatencySeconds: current.avgLatencySeconds,
          allUsers: current.allUsers,
          filteredUsers: current.filteredUsers,
          allLogs: current.allLogs,
          filteredLogs: filtered,
          currentLogFilter: f,
        ));
      }
    });
  }
}
