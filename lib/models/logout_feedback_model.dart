class LogoutFeedbackModel {
  final String uid;
  final String reason;
  final String feedback;
  final int timestamp;

  LogoutFeedbackModel({
    required this.uid,
    required this.reason,
    required this.feedback,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "reason": reason,
      "feedback": feedback,
      "timestamp": timestamp,
    };
  }
}