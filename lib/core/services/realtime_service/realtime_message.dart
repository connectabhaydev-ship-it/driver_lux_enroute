import 'package:meta/meta.dart';

/// One frame received on [topic]. [payload] is null for an empty frame (a
/// cleared retained topic).
@immutable
class RealtimeMessage {
  const RealtimeMessage({
    required this.topic,
    required this.payload,
    required this.receivedAt,
    this.retained = false,
  });

  final String topic;
  final Map<String, dynamic>? payload;
  final DateTime receivedAt;
  final bool retained;
}
