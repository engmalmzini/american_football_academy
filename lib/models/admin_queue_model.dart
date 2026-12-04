import '../l10n/app_localizations.dart';

class AdminQueueItem {
  final String postId;
  final String reason;
  final DateTime createdAt;
  final String status;
  final String source;
  final String? reporterUid;
  final int reportCount;

  const AdminQueueItem({
    required this.postId,
    required this.reason,
    required this.createdAt,
    this.status = 'pending',
    this.source = 'auto',
    this.reporterUid,
    this.reportCount = 0,
  });

  bool get isUserReport => source == 'user_report';

  factory AdminQueueItem.fromJson(Map<String, dynamic> json) {
    return AdminQueueItem(
      postId: json['postId'] as String,
      reason: json['reason'] as String? ??
          AppLocalizations.current.adminAutoReview,
      createdAt: _parseDate(json['createdAt']),
      status: json['status'] as String? ?? 'pending',
      source: json['source'] as String? ?? 'auto',
      reporterUid: json['reporterUid'] as String?,
      reportCount: (json['reportCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'postId': postId,
        'reason': reason,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
        'source': source,
        if (reporterUid != null) 'reporterUid': reporterUid,
        'reportCount': reportCount,
      };

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}

class ReportedAccount {
  final String uid;
  final String reason;
  final DateTime reportedAt;
  final String status;

  const ReportedAccount({
    required this.uid,
    required this.reason,
    required this.reportedAt,
    this.status = 'pending',
  });

  factory ReportedAccount.fromJson(Map<String, dynamic> json) {
    return ReportedAccount(
      uid: json['uid'] as String,
      reason: json['reason'] as String? ?? '',
      reportedAt: _parseDate(json['reportedAt']),
      status: json['status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'reason': reason,
        'reportedAt': reportedAt.toIso8601String(),
        'status': status,
      };

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
