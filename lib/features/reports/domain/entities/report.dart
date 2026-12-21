import 'package:equatable/equatable.dart';

enum ReportTarget { poem, comment }

enum ReportReason {
  spam,
  abuse,
  copyright,
  other;

  String get l10nKey => 'reason_$name';

  static ReportReason fromName(String? n) => ReportReason.values
      .firstWhere((r) => r.name == n, orElse: () => ReportReason.other);
}

class Report extends Equatable {
  const Report({
    required this.id,
    required this.target,
    required this.poemId,
    this.commentId,
    required this.reportedUserId,
    required this.reporterId,
    required this.reason,
    required this.snippet,
    required this.createdAt,
  });

  final String id;
  final ReportTarget target;
  final String poemId;
  final String? commentId;
  final String reportedUserId;
  final String reporterId;
  final ReportReason reason;
  final String snippet;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, target, poemId, commentId, reportedUserId, reporterId, reason, snippet, createdAt];
}

class NewReport {
  const NewReport({
    required this.target,
    required this.poemId,
    this.commentId,
    required this.reportedUserId,
    required this.reporterId,
    required this.reason,
    required this.snippet,
  });

  final ReportTarget target;
  final String poemId;
  final String? commentId;
  final String reportedUserId;
  final String reporterId;
  final ReportReason reason;
  final String snippet;
}
