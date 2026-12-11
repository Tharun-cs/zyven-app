enum ApplicationStatus {
  saved,
  planning,
  applied,
  assessment,
  interview,
  offer,
  rejected,
  withdrawn;

  String get label {
    switch (this) {
      case ApplicationStatus.saved:
        return 'Saved';
      case ApplicationStatus.planning:
        return 'Planning to Apply';
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.assessment:
        return 'Assessment';
      case ApplicationStatus.interview:
        return 'Interview';
      case ApplicationStatus.offer:
        return 'Offer';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.withdrawn:
        return 'Withdrawn';
    }
  }
}

class Application {
  final String id;
  final String opportunityId;
  final String title;
  final String organizer;
  final ApplicationStatus status;
  final String appliedDate;
  final String category;
  final String? notes;
  final String? iconCode;

  const Application({
    required this.id,
    required this.opportunityId,
    required this.title,
    required this.organizer,
    required this.status,
    required this.appliedDate,
    required this.category,
    this.notes,
    this.iconCode,
  });

  Application copyWith({
    String? id,
    String? opportunityId,
    String? title,
    String? organizer,
    ApplicationStatus? status,
    String? appliedDate,
    String? category,
    String? notes,
    String? iconCode,
  }) {
    return Application(
      id: id ?? this.id,
      opportunityId: opportunityId ?? this.opportunityId,
      title: title ?? this.title,
      organizer: organizer ?? this.organizer,
      status: status ?? this.status,
      appliedDate: appliedDate ?? this.appliedDate,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      iconCode: iconCode ?? this.iconCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'opportunityId': opportunityId,
      'title': title,
      'organizer': organizer,
      'status': status.name,
      'appliedDate': appliedDate,
      'category': category,
      'notes': notes,
      'iconCode': iconCode,
    };
  }

  factory Application.fromJson(Map<String, dynamic> json) {
    return Application(
      id: json['id'] as String,
      opportunityId: json['opportunityId'] as String,
      title: json['title'] as String,
      organizer: json['organizer'] as String,
      status: ApplicationStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ApplicationStatus.applied,
      ),
      appliedDate: json['appliedDate'] as String,
      category: json['category'] as String? ?? 'General',
      notes: json['notes'] as String?,
      iconCode: json['iconCode'] as String?,
    );
  }
}
