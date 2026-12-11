enum StudentAccountStatus { active, flagged, suspended }

class AdminStudent {
  final String id;
  final String name;
  final String email;
  final String college;
  final String degree;
  final String year;
  final List<String> skills;
  final StudentAccountStatus status;
  final String registeredDate;
  final int applicationsCount;
  final int reportsCount;
  final bool isVerified;
  final String? moderationNote;

  const AdminStudent({
    required this.id,
    required this.name,
    required this.email,
    required this.college,
    required this.degree,
    required this.year,
    required this.skills,
    this.status = StudentAccountStatus.active,
    required this.registeredDate,
    this.applicationsCount = 0,
    this.reportsCount = 0,
    this.isVerified = true,
    this.moderationNote,
  });

  AdminStudent copyWith({
    String? id,
    String? name,
    String? email,
    String? college,
    String? degree,
    String? year,
    List<String>? skills,
    StudentAccountStatus? status,
    String? registeredDate,
    int? applicationsCount,
    int? reportsCount,
    bool? isVerified,
    String? moderationNote,
  }) {
    return AdminStudent(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      college: college ?? this.college,
      degree: degree ?? this.degree,
      year: year ?? this.year,
      skills: skills ?? this.skills,
      status: status ?? this.status,
      registeredDate: registeredDate ?? this.registeredDate,
      applicationsCount: applicationsCount ?? this.applicationsCount,
      reportsCount: reportsCount ?? this.reportsCount,
      isVerified: isVerified ?? this.isVerified,
      moderationNote: moderationNote ?? this.moderationNote,
    );
  }
}

enum OrganizerVerificationStatus { verified, pending, rejected }

class AdminOrganizer {
  final String id;
  final String name;
  final String type;
  final String contactEmail;
  final OrganizerVerificationStatus status;
  final int createdOpportunitiesCount;
  final String website;
  final String submittedDocuments;
  final String requestedDate;
  final String? verifiedDate;
  final String? rejectionReason;

  const AdminOrganizer({
    required this.id,
    required this.name,
    required this.type,
    required this.contactEmail,
    this.status = OrganizerVerificationStatus.pending,
    this.createdOpportunitiesCount = 0,
    required this.website,
    required this.submittedDocuments,
    required this.requestedDate,
    this.verifiedDate,
    this.rejectionReason,
  });

  AdminOrganizer copyWith({
    String? id,
    String? name,
    String? type,
    String? contactEmail,
    OrganizerVerificationStatus? status,
    int? createdOpportunitiesCount,
    String? website,
    String? submittedDocuments,
    String? requestedDate,
    String? verifiedDate,
    String? rejectionReason,
  }) {
    return AdminOrganizer(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      contactEmail: contactEmail ?? this.contactEmail,
      status: status ?? this.status,
      createdOpportunitiesCount: createdOpportunitiesCount ?? this.createdOpportunitiesCount,
      website: website ?? this.website,
      submittedDocuments: submittedDocuments ?? this.submittedDocuments,
      requestedDate: requestedDate ?? this.requestedDate,
      verifiedDate: verifiedDate ?? this.verifiedDate,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}

enum ReportTargetType { opportunity, student, team }
enum ReportStatus { pending, resolved, dismissed }

class AdminReport {
  final String id;
  final ReportTargetType targetType;
  final String targetId;
  final String targetTitle;
  final String reportedBy;
  final String reason;
  final String details;
  final String timestamp;
  final ReportStatus status;
  final String? resolutionNote;

  const AdminReport({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.targetTitle,
    required this.reportedBy,
    required this.reason,
    required this.details,
    required this.timestamp,
    this.status = ReportStatus.pending,
    this.resolutionNote,
  });

  AdminReport copyWith({
    String? id,
    ReportTargetType? targetType,
    String? targetId,
    String? targetTitle,
    String? reportedBy,
    String? reason,
    String? details,
    String? timestamp,
    ReportStatus? status,
    String? resolutionNote,
  }) {
    return AdminReport(
      id: id ?? this.id,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      targetTitle: targetTitle ?? this.targetTitle,
      reportedBy: reportedBy ?? this.reportedBy,
      reason: reason ?? this.reason,
      details: details ?? this.details,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }
}

class AdminActivityLog {
  final String id;
  final String action;
  final String target;
  final String adminEmail;
  final String timestamp;
  final String details;
  final String category; // 'Approval', 'Moderation', 'Opportunity', 'Settings'

  const AdminActivityLog({
    required this.id,
    required this.action,
    required this.target,
    required this.adminEmail,
    required this.timestamp,
    required this.details,
    required this.category,
  });
}

class AdminFeedback {
  final String id;
  final String userEmail;
  final String userRole;
  final String category;
  final String message;
  final int rating;
  final String timestamp;
  final String status; // 'New', 'Reviewed', 'Addressed'

  const AdminFeedback({
    required this.id,
    required this.userEmail,
    required this.userRole,
    required this.category,
    required this.message,
    required this.rating,
    required this.timestamp,
    this.status = 'New',
  });

  AdminFeedback copyWith({
    String? id,
    String? userEmail,
    String? userRole,
    String? category,
    String? message,
    int? rating,
    String? timestamp,
    String? status,
  }) {
    return AdminFeedback(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      userRole: userRole ?? this.userRole,
      category: category ?? this.category,
      message: message ?? this.message,
      rating: rating ?? this.rating,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
    );
  }
}

class AdminNotificationItem {
  final String id;
  final String title;
  final String message;
  final String type; // 'approval', 'report', 'organizer', 'system'
  final String timestamp;
  final bool isRead;

  const AdminNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  AdminNotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    String? timestamp,
    bool? isRead,
  }) {
    return AdminNotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
