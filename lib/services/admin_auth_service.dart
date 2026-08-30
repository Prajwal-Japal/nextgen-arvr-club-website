import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The single shared admin login. There is no sign-up screen anywhere
/// in this app and no "users" table you manage - just one account,
/// created once (see README) in Supabase Authentication, that all ~12
/// admins log into with the same username/password. Row Level Security
/// in schema.sql only grants write access to whoever is signed in as
/// that one account.
class AdminAuthService {
  AdminAuthService._();

  static final _client = Supabase.instance.client;

  static bool get isAdmin => _client.auth.currentSession != null;

  /// A Listenable that go_router watches so the app redirects to/from
  /// the admin area the moment login state changes, without a manual
  /// page refresh.
  static final sessionActive = _SessionListenable();

  /// The "username" shown on the login screen is really the email of
  /// the one shared Supabase Auth account (see README setup step 5).
  static Future<void> login({
    required String username,
    required String password,
  }) async {
    await _client.auth
        .signInWithPassword(email: username.trim(), password: password);
  }

  static Future<void> logout() => _client.auth.signOut();

  /// Used by the "Reset Password" screen in the admin panel. Must be
  /// called while already signed in - changes the one shared password
  /// going forward for all admins.
  static Future<void> resetPassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }
}

class _SessionListenable extends ChangeNotifier {
  _SessionListenable() {
    Supabase.instance.client.auth.onAuthStateChange
        .listen((_) => notifyListeners());
  }
}
