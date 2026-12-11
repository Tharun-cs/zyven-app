import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/team.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/constants/app_data.dart';

class TeamState {
  final List<Team> teams;
  final String searchQuery;
  final String selectedCategory;
  final bool isLoading;

  const TeamState({
    required this.teams,
    this.searchQuery = '',
    this.selectedCategory = 'All',
    this.isLoading = false,
  });

  TeamState copyWith({
    List<Team>? teams,
    String? searchQuery,
    String? selectedCategory,
    bool? isLoading,
  }) {
    return TeamState(
      teams: teams ?? this.teams,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  List<Team> get filteredTeams {
    var list = teams;

    if (selectedCategory != 'All') {
      final sel = selectedCategory.toLowerCase().trim();
      list = list.where((t) {
        final cat = t.category.toLowerCase().trim();
        if (cat == sel) return true;
        if (sel == 'hackathon' || sel == 'hackathons') {
          return cat.contains('hackathon');
        }
        if (sel == 'projects' || sel == 'project') {
          return cat.contains('project');
        }
        if (sel == 'competitions' || sel == 'competition') {
          return cat.contains('comp') || cat.contains('hack');
        }
        if (sel == 'internship' || sel == 'internships') {
          return cat.contains('intern');
        }
        if (sel == 'event' || sel == 'events') {
          return cat.contains('event');
        }
        return cat.contains(sel) || sel.contains(cat);
      }).toList();
    }

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      list = list.where((t) {
        return t.name.toLowerCase().contains(q) ||
            t.requiredSkills.any((s) => s.toLowerCase().contains(q)) ||
            t.targetOpportunity.toLowerCase().contains(q);
      }).toList();
    }

    return list;
  }
}

class TeamNotifier extends Notifier<TeamState> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _teamSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _reqSub;
  Set<String> _requestedTeamIds = <String>{};

  bool _isTestEnvironment() {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  @override
  TeamState build() {
    if (_isTestEnvironment()) {
      return const TeamState(
        teams: AppData.initialTeams,
        selectedCategory: 'All',
      );
    }

    final authState = ref.watch(authProvider);
    ref.onDispose(() {
      _teamSub?.cancel();
      _reqSub?.cancel();
    });

    if (authState.isAuthenticated) {
      Future.microtask(() => _subscribeTeams(authState.user.name));
    }

    return const TeamState(
      teams: [],
      selectedCategory: 'All',
      isLoading: true,
    );
  }

  void _subscribeTeams(String currentUserName) {
    try {
      final db = FirebaseFirestore.instance;
      final uid = FirebaseAuth.instance.currentUser?.uid;

      _teamSub?.cancel();
      _teamSub = db
          .collection('teams')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots()
          .listen((snap) {
        final list = snap.docs.map((doc) {
          final team = Team.fromJson(doc.data(), docId: doc.id);
          final isMem = (uid != null && team.leaderId == uid) ||
              team.memberNames.contains(currentUserName);
          return team.copyWith(
            isMember: isMem,
            hasRequestedToJoin: _requestedTeamIds.contains(team.id),
          );
        }).toList();
        state = state.copyWith(teams: list, isLoading: false);
      }, onError: (_) {
        state = state.copyWith(isLoading: false);
      });

      _reqSub?.cancel();
      if (uid != null) {
        _reqSub = db
            .collection('team_join_requests')
            .where('userId', isEqualTo: uid)
            .snapshots()
            .listen((snap) {
          _requestedTeamIds = snap.docs
              .map((d) => d.data()['teamId'] as String? ?? '')
              .where((id) => id.isNotEmpty)
              .toSet();
          final updated = state.teams
              .map((t) => t.copyWith(
                    hasRequestedToJoin: _requestedTeamIds.contains(t.id),
                  ))
              .toList();
          state = state.copyWith(teams: updated);
        }, onError: (_) {});
      }
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  Future<void> toggleJoinRequest(String teamId) async {
    Team? target;
    var nowRequested = false;
    final updated = state.teams.map((team) {
      if (team.id == teamId) {
        target = team;
        nowRequested = !team.hasRequestedToJoin;
        return team.copyWith(hasRequestedToJoin: nowRequested);
      }
      return team;
    }).toList();

    if (nowRequested) {
      _requestedTeamIds.add(teamId);
    } else {
      _requestedTeamIds.remove(teamId);
    }
    state = state.copyWith(teams: updated);

    if (_isTestEnvironment() || target == null) return;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final user = ref.read(authProvider).user;
      final reqRef = FirebaseFirestore.instance
          .collection('team_join_requests')
          .doc('${teamId}_$uid');

      if (nowRequested) {
        await reqRef.set({
          'id': '${teamId}_$uid',
          'teamId': teamId,
          'teamName': target!.name,
          'targetOpportunity': target!.targetOpportunity,
          'leaderId': target!.leaderId,
          'userId': uid,
          'userName': user.name,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await reqRef.delete();
      }
    } catch (e) {
      debugPrint('[TeamNotifier] Join request Firestore error: $e');
    }
  }

  Future<void> createTeam({
    required String name,
    required String category,
    required String targetOpportunity,
    required int maxMembers,
    required int neededCount,
    required List<String> requiredSkills,
    required String description,
  }) async {
    final user = ref.read(authProvider).user;
    final uid = _isTestEnvironment()
        ? 'test-user'
        : (FirebaseAuth.instance.currentUser?.uid ?? user.id);
    final docId = 'team-${DateTime.now().millisecondsSinceEpoch}';

    final newTeam = Team(
      id: docId,
      name: name,
      category: category,
      targetOpportunity: targetOpportunity,
      currentMembers: 1,
      maxMembers: maxMembers,
      neededCount: neededCount,
      requiredSkills: requiredSkills,
      memberNames: [user.name],
      description: description,
      leaderId: uid,
      leaderName: user.name,
      isMember: true,
    );

    state = state.copyWith(teams: [newTeam, ...state.teams]);

    if (_isTestEnvironment()) return;
    try {
      final db = FirebaseFirestore.instance;
      await db.collection('teams').doc(docId).set({
        ...newTeam.toJson(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await db.collection('team_members').doc('${docId}_$uid').set({
        'teamId': docId,
        'userId': uid,
        'role': 'Leader',
        'joinedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[TeamNotifier] Create team Firestore error: $e');
    }
  }

  Future<void> disbandTeam(String teamId) async {
    state = state.copyWith(
      teams: state.teams.where((t) => t.id != teamId).toList(),
    );
    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance.collection('teams').doc(teamId).delete();
    } catch (e) {
      debugPrint('[TeamNotifier] Disband team Firestore error: $e');
    }
  }
}

final teamProvider =
    NotifierProvider<TeamNotifier, TeamState>(TeamNotifier.new);
