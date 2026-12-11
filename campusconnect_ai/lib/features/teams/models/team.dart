class Team {
  final String id;
  final String name;
  final String category;
  final String targetOpportunity;
  final String? opportunityId;
  final int currentMembers;
  final int maxMembers;
  final int neededCount;
  final List<String> requiredSkills;
  final List<String> memberNames;
  final String description;
  final bool hasRequestedToJoin;
  final bool isMember;
  final String leaderId;
  final String leaderName;

  const Team({
    required this.id,
    required this.name,
    required this.category,
    required this.targetOpportunity,
    this.opportunityId,
    required this.currentMembers,
    required this.maxMembers,
    required this.neededCount,
    required this.requiredSkills,
    required this.memberNames,
    required this.description,
    this.hasRequestedToJoin = false,
    this.isMember = false,
    this.leaderId = '',
    required this.leaderName,
  });

  Team copyWith({
    String? id,
    String? name,
    String? category,
    String? targetOpportunity,
    String? opportunityId,
    int? currentMembers,
    int? maxMembers,
    int? neededCount,
    List<String>? requiredSkills,
    List<String>? memberNames,
    String? description,
    bool? hasRequestedToJoin,
    bool? isMember,
    String? leaderId,
    String? leaderName,
  }) {
    return Team(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      targetOpportunity: targetOpportunity ?? this.targetOpportunity,
      opportunityId: opportunityId ?? this.opportunityId,
      currentMembers: currentMembers ?? this.currentMembers,
      maxMembers: maxMembers ?? this.maxMembers,
      neededCount: neededCount ?? this.neededCount,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      memberNames: memberNames ?? this.memberNames,
      description: description ?? this.description,
      hasRequestedToJoin: hasRequestedToJoin ?? this.hasRequestedToJoin,
      isMember: isMember ?? this.isMember,
      leaderId: leaderId ?? this.leaderId,
      leaderName: leaderName ?? this.leaderName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'targetOpportunity': targetOpportunity,
      'opportunityId': opportunityId,
      'currentMembers': currentMembers,
      'maxMembers': maxMembers,
      'neededCount': neededCount,
      'requiredSkills': requiredSkills,
      'memberNames': memberNames,
      'description': description,
      'hasRequestedToJoin': hasRequestedToJoin,
      'isMember': isMember,
      'leaderId': leaderId,
      'leaderName': leaderName,
    };
  }

  factory Team.fromJson(Map<String, dynamic> json, {String? docId}) {
    return Team(
      id: (json['id'] as String?) ?? docId ?? '',
      name: json['name'] as String? ?? 'Team',
      category: json['category'] as String? ?? 'Hackathon',
      targetOpportunity: json['targetOpportunity'] as String? ?? '',
      opportunityId: json['opportunityId'] as String?,
      currentMembers: (json['currentMembers'] as num?)?.toInt() ?? 1,
      maxMembers: (json['maxMembers'] as num?)?.toInt() ?? 4,
      neededCount: (json['neededCount'] as num?)?.toInt() ?? 1,
      requiredSkills: List<String>.from(json['requiredSkills'] as List? ?? []),
      memberNames: List<String>.from(json['memberNames'] as List? ?? []),
      description: json['description'] as String? ?? '',
      hasRequestedToJoin: json['hasRequestedToJoin'] as bool? ?? false,
      isMember: json['isMember'] as bool? ?? false,
      leaderId: json['leaderId'] as String? ?? '',
      leaderName: json['leaderName'] as String? ?? 'Student Leader',
    );
  }
}
