import 'package:equatable/equatable.dart';

enum ReportTarget { poem, comment, user }

enum ReportReason {
  spam,
  abuse,
  copyright,
  other,
  // Kullanıcı şikayetine özel nedenler
  harassment,
  disturbing,
  threat,
  hate,
  sexual,
  scam,
  impersonation,
  privacy,
  violence,
  childSafety;

  String get l10nKey => 'reason_$name';

  /// Şiir ve yorum şikayetinde gösterilen nedenler.
  static const content = [spam, abuse, copyright, other];

  /// Kullanıcı şikayetinde açılır listede gösterilen nedenler.
  static const user = [
    harassment,
    disturbing,
    threat,
    hate,
    sexual,
    spam,
    scam,
    impersonation,
    privacy,
    violence,
    childSafety,
    copyright,
    other,
  ];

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
    this.details = '',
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
  final String details;

  @override
  List<Object?> get props => [id, target, poemId, commentId, reportedUserId, reporterId, reason, snippet, createdAt, details];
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
    this.details = '',
    this.conversationId,
  });

  final ReportTarget target;
  final String poemId;
  final String? commentId;
  final String reportedUserId;
  final String reporterId;
  final ReportReason reason;
  final String snippet;
  final String details;
  final String? conversationId;
}
