part of 'ride_offer_cubit.dart';

@immutable
class RideOfferState extends Equatable {
  const RideOfferState({this.offer, this.seenOffers = const []});

  /// The offer in the dialog; null when none is open.
  final Ride? offer;

  /// [Ride.offerKey]s of the offers already shown, oldest first.
  final List<String> seenOffers;

  @override
  List<Object?> get props => [offer, seenOffers];
}
