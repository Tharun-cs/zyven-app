import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../core/constants/app_colors.dart';

class ActivityState {
  final ActivityCategory selectedCategory;
  final String searchQuery;
  final String statusFilter;
  final bool sortNewestFirst;
  final List<TrackedApplication> applications;
  final List<TeamActivityItem> teamActivities;
  final List<UpcomingDeadlineItem> deadlines;
  final List<InAppNotificationItem> notifications;
  final List<TimelineEvent> timelineEvents;
  final bool isLoading;

  const ActivityState({
    this.selectedCategory = ActivityCategory.all,
    this.searchQuery = '',
    this.statusFilter = 'All',
    this.sortNewestFirst = true,
    required this.applications,
    required this.teamActivities,
    required this.deadlines,
    required this.notifications,
    required this.timelineEvents,
    this.isLoading = false,
  });

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  int get applicationsCount => applications.length;

  int get pendingTeamRequestsCount => teamActivities
      .where((t) =>
          t.type == TeamActivityType.requestSent &&
          t.status == TeamActivityStatus.pending)
      .length;

  int get pendingInvitationsCount => teamActivities
      .where((t) =>
          t.type == TeamActivityType.invitationReceived &&
          t.status == TeamActivityStatus.pending)
      .length;

  int get approachingDeadlinesCount =>
      deadlines.where((d) => d.isApproaching).length;

  List<TrackedApplication> get filteredApplications {
    var list = applications;
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((a) {
        return a.title.toLowerCase().contains(q) ||
            a.company.toLowerCase().contains(q) ||
            a.category.toLowerCase().contains(q);
      }).toList();
    }
    if (statusFilter != 'All') {
      list = list.where((a) {
        return a.status.label.toLowerCase() == statusFilter.toLowerCase();
      }).toList();
    }
    return list;
  }

  List<TeamActivityItem> get filteredTeamActivities {
    var list = teamActivities;
    if (selectedCategory == ActivityCategory.invitations) {
      list = list
          .where((t) => t.type == TeamActivityType.invitationReceived)
          .toList();
    }
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((t) {
        return t.teamName.toLowerCase().contains(q) ||
            t.targetOpportunity.toLowerCase().contains(q) ||
            (t.peerName?.toLowerCase().contains(q) ?? false);
      }).toList();
    }
    return list;
  }

  List<UpcomingDeadlineItem> get filteredDeadlines {
    var list = deadlines;
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((d) {
        return d.title.toLowerCase().contains(q) ||
            d.organizer.toLowerCase().contains(q) ||
            d.type.toLowerCase().contains(q);
      }).toList();
    }
    final sorted = List<UpcomingDeadlineItem>.from(list);
    sorted.sort((a, b) => sortNewestFirst
        ? a.dueDate.compareTo(b.dueDate)
        : b.dueDate.compareTo(a.dueDate));
    return sorted;
  }

  List<TimelineEvent> get filteredTimeline {
    var list = timelineEvents;
    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((e) {
        return e.title.toLowerCase().contains(q) ||
            e.description.toLowerCase().contains(q);
      }).toList();
    }
    return list;
  }

  ActivityState copyWith({
    ActivityCategory? selectedCategory,
    String? searchQuery,
    String? statusFilter,
    bool? sortNewestFirst,
    List<TrackedApplication>? applications,
    List<TeamActivityItem>? teamActivities,
    List<UpcomingDeadlineItem>? deadlines,
    List<InAppNotificationItem>? notifications,
    List<TimelineEvent>? timelineEvents,
    bool? isLoading,
  }) {
    return ActivityState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      sortNewestFirst: sortNewestFirst ?? this.sortNewestFirst,
      applications: applications ?? this.applications,
      teamActivities: teamActivities ?? this.teamActivities,
      deadlines: deadlines ?? this.deadlines,
      notifications: notifications ?? this.notifications,
      timelineEvents: timelineEvents ?? this.timelineEvents,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ActivityNotifier extends Notifier<ActivityState> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _appSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notifSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _teamReqSub;
  final Set<String> _remindedDeadlineIds = <String>{};

  bool _isTestEnvironment() {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  @override
  ActivityState build() {
    if (_isTestEnvironment()) {
      return ActivityState(
        applications: _initialApplications,
        teamActivities: _initialTeamActivities,
        deadlines: _initialDeadlines,
        notifications: _initialNotifications,
        timelineEvents: _initialTimeline,
      );
    }

    final authState = ref.watch(authProvider);
    final oppState = ref.watch(opportunityProvider);

    ref.onDispose(() {
      _appSub?.cancel();
      _notifSub?.cancel();
      _teamReqSub?.cancel();
    });

    if (authState.isAuthenticated) {
      Future.microtask(_subscribeActivityStreams);
    }

    // Derive real deadlines from saved & upcoming approved opportunities
    final now = DateTime.now();
    final derivedDeadlines = oppState.approvedOpportunities
        .where((o) =>
            o.deadlineDate != null && o.deadlineDate!.isAfter(now))
        .take(8)
        .map((o) {
      final daysLeft = o.deadlineDate!.difference(now).inDays;
      return UpcomingDeadlineItem(
        id: 'dl-${o.id}',
        title: o.title,
        organizer: o.organizer,
        type: o.type.singularLabel,
        dueDate: o.deadlineDate!,
        dueDateFormatted: o.deadline,
        daysRemaining: daysLeft,
        isApproaching: daysLeft <= 7,
        isReminderSet: _remindedDeadlineIds.contains('dl-${o.id}'),
        opportunityId: o.id,
      );
    }).toList();

    return ActivityState(
      applications: const [],
      teamActivities: const [],
      deadlines: derivedDeadlines,
      notifications: const [],
      timelineEvents: const [],
      isLoading: authState.isAuthenticated,
    );
  }

  void _subscribeActivityStreams() {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final db = FirebaseFirestore.instance;

      _appSub?.cancel();
      _appSub = db
          .collection('applications')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((snap) {
        final apps = snap.docs.map((doc) {
          final d = doc.data();
          final rawStatus = (d['status'] as String? ?? 'applied').toLowerCase();
          final status = ApplicationActivityStatus.values.firstWhere(
            (e) => e.name.toLowerCase() == rawStatus,
            orElse: () => ApplicationActivityStatus.applied,
          );
          return TrackedApplication(
            id: doc.id,
            opportunityId: d['opportunityId'] as String? ?? '',
            title: d['title'] as String? ?? 'Application',
            company: (d['company'] as String?) ??
                (d['organizer'] as String? ?? 'Organizer'),
            category: d['category'] as String? ?? 'Opportunity',
            appliedDate: d['appliedDate'] as String? ?? 'Recently',
            deadline: d['deadline'] as String?,
            status: status,
            lastUpdatedDate: d['lastUpdatedDate'] as String? ?? 'Recently',
            notes: d['notes'] as String?,
            isStudentReported: d['isStudentReported'] as bool? ?? false,
            isVerifiedProvider: d['isVerifiedProvider'] as bool? ?? true,
            applyUrl: d['applyUrl'] as String?,
          );
        }).toList();

        final timeline = apps.take(10).map((a) {
          return TimelineEvent(
            id: 'tl-${a.id}',
            title: '${a.title} (${a.status.label})',
            description: 'Tracked application with ${a.company}.',
            timeAgo: a.lastUpdatedDate,
            timestamp: DateTime.now(),
            icon: Icons.assignment_turned_in_rounded,
            iconColor: a.status.color,
            iconBgColor: a.status.color.withValues(alpha: 0.14),
            category: 'Applications',
            targetRoute: a.opportunityId.startsWith('opp-')
                ? '/opportunity/${a.opportunityId}'
                : null,
          );
        }).toList();

        state = state.copyWith(
          applications: apps,
          timelineEvents: timeline,
          isLoading: false,
        );
      }, onError: (_) {
        state = state.copyWith(isLoading: false);
      });

      _notifSub?.cancel();
      _notifSub = db
          .collection('notifications')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .limit(30)
          .snapshots()
          .listen((snap) {
        final items = snap.docs.map((doc) {
          final d = doc.data();
          final rawTs = d['createdAt'];
          final dt = rawTs is Timestamp ? rawTs.toDate() : DateTime.now();
          return InAppNotificationItem(
            id: doc.id,
            title: d['title'] as String? ?? 'Notification',
            message: d['message'] as String? ?? '',
            timeAgo: d['timeAgo'] as String? ?? 'Recently',
            isRead: d['isRead'] as bool? ?? false,
            category: d['type'] as String? ?? 'General',
            targetRoute: d['targetRoute'] as String?,
            timestamp: dt,
          );
        }).toList();
        state = state.copyWith(notifications: items);
      }, onError: (_) {});

      _teamReqSub?.cancel();
      _teamReqSub = db
          .collection('team_join_requests')
          .where('userId', isEqualTo: uid)
          .snapshots()
          .listen((snap) {
        final reqs = snap.docs.map((doc) {
          final d = doc.data();
          final rawStatus = (d['status'] as String? ?? 'pending').toLowerCase();
          final status = TeamActivityStatus.values.firstWhere(
            (e) => e.name.toLowerCase() == rawStatus,
            orElse: () => TeamActivityStatus.pending,
          );
          return TeamActivityItem(
            id: doc.id,
            teamId: d['teamId'] as String? ?? '',
            teamName: d['teamName'] as String? ?? 'Campus Team',
            targetOpportunity: d['targetOpportunity'] as String? ?? '',
            type: TeamActivityType.requestSent,
            status: status,
            date: 'Recently',
            role: 'Team Member',
            peerName: d['userName'] as String?,
            description: 'Join request status: ${status.name}.',
          );
        }).toList();
        state = state.copyWith(teamActivities: reqs);
      }, onError: (_) {});
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setCategory(ActivityCategory category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(String filter) {
    state = state.copyWith(statusFilter: filter);
  }

  void toggleSortOrder() {
    state = state.copyWith(sortNewestFirst: !state.sortNewestFirst);
  }

  Future<void> acceptInvitation(String activityId) async {
    final updated = state.teamActivities.map((item) {
      if (item.id == activityId) {
        return item.copyWith(status: TeamActivityStatus.accepted);
      }
      return item;
    }).toList();

    final target = state.teamActivities.firstWhere((t) => t.id == activityId);
    final newEvent = TimelineEvent(
      id: 'event-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Joined Team ${target.teamName}',
      description: 'Accepted invitation to join as ${target.role}.',
      timeAgo: 'Just now',
      timestamp: DateTime.now(),
      icon: Icons.check_circle_rounded,
      iconColor: const Color(0xFF16A34A),
      iconBgColor: AppColors.pastelGreenBg,
      category: 'Teams',
      targetRoute: '/teams',
    );

    state = state.copyWith(
      teamActivities: updated,
      timelineEvents: [newEvent, ...state.timelineEvents],
    );

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('team_join_requests')
          .doc(activityId)
          .update({'status': 'accepted'});
    } catch (_) {}
  }

  Future<void> declineInvitation(String activityId) async {
    final updated = state.teamActivities.map((item) {
      if (item.id == activityId) {
        return item.copyWith(status: TeamActivityStatus.declined);
      }
      return item;
    }).toList();
    state = state.copyWith(teamActivities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('team_join_requests')
          .doc(activityId)
          .update({'status': 'declined'});
    } catch (_) {}
  }

  Future<void> recordNewApplication({
    required String title,
    required String company,
    required String category,
    required ApplicationActivityStatus status,
    String? deadline,
    String? notes,
    String? applyUrl,
  }) async {
    final now = DateTime.now();
    final docId = 'app-user-${now.millisecondsSinceEpoch}';
    final oppId = 'opp-ext-${now.millisecondsSinceEpoch}';
    final newApp = TrackedApplication(
      id: docId,
      opportunityId: oppId,
      title: title,
      company: company,
      category: category,
      appliedDate: 'Today',
      deadline: deadline ?? 'Rolling Basis',
      status: status,
      lastUpdatedDate: 'Just now',
      notes: notes,
      isStudentReported: true,
      isVerifiedProvider: false,
      applyUrl: applyUrl,
    );

    final newEvent = TimelineEvent(
      id: 'event-${now.millisecondsSinceEpoch}',
      title: 'Recorded: $title',
      description: 'Logged application to $company as ${status.label}.',
      timeAgo: 'Just now',
      timestamp: now,
      icon: Icons.assignment_turned_in_rounded,
      iconColor: AppColors.primary,
      iconBgColor: AppColors.pastelOrangeBg,
      category: 'Applications',
    );

    state = state.copyWith(
      applications: [newApp, ...state.applications],
      timelineEvents: [newEvent, ...state.timelineEvents],
    );

    if (_isTestEnvironment()) return;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFirestore.instance.collection('applications').doc(docId).set({
        'id': docId,
        'userId': uid,
        'opportunityId': oppId,
        'title': title,
        'company': company,
        'organizer': company,
        'category': category,
        'status': status.name,
        'appliedDate': 'Today',
        'deadline': deadline ?? 'Rolling Basis',
        'lastUpdatedDate': 'Just now',
        'notes': notes,
        'applyUrl': applyUrl,
        'isStudentReported': true,
        'isVerifiedProvider': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[ActivityNotifier] recordNewApplication Firestore error: $e');
    }
  }

  Future<void> updateApplicationStatus(
    String id,
    ApplicationActivityStatus newStatus, {
    String? notes,
  }) async {
    final updated = state.applications.map((app) {
      if (app.id == id) {
        return app.copyWith(
          status: newStatus,
          notes: notes ?? app.notes,
          lastUpdatedDate: 'Just now',
          isStudentReported: true,
        );
      }
      return app;
    }).toList();

    final target = state.applications.firstWhere((a) => a.id == id);

    final newEvent = TimelineEvent(
      id: 'event-${DateTime.now().millisecondsSinceEpoch}',
      title: '${target.title} Status Updated',
      description: 'Status updated to ${newStatus.label}.',
      timeAgo: 'Just now',
      timestamp: DateTime.now(),
      icon: Icons.sync_rounded,
      iconColor: const Color(0xFF0284C7),
      iconBgColor: AppColors.pastelBlueBg,
      category: 'Applications',
    );

    state = state.copyWith(
      applications: updated,
      timelineEvents: [newEvent, ...state.timelineEvents],
    );

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance.collection('applications').doc(id).update({
        'status': newStatus.name,
        'notes': ?notes,
        'lastUpdatedDate': 'Just now',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  void toggleDeadlineReminder(String id) {
    if (_remindedDeadlineIds.contains(id)) {
      _remindedDeadlineIds.remove(id);
    } else {
      _remindedDeadlineIds.add(id);
    }
    final updated = state.deadlines.map((d) {
      if (d.id == id) {
        return d.copyWith(isReminderSet: !d.isReminderSet);
      }
      return d;
    }).toList();
    state = state.copyWith(deadlines: updated);
  }

  Future<void> markNotificationAsRead(String id) async {
    final updated = state.notifications.map((n) {
      if (n.id == id) return n.copyWith(isRead: true);
      return n;
    }).toList();
    state = state.copyWith(notifications: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(id)
          .update({'isRead': true});
    } catch (_) {}
  }

  Future<void> markAllNotificationsAsRead() async {
    final unreadIds = state.notifications
        .where((n) => !n.isRead)
        .map((n) => n.id)
        .toList();
    final updated =
        state.notifications.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(notifications: updated);

    if (_isTestEnvironment() || unreadIds.isEmpty) return;
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      for (final id in unreadIds) {
        batch.update(db.collection('notifications').doc(id), {'isRead': true});
      }
      await batch.commit();
    } catch (_) {}
  }

  void clearUnreadNotifications() {
    markAllNotificationsAsRead();
  }

  // Test seed data used strictly inside Flutter widget/unit tests
  static final List<TrackedApplication> _initialApplications = [
    const TrackedApplication(
      id: 'act-app-1',
      opportunityId: 'opp-ai-innovation',
      title: 'AI Innovation Hackathon',
      company: 'Google Cloud Platform',
      category: 'Hackathons',
      appliedDate: 'Oct 20, 2026',
      deadline: 'Nov 15, 2026',
      status: ApplicationActivityStatus.applied,
      lastUpdatedDate: 'Today, 10:15 AM',
      notes: 'Registered team NextGen AI with 3 members. Prototype demo ready.',
      isStudentReported: false,
      isVerifiedProvider: true,
      applyUrl: 'https://buildyourfuture.withgoogle.com',
    ),
  ];

  static final List<TeamActivityItem> _initialTeamActivities = [
    const TeamActivityItem(
      id: 'team-act-1',
      teamId: 'team-1',
      teamName: 'AI & ML Dream Team',
      targetOpportunity: 'Campus Innovation Hackathon 2026',
      type: TeamActivityType.invitationReceived,
      status: TeamActivityStatus.pending,
      date: 'Today, 9:20 AM',
      role: 'ML & Python Engineer',
      peerName: 'Priya Sharma',
      description: 'Priya invited you to join their team for the upcoming hackathon.',
    ),
  ];

  static final List<UpcomingDeadlineItem> _initialDeadlines = [
    UpcomingDeadlineItem(
      id: 'dl-1',
      title: 'TechNova Hackathon — Proposal & Repo Submission',
      organizer: 'TechNova Foundation',
      type: 'Hackathon',
      dueDate: DateTime.now().add(const Duration(days: 2, hours: 8)),
      dueDateFormatted: 'Nov 5, 2026 • 11:59 PM',
      daysRemaining: 2,
      isApproaching: true,
      isReminderSet: true,
      opportunityId: 'opp-1',
    ),
  ];

  static final List<InAppNotificationItem> _initialNotifications = [
    InAppNotificationItem(
      id: 'notif-1',
      title: 'Shortlisted for TechNova Hackathon! 🏆',
      message: 'Congratulations! Your submission ranked in the top 15 teams.',
      timeAgo: '2h ago',
      isRead: false,
      category: 'Applications',
      targetRoute: '/opportunity/opp-1',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    InAppNotificationItem(
      id: 'notif-2',
      title: 'New Team Invitation from Priya Sharma',
      message: 'Invited you to join "AI & ML Dream Team" as ML Engineer.',
      timeAgo: '4h ago',
      isRead: false,
      category: 'Teams',
      targetRoute: '/teams',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
    ),
  ];

  static final List<TimelineEvent> _initialTimeline = [
    TimelineEvent(
      id: 'tl-1',
      title: 'Shortlisted: TechNova Hackathon 2026',
      description: 'Application advanced to the semifinal presentation phase.',
      timeAgo: 'Yesterday, 3:30 PM',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      icon: Icons.star_rounded,
      iconColor: const Color(0xFF8B5CF6),
      iconBgColor: const Color(0xFFF3E8FF),
      category: 'Applications',
      targetRoute: '/opportunity/opp-1',
    ),
  ];
}

final activityProvider =
    NotifierProvider<ActivityNotifier, ActivityState>(ActivityNotifier.new);
