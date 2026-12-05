import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase.dart';

enum UserRole { owner, vet, admin }

/// The profile's role is not one this app knows (QA L-4).
class UnknownRole implements Exception {
  const UnknownRole(this.role);

  final String role;

  @override
  String toString() => 'UnknownRole($role)';
}

const unknownRoleNotice = 'لا يمكن فتح هذا الحساب في التطبيق. تواصل مع فريق بيطار.';

UserRole parseRole(String role) => UserRole.values.asNameMap()[role] ?? (throw UnknownRole(role));

class Profile {
  const Profile({
    required this.id,
    required this.role,
    required this.fullName,
    required this.email,
    this.mobile,
    this.pushEnabled = true,
  });

  final String id;
  final UserRole role;
  final String fullName;
  final String email;
  final String? mobile;
  final bool pushEnabled;

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: m['id'] as String,
        role: parseRole(m['role'] as String),
        fullName: m['full_name'] as String,
        email: m['email'] as String,
        mobile: m['mobile'] as String?,
        pushEnabled: (m['push_enabled'] as bool?) ?? true,
      );
}

typedef SignedInHook = Future<void> Function(Profile profile);

/// Who is signed in and with which role. The router listens to it.
class Session extends ChangeNotifier {
  Session._();

  static final instance = Session._();

  /// Features register work to run after every sign-in (for example push registration).
  final List<SignedInHook> onSignedIn = [];

  Profile? profile;
  bool loading = false;

  /// A message for the sign-in screen after the app signed the user out itself; read once with [takeNotice].
  String? notice;

  String? takeNotice() {
    final n = notice;
    notice = null;
    return n;
  }

  /// US-40: a password reset on another device ends this session at once; the database then refuses its requests
  /// (refuse_ended_session). The app checks every 30 seconds and whenever it comes back to the screen.
  static const sessionEndedNotice = 'انتهت هذه الجلسة لأن كلمة مرور الحساب تغيّرت. سجّل الدخول بكلمة المرور الجديدة.';
  Timer? _aliveTimer;
  AppLifecycleListener? _lifecycle;
  bool _ending = false;

  Future<void> checkAlive() async {
    if (!signedIn || _ending) return;
    try {
      await db.auth.getUser();
    } on AuthException catch (e) {
      if (e.code == 'session_not_found') await sessionEnded();
    } catch (e) {
      debugPrint('session check skipped: $e'); // offline or a server hiccup: the next check tries again
    }
  }

  /// Signs out on this device only (the server already ended the session) and tells the sign-in screen why.
  Future<void> sessionEnded() async {
    if (_ending || !signedIn) return;
    _ending = true;
    notice = sessionEndedNotice;
    try {
      await db.auth.signOut();
    } catch (e) {
      debugPrint('local sign-out: $e');
    } finally {
      _ending = false;
    }
  }

  StreamSubscription<AuthState>? _sub;

  bool get signedIn => db.auth.currentSession != null;

  void start() {
    _sub ??= db.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.signedOut) {
        profile = null;
        notifyListeners();
      } else if (state.session != null && profile?.id != state.session!.user.id) {
        reload();
      }
    });
    if (signedIn) reload();
    _aliveTimer ??= Timer.periodic(const Duration(seconds: 30), (_) => checkAlive());
    _lifecycle ??= AppLifecycleListener(onResume: checkAlive);
  }

  Future<void> reload() async {
    final uid = currentUserId;
    if (uid == null) return;
    loading = true;
    notifyListeners();
    try {
      final row = await db.from('profiles').select().eq('id', uid).maybeSingle();
      profile = row == null ? null : Profile.fromMap(row);
      if (profile != null) {
        for (final hook in onSignedIn) {
          unawaited(hook(profile!).catchError((Object e) => debugPrint('sign-in hook failed: $e')));
        }
      }
    } on PostgrestException catch (e) {
      if (e.code != 'session_ended') rethrow;
      await sessionEnded();
    } on UnknownRole catch (e) {
      debugPrint('signed out: $e');
      profile = null;
      notice = unknownRoleNotice;
      await db.auth.signOut();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _aliveTimer?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }
}
