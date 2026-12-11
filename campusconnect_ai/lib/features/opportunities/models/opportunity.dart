import 'package:cloud_firestore/cloud_firestore.dart';

enum OpportunityType {
  hackathon,
  internship,
  workshop,
  scholarship,
  competition,
  event;

  String get label {
    switch (this) {
      case OpportunityType.hackathon:
        return 'Hackathons';
      case OpportunityType.internship:
        return 'Internships';
      case OpportunityType.workshop:
        return 'Workshops';
      case OpportunityType.scholarship:
        return 'Scholarships';
      case OpportunityType.competition:
        return 'Competitions';
      case OpportunityType.event:
        return 'College Events';
    }
  }

  String get singularLabel {
    switch (this) {
      case OpportunityType.hackathon:
        return 'Hackathon';
      case OpportunityType.internship:
        return 'Internship';
      case OpportunityType.workshop:
        return 'Workshop';
      case OpportunityType.scholarship:
        return 'Scholarship';
      case OpportunityType.competition:
        return 'Competition';
      case OpportunityType.event:
        return 'College Event';
    }
  }
}

DateTime? _parseDynamicDate(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is Timestamp) return value.toDate();
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

class Opportunity {
  final String id;
  final String title;
  final String? summary;
  final OpportunityType type;
  final String organizer;
  final String organizerType;
  final String dateRange;
  final String deadline;
  final String mode; // 'Online' | 'Hybrid' | 'On Campus'
  final String? location;
  final String? city;
  final String teamSize;
  final String? prize;
  final String? stipend;
  final String participationFee;
  final List<String> requiredSkills;
  final String about;
  final String eligibility;
  final String eligibleYears;
  final String officialSource;
  final String applyUrl;
  final bool isVerified;
  final String lastVerifiedDate;
  final bool isFeatured;
  final String reviewStatus; // 'pending' | 'approved' | 'rejected'
  final String? rejectionReason;
  final bool isSaved;
  final String? iconCode;
  final DateTime? deadlineDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? recommendationReason;
  final String? instructions;
  final String? benefits;

  // Synchronization & moderation metadata
  final String? sourceName;
  final String? externalId;
  final String? sourceUrl;
  final String? imageUrl;
  final DateTime? lastSyncedAt;
  final bool isActive;
  final bool isHidden;
  final String? submittedByUid;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Opportunity({
    required this.id,
    required this.title,
    this.summary,
    required this.type,
    required this.organizer,
    required this.organizerType,
    required this.dateRange,
    required this.deadline,
    required this.mode,
    this.location,
    this.city,
    required this.teamSize,
    this.prize,
    this.stipend,
    this.participationFee = 'Free',
    required this.requiredSkills,
    required this.about,
    required this.eligibility,
    this.eligibleYears = 'All Years',
    required this.officialSource,
    required this.applyUrl,
    this.isVerified = true,
    this.lastVerifiedDate = 'Synced',
    this.isFeatured = false,
    this.reviewStatus = 'approved',
    this.rejectionReason,
    this.isSaved = false,
    this.iconCode,
    this.deadlineDate,
    this.startDate,
    this.endDate,
    this.recommendationReason,
    this.instructions,
    this.benefits,
    this.sourceName,
    this.externalId,
    this.sourceUrl,
    this.imageUrl,
    this.lastSyncedAt,
    this.isActive = true,
    this.isHidden = false,
    this.submittedByUid,
    this.createdAt,
    this.updatedAt,
  });

  /// Alias matching schema naming (`fee` / `participationFee`).
  String get fee => participationFee;

  bool get isExpired {
    if (!isActive) return true;
    final refDate = endDate ?? deadlineDate;
    if (refDate != null) {
      final endOfDeadlineDay = DateTime(
        refDate.year,
        refDate.month,
        refDate.day,
        23,
        59,
        59,
      );
      return DateTime.now().isAfter(endOfDeadlineDay);
    }
    final dl = deadline.toLowerCase();
    return dl.contains('closed') || dl.contains('passed') || dl.contains('ended');
  }

  Opportunity copyWith({
    String? id,
    String? title,
    String? summary,
    OpportunityType? type,
    String? organizer,
    String? organizerType,
    String? dateRange,
    String? deadline,
    String? mode,
    String? location,
    String? city,
    String? teamSize,
    String? prize,
    String? stipend,
    String? participationFee,
    List<String>? requiredSkills,
    String? about,
    String? eligibility,
    String? eligibleYears,
    String? officialSource,
    String? applyUrl,
    bool? isVerified,
    String? lastVerifiedDate,
    bool? isFeatured,
    String? reviewStatus,
    String? rejectionReason,
    bool? isSaved,
    String? iconCode,
    DateTime? deadlineDate,
    DateTime? startDate,
    DateTime? endDate,
    String? recommendationReason,
    String? instructions,
    String? benefits,
    String? sourceName,
    String? externalId,
    String? sourceUrl,
    String? imageUrl,
    DateTime? lastSyncedAt,
    bool? isActive,
    bool? isHidden,
    String? submittedByUid,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Opportunity(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      type: type ?? this.type,
      organizer: organizer ?? this.organizer,
      organizerType: organizerType ?? this.organizerType,
      dateRange: dateRange ?? this.dateRange,
      deadline: deadline ?? this.deadline,
      mode: mode ?? this.mode,
      location: location ?? this.location,
      city: city ?? this.city,
      teamSize: teamSize ?? this.teamSize,
      prize: prize ?? this.prize,
      stipend: stipend ?? this.stipend,
      participationFee: participationFee ?? this.participationFee,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      about: about ?? this.about,
      eligibility: eligibility ?? this.eligibility,
      eligibleYears: eligibleYears ?? this.eligibleYears,
      officialSource: officialSource ?? this.officialSource,
      applyUrl: applyUrl ?? this.applyUrl,
      isVerified: isVerified ?? this.isVerified,
      lastVerifiedDate: lastVerifiedDate ?? this.lastVerifiedDate,
      isFeatured: isFeatured ?? this.isFeatured,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      isSaved: isSaved ?? this.isSaved,
      iconCode: iconCode ?? this.iconCode,
      deadlineDate: deadlineDate ?? this.deadlineDate,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      recommendationReason: recommendationReason ?? this.recommendationReason,
      instructions: instructions ?? this.instructions,
      benefits: benefits ?? this.benefits,
      sourceName: sourceName ?? this.sourceName,
      externalId: externalId ?? this.externalId,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      imageUrl: imageUrl ?? this.imageUrl,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isActive: isActive ?? this.isActive,
      isHidden: isHidden ?? this.isHidden,
      submittedByUid: submittedByUid ?? this.submittedByUid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson({bool forFirestore = false}) {
    final map = <String, dynamic>{
      'id': id,
      'title': title,
      'summary': summary,
      'type': type.name,
      'organizer': organizer,
      'organizerType': organizerType,
      'dateRange': dateRange,
      'deadline': deadline,
      'mode': mode,
      'location': location,
      'city': city,
      'teamSize': teamSize,
      'prize': prize,
      'stipend': stipend,
      'fee': participationFee,
      'participationFee': participationFee,
      'requiredSkills': requiredSkills,
      'about': about,
      'eligibility': eligibility,
      'eligibleYears': eligibleYears,
      'officialSource': officialSource,
      'applyUrl': applyUrl,
      'isVerified': isVerified,
      'lastVerifiedDate': lastVerifiedDate,
      'isFeatured': isFeatured,
      'reviewStatus': reviewStatus,
      'rejectionReason': rejectionReason,
      'iconCode': iconCode,
      'deadlineDate': forFirestore && deadlineDate != null
          ? Timestamp.fromDate(deadlineDate!)
          : deadlineDate?.toIso8601String(),
      'startDate': forFirestore && startDate != null
          ? Timestamp.fromDate(startDate!)
          : startDate?.toIso8601String(),
      'endDate': forFirestore && endDate != null
          ? Timestamp.fromDate(endDate!)
          : endDate?.toIso8601String(),
      'recommendationReason': recommendationReason,
      'instructions': instructions,
      'benefits': benefits,
      'sourceName': sourceName,
      'externalId': externalId,
      'sourceUrl': sourceUrl ?? officialSource,
      'imageUrl': imageUrl,
      'lastSyncedAt': forFirestore && lastSyncedAt != null
          ? Timestamp.fromDate(lastSyncedAt!)
          : lastSyncedAt?.toIso8601String(),
      'isActive': isActive,
      'isHidden': isHidden,
      'submittedByUid': submittedByUid,
      'createdAt': forFirestore
          ? (createdAt != null
              ? Timestamp.fromDate(createdAt!)
              : FieldValue.serverTimestamp())
          : createdAt?.toIso8601String(),
      'updatedAt': forFirestore
          ? FieldValue.serverTimestamp()
          : updatedAt?.toIso8601String(),
    };
    if (!forFirestore) {
      map['isSaved'] = isSaved;
    }
    return map;
  }

  factory Opportunity.fromJson(Map<String, dynamic> json, {String? docId}) {
    final rawType = (json['type'] as String? ?? 'hackathon').toLowerCase();
    final parsedType = OpportunityType.values.firstWhere(
      (e) => e.name.toLowerCase() == rawType,
      orElse: () => OpportunityType.hackathon,
    );

    final feeStr = (json['participationFee'] as String?) ??
        (json['fee'] as String?) ??
        'Free';

    return Opportunity(
      id: (json['id'] as String?) ?? docId ?? '',
      title: json['title'] as String? ?? 'Untitled Opportunity',
      summary: json['summary'] as String?,
      type: parsedType,
      organizer: json['organizer'] as String? ?? 'Organizer',
      organizerType:
          json['organizerType'] as String? ?? 'College Organization',
      dateRange: json['dateRange'] as String? ?? 'Open Now',
      deadline: json['deadline'] as String? ?? 'Open',
      mode: json['mode'] as String? ?? 'Online',
      location: json['location'] as String?,
      city: json['city'] as String?,
      teamSize: json['teamSize'] as String? ?? '1 - 4',
      prize: json['prize'] as String?,
      stipend: json['stipend'] as String?,
      participationFee: feeStr,
      requiredSkills: List<String>.from(json['requiredSkills'] as List? ?? []),
      about: json['about'] as String? ?? (json['summary'] as String? ?? ''),
      eligibility:
          json['eligibility'] as String? ?? 'Open to all students',
      eligibleYears: json['eligibleYears'] as String? ?? 'All Years',
      officialSource: json['officialSource'] as String? ??
          (json['sourceUrl'] as String? ?? ''),
      applyUrl: json['applyUrl'] as String? ?? '',
      isVerified: json['isVerified'] as bool? ?? true,
      lastVerifiedDate:
          json['lastVerifiedDate'] as String? ?? 'Live Synced',
      isFeatured: json['isFeatured'] as bool? ?? false,
      reviewStatus:
          (json['reviewStatus'] as String? ?? 'approved').toLowerCase(),
      rejectionReason: json['rejectionReason'] as String?,
      isSaved: json['isSaved'] as bool? ?? false,
      iconCode: json['iconCode'] as String?,
      deadlineDate: _parseDynamicDate(json['deadlineDate']),
      startDate: _parseDynamicDate(json['startDate']),
      endDate: _parseDynamicDate(json['endDate']),
      recommendationReason: json['recommendationReason'] as String?,
      instructions: json['instructions'] as String?,
      benefits: json['benefits'] as String?,
      sourceName: json['sourceName'] as String?,
      externalId: json['externalId'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
      lastSyncedAt: _parseDynamicDate(json['lastSyncedAt']),
      isActive: json['isActive'] as bool? ?? true,
      isHidden: json['isHidden'] as bool? ?? false,
      submittedByUid: json['submittedByUid'] as String?,
      createdAt: _parseDynamicDate(json['createdAt']),
      updatedAt: _parseDynamicDate(json['updatedAt']),
    );
  }
}
