/// Where one of our messages stands: published, echoed by the broker,
/// delivered to the other phone, read; or not sent at all.
enum ChatMessageStatus {
  sending,
  sent,
  delivered,
  read,
  failed;

  bool get isFailed => this == failed;

  /// Status only moves forward (a late `sent` echo never undoes `read`).
  ChatMessageStatus advanceTo(ChatMessageStatus next) =>
      next.index > index || isFailed ? next : this;
}
