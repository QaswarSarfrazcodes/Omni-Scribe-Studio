import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:omni_studio/features/generation/domain/entities/generation_entity.dart';
import 'package:omni_studio/features/generation/domain/repositories/generation_repository.dart';

// --- Events ---
abstract class ProjectsHistoryEvent extends Equatable {
  const ProjectsHistoryEvent();
  @override
  List<Object?> get props => [];
}

class ProjectsHistoryFetchRequested extends ProjectsHistoryEvent {
  const ProjectsHistoryFetchRequested();
}

class ProjectsHistorySearchQueryChanged extends ProjectsHistoryEvent {
  final String query;
  const ProjectsHistorySearchQueryChanged(this.query);
  @override
  List<Object?> get props => [query];
}

class ProjectsHistoryFilterDateChanged extends ProjectsHistoryEvent {
  final DateTime? startDate;
  final DateTime? endDate;
  const ProjectsHistoryFilterDateChanged({this.startDate, this.endDate});
  @override
  List<Object?> get props => [startDate, endDate];
}

class ProjectsHistoryDeleteRequested extends ProjectsHistoryEvent {
  final String projectId;
  const ProjectsHistoryDeleteRequested(this.projectId);
  @override
  List<Object?> get props => [projectId];
}

// --- States ---
abstract class ProjectsHistoryState extends Equatable {
  const ProjectsHistoryState();
  @override
  List<Object?> get props => [];
}

class ProjectsHistoryInitial extends ProjectsHistoryState {}

class ProjectsHistoryLoading extends ProjectsHistoryState {}

class ProjectsHistoryLoaded extends ProjectsHistoryState {
  final List<GenerationEntity> allProjects;
  final List<GenerationEntity> projects;
  final String searchQuery;

  const ProjectsHistoryLoaded({
    required this.allProjects,
    required this.projects,
    this.searchQuery = '',
  });

  @override
  List<Object?> get props => [allProjects, projects, searchQuery];
}

class ProjectsHistoryFailure extends ProjectsHistoryState {
  final String message;
  const ProjectsHistoryFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// --- Bloc ---
class ProjectsHistoryBloc extends Bloc<ProjectsHistoryEvent, ProjectsHistoryState> {
  final GenerationRepository repository;

  ProjectsHistoryBloc({required this.repository}) : super(ProjectsHistoryInitial()) {
    on<ProjectsHistoryFetchRequested>((event, emit) async {
      emit(ProjectsHistoryLoading());
      try {
        final list = await repository.getProjects();
        emit(ProjectsHistoryLoaded(allProjects: list, projects: list));
      } catch (e) {
        emit(ProjectsHistoryFailure(e.toString()));
      }
    });

    on<ProjectsHistorySearchQueryChanged>((event, emit) {
      if (state is ProjectsHistoryLoaded) {
        final current = state as ProjectsHistoryLoaded;
        final q = event.query.toLowerCase().trim();
        if (q.isEmpty) {
          emit(ProjectsHistoryLoaded(allProjects: current.allProjects, projects: current.allProjects, searchQuery: ''));
        } else {
          final filtered = current.allProjects.where((p) {
            return p.title.toLowerCase().contains(q) ||
                p.blogMarkdown.toLowerCase().contains(q) ||
                p.linkedinPost.toLowerCase().contains(q);
          }).toList();
          emit(ProjectsHistoryLoaded(allProjects: current.allProjects, projects: filtered, searchQuery: q));
        }
      }
    });

    on<ProjectsHistoryDeleteRequested>((event, emit) async {
      if (state is ProjectsHistoryLoaded) {
        final current = state as ProjectsHistoryLoaded;
        await repository.deleteProject(event.projectId);
        final updatedAll = current.allProjects.where((p) => p.id != event.projectId).toList();
        final updatedFiltered = current.projects.where((p) => p.id != event.projectId).toList();
        emit(ProjectsHistoryLoaded(
          allProjects: updatedAll,
          projects: updatedFiltered,
          searchQuery: current.searchQuery,
        ));
      }
    });
  }
}
