class UserProfile {
  final String id;
  final String name;
  final String email;
  final String degree;
  final String year;
  final String college;
  final String avatarUrl;
  final String bio;
  final String phone;
  final String githubUrl;
  final String linkedinUrl;
  final String portfolioUrl;
  final int applicationsCount;
  final int savedCount;
  final int teamsCount;
  final List<String> skills;
  final List<String> interests;
  final String role; // 'student' | 'organizer' | 'admin'
  final bool isVerified;
  final String status; // 'active' | 'flagged' | 'suspended'

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.degree,
    required this.year,
    required this.college,
    required this.avatarUrl,
    this.bio = 'Passionate student eager to learn and build impactful products.',
    this.phone = '+91 98765 43210',
    this.githubUrl = 'github.com/student',
    this.linkedinUrl = 'linkedin.com/in/student',
    this.portfolioUrl = '',
    required this.applicationsCount,
    required this.savedCount,
    required this.teamsCount,
    required this.skills,
    this.interests = const ['Web Dev', 'AI', 'Hackathons'],
    this.role = 'student',
    this.isVerified = false,
    this.status = 'active',
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? degree,
    String? year,
    String? college,
    String? avatarUrl,
    String? bio,
    String? phone,
    String? githubUrl,
    String? linkedinUrl,
    String? portfolioUrl,
    int? applicationsCount,
    int? savedCount,
    int? teamsCount,
    List<String>? skills,
    List<String>? interests,
    String? role,
    bool? isVerified,
    String? status,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      degree: degree ?? this.degree,
      year: year ?? this.year,
      college: college ?? this.college,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      githubUrl: githubUrl ?? this.githubUrl,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      applicationsCount: applicationsCount ?? this.applicationsCount,
      savedCount: savedCount ?? this.savedCount,
      teamsCount: teamsCount ?? this.teamsCount,
      skills: skills ?? this.skills,
      interests: interests ?? this.interests,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'degree': degree,
      'year': year,
      'college': college,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'phone': phone,
      'githubUrl': githubUrl,
      'linkedinUrl': linkedinUrl,
      'portfolioUrl': portfolioUrl,
      'applicationsCount': applicationsCount,
      'savedCount': savedCount,
      'teamsCount': teamsCount,
      'skills': skills,
      'interests': interests,
      'role': role,
      'isVerified': isVerified,
      'status': status,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json, {String? docId}) {
    return UserProfile(
      id: (json['id'] as String?) ?? docId ?? '',
      name: json['name'] as String? ?? 'Student',
      email: json['email'] as String? ?? '',
      degree: json['degree'] as String? ?? 'B.Tech Computer Science',
      year: json['year'] as String? ?? '3rd Year',
      college: json['college'] as String? ?? 'Campus University',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      bio: json['bio'] as String? ??
          'Passionate student eager to learn and build impactful products.',
      phone: json['phone'] as String? ?? '',
      githubUrl: json['githubUrl'] as String? ?? '',
      linkedinUrl: json['linkedinUrl'] as String? ?? '',
      portfolioUrl: json['portfolioUrl'] as String? ?? '',
      applicationsCount: (json['applicationsCount'] as num?)?.toInt() ?? 0,
      savedCount: (json['savedCount'] as num?)?.toInt() ?? 0,
      teamsCount: (json['teamsCount'] as num?)?.toInt() ?? 0,
      skills: List<String>.from(json['skills'] as List? ?? const []),
      interests: List<String>.from(
        json['interests'] as List? ?? const ['Web Dev', 'AI', 'Hackathons'],
      ),
      role: json['role'] as String? ?? 'student',
      isVerified: json['isVerified'] as bool? ?? false,
      status: json['status'] as String? ?? 'active',
    );
  }
}
