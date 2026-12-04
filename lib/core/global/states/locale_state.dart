import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

@immutable
class LocaleState extends Equatable {
  const LocaleState({
    required this.currentLocale,
    required this.selectedLocale,
  });

  /// Locale the app is rendered in.
  final Locale currentLocale;

  /// Locale picked in a language picker but not applied yet.
  final Locale selectedLocale;

  LocaleState copyWith({Locale? currentLocale, Locale? selectedLocale}) =>
      LocaleState(
        currentLocale: currentLocale ?? this.currentLocale,
        selectedLocale: selectedLocale ?? this.selectedLocale,
      );

  @override
  List<Object?> get props => [currentLocale, selectedLocale];
}
