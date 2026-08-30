import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/about/about_screen.dart';
import '../../features/join/join_screen.dart';
import '../../features/events/events_screen.dart';
import '../../features/events/event_registration_screen.dart';
import '../../features/members/members_screen.dart';
import '../../features/esports/esports_hub_screen.dart';
import '../../features/feedback/feedback_screen.dart';
import '../../features/contact/contact_screen.dart';
import '../../features/admin/admin_login_screen.dart';
import '../../features/admin/admin_shell.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/admin_members_screen.dart';
import '../../features/admin/admin_events_screen.dart';
import '../../features/admin/admin_form_builder_screen.dart';
import '../../features/admin/admin_registrations_screen.dart';
import '../../features/admin/admin_esports_screen.dart';
import '../../features/admin/admin_feedback_screen.dart';
import '../../features/admin/admin_settings_screen.dart';
import '../../services/admin_auth_service.dart';

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/',
    // Re-runs the redirect logic below whenever the login state
    // changes, so getting sent to /admin/dashboard right after logging
    // in (or bounced to /admin/login right after logging out) works
    // without a manual refresh.
    refreshListenable: AdminAuthService.sessionActive,
    redirect: (context, state) {
      final goingToAdminArea = state.matchedLocation.startsWith('/admin');
      final goingToLogin = state.matchedLocation == '/admin/login';
      final isAdmin = AdminAuthService.isAdmin;

      if (goingToAdminArea && !goingToLogin && !isAdmin) {
        return '/admin/login';
      }
      if (goingToLogin && isAdmin) {
        return '/admin/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
      GoRoute(path: '/join', builder: (context, state) => const JoinScreen()),
      GoRoute(
          path: '/events', builder: (context, state) => const EventsScreen()),
      GoRoute(
        path: '/events/:eventId/register',
        builder: (context, state) => EventRegistrationScreen(
          eventId: state.pathParameters['eventId']!,
          formType: 'registration',
        ),
      ),
      GoRoute(
        path: '/events/:eventId/volunteer',
        builder: (context, state) => EventRegistrationScreen(
          eventId: state.pathParameters['eventId']!,
          formType: 'volunteering',
        ),
      ),
      GoRoute(
          path: '/members', builder: (context, state) => const MembersScreen()),
      GoRoute(
          path: '/esports',
          builder: (context, state) => const EsportsHubScreen()),
      GoRoute(
          path: '/feedback',
          builder: (context, state) => const FeedbackScreen()),
      GoRoute(
          path: '/contact', builder: (context, state) => const ContactScreen()),
      GoRoute(
          path: '/admin/login',
          builder: (context, state) => const AdminLoginScreen()),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
              path: '/admin/dashboard',
              builder: (context, state) => const AdminDashboardScreen()),
          GoRoute(
              path: '/admin/members',
              builder: (context, state) => const AdminMembersScreen()),
          GoRoute(
              path: '/admin/events',
              builder: (context, state) => const AdminEventsScreen()),
          GoRoute(
            path: '/admin/events/:eventId/form/:formType',
            builder: (context, state) => AdminFormBuilderScreen(
              eventId: state.pathParameters['eventId']!,
              formType: state.pathParameters['formType']!,
            ),
          ),
          GoRoute(
            path: '/admin/events/:eventId/registrations/:formType',
            builder: (context, state) => AdminRegistrationsScreen(
              eventId: state.pathParameters['eventId']!,
              formType: state.pathParameters['formType']!,
            ),
          ),
          GoRoute(
              path: '/admin/esports',
              builder: (context, state) => const AdminEsportsScreen()),
          GoRoute(
              path: '/admin/feedback',
              builder: (context, state) => const AdminFeedbackScreen()),
          GoRoute(
              path: '/admin/settings',
              builder: (context, state) => const AdminSettingsScreen()),
        ],
      ),
    ],
  );
}
