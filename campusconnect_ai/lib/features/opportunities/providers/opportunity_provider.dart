import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/opportunity.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/constants/app_data.dart';

const String _kSavedOppsKey = 'campusconnect_saved_opp_ids_v1';
const String _kRecentSearchesKey = 'campusconnect_recent_searches_v1';
const String _kCachedLiveOppsKey = 'campusconnect_cached_live_opps_v1';

class OpportunityState {
  final List<Opportunity> allOpportunities;
  final String searchQuery;
  final OpportunityType? selectedType;
  final String? selectedMode;
  final String? selectedCity;
  final List<String> selectedSkills;
  final String? selectedYear;
  final bool isFreeOnly;
  final bool verifiedOnly;
  final bool hasPrizeOrStipend;
  final String? deadlineFilter;
  final String sortBy; // 'recommended' | 'latest' | 'deadline' | 'relevant'
  final List<String> recentSearches;
  final bool isLoading;
  final bool isSyncingLive;
  final DateTime? lastSyncedAt;
  final String syncSourceLabel;
  final String? errorMessage;
  final int pageLimit;
  final bool hasMore;
  final Map<String, dynamic>? syncSourcesStatus;

  const OpportunityState({
    required this.allOpportunities,
    this.searchQuery = '',
    this.selectedType,
    this.selectedMode,
    this.selectedCity,
    this.selectedSkills = const [],
    this.selectedYear,
    this.isFreeOnly = false,
    this.verifiedOnly = false,
    this.hasPrizeOrStipend = false,
    this.deadlineFilter,
    this.sortBy = 'recommended',
    this.recentSearches = const [
      'Flutter',
      'Python',
      'Remote Internship',
      'Hackathon',
      'AI',
    ],
    this.isLoading = false,
    this.isSyncingLive = false,
    this.lastSyncedAt,
    this.syncSourceLabel = 'Cloud Firestore',
    this.errorMessage,
    this.pageLimit = 50,
    this.hasMore = false,
    this.syncSourcesStatus,
  });

  int get activeFiltersCount {
    int count = 0;
    if (selectedType != null) count++;
    if (selectedMode != null && selectedMode != 'All') count++;
    if (selectedCity != null && selectedCity != 'All') count++;
    if (selectedSkills.isNotEmpty) count += selectedSkills.length;
    if (selectedYear != null && selectedYear != 'All') count++;
    if (isFreeOnly) count++;
    if (verifiedOnly) count++;
    if (hasPrizeOrStipend) count++;
    if (deadlineFilter != null && deadlineFilter != 'all') count++;
    return count;
  }

  OpportunityState copyWith({
    List<Opportunity>? allOpportunities,
    String? searchQuery,
    OpportunityType? selectedType,
    bool clearType = false,
    String? selectedMode,
    bool clearMode = false,
    String? selectedCity,
    bool clearCity = false,
    List<String>? selectedSkills,
    String? selectedYear,
    bool clearYear = false,
    bool? isFreeOnly,
    bool? verifiedOnly,
    bool? hasPrizeOrStipend,
    String? deadlineFilter,
    bool clearDeadline = false,
    String? sortBy,
    List<String>? recentSearches,
    bool? isLoading,
    bool? isSyncingLive,
    DateTime? lastSyncedAt,
    String? syncSourceLabel,
    String? errorMessage,
    bool clearError = false,
    int? pageLimit,
    bool? hasMore,
    Map<String, dynamic>? syncSourcesStatus,
  }) {
    return OpportunityState(
      allOpportunities: allOpportunities ?? this.allOpportunities,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedMode: clearMode ? null : (selectedMode ?? this.selectedMode),
      selectedCity: clearCity ? null : (selectedCity ?? this.selectedCity),
      selectedSkills: selectedSkills ?? this.selectedSkills,
      selectedYear: clearYear ? null : (selectedYear ?? this.selectedYear),
      isFreeOnly: isFreeOnly ?? this.isFreeOnly,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      hasPrizeOrStipend: hasPrizeOrStipend ?? this.hasPrizeOrStipend,
      deadlineFilter:
          clearDeadline ? null : (deadlineFilter ?? this.deadlineFilter),
      sortBy: sortBy ?? this.sortBy,
      recentSearches: recentSearches ?? this.recentSearches,
      isLoading: isLoading ?? this.isLoading,
      isSyncingLive: isSyncingLive ?? this.isSyncingLive,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      syncSourceLabel: syncSourceLabel ?? this.syncSourceLabel,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pageLimit: pageLimit ?? this.pageLimit,
      hasMore: hasMore ?? this.hasMore,
      syncSourcesStatus: syncSourcesStatus ?? this.syncSourcesStatus,
    );
  }

  List<Opportunity> get approvedOpportunities {
    return allOpportunities
        .where(
          (o) =>
              o.reviewStatus == 'approved' &&
              o.isActive &&
              !o.isHidden &&
              !o.isExpired,
        )
        .toList();
  }

  List<Opportunity> get featuredOpportunities {
    return approvedOpportunities.where((o) => o.isFeatured).toList();
  }

  List<Opportunity> get savedOpportunities {
    return allOpportunities.where((o) => o.isSaved).toList();
  }

  List<Opportunity> get upcomingOpportunities {
    return approvedOpportunities.where((o) => !o.isFeatured).toList();
  }

  List<Opportunity> get pendingAdminReview {
    return allOpportunities.where((o) => o.reviewStatus == 'pending').toList();
  }

  List<Opportunity> recommendedForUser(List<String> skills, String year) {
    final userSkills = skills.map((s) => s.toLowerCase()).toSet();
    final userYear = year.toLowerCase();

    final approved = approvedOpportunities;
    final scored = approved.map((opp) {
      int score = 0;
      for (final skill in opp.requiredSkills) {
        if (userSkills.contains(skill.toLowerCase())) {
          score += 2;
        }
      }
      if (opp.eligibleYears.toLowerCase().contains(userYear) ||
          opp.eligibleYears.toLowerCase().contains('all years')) {
        score += 1;
      }
      if (opp.isFeatured) score += 1;
      return MapEntry(opp, score);
    }).toList();

    scored.sort((a, b) => b.value.compareTo(a.value));
    final matched = scored.where((e) => e.value > 0).map((e) => e.key).toList();
    return matched.isNotEmpty ? matched : approved.take(6).toList();
  }

  List<Opportunity> get recommendedOpportunities =>
      recommendedForUser(AppData.currentUser.skills, AppData.currentUser.year);

  List<Opportunity> filteredForUser(List<String> userSkillsList) {
    var list = approvedOpportunities;

    if (selectedType != null) {
      list = list.where((o) => o.type == selectedType).toList();
    }

    if (selectedMode != null &&
        selectedMode!.isNotEmpty &&
        selectedMode != 'All') {
      list = list
          .where((o) => o.mode.toLowerCase().contains(selectedMode!.toLowerCase()))
          .toList();
    }

    if (selectedCity != null &&
        selectedCity!.isNotEmpty &&
        selectedCity != 'All') {
      final cityLower = selectedCity!.toLowerCase();
      list = list.where((o) {
        return (o.city?.toLowerCase().contains(cityLower) ?? false) ||
            (o.location?.toLowerCase().contains(cityLower) ?? false);
      }).toList();
    }

    if (selectedSkills.isNotEmpty) {
      list = list.where((o) {
        final oppSkillsLower =
            o.requiredSkills.map((s) => s.toLowerCase()).toSet();
        return selectedSkills
            .any((selSkill) => oppSkillsLower.contains(selSkill.toLowerCase()));
      }).toList();
    }

    if (selectedYear != null &&
        selectedYear!.isNotEmpty &&
        selectedYear != 'All') {
      final yearLower = selectedYear!.toLowerCase();
      list = list.where((o) {
        return o.eligibleYears.toLowerCase().contains(yearLower) ||
            o.eligibleYears.toLowerCase().contains('all years');
      }).toList();
    }

    if (isFreeOnly) {
      list = list
          .where((o) => o.participationFee.toLowerCase().contains('free'))
          .toList();
    }

    if (verifiedOnly) {
      list = list.where((o) => o.isVerified).toList();
    }

    if (hasPrizeOrStipend) {
      list = list.where((o) => o.prize != null || o.stipend != null).toList();
    }

    if (deadlineFilter != null && deadlineFilter != 'all') {
      final now = DateTime.now();
      if (deadlineFilter == 'closing_soon') {
        list = list.where((o) {
          if (o.deadlineDate == null) return false;
          final diff = o.deadlineDate!.difference(now).inDays;
          return diff >= 0 && diff <= 10;
        }).toList();
      } else if (deadlineFilter == 'this_month') {
        list = list.where((o) {
          if (o.deadlineDate == null) return true;
          return o.deadlineDate!.month == now.month &&
              o.deadlineDate!.year == now.year;
        }).toList();
      }
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase().trim();
      list = list.where((o) {
        final titleMatch = o.title.toLowerCase().contains(query);
        final orgMatch = o.organizer.toLowerCase().contains(query);
        final descMatch = o.about.toLowerCase().contains(query);
        final skillMatch =
            o.requiredSkills.any((s) => s.toLowerCase().contains(query));
        final catMatch = o.type.label.toLowerCase().contains(query) ||
            o.type.singularLabel.toLowerCase().contains(query);
        final locMatch = (o.location?.toLowerCase().contains(query) ?? false) ||
            (o.city?.toLowerCase().contains(query) ?? false);
        return titleMatch ||
            orgMatch ||
            descMatch ||
            skillMatch ||
            catMatch ||
            locMatch;
      }).toList();
    }

    final resultList = List<Opportunity>.from(list);
    switch (sortBy) {
      case 'recommended':
        final userSkills = userSkillsList.map((s) => s.toLowerCase()).toSet();
        resultList.sort((a, b) {
          int scoreA = a.requiredSkills
              .where((s) => userSkills.contains(s.toLowerCase()))
              .length;
          int scoreB = b.requiredSkills
              .where((s) => userSkills.contains(s.toLowerCase()))
              .length;
          if (a.isFeatured) scoreA += 1;
          if (b.isFeatured) scoreB += 1;
          return scoreB.compareTo(scoreA);
        });
        break;
      case 'latest':
        resultList.sort((a, b) {
          final da = a.updatedAt ?? a.createdAt;
          final db = b.updatedAt ?? b.createdAt;
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return db.compareTo(da);
        });
        break;
      case 'deadline':
        resultList.sort((a, b) {
          if (a.deadlineDate == null) return 1;
          if (b.deadlineDate == null) return -1;
          return a.deadlineDate!.compareTo(b.deadlineDate!);
        });
        break;
      case 'relevant':
      default:
        if (searchQuery.isNotEmpty) {
          final query = searchQuery.toLowerCase();
          resultList.sort((a, b) {
            final aDirect = a.title.toLowerCase().contains(query);
            final bDirect = b.title.toLowerCase().contains(query);
            if (aDirect && !bDirect) return -1;
            if (!aDirect && bDirect) return 1;
            return 0;
          });
        }
        break;
    }

    return resultList;
  }

  List<Opportunity> get filteredOpportunities =>
      filteredForUser(AppData.currentUser.skills);
}

class OpportunityNotifier extends Notifier<OpportunityState> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _oppSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _savedSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _metaSub;
  Set<String> _savedIds = <String>{};

  bool _isTestEnvironment() {
    if (!kIsWeb) {
      try {
        if (Platform.environment.containsKey('FLUTTER_TEST')) return true;
      } catch (_) {}
    }
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  @override
  OpportunityState build() {
    if (_isTestEnvironment()) {
      return OpportunityState(allOpportunities: AppData.initialOpportunities);
    }

    final authState = ref.watch(authProvider);
    ref.onDispose(() {
      _oppSub?.cancel();
      _savedSub?.cancel();
      _metaSub?.cancel();
    });

    Future.microtask(() async {
      await _loadCachedState();
      _subscribeFirestore(
        isAdmin: authState.isAdminMode,
        uid: FirebaseAuth.instance.currentUser?.uid,
        limit: state.pageLimit,
      );
    });

    return const OpportunityState(
      allOpportunities: [],
      isLoading: true,
      syncSourceLabel: 'Connecting to Firestore...',
    );
  }

  Future<void> _loadCachedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedIds = prefs.getStringList(_kSavedOppsKey) ?? [];
      _savedIds = savedIds.toSet();
      final recent = prefs.getStringList(_kRecentSearchesKey);
      final cachedJson = prefs.getString(_kCachedLiveOppsKey);

      var cachedOpps = <Opportunity>[];
      if (cachedJson != null && cachedJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(cachedJson) as List;
          cachedOpps = decoded
              .whereType<Map<String, dynamic>>()
              .map(Opportunity.fromJson)
              .where((o) => !o.isExpired)
              .map((o) => o.copyWith(isSaved: _savedIds.contains(o.id)))
              .toList();
        } catch (_) {}
      }

      if (cachedOpps.isNotEmpty || recent != null) {
        state = state.copyWith(
          allOpportunities:
              cachedOpps.isNotEmpty ? cachedOpps : state.allOpportunities,
          recentSearches: recent ?? state.recentSearches,
          isLoading: cachedOpps.isEmpty,
        );
      }
    } catch (_) {}
  }

  void _subscribeFirestore({
    required bool isAdmin,
    required String? uid,
    required int limit,
  }) {
    try {
      final db = FirebaseFirestore.instance;

      _oppSub?.cancel();
      Query<Map<String, dynamic>> query = db.collection('opportunities');
      if (!isAdmin) {
        query = query
            .where('reviewStatus', isEqualTo: 'approved')
            .where('isActive', isEqualTo: true);
      }
      query = query.orderBy('updatedAt', descending: true).limit(limit);

      _oppSub = query.snapshots(includeMetadataChanges: true).listen(
        (snapshot) {
          final opps = snapshot.docs.map((doc) {
            final opp = Opportunity.fromJson(doc.data(), docId: doc.id);
            return opp.copyWith(isSaved: _savedIds.contains(opp.id));
          }).toList();

          state = state.copyWith(
            allOpportunities: opps,
            isLoading: false,
            isSyncingLive: false,
            hasMore: snapshot.docs.length >= limit,
            syncSourceLabel: snapshot.metadata.isFromCache
                ? 'Offline Cache'
                : 'Live Firestore',
            clearError: true,
          );

          _cacheOpportunities(opps);
        },
        onError: (Object err) {
          debugPrint('[OpportunityNotifier] Firestore stream error: $err');
          state = state.copyWith(
            isLoading: false,
            isSyncingLive: false,
            errorMessage: 'Unable to sync live opportunities right now.',
          );
        },
      );

      _savedSub?.cancel();
      if (uid != null && uid.isNotEmpty) {
        _savedSub = db
            .collection('saved_opportunities')
            .where('userId', isEqualTo: uid)
            .snapshots()
            .listen((snapshot) {
          _savedIds = snapshot.docs
              .map((d) => d.data()['opportunityId'] as String? ?? '')
              .where((id) => id.isNotEmpty)
              .toSet();
          final updated = state.allOpportunities
              .map((o) => o.copyWith(isSaved: _savedIds.contains(o.id)))
              .toList();
          state = state.copyWith(allOpportunities: updated);
          _persistSavedIdsLocally(_savedIds.toList());
        }, onError: (_) {});
      }

      _metaSub?.cancel();
      if (uid != null && uid.isNotEmpty) {
        _metaSub = db
            .collection('sync_metadata')
            .doc('status')
            .snapshots()
            .listen((snap) {
          final data = snap.data();
          if (data == null) return;
          final rawLastSync = data['lastSuccessfulSyncAt'];
          DateTime? parsedSync;
          if (rawLastSync is Timestamp) {
            parsedSync = rawLastSync.toDate();
          } else if (rawLastSync is String) {
            parsedSync = DateTime.tryParse(rawLastSync);
          }
          state = state.copyWith(
            lastSyncedAt: parsedSync ?? state.lastSyncedAt,
            syncSourcesStatus: data['sourcesStatus'] as Map<String, dynamic>?,
          );
        }, onError: (_) {});
      }
    } catch (e) {
      debugPrint('[OpportunityNotifier] Subscribe error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Database connection error.',
      );
    }
  }

  Future<void> _cacheOpportunities(List<Opportunity> opps) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final approved = opps
          .where((o) => o.reviewStatus == 'approved' && o.isActive)
          .take(50)
          .map((o) => o.toJson())
          .toList();
      await prefs.setString(_kCachedLiveOppsKey, jsonEncode(approved));
    } catch (_) {}
  }

  Future<void> loadMoreOpportunities() async {
    if (_isTestEnvironment() || !state.hasMore) return;
    final nextLimit = state.pageLimit + 30;
    state = state.copyWith(pageLimit: nextLimit);
    final isAdmin = ref.read(authProvider).isAdminMode;
    _subscribeFirestore(
      isAdmin: isAdmin,
      uid: FirebaseAuth.instance.currentUser?.uid,
      limit: nextLimit,
    );
  }

  Future<void> syncLiveOpportunities({bool forceRefresh = false}) async {
    if (_isTestEnvironment()) return;
    state = state.copyWith(isSyncingLive: true, clearError: true);
    final isAdmin = ref.read(authProvider).isAdminMode;
    _subscribeFirestore(
      isAdmin: isAdmin,
      uid: FirebaseAuth.instance.currentUser?.uid,
      limit: state.pageLimit,
    );
  }

  Future<void> refreshOpportunities() async {
    if (_isTestEnvironment()) {
      state = state.copyWith(isLoading: true);
      await Future.delayed(const Duration(milliseconds: 200));
      state = state.copyWith(isLoading: false);
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    final isAdmin = ref.read(authProvider).isAdminMode;
    _subscribeFirestore(
      isAdmin: isAdmin,
      uid: FirebaseAuth.instance.currentUser?.uid,
      limit: state.pageLimit,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    if (query.trim().length > 2) {
      addRecentSearch(query.trim());
    }
  }

  void clearSearchQuery() {
    state = state.copyWith(searchQuery: '');
  }

  void setTypeFilter(OpportunityType? type) {
    if (type == null) {
      state = state.copyWith(clearType: true);
    } else {
      state = state.copyWith(selectedType: type);
    }
  }

  void selectType(OpportunityType? type) {
    if (type == null || state.selectedType == type) {
      state = state.copyWith(clearType: true);
    } else {
      state = state.copyWith(selectedType: type);
    }
  }

  void selectMode(String? mode) {
    if (mode == null || state.selectedMode == mode) {
      state = state.copyWith(clearMode: true);
    } else {
      state = state.copyWith(selectedMode: mode);
    }
  }

  void selectCity(String? city) {
    if (city == null || state.selectedCity == city) {
      state = state.copyWith(clearCity: true);
    } else {
      state = state.copyWith(selectedCity: city);
    }
  }

  void toggleSkillFilter(String skill) {
    final current = List<String>.from(state.selectedSkills);
    if (current.contains(skill)) {
      current.remove(skill);
    } else {
      current.add(skill);
    }
    state = state.copyWith(selectedSkills: current);
  }

  void selectYear(String? year) {
    if (year == null || state.selectedYear == year) {
      state = state.copyWith(clearYear: true);
    } else {
      state = state.copyWith(selectedYear: year);
    }
  }

  void toggleFreeOnly() {
    state = state.copyWith(isFreeOnly: !state.isFreeOnly);
  }

  void toggleVerifiedOnly() {
    state = state.copyWith(verifiedOnly: !state.verifiedOnly);
  }

  void togglePrizeOrStipend() {
    state = state.copyWith(hasPrizeOrStipend: !state.hasPrizeOrStipend);
  }

  void setDeadlineFilter(String? filter) {
    if (filter == null || filter == 'all' || state.deadlineFilter == filter) {
      state = state.copyWith(clearDeadline: true);
    } else {
      state = state.copyWith(deadlineFilter: filter);
    }
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
  }

  void resetFilters() {
    state = state.copyWith(
      clearType: true,
      clearMode: true,
      clearCity: true,
      selectedSkills: [],
      clearYear: true,
      isFreeOnly: false,
      verifiedOnly: false,
      hasPrizeOrStipend: false,
      clearDeadline: true,
      sortBy: 'recommended',
    );
  }

  Future<void> toggleSave(String opportunityId) async {
    var nowSaved = false;
    final updated = state.allOpportunities.map((opp) {
      if (opp.id == opportunityId) {
        nowSaved = !opp.isSaved;
        return opp.copyWith(isSaved: nowSaved);
      }
      return opp;
    }).toList();

    if (nowSaved) {
      _savedIds.add(opportunityId);
    } else {
      _savedIds.remove(opportunityId);
    }
    state = state.copyWith(allOpportunities: updated);
    await _persistSavedIdsLocally(_savedIds.toList());

    if (_isTestEnvironment()) return;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final docRef = FirebaseFirestore.instance
          .collection('saved_opportunities')
          .doc('${uid}_$opportunityId');
      if (nowSaved) {
        await docRef.set({
          'userId': uid,
          'opportunityId': opportunityId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await docRef.delete();
      }
    } catch (e) {
      debugPrint('[OpportunityNotifier] toggleSave Firestore note: $e');
    }
  }

  Future<void> _persistSavedIdsLocally(List<String> savedIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kSavedOppsKey, savedIds);
    } catch (_) {}
  }

  Future<void> addRecentSearch(String term) async {
    if (term.isEmpty) return;
    final list = List<String>.from(state.recentSearches);
    list.remove(term);
    list.insert(0, term);
    if (list.length > 8) list.removeLast();
    state = state.copyWith(recentSearches: list);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kRecentSearchesKey, list);
    } catch (_) {}
  }

  Future<void> removeRecentSearch(String term) async {
    final list = List<String>.from(state.recentSearches)..remove(term);
    state = state.copyWith(recentSearches: list);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_kRecentSearchesKey, list);
    } catch (_) {}
  }

  Future<void> clearRecentSearches() async {
    state = state.copyWith(recentSearches: []);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kRecentSearchesKey);
    } catch (_) {}
  }

  Future<void> addOpportunity({
    required String title,
    String? summary,
    required OpportunityType type,
    required String organizer,
    required String organizerType,
    required String dateRange,
    required String deadline,
    required String mode,
    required String teamSize,
    required String prize,
    required List<String> requiredSkills,
    required String about,
    required String eligibility,
    required String officialSource,
    required String applyUrl,
    String participationFee = 'Free',
    String? stipend,
    String? city,
  }) async {
    final uid =
        _isTestEnvironment() ? 'test-user' : FirebaseAuth.instance.currentUser?.uid;
    final docId = 'opp-sub-${DateTime.now().millisecondsSinceEpoch}';
    final newOpp = Opportunity(
      id: docId,
      title: title,
      summary: summary,
      type: type,
      organizer: organizer,
      organizerType: organizerType,
      dateRange: dateRange,
      deadline: deadline,
      mode: mode,
      teamSize: teamSize,
      prize: prize.isEmpty ? null : prize,
      stipend: stipend,
      participationFee: participationFee,
      city: city,
      requiredSkills: requiredSkills,
      about: about,
      eligibility: eligibility,
      officialSource: officialSource,
      sourceUrl: officialSource,
      sourceName: 'student_submission',
      applyUrl: applyUrl,
      isVerified: false,
      isFeatured: false,
      reviewStatus: 'pending',
      isActive: true,
      isHidden: false,
      submittedByUid: uid,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    state = state.copyWith(allOpportunities: [newOpp, ...state.allOpportunities]);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(docId)
          .set(newOpp.toJson(forFirestore: true));
    } catch (e) {
      debugPrint('[OpportunityNotifier] Submit opportunity Firestore error: $e');
      rethrow;
    }
  }

  Future<void> addDirectOpportunity(Opportunity opp) async {
    state = state.copyWith(allOpportunities: [opp, ...state.allOpportunities]);
    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(opp.id)
          .set({
        ...opp.toJson(forFirestore: true),
        'manuallyEdited': true,
      });
    } catch (e) {
      debugPrint('[OpportunityNotifier] Admin add error: $e');
    }
  }

  Future<void> approveOpportunity(String id) async {
    final updated = state.allOpportunities.map((opp) {
      if (opp.id == id) {
        return opp.copyWith(
          reviewStatus: 'approved',
          isVerified: true,
          isActive: true,
          isHidden: false,
        );
      }
      return opp;
    }).toList();
    state = state.copyWith(allOpportunities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(id)
          .update({
        'reviewStatus': 'approved',
        'isVerified': true,
        'isActive': true,
        'isHidden': false,
        'manuallyEdited': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[OpportunityNotifier] Approve error: $e');
    }
  }

  Future<void> rejectOpportunity(String id, String reason) async {
    final updated = state.allOpportunities.map((opp) {
      if (opp.id == id) {
        return opp.copyWith(
          reviewStatus: 'rejected',
          rejectionReason: reason,
          isActive: false,
          isHidden: true,
        );
      }
      return opp;
    }).toList();
    state = state.copyWith(allOpportunities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(id)
          .update({
        'reviewStatus': 'rejected',
        'rejectionReason': reason,
        'isActive': false,
        'isHidden': true,
        'manuallyEdited': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[OpportunityNotifier] Reject error: $e');
    }
  }

  Future<void> requestCorrectionOpportunity(String id, String feedback) async {
    final updated = state.allOpportunities.map((opp) {
      if (opp.id == id) {
        return opp.copyWith(
          reviewStatus: 'pending',
          rejectionReason: 'Correction Requested: $feedback',
        );
      }
      return opp;
    }).toList();
    state = state.copyWith(allOpportunities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(id)
          .update({
        'reviewStatus': 'pending',
        'rejectionReason': 'Correction Requested: $feedback',
        'manuallyEdited': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[OpportunityNotifier] Request correction error: $e');
    }
  }

  Future<void> updateOpportunity(Opportunity updatedOpp) async {
    final updated = state.allOpportunities.map((opp) {
      if (opp.id == updatedOpp.id) return updatedOpp;
      return opp;
    }).toList();
    state = state.copyWith(allOpportunities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(updatedOpp.id)
          .set({
        ...updatedOpp.toJson(forFirestore: true),
        'manuallyEdited': true,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('[OpportunityNotifier] Update error: $e');
    }
  }

  Future<void> deleteOpportunity(String id) async {
    final updated = state.allOpportunities.where((opp) => opp.id != id).toList();
    state = state.copyWith(allOpportunities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(id)
          .delete();
    } catch (e) {
      debugPrint('[OpportunityNotifier] Delete error: $e');
    }
  }

  Future<void> archiveOpportunity(String id) async {
    final updated = state.allOpportunities.map((opp) {
      if (opp.id == id) {
        return opp.copyWith(
          reviewStatus: 'archived',
          isActive: false,
          isHidden: true,
        );
      }
      return opp;
    }).toList();
    state = state.copyWith(allOpportunities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(id)
          .update({
        'reviewStatus': 'archived',
        'isActive': false,
        'isHidden': true,
        'manuallyEdited': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[OpportunityNotifier] Archive error: $e');
    }
  }

  Future<void> publishOpportunity(String id) async {
    await approveOpportunity(id);
  }

  Future<void> unpublishOpportunity(String id) async {
    final updated = state.allOpportunities.map((opp) {
      if (opp.id == id) {
        return opp.copyWith(
          reviewStatus: 'draft',
          isActive: false,
          isHidden: true,
        );
      }
      return opp;
    }).toList();
    state = state.copyWith(allOpportunities: updated);

    if (_isTestEnvironment()) return;
    try {
      await FirebaseFirestore.instance
          .collection('opportunities')
          .doc(id)
          .update({
        'reviewStatus': 'draft',
        'isActive': false,
        'isHidden': true,
        'manuallyEdited': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[OpportunityNotifier] Unpublish error: $e');
    }
  }
}

final opportunityProvider =
    NotifierProvider<OpportunityNotifier, OpportunityState>(
        OpportunityNotifier.new);
