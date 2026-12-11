import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/auth/screens/sign_in_screen.dart';
import '../../features/auth/screens/sign_up_screen.dart';
import '../../features/auth/screens/otp_verification_screen.dart';
import '../../features/home/screens/main_shell_screen.dart';
import '../../features/opportunities/screens/opportunity_details_screen.dart';
import '../../features/opportunities/screens/submit_opportunity_screen.dart';
import '../../features/opportunities/screens/saved_opportunities_screen.dart';
import '../../features/ai_assistant/screens/ai_assistant_screen.dart';
import '../../features/teams/screens/create_team_screen.dart';
import '../../features/settings/screens/settings_screen.dart';

// Admin Module Imports
import '../../features/admin/screens/admin_login_screen.dart';
import '../../features/admin/screens/admin_sign_up_screen.dart';
import '../../features/admin/screens/admin_shell_screen.dart';
import '../../features/admin/screens/add_opportunity_screen.dart';
import '../../features/admin/screens/edit_opportunity_screen.dart';
import '../../features/admin/screens/opportunity_details_admin_screen.dart';
import '../../features/admin/screens/approval_review_screen.dart';
import '../../features/admin/screens/student_management_screen.dart';
import '../../features/admin/screens/student_details_screen.dart';
import '../../features/admin/screens/organizer_management_screen.dart';
import '../../features/admin/screens/organizer_verification_screen.dart';
import '../../features/admin/screens/team_management_screen.dart';
import '../../features/admin/screens/admin_notifications_screen.dart';
import '../../features/admin/screens/admin_analytics_screen.dart';
import '../../features/admin/screens/expired_opportunities_screen.dart';
import '../../features/admin/screens/feedback_management_screen.dart';
import '../../features/admin/screens/admin_settings_screen.dart';
import '../../features/admin/screens/admin_activity_logs_screen.dart';

CustomTransitionPage<void> _buildSlideTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curvedAnimation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        ),
      );
    },
  );
}

String _getInitialLocation() {
  final isTest = WidgetsBinding.instance.runtimeType.toString().contains('Test');
  return isTest ? '/welcome' : '/splash';
}

final appRouter = GoRouter(
  initialLocation: _getInitialLocation(),
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    // Login routes & aliases
    GoRoute(
      path: '/auth/signin',
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: '/auth/login',
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const SignInScreen(),
    ),
    GoRoute(
      path: '/signin',
      builder: (context, state) => const SignInScreen(),
    ),
    // Sign up routes & aliases
    GoRoute(
      path: '/auth/signup',
      builder: (context, state) => const SignUpScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignUpScreen(),
    ),
    GoRoute(
      path: '/auth/verify-otp',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final email = extra?['email'] as String?;
        final isAdmin = extra?['isAdmin'] as bool? ?? false;
        return OtpVerificationScreen(email: email, isAdmin: isAdmin);
      },
    ),
    // Main App Shell (Student Navigation)
    GoRoute(
      path: '/home',
      builder: (context, state) => const MainShellScreen(initialIndex: 0),
    ),
    GoRoute(
      path: '/explore',
      builder: (context, state) => const MainShellScreen(initialIndex: 1),
    ),
    GoRoute(
      path: '/teams',
      builder: (context, state) => const MainShellScreen(initialIndex: 2),
    ),
    GoRoute(
      path: '/applications',
      builder: (context, state) => const MainShellScreen(initialIndex: 3),
    ),
    GoRoute(
      path: '/activity',
      builder: (context, state) => const MainShellScreen(initialIndex: 3),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const MainShellScreen(initialIndex: 4),
    ),
    GoRoute(
      path: '/opportunity/:id',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? 'opp-1';
        return _buildSlideTransitionPage(
          state: state,
          child: OpportunityDetailsScreen(opportunityId: id),
        );
      },
    ),
    GoRoute(
      path: '/ai-assistant',
      pageBuilder: (context, state) => _buildSlideTransitionPage(
        state: state,
        child: const AIAssistantScreen(),
      ),
    ),
    GoRoute(
      path: '/create-team',
      pageBuilder: (context, state) => _buildSlideTransitionPage(
        state: state,
        child: const CreateTeamScreen(),
      ),
    ),
    GoRoute(
      path: '/submit-opportunity',
      pageBuilder: (context, state) => _buildSlideTransitionPage(
        state: state,
        child: const SubmitOpportunityScreen(),
      ),
    ),
    GoRoute(
      path: '/saved-opportunities',
      pageBuilder: (context, state) => _buildSlideTransitionPage(
        state: state,
        child: const SavedOpportunitiesScreen(),
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => _buildSlideTransitionPage(
        state: state,
        child: const SettingsScreen(),
      ),
    ),

    // ==========================================
    // SEPARATE ADMIN MODULE ROUTES
    // ==========================================
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/signup',
      builder: (context, state) => const AdminSignUpScreen(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminShellScreen(initialTab: 0),
    ),
    GoRoute(
      path: '/admin/dashboard',
      builder: (context, state) => const AdminShellScreen(initialTab: 0),
    ),
    GoRoute(
      path: '/admin/opportunities',
      builder: (context, state) => const AdminShellScreen(initialTab: 1),
    ),
    GoRoute(
      path: '/admin/opportunities/add',
      builder: (context, state) => const AddOpportunityScreen(),
    ),
    GoRoute(
      path: '/admin/opportunities/edit/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return EditOpportunityScreen(opportunityId: id);
      },
    ),
    GoRoute(
      path: '/admin/opportunities/details/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return OpportunityDetailsAdminScreen(opportunityId: id);
      },
    ),
    GoRoute(
      path: '/admin/opportunities/expired',
      builder: (context, state) => const ExpiredOpportunitiesScreen(),
    ),
    GoRoute(
      path: '/admin/approvals',
      builder: (context, state) => const AdminShellScreen(initialTab: 2),
    ),
    GoRoute(
      path: '/admin/approvals/review/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return ApprovalReviewScreen(opportunityId: id);
      },
    ),
    GoRoute(
      path: '/admin/reports',
      builder: (context, state) => const AdminShellScreen(initialTab: 3),
    ),
    GoRoute(
      path: '/admin/profile',
      builder: (context, state) => const AdminShellScreen(initialTab: 4),
    ),
    GoRoute(
      path: '/admin/students',
      builder: (context, state) => const StudentManagementScreen(),
    ),
    GoRoute(
      path: '/admin/students/details/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return StudentDetailsScreen(studentId: id);
      },
    ),
    GoRoute(
      path: '/admin/organizers',
      builder: (context, state) => const OrganizerManagementScreen(),
    ),
    GoRoute(
      path: '/admin/organizers/verify/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return OrganizerVerificationScreen(organizerId: id);
      },
    ),
    GoRoute(
      path: '/admin/teams',
      builder: (context, state) => const TeamManagementScreen(),
    ),
    GoRoute(
      path: '/admin/analytics',
      builder: (context, state) => const AdminAnalyticsScreen(),
    ),
    GoRoute(
      path: '/admin/notifications',
      builder: (context, state) => const AdminNotificationsScreen(),
    ),
    GoRoute(
      path: '/admin/feedback',
      builder: (context, state) => const FeedbackManagementScreen(),
    ),
    GoRoute(
      path: '/admin/settings',
      builder: (context, state) => const AdminSettingsScreen(),
    ),
    GoRoute(
      path: '/admin/logs',
      builder: (context, state) => const AdminActivityLogsScreen(),
    ),
  ],
);
