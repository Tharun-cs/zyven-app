import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotifications = true;
  bool _deadlineReminders = true;
  bool _applicationAlerts = true;
  bool _aiFlashcardNudges = true;

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildThemeSelectionPill({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.sunsetCtaGradient : null,
            color: isSelected
                ? null
                : (isDark ? AppColors.darkCardSoft : Colors.white),
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFFF6584).withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : (isDark ? AppColors.darkBorder : AppColors.border),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                size: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark ? [] : AppColors.softCardShadow,
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Icon(icon, color: iconColor, size: 22),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentThemeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/profile');
            }
          },
        ),
        title: Text(
          'Preferences & Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Theme & Appearance Section Header
              _buildSectionHeader('APPEARANCE & THEME'),

              // 1. Dark Mode Quick Switch Master Tile
              _buildSettingTile(
                context: context,
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                iconColor: isDark ? const Color(0xFFC3B0FE) : const Color(0xFFFF9459),
                iconBg: isDark ? const Color(0xFF2B2446) : const Color(0xFFFEF3C7),
                title: 'Dark Mode',
                subtitle: isDark ? 'Midnight Obsidian theme active' : 'Soft Pastel theme active',
                trailing: Switch.adaptive(
                  value: currentThemeMode == ThemeMode.dark,
                  activeColor: AppColors.primary,
                  activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                  onChanged: (val) {
                    ref.read(themeModeProvider.notifier).setThemeMode(
                          val ? ThemeMode.dark : ThemeMode.light,
                        );
                  },
                ),
              ),

              // 2. Three-way Selector (Light / Dark / System)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: isDark ? [] : AppColors.softCardShadow,
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    _buildThemeSelectionPill(
                      context: context,
                      label: 'Light Mode',
                      icon: Icons.wb_sunny_rounded,
                      isSelected: currentThemeMode == ThemeMode.light,
                      onTap: () {
                        ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildThemeSelectionPill(
                      context: context,
                      label: 'Dark Mode',
                      icon: Icons.nightlight_round,
                      isSelected: currentThemeMode == ThemeMode.dark,
                      onTap: () {
                        ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildThemeSelectionPill(
                      context: context,
                      label: 'System Auto',
                      icon: Icons.brightness_auto_rounded,
                      isSelected: currentThemeMode == ThemeMode.system,
                      onTap: () {
                        ref.read(themeModeProvider.notifier).setThemeMode(ThemeMode.system);
                      },
                    ),
                  ],
                ),
              ),

              // Notifications Section
              _buildSectionHeader('NOTIFICATIONS & ALERTS'),

              _buildSettingTile(
                context: context,
                icon: Icons.notifications_active_rounded,
                iconColor: const Color(0xFF0984E3),
                iconBg: isDark ? const Color(0xFF1E293B) : const Color(0xFFE5F3FE),
                title: 'Push Notifications',
                subtitle: 'Get notified for urgent opportunities & chats',
                trailing: Switch.adaptive(
                  value: _pushNotifications,
                  activeColor: const Color(0xFFFF6584),
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
              ),

              _buildSettingTile(
                context: context,
                icon: Icons.alarm_rounded,
                iconColor: const Color(0xFFE17055),
                iconBg: isDark ? const Color(0xFF3B2925) : const Color(0xFFFEF3C7),
                title: 'Deadline Reminders',
                subtitle: '24h alert before hackathon registration closes',
                trailing: Switch.adaptive(
                  value: _deadlineReminders,
                  activeColor: const Color(0xFFFF6584),
                  onChanged: (val) => setState(() => _deadlineReminders = val),
                ),
              ),

              _buildSettingTile(
                context: context,
                icon: Icons.verified_user_rounded,
                iconColor: const Color(0xFF00B894),
                iconBg: isDark ? const Color(0xFF1B382F) : const Color(0xFFDCFCE7),
                title: 'Application Status Alerts',
                subtitle: 'Instant updates when your application changes state',
                trailing: Switch.adaptive(
                  value: _applicationAlerts,
                  activeColor: const Color(0xFFFF6584),
                  onChanged: (val) => setState(() => _applicationAlerts = val),
                ),
              ),

              // AI Career Assistant Preferences
              _buildSectionHeader('AI CAREER ASSISTANT'),

              _buildSettingTile(
                context: context,
                icon: Icons.psychology_rounded,
                iconColor: const Color(0xFFE84393),
                iconBg: isDark ? const Color(0xFF381F30) : const Color(0xFFFFE7F1),
                title: 'Daily Smart Flashcards',
                subtitle: 'Daily active recall prompts for coding & interview rounds',
                trailing: Switch.adaptive(
                  value: _aiFlashcardNudges,
                  activeColor: const Color(0xFFFF6584),
                  onChanged: (val) => setState(() => _aiFlashcardNudges = val),
                ),
              ),

              // Account & Cache
              _buildSectionHeader('DATA & STORAGE'),

              _buildSettingTile(
                context: context,
                icon: Icons.cleaning_services_rounded,
                iconColor: AppColors.primary,
                iconBg: isDark ? const Color(0xFF2C2422) : AppColors.pastelOrangeBg,
                title: 'Clear Cache & Offline Storage',
                subtitle: 'Free up local memory without losing saved items',
                trailing: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Offline cache cleared successfully! ✨'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  child: const Text(
                    'Clear',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // App Version
              Center(
                child: Text(
                  'Zyven • Smart Student Opportunity Platform',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
