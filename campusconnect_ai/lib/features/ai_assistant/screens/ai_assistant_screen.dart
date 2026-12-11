import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_button.dart';
import '../models/chat_message.dart';
import '../providers/ai_assistant_provider.dart';

class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _showLiveChat = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? predefined]) {
    final text = predefined ?? _textController.text;
    if (text.trim().isEmpty) return;

    ref.read(aiAssistantProvider.notifier).sendMessage(text);
    _textController.clear();

    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ZenZ Screen 4 - Sticky Notes 3D Header Illustration
  Widget _buildStickyNotesIllustration() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFAF7FF),
            const Color(0xFFF3EDFF).withValues(alpha: 0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft ambient blur circles
          Positioned(
            left: 40,
            top: 20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFD4E2).withValues(alpha: 0.4),
              ),
            ),
          ),
          Positioned(
            right: 50,
            top: 40,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE0D7FE).withValues(alpha: 0.45),
              ),
            ),
          ),

          // Layer 1 - Mint green tilted card behind
          Transform.rotate(
            angle: -0.16,
            child: Container(
              width: 140,
              height: 110,
              decoration: BoxDecoration(
                color: const Color(0xFFD4F7DC),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6EDBA2).withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),

          // Layer 2 - Pastel yellow card tilted right
          Transform.rotate(
            angle: 0.12,
            child: Container(
              width: 145,
              height: 115,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
            ),
          ),

          // Layer 3 - Pastel pink card tilted slightly
          Transform.rotate(
            angle: -0.04,
            child: Container(
              width: 155,
              height: 118,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4E6),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFB7185).withValues(alpha: 0.2),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
          ),

          // Top White Sticky Note with Question text
          Transform.rotate(
            angle: -0.02,
            child: Container(
              width: 160,
              height: 120,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                  const BoxShadow(
                    color: Colors.white,
                    blurRadius: 4,
                    offset: Offset(-2, -2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 24,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF859B),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'What is\nSystem Design?',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.25,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Decorative 3D brain / candy mascot
          Positioned(
            right: 48,
            bottom: 30,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const RadialGradient(
                  center: Alignment(-0.2, -0.3),
                  radius: 0.9,
                  colors: [
                    Color(0xFFFFB3C6),
                    Color(0xFFFF6584),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF6584).withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.psychology_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),

          // Floating Sparkle stars
          Positioned(
            left: 60,
            top: 25,
            child: Transform.rotate(
              angle: 0.3,
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFFEBF10),
                size: 22,
              ),
            ),
          ),
          Positioned(
            right: 75,
            top: 28,
            child: Transform.rotate(
              angle: -0.2,
              child: const Icon(
                Icons.star_rounded,
                color: Color(0xFFFF9459),
                size: 18,
              ),
            ),
          ),
          Positioned(
            left: 36,
            bottom: 45,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Feature Card Widget matching ZenZ 4 cards
  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconColor,
    required Color squircleColor,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(22),
        boxShadow: context.isDark ? null : AppColors.softCardShadow,
        border: Border.all(
          color: context.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Pastel Squircle Icon Box
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: context.isDark ? AppColors.darkCardSoft : squircleColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimaryColor,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: context.textSecondaryColor,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sticky Notes 3D Illustration
          _buildStickyNotesIllustration(),

          const SizedBox(height: 24),

          // Header Title & Sparkle
          Row(
            children: [
              const Text(
                'Smart Flashcards',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB3C6), Color(0xFFFEBF10)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.white, size: 12),
                    SizedBox(width: 3),
                    Text(
                      'AI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Learn faster with active recall and spaced repetition for interviews & tech rounds.',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 24),

          // Feature 1: Create & Customize
          _buildFeatureCard(
            icon: Icons.edit_calendar_rounded,
            iconColor: const Color(0xFFE84393),
            squircleColor: const Color(0xFFFFE7F1),
            title: 'Create & Customize',
            description: 'Make your own flashcards or choose from career & coding templates.',
          ),

          // Feature 2: Spaced Repetition
          _buildFeatureCard(
            icon: Icons.sync_rounded,
            iconColor: const Color(0xFF0984E3),
            squircleColor: const Color(0xFFE5F3FE),
            title: 'Spaced Repetition',
            description: 'Review at the perfect time to remember algorithms & system concepts.',
          ),

          // Feature 3: Track & Improve
          _buildFeatureCard(
            icon: Icons.bar_chart_rounded,
            iconColor: const Color(0xFF00B894),
            squircleColor: const Color(0xFFDCFCE7),
            title: 'Track & Improve',
            description: 'See your accuracy and strengthen weaknesses each day.',
          ),

          // Feature 4: Fun & Engaging
          _buildFeatureCard(
            icon: Icons.sports_esports_rounded,
            iconColor: const Color(0xFFE17055),
            squircleColor: const Color(0xFFFEF3C7),
            title: 'Fun & Engaging',
            description: 'Learn like a game, unlock badges, and stay streak motivated.',
          ),

          const SizedBox(height: 10),

          // Sunset Gradient CTA Button matching ZenZ
          CCButton(
            text: 'Try Flashcards',
            variant: CCButtonVariant.sunset,
            onPressed: () {
              setState(() {
                _showLiveChat = true;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAIMessage(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [Color(0xFFFFD1DC), Color(0xFFC3B0FE)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                boxShadow: context.isDark ? null : AppColors.softCardShadow,
                border: Border.all(color: context.borderColor, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimaryColor,
                      height: 1.4,
                    ),
                  ),
                  if (message.skillGaps != null && message.skillGaps!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: message.skillGaps!.map((skill) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.tagMintBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            skill,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.tagMintText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMessage(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            gradient: AppColors.sunsetCtaGradient,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(6),
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(22),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF6584).withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Text(
            message.text,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveChatTab() {
    final aiState = ref.watch(aiAssistantProvider);

    return Column(
      children: [
        // Quick Prompt Chips
        Container(
          height: 44,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildPromptPill('System Design Quiz 💡', () => _sendMessage('Can you quiz me on System Design concepts?')),
              _buildPromptPill('Spaced Recall Review 🔄', () => _sendMessage('Give me 3 flashcards for React and state management.')),
              _buildPromptPill('Resume Review ✨', () => _sendMessage('Analyze my skills for software engineering roles.')),
            ],
          ),
        ),

        // Chat message list
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            itemCount: aiState.messages.length + (aiState.isThinking ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == aiState.messages.length) {
                return Padding(
                  padding: const EdgeInsets.only(left: 48, bottom: 16),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.candyCoral),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Generating smart flashcards...',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final msg = aiState.messages[index];
              return msg.isUser ? _buildUserMessage(msg) : _buildAIMessage(msg);
            },
          ),
        ),

        // Message input pill bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: context.isDark ? null : [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
            border: context.isDark ? Border(top: BorderSide(color: context.borderColor, width: 1)) : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: context.isDark ? AppColors.darkCardSoft : AppColors.cardSoft,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: context.borderColor, width: 1),
                  ),
                  child: TextField(
                    controller: _textController,
                    onSubmitted: (val) => _sendMessage(),
                    style: TextStyle(fontSize: 14, color: context.textPrimaryColor),
                    decoration: InputDecoration(
                      hintText: 'Ask a question or request flashcards...',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: context.textMutedColor,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _sendMessage(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppColors.sunsetCtaGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF6584).withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 22),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPromptPill(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: context.isDark ? null : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(color: context.borderColor, width: 1),
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.textPrimaryColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: context.textPrimaryColor,
          ),
          onPressed: () {
            if (_showLiveChat) {
              setState(() => _showLiveChat = false);
            } else if (context.canPop()) {
              context.pop();
            }
          },
        ),
        actions: [
          // Toggle View Pill
          GestureDetector(
            onTap: () {
              setState(() {
                _showLiveChat = !_showLiveChat;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: context.isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: context.isDark ? Border.all(color: context.borderColor, width: 1) : null,
                boxShadow: context.isDark ? null : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    _showLiveChat ? Icons.grid_view_rounded : Icons.chat_bubble_outline_rounded,
                    size: 15,
                    color: AppColors.candyCoral,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    _showLiveChat ? 'Guide' : 'Chat',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Bookmark icon
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: context.isDark ? AppColors.darkCard : Colors.white,
              shape: BoxShape.circle,
              boxShadow: context.isDark ? null : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.bookmark_border_rounded,
                color: context.textPrimaryColor,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // More Options icon
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: context.isDark ? AppColors.darkCard : Colors.white,
                shape: BoxShape.circle,
                boxShadow: context.isDark ? null : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.more_horiz_rounded,
                  color: context.textPrimaryColor,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _showLiveChat ? _buildLiveChatTab() : _buildOverviewTab(),
      ),
    );
  }
}
