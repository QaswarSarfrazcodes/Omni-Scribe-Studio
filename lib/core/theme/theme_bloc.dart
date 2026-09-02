import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/storage_service.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object?> get props => [];
}

class ThemeModeToggled extends ThemeEvent {
  final bool isDark;
  const ThemeModeToggled(this.isDark);
  @override
  List<Object?> get props => [isDark];
}

class ThemeModeInitialized extends ThemeEvent {
  const ThemeModeInitialized();
}

class ThemeState extends Equatable {
  final ThemeMode themeMode;
  const ThemeState(this.themeMode);

  bool get isDark => themeMode == ThemeMode.dark;

  @override
  List<Object?> get props => [themeMode];
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final StorageService storageService;

  ThemeBloc({required this.storageService})
      : super(
          ThemeState(
            storageService.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light,
          ),
        ) {
    on<ThemeModeInitialized>((event, emit) {
      final mode = storageService.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light;
      emit(ThemeState(mode));
    });

    on<ThemeModeToggled>((event, emit) async {
      final newMode = event.isDark ? ThemeMode.dark : ThemeMode.light;
      await storageService.setThemeMode(event.isDark ? 'dark' : 'light');
      emit(ThemeState(newMode));
    });
  }
}
