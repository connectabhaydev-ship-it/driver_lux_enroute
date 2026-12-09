import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// The rider of a ride (`userDetails`).
@immutable
class RideRider extends Equatable {
  const RideRider({
    this.id,
    this.firstName,
    this.mobile,
    this.email,
    this.profilePicUrl,
    this.avgRating,
  });

  /// `userId` (also sent as `_id`).
  final String? id;

  /// The rider's full name (the API sends it as `firstName`).
  final String? firstName;
  final String? mobile;
  final String? email;
  final String? profilePicUrl;
  final num? avgRating;

  @override
  List<Object?> get props => [
    id,
    firstName,
    mobile,
    email,
    profilePicUrl,
    avgRating,
  ];
}
