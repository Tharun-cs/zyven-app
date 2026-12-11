import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/network/api_client.dart';
import '../features/opportunities/models/opportunity.dart';

class LiveSyncResult {
  final List<Opportunity> opportunities;
  final String sourceLabel;
  final DateTime syncedAt;

  const LiveSyncResult({
    required this.opportunities,
    required this.sourceLabel,
    required this.syncedAt,
  });
}

class LiveOpportunityService {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const Map<String, int> _monthMap = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  static String _formatShortDate(DateTime d) {
    return '${_months[d.month - 1]} ${d.day}, ${d.year}';
  }

  static String _stripHtml(String? html) {
    if (html == null || html.isEmpty) return '';
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static DateTime _parseDevpostEndDate(String? periodStr, String? timeLeftStr) {
    final now = DateTime.now();
    if (periodStr != null && periodStr.isNotEmpty) {
      final parts = periodStr.split(' - ').map((s) => s.trim()).toList();
      final endPart = parts.length > 1 ? parts.last : parts.first;
      final yearMatch = RegExp(r'\b(20\d{2})\b').firstMatch(periodStr);
      final fallbackYear = yearMatch != null ? int.parse(yearMatch.group(1)!) : now.year;

      // e.g. "Dec 22, 2026" or "Jan 11, 2027" or "Dec 22"
      final tokens = endPart.replaceAll(',', '').split(RegExp(r'\s+'));
      if (tokens.length >= 2) {
        final month = _monthMap[tokens[0].toLowerCase().substring(0, 3)];
        final day = int.tryParse(tokens[1]);
        final year = tokens.length >= 3 ? (int.tryParse(tokens[2]) ?? fallbackYear) : fallbackYear;
        if (month != null && day != null) {
          return DateTime(year, month, day, 23, 59);
        }
      } else if (tokens.length == 1 && parts.length > 1) {
        final leftTokens = parts.first.replaceAll(',', '').split(RegExp(r'\s+'));
        final month = leftTokens.isNotEmpty
            ? _monthMap[leftTokens.first.toLowerCase().substring(0, 3)]
            : null;
        final day = int.tryParse(tokens.first);
        if (month != null && day != null) {
          return DateTime(fallbackYear, month, day, 23, 59);
        }
      }
    }

    if (timeLeftStr != null && timeLeftStr.isNotEmpty) {
      final lower = timeLeftStr.toLowerCase();
      final numMatch = RegExp(r'(\d+)').firstMatch(lower);
      final amount = numMatch != null ? int.parse(numMatch.group(1)!) : 7;
      if (lower.contains('month')) {
        return now.add(Duration(days: amount * 30));
      }
      if (lower.contains('day')) {
        return now.add(Duration(days: amount));
      }
      if (lower.contains('hour')) {
        return now.add(const Duration(days: 1));
      }
    }

    return now.add(const Duration(days: 14));
  }

  /// Attempts backend live sync first; if unavailable on standalone mobile,
  /// fetches live hackathons, coding competitions, and tech events directly.
  Future<LiveSyncResult?> fetchLiveOpportunities({bool forceRefresh = false}) async {
    // 1. Try CampusConnect / Zyven Backend Aggregator first
    try {
      final endpoint = forceRefresh ? '/opportunities/live' : '/opportunities';
      final response = await ApiClient().dio.get(
        endpoint,
        options: Options(
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 4),
        ),
      );
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final rawList = response.data['opportunities'] as List? ?? [];
        final parsed = rawList
            .whereType<Map<String, dynamic>>()
            .map(Opportunity.fromJson)
            .toList();
        if (parsed.isNotEmpty) {
          return LiveSyncResult(
            opportunities: parsed,
            sourceLabel: 'Live Server Feed',
            syncedAt: DateTime.now(),
          );
        }
      }
    } catch (e) {
      debugPrint('ℹ️ [LiveSync] Backend unreachable, switching to direct live feeds: $e');
    }

    // 2. Direct Parallel Live Public Feeds (Devpost + Codeforces + GDG + CNCF)
    final results = await Future.wait<List<Opportunity>>([
      _fetchDevpostHackathons(),
      _fetchCodeforcesCompetitions(),
      _fetchGdgEvents(),
      _fetchCncfEvents(),
    ]);

    final combined = <Opportunity>[
      ...results[0],
      ...results[1],
      ...results[2],
      ...results[3],
    ];

    if (combined.isEmpty) return null;

    return LiveSyncResult(
      opportunities: combined,
      sourceLabel: 'Live Global Feeds',
      syncedAt: DateTime.now(),
    );
  }

  Future<List<Opportunity>> _fetchDevpostHackathons() async {
    try {
      final uri = Uri.parse(
        'https://devpost.com/api/hackathons?status[]=open&status[]=upcoming&page=1',
      );
      final res = await http.get(uri, headers: {
        'Accept': 'application/json',
        'User-Agent': 'ZyvenApp/1.0',
      }).timeout(const Duration(seconds: 5));

      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final hackathons = decoded['hackathons'] as List? ?? [];
      final todayStr = _formatShortDate(DateTime.now());

      return hackathons.take(10).whereType<Map<String, dynamic>>().map((h) {
        final period = h['submission_period_dates'] as String?;
        final timeLeft = h['time_left_to_submission'] as String?;
        final endDate = _parseDevpostEndDate(period, timeLeft);
        final rawThemes = h['themes'] as List? ?? [];
        final skills = rawThemes
            .whereType<Map<String, dynamic>>()
            .map((t) => t['name'] as String? ?? '')
            .where((s) => s.isNotEmpty)
            .take(4)
            .toList();
        final orgName = (h['organization_name'] as String? ?? 'Devpost').trim();
        final rawPrize = _stripHtml(h['prize_amount'] as String?);
        final locMap = h['displayed_location'] as Map<String, dynamic>?;
        final loc = (locMap?['location'] as String? ?? 'Online').trim();
        final isOnline = loc.toLowerCase().contains('online') || loc.toLowerCase().contains('virtual');
        final regs = h['registrations_count'];
        final regsNote = (regs is int && regs > 0) ? ' $regs builders registered.' : '';
        final url = h['url'] as String? ?? 'https://devpost.com/hackathons';
        final applyUrl = h['start_a_submission_url'] as String? ?? url;

        return Opportunity(
          id: 'live-devpost-${h['id']}',
          title: h['title'] as String? ?? 'Live Hackathon',
          type: OpportunityType.hackathon,
          organizer: orgName.isEmpty ? 'Devpost' : orgName,
          organizerType: 'Live Devpost Hackathon',
          dateRange: period ?? 'Open Now',
          deadline: timeLeft ?? _formatShortDate(endDate),
          deadlineDate: endDate,
          mode: isOnline ? 'Online' : 'Hybrid',
          location: loc,
          city: isOnline ? 'Online' : loc,
          teamSize: '1 - 4 Members',
          prize: rawPrize.isNotEmpty ? '$rawPrize Prize Pool' : 'Cash Prizes & Swag',
          participationFee: 'Free',
          requiredSkills: skills.isNotEmpty ? skills : ['Software Engineering', 'AI/ML', 'Product'],
          about:
              'Live hackathon hosted by ${orgName.isEmpty ? 'Devpost' : orgName} on Devpost.$regsNote Submit your prototype before ${period ?? 'the deadline'}.',
          eligibility: (h['invite_only'] == true)
              ? 'By invitation / eligible builders'
              : 'Open to eligible students & developers worldwide.',
          eligibleYears: 'All Years',
          officialSource: url,
          applyUrl: applyUrl,
          isVerified: true,
          lastVerifiedDate: 'Live • $todayStr',
          isFeatured: h['featured'] == true,
          reviewStatus: 'approved',
          iconCode: orgName.toLowerCase().contains('google') ? 'google' : 'devpost_live',
          recommendationReason: 'Real-time active hackathon (${timeLeft ?? 'Open now'}).',
          instructions: 'Register on Devpost and submit your working demo & repository.',
          benefits: rawPrize.isNotEmpty
              ? 'Compete for $rawPrize in prizes and sponsor tracks.'
              : 'Win prizes and global recognition.',
        );
      }).toList();
    } catch (e) {
      debugPrint('⚠️ [LiveSync] Devpost error: $e');
      return [];
    }
  }

  Future<List<Opportunity>> _fetchCodeforcesCompetitions() async {
    try {
      final uri = Uri.parse('https://codeforces.com/api/contest.list?gym=false');
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final list = decoded['result'] as List? ?? [];
      final upcoming = list
          .whereType<Map<String, dynamic>>()
          .where((c) => c['phase'] == 'BEFORE' && c['startTimeSeconds'] is int)
          .toList()
        ..sort((a, b) => (a['startTimeSeconds'] as int).compareTo(b['startTimeSeconds'] as int));

      final todayStr = _formatShortDate(DateTime.now());
      return upcoming.take(4).map((c) {
        final startSec = c['startTimeSeconds'] as int;
        final durSec = (c['durationSeconds'] as int?) ?? 7200;
        final start = DateTime.fromMillisecondsSinceEpoch(startSec * 1000);
        final hours = (durSec / 3600).round().clamp(1, 24);
        final name = c['name'] as String? ?? 'Codeforces Contest';
        final isIcpc = name.toLowerCase().contains('icpc') || c['type'] == 'ICPC';
        final cid = c['id'];

        return Opportunity(
          id: 'live-cf-$cid',
          title: name,
          type: OpportunityType.competition,
          organizer: isIcpc ? 'ICPC / Codeforces' : 'Codeforces',
          organizerType: 'Live Coding Arena',
          dateRange: '${_formatShortDate(start)} (${hours}h)',
          deadline: _formatShortDate(start),
          deadlineDate: start,
          mode: 'Online',
          location: 'Codeforces Contest Arena',
          city: 'Virtual',
          teamSize: isIcpc ? 'Team of 3' : 'Individual',
          prize: 'Global Rating & Ranking',
          participationFee: 'Free',
          requiredSkills: const ['Algorithms', 'Data Structures', 'C++', 'Python'],
          about:
              'Live upcoming algorithmic programming contest scheduled on Codeforces ($hours hours).',
          eligibility: 'Open to all students and competitive programmers.',
          eligibleYears: 'All Years',
          officialSource: 'https://codeforces.com/contests',
          applyUrl: 'https://codeforces.com/contestRegistration/$cid',
          isVerified: true,
          lastVerifiedDate: 'Live • $todayStr',
          isFeatured: false,
          reviewStatus: 'approved',
          iconCode: 'acm',
          recommendationReason: 'Live scheduled competitive coding round.',
          instructions: 'Register on Codeforces before contest start.',
          benefits: 'Official rating update and editorial solutions.',
        );
      }).toList();
    } catch (e) {
      debugPrint('⚠️ [LiveSync] Codeforces error: $e');
      return [];
    }
  }

  Future<List<Opportunity>> _fetchGdgEvents() async {
    try {
      final uri = Uri.parse('https://gdg.community.dev/api/event/?status=Live&page_size=12');
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final raw = decoded['results'] as List? ?? [];
      final now = DateTime.now();
      final todayStr = _formatShortDate(now);

      final future = raw.whereType<Map<String, dynamic>>().where((e) {
        final s = e['start_date'] as String?;
        final dt = s != null ? DateTime.tryParse(s) : null;
        return dt != null && dt.isAfter(now);
      }).toList()
        ..sort((a, b) {
          final da = DateTime.parse(a['start_date'] as String);
          final db = DateTime.parse(b['start_date'] as String);
          return da.compareTo(db);
        });

      return future.take(4).map((e) {
        final dt = DateTime.parse(e['start_date'] as String);
        final title = _stripHtml(e['title'] as String? ?? 'GDG Session');
        final lower = title.toLowerCase();
        final type = lower.contains('hackathon')
            ? OpportunityType.hackathon
            : (lower.contains('workshop') || lower.contains('study') || lower.contains('cocoa') || lower.contains('build'))
                ? OpportunityType.workshop
                : OpportunityType.event;
        final chapter = (e['chapter'] as Map<String, dynamic>?)?['title'] as String? ??
            'Google Developer Groups';
        final url = e['url'] as String? ?? 'https://gdg.community.dev';

        return Opportunity(
          id: 'live-gdg-${e['id']}',
          title: title,
          type: type,
          organizer: chapter,
          organizerType: 'Google Developer Group',
          dateRange: _formatShortDate(dt),
          deadline: _formatShortDate(dt),
          deadlineDate: dt,
          mode: lower.contains('virtual') ? 'Online' : 'Hybrid',
          location: chapter,
          city: lower.contains('virtual') ? 'Virtual' : 'Global',
          teamSize: 'Individual',
          prize: 'Community Certificate & Networking',
          participationFee: 'Free',
          requiredSkills: const ['Flutter', 'Cloud', 'AI/ML', 'Android'],
          about:
              'Live Google Developer Group event hosted by $chapter. Connect with local & global developer mentors.',
          eligibility: 'Open to developers and college students.',
          eligibleYears: 'All Years',
          officialSource: url,
          applyUrl: url,
          isVerified: true,
          lastVerifiedDate: 'Live • $todayStr',
          isFeatured: false,
          reviewStatus: 'approved',
          iconCode: 'google',
          recommendationReason: 'Live GDG developer community session.',
          instructions: 'RSVP on GDG Community portal for joining details.',
          benefits: 'Hands-on developer demos and community networking.',
        );
      }).toList();
    } catch (e) {
      debugPrint('⚠️ [LiveSync] GDG error: $e');
      return [];
    }
  }

  Future<List<Opportunity>> _fetchCncfEvents() async {
    try {
      final uri = Uri.parse('https://community.cncf.io/api/event/?status=Live&page_size=8');
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      final raw = decoded['results'] as List? ?? [];
      final now = DateTime.now();
      final todayStr = _formatShortDate(now);

      final future = raw.whereType<Map<String, dynamic>>().where((e) {
        final s = e['start_date'] as String?;
        final dt = s != null ? DateTime.tryParse(s) : null;
        return dt != null && dt.isAfter(now);
      }).toList()
        ..sort((a, b) {
          final da = DateTime.parse(a['start_date'] as String);
          final db = DateTime.parse(b['start_date'] as String);
          return da.compareTo(db);
        });

      return future.take(3).map((e) {
        final dt = DateTime.parse(e['start_date'] as String);
        final title = _stripHtml(e['title'] as String? ?? 'Cloud Native Session');
        final chapter = (e['chapter'] as Map<String, dynamic>?)?['title'] as String? ??
            'CNCF Community';
        final url = e['url'] as String? ?? 'https://community.cncf.io';
        final isOnline =
            title.toLowerCase().contains('fireside') || chapter.toLowerCase().contains('online');

        return Opportunity(
          id: 'live-cncf-${e['id']}',
          title: title,
          type: title.toLowerCase().contains('chat')
              ? OpportunityType.workshop
              : OpportunityType.event,
          organizer: chapter,
          organizerType: 'Cloud Native Computing Foundation',
          dateRange: _formatShortDate(dt),
          deadline: _formatShortDate(dt),
          deadlineDate: dt,
          mode: isOnline ? 'Online' : 'On Campus',
          location: chapter,
          city: isOnline ? 'Virtual' : 'Global',
          teamSize: 'Individual',
          prize: 'Live Maintainer Q&A',
          participationFee: 'Free',
          requiredSkills: const ['Kubernetes', 'Cloud', 'Docker', 'Open Source'],
          about:
              'Live Cloud Native Computing Foundation event ($title) featuring maintainer talks and engineering sessions.',
          eligibility: 'Open to all students and cloud engineers.',
          eligibleYears: 'All Years',
          officialSource: url,
          applyUrl: url,
          isVerified: true,
          lastVerifiedDate: 'Live • $todayStr',
          isFeatured: false,
          reviewStatus: 'approved',
          iconCode: 'aws',
          recommendationReason: 'Expand your Cloud & System Design skills live.',
          instructions: 'RSVP on CNCF Community page to attend live.',
          benefits: 'Connect with Kubernetes & open-source contributors.',
        );
      }).toList();
    } catch (e) {
      debugPrint('⚠️ [LiveSync] CNCF error: $e');
      return [];
    }
  }
}
