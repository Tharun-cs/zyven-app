class RoadmapItem {
  final int step;
  final String title;
  final String duration;

  const RoadmapItem({
    required this.step,
    required this.title,
    required this.duration,
  });

  Map<String, dynamic> toJson() => {
    'step': step,
    'title': title,
    'duration': duration,
  };

  factory RoadmapItem.fromJson(Map<String, dynamic> json) => RoadmapItem(
    step: json['step'] as int? ?? 1,
    title: json['title'] as String? ?? '',
    duration: json['duration'] as String? ?? '',
  );
}

class ChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final List<String>? skillGaps;
  final List<RoadmapItem>? roadmap;
  final List<String>? recommendations;

  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.skillGaps,
    this.roadmap,
    this.recommendations,
  });
}
