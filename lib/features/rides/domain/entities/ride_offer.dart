import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Timing of an open dispatch offer (`isOffer` and the `offer…` fields).
@immutable
class RideOffer extends Equatable {
  const RideOffer({
    required this.endsAt,
    this.startedAt,
    this.expiresAt,
    this.durationSeconds = 0,
    this.remainingSeconds = 0,
  });

  /// When the offer ends on this phone's clock: the time the response was
  /// read plus [remainingSeconds]. Count down to this, never to [expiresAt]:
  /// the phone's clock can differ from the server's.
  final DateTime endsAt;

  /// `offerStartedAt` / `offerExpiresAt`, on the server's clock.
  final DateTime? startedAt;
  final DateTime? expiresAt;

  /// `offerDurationSeconds`: how long the offer stays open in total.
  final int durationSeconds;

  /// `offerRemainingSeconds`: seconds left when the server answered.
  final int remainingSeconds;

  @override
  List<Object?> get props => [
    endsAt,
    startedAt,
    expiresAt,
    durationSeconds,
    remainingSeconds,
  ];
}
