import 'package:flutter/material.dart';

enum ActivityCategory {
  all,
  applications,
  teams,
  invitations,
  deadlines;

  String get label {
    switch (this) {
      case ActivityCategory.all:
        return 'All Activity';
      case ActivityCategory.applications:
        return 'Applications';
      case ActivityCategory.teams:
        return 'Teams';
      case ActivityCategory.invitations:
        return 'Invitations';
      case ActivityCategory.deadlines:
        return 'Deadlines';
    }
  }

  IconData get icon {
    switch (this) {
      case ActivityCategory.all:
        return Icons.dashboard_outlined;
      case ActivityCategory.applications:
        return Icons.assignment_outlined;
      case ActivityCategory.teams:
        return Icons.groups_outlined;
      case ActivityCategory.invitations:
        return Icons.mail_outline_rounded;
      case ActivityCategory.deadlines:
        return Icons.alarm_rounded;
    }
  }
}

enum ApplicationActivityStatus {
  applied,
  underReview,
  shortlisted,
  accepted,
  rejected,
  withdrawn;

  String get label {
    switch (this) {
      case ApplicationActivityStatus.applied:
        return 'Applied';
      case ApplicationActivityStatus.underReview:
        return 'Under Review';
      case ApplicationActivityStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationActivityStatus.accepted:
        return 'Accepted';
      case ApplicationActivityStatus.rejected:
        return 'Rejected';
      case ApplicationActivityStatus.withdrawn:
        return 'Withdrawn';
    }
  }

  Color get color {
    switch (this) {
      case ApplicationActivityStatus.applied:
        return const Color(0xFF0284C7);
      case ApplicationActivityStatus.underReview:
        return const Color(0xFFF59E0B);
      case ApplicationActivityStatus.shortlisted:
        return const Color(0xFF8B5CF6);
      case ApplicationActivityStatus.accepted:
        return const Color(0xFF16A34A);
      case ApplicationActivityStatus.rejected:
        return const Color(0xFFEF4444);
      case ApplicationActivityStatus.withdrawn:
        return const Color(0xFF64748B);
    }
  }
}

class TrackedApplication {
  final String id;
  final String opportunityId;
  final String title;
  final String company;
  final String category;
  final String appliedDate;
  final String? deadline;
  final ApplicationActivityStatus status;
  final String lastUpdatedDate;
  final String? notes;
  final bool isStudentReported;
  final bool isVerifiedProvider;
  final String? applyUrl;

  const TrackedApplication({
    required this.id,
    required this.opportunityId,
    required this.title,
    required this.company,
    required this.category,
    required this.appliedDate,
    this.deadline,
    required this.status,
    required this.lastUpdatedDate,
    this.notes,
    this.isStudentReported = false,
    this.isVerifiedProvider = true,
    this.applyUrl,
  });

  TrackedApplication copyWith({
    String? id,
    String? opportunityId,
    String? title,
    String? company,
    String? category,
    String? appliedDate,
    String? deadline,
    ApplicationActivityStatus? status,
    String? lastUpdatedDate,
    String? notes,
    bool? isStudentReported,
    bool? isVerifiedProvider,
    String? applyUrl,
  }) {
    return TrackedApplication(
      id: id ?? this.id,
      opportunityId: opportunityId ?? this.opportunityId,
      title: title ?? this.title,
      company: company ?? this.company,
      category: category ?? this.category,
      appliedDate: appliedDate ?? this.appliedDate,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      lastUpdatedDate: lastUpdatedDate ?? this.lastUpdatedDate,
      notes: notes ?? this.notes,
      isStudentReported: isStudentReported ?? this.isStudentReported,
      isVerifiedProvider: isVerifiedProvider ?? this.isVerifiedProvider,
      applyUrl: applyUrl ?? this.applyUrl,
    );
  }
}

enum TeamActivityType {
  requestSent,
  invitationReceived,
  invitationDecision,
  membershipUpdate,
}

enum TeamActivityStatus {
  pending,
  accepted,
  declined,
  rejected,
}

class TeamActivityItem {
  final String id;
  final String teamId;
  final String teamName;
  final String targetOpportunity;
  final TeamActivityType type;
  final TeamActivityStatus status;
  final String date;
  final String role;
  final String? peerName;
  final String description;

  const TeamActivityItem({
    required this.id,
    required this.teamId,
    required this.teamName,
    required this.targetOpportunity,
    required this.type,
    required this.status,
    required this.date,
    required this.role,
    this.peerName,
    required this.description,
  });

  TeamActivityItem copyWith({
    String? id,
    String? teamId,
    String? teamName,
    String? targetOpportunity,
    TeamActivityType? type,
    TeamActivityStatus? status,
    String? date,
    String? role,
    String? peerName,
    String? description,
  }) {
    return TeamActivityItem(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      teamName: teamName ?? this.teamName,
      targetOpportunity: targetOpportunity ?? this.targetOpportunity,
      type: type ?? this.type,
      status: status ?? this.status,
      date: date ?? this.date,
      role: role ?? this.role,
      peerName: peerName ?? this.peerName,
      description: description ?? this.description,
    );
  }
}

class UpcomingDeadlineItem {
  final String id;
  final String title;
  final String organizer;
  final String type; // 'Hackathon' | 'Internship' | 'Interview' | 'Milestone'
  final DateTime dueDate;
  final String dueDateFormatted;
  final int daysRemaining;
  final bool isApproaching;
  final bool isOverdue;
  final bool isReminderSet;
  final String? opportunityId;
  final String? teamId;

  const UpcomingDeadlineItem({
    required this.id,
    required this.title,
    required this.organizer,
    required this.type,
    required this.dueDate,
    required this.dueDateFormatted,
    required this.daysRemaining,
    required this.isApproaching,
    this.isOverdue = false,
    this.isReminderSet = true,
    this.opportunityId,
    this.teamId,
  });

  UpcomingDeadlineItem copyWith({
    String? id,
    String? title,
    String? organizer,
    String? type,
    DateTime? dueDate,
    String? dueDateFormatted,
    int? daysRemaining,
    bool? isApproaching,
    bool? isOverdue,
    bool? isReminderSet,
    String? opportunityId,
    String? teamId,
  }) {
    return UpcomingDeadlineItem(
      id: id ?? this.id,
      title: title ?? this.title,
      organizer: organizer ?? this.organizer,
      type: type ?? this.type,
      dueDate: dueDate ?? this.dueDate,
      dueDateFormatted: dueDateFormatted ?? this.dueDateFormatted,
      daysRemaining: daysRemaining ?? this.daysRemaining,
      isApproaching: isApproaching ?? this.isApproaching,
      isOverdue: isOverdue ?? this.isOverdue,
      isReminderSet: isReminderSet ?? this.isReminderSet,
      opportunityId: opportunityId ?? this.opportunityId,
      teamId: teamId ?? this.teamId,
    );
  }
}

class InAppNotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final bool isRead;
  final String category;
  final String? targetRoute;
  final DateTime timestamp;

  const InAppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.isRead = false,
    required this.category,
    this.targetRoute,
    required this.timestamp,
  });

  InAppNotificationItem copyWith({
    String? id,
    String? title,
    String? message,
    String? timeAgo,
    bool? isRead,
    String? category,
    String? targetRoute,
    DateTime? timestamp,
  }) {
    return InAppNotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timeAgo: timeAgo ?? this.timeAgo,
      isRead: isRead ?? this.isRead,
      category: category ?? this.category,
      targetRoute: targetRoute ?? this.targetRoute,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

class TimelineEvent {
  final String id;
  final String title;
  final String description;
  final String timeAgo;
  final DateTime timestamp;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String category;
  final String? actionLabel;
  final String? targetRoute;

  const TimelineEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.timestamp,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.category,
    this.actionLabel,
    this.targetRoute,
  });
}
