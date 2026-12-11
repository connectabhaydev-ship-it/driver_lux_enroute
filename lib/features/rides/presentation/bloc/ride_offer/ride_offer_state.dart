part of 'ride_offer_cubit.dart';

@immutable
class RideOfferState extends Equatable {
  const RideOfferState({this.offer, this.seenIds = const []});

  /// The offer in the dialog; null when none is open.
  final Ride? offer;

  /// Booking ids of the offers already shown, oldest first.
  final List<String> seenIds;

  @override
  List<Object?> get props => [offer, seenIds];
}
