import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// One search suggestion; resolve it with `BaseMapsService.place`.
@immutable
class PlaceSuggestion extends Equatable {
  const PlaceSuggestion({
    required this.placeId,
    required this.title,
    required this.subtitle,
  });

  final String placeId;
  final String title;
  final String subtitle;

  @override
  List<Object?> get props => [placeId, title, subtitle];
}
