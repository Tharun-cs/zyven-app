import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../models/chat_message.dart';

class AIAssistantState {
  final List<ChatMessage> messages;
  final bool isThinking;
  final List<String> suggestions;

  const AIAssistantState({
    required this.messages,
    this.isThinking = false,
    this.suggestions = const [
      'Analyze my profile for summer internships',
      'Recommend hackathons for my skills',
      'What are my skill gaps right now?',
      'Suggest a 4-week roadmap for System Design',
    ],
  });

  AIAssistantState copyWith({
    List<ChatMessage>? messages,
    bool? isThinking,
    List<String>? suggestions,
  }) {
    return AIAssistantState(
      messages: messages ?? this.messages,
      isThinking: isThinking ?? this.isThinking,
      suggestions: suggestions ?? this.suggestions,
    );
  }
}

class AIAssistantNotifier extends Notifier<AIAssistantState> {
  bool _isTest() {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  @override
  AIAssistantState build() {
    final user = ref.read(authProvider).user;
    final skillsStr = user.skills.isNotEmpty
        ? user.skills.take(4).join(', ')
        : 'your core skills';

    return AIAssistantState(
      messages: [
        ChatMessage(
          id: 'msg-1',
          isUser: true,
          text: 'Analyze my profile and suggest improvements for my career.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        ChatMessage(
          id: 'msg-2',
          isUser: false,
          text:
              "Hi ${user.name.split(' ').first}! Based on your ${user.degree} profile and skills ($skillsStr), here's your personalized analysis:",
          timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
          skillGaps: const [
            'System Design & Architecture',
            'Cloud Deployment (Docker / Firebase)',
            'Technical Communication',
          ],
          roadmap: const [
            RoadmapItem(
              step: 1,
              title: 'Build 1 end-to-end project with live APIs',
              duration: '(2 weeks)',
            ),
            RoadmapItem(
              step: 2,
              title: 'Practice System Design & Data Structures',
              duration: '(3 weeks)',
            ),
            RoadmapItem(
              step: 3,
              title: 'Join a live Hackathon team on Zyven',
              duration: '(1 week)',
            ),
          ],
        ),
      ],
    );
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(
      id: 'msg-user-${DateTime.now().millisecondsSinceEpoch}',
      isUser: true,
      text: text.trim(),
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isThinking: true,
    );

    if (!_isTest()) {
      await Future.delayed(const Duration(milliseconds: 450));
    }

    final user = ref.read(authProvider).user;
    final oppState = ref.read(opportunityProvider);
    final liveOpps = oppState.recommendedForUser(user.skills, user.year);
    final lower = text.toLowerCase();

    ChatMessage aiReply;

    if (lower.contains('hackathon') ||
        lower.contains('recommend') ||
        lower.contains('internship') ||
        lower.contains('opportunity')) {
      final matches = liveOpps.take(3).toList();
      final lines = matches.isNotEmpty
          ? matches
              .map((o) =>
                  '• **${o.title}** (${o.organizer}) — ${o.mode}, Deadline: ${o.deadline}')
              .join('\n')
          : '• No matching live opportunities synced yet. Pull down on Explore to sync.';

      aiReply = ChatMessage(
        id: 'msg-ai-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            "Based on your skills (${user.skills.isEmpty ? 'General' : user.skills.join(', ')}), here are live matched opportunities from Zyven:\n\n$lines",
        timestamp: DateTime.now(),
        skillGaps: _computeSkillGaps(user.skills),
        roadmap: const [
          RoadmapItem(
            step: 1,
            title: 'Shortlist 2 opportunities & check eligibility',
            duration: '(Day 1)',
          ),
          RoadmapItem(
            step: 2,
            title: 'Find teammates via Zyven Teams tab',
            duration: '(Day 2)',
          ),
          RoadmapItem(
            step: 3,
            title: 'Track application progress in Activity',
            duration: '(Ongoing)',
          ),
        ],
      );
    } else if (lower.contains('gap') || lower.contains('skill')) {
      final gaps = _computeSkillGaps(user.skills);
      aiReply = ChatMessage(
        id: 'msg-ai-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            "For ${user.degree} (${user.year}), you already have ${user.skills.length} listed skills. Strengthening these areas will unlock more internships & hackathons:",
        timestamp: DateTime.now(),
        skillGaps: gaps,
        roadmap: const [
          RoadmapItem(
            step: 1,
            title: 'Solve 15 coding problems & review fundamentals',
            duration: '(1 week)',
          ),
          RoadmapItem(
            step: 2,
            title: 'Ship a cloud-backed portfolio project',
            duration: '(2 weeks)',
          ),
        ],
      );
    } else {
      aiReply = ChatMessage(
        id: 'msg-ai-${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text:
            "I've analyzed your ${user.college} profile (${user.skills.join(', ')}). There are currently ${oppState.approvedOpportunities.length} active opportunities in Zyven tailored to students.",
        timestamp: DateTime.now(),
        skillGaps: _computeSkillGaps(user.skills),
        roadmap: const [
          RoadmapItem(
            step: 1,
            title: 'Complete your GitHub & Portfolio links in Profile',
            duration: '(1 day)',
          ),
          RoadmapItem(
            step: 2,
            title: 'Apply to 2 matched roles this week',
            duration: '(1 week)',
          ),
        ],
      );
    }

    state = state.copyWith(
      messages: [...state.messages, aiReply],
      isThinking: false,
    );
  }

  List<String> _computeSkillGaps(List<String> userSkills) {
    final lower = userSkills.map((s) => s.toLowerCase()).toSet();
    const highDemand = [
      'System Design',
      'Cloud Computing',
      'Docker & CI/CD',
      'Data Structures',
      'SQL & Databases',
      'Git & Open Source',
    ];
    final gaps = highDemand
        .where((s) => !lower.any((u) => s.toLowerCase().contains(u)))
        .take(3)
        .toList();
    return gaps.isNotEmpty
        ? gaps
        : const ['Mock Technical Interviews', 'System Architecture'];
  }
}

final aiAssistantProvider =
    NotifierProvider<AIAssistantNotifier, AIAssistantState>(
        AIAssistantNotifier.new);
