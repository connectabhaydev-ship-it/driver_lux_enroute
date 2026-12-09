/// MQTT delivery guarantee for a publish or subscription.
enum RealtimeQos {
  /// QoS 0: fire and forget (location fixes, presence).
  atMostOnce,

  /// QoS 1: delivered at least once (chat).
  atLeastOnce,
}
