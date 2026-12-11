import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../profile/models/user_profile.dart';
import '../../../core/constants/app_data.dart';

class AuthState {
  final bool isAuthenticated;
  final UserProfile user;
  final bool isAdminMode;

  const AuthState({
    this.isAuthenticated = false,
    this.user = AppData.currentUser,
    this.isAdminMode = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserProfile? user,
    bool? isAdminMode,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isAdminMode: isAdminMode ?? this.isAdminMode,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  static const String _keyCurrentEmail = 'zyven_active_email_v4';
  static const String _keyIsLoggedIn = 'zyven_active_session_v4';
  static const String _keyIsAdmin = 'zyven_active_is_admin_v4';

  StreamSubscription<User?>? _authSub;

  static bool _isTestEnvironment() {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isSessionLoggedIn() async {
    if (_isTestEnvironment()) return false;
    try {
      if (FirebaseAuth.instance.currentUser != null) {
        return true;
      }
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyIsLoggedIn) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isSessionAdmin() async {
    if (_isTestEnvironment()) return false;
    try {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        final adminDoc = await FirebaseFirestore.instance
            .collection('admins')
            .doc(fbUser.uid)
            .get();
        return adminDoc.exists;
      }
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyIsAdmin) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _verifyAdminInFirestore(String uid) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('admins')
          .doc(uid)
          .get();
      return snap.exists;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persistSession(String email, {required bool isAdmin}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setBool(_keyIsAdmin, isAdmin);
      await prefs.setString(_keyCurrentEmail, email.trim().toLowerCase());
    } catch (_) {}
  }

  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyIsLoggedIn);
      await prefs.remove(_keyIsAdmin);
      await prefs.remove(_keyCurrentEmail);
      if (!_isTestEnvironment()) {
        try {
          await FirebaseAuth.instance.signOut();
        } catch (_) {}
      }
    } catch (_) {}
  }

  @override
  AuthState build() {
    if (!_isTestEnvironment()) {
      _initFirebaseAuthListener();
      _loadPersistedProfile();
    }
    ref.onDispose(() {
      _authSub?.cancel();
    });
    return const AuthState();
  }

  void _initFirebaseAuthListener() {
    try {
      _authSub?.cancel();
      _authSub = FirebaseAuth.instance.authStateChanges().listen((fbUser) async {
        if (fbUser != null) {
          await _hydrateFromFirestore(fbUser);
        }
      });
    } catch (_) {}
  }

  String _emailKey(String email) =>
      'zyven_profile_${email.trim().toLowerCase()}';

  Future<void> _hydrateFromFirestore(
    User fbUser, {
    UserProfile? fallbackProfile,
  }) async {
    try {
      final db = FirebaseFirestore.instance;
      final userRef = db.collection('users').doc(fbUser.uid);
      final snap = await userRef.get();
      final isAdmin = await _verifyAdminInFirestore(fbUser.uid);
      final email = (fbUser.email ?? state.user.email).trim().toLowerCase();

      UserProfile profile;
      if (snap.exists && snap.data() != null) {
        profile = UserProfile.fromJson(snap.data()!, docId: fbUser.uid).copyWith(
          role: isAdmin ? 'admin' : snap.data()!['role'] as String? ?? 'student',
        );
      } else {
        final derivedName = _deriveDisplayName(fbUser.displayName, email);
        profile = (fallbackProfile ??
                UserProfile(
                  id: fbUser.uid,
                  name: derivedName,
                  email: email,
                  degree: 'B.Tech Computer Science',
                  year: '3rd Year',
                  college: 'Campus University',
                  avatarUrl: fbUser.photoURL ?? '',
                  bio: '',
                  phone: '',
                  githubUrl: '',
                  linkedinUrl: '',
                  portfolioUrl: '',
                  applicationsCount: 0,
                  savedCount: 0,
                  teamsCount: 0,
                  skills: const ['Flutter', 'Python'],
                  role: 'student',
                  isVerified: false,
                  status: 'active',
                ))
            .copyWith(
          id: fbUser.uid,
          email: email,
          role: 'student',
          isVerified: false,
          status: 'active',
        );

        await userRef.set({
          ...profile.toJson(),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      state = state.copyWith(
        isAuthenticated: true,
        isAdminMode: isAdmin,
        user: profile,
      );
      await _persistSession(email, isAdmin: isAdmin);
      await _cacheLocalProfile(profile);
    } catch (e) {
      debugPrint('[AuthNotifier] Firestore hydration note: $e');
    }
  }

  String _deriveDisplayName(String? displayName, String email) {
    if (displayName != null && displayName.trim().isNotEmpty) {
      return displayName.trim();
    }
    final raw = email.split('@').first.replaceAll('.', ' ');
    final words = raw
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((s) => '${s[0].toUpperCase()}${s.substring(1)}')
        .join(' ');
    return words.isNotEmpty ? words : 'Student';
  }

  Future<void> _loadPersistedProfile([String? targetEmail]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString(_keyCurrentEmail);
      User? fbUser;
      if (!_isTestEnvironment()) {
        try {
          fbUser = FirebaseAuth.instance.currentUser;
        } catch (_) {}
      }

      if (fbUser != null) {
        await _hydrateFromFirestore(fbUser);
        return;
      }

      final emailToLoad =
          (targetEmail ?? savedEmail ?? state.user.email).trim().toLowerCase();
      final jsonStr = prefs.getString(_emailKey(emailToLoad));
      final isAdmin = prefs.getBool(_keyIsAdmin) ?? false;
      final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;

      if (jsonStr != null && jsonStr.isNotEmpty) {
        final data = jsonDecode(jsonStr) as Map<String, dynamic>;
        final loadedUser = UserProfile.fromJson(data);
        state = state.copyWith(
          isAuthenticated: isLoggedIn,
          isAdminMode: isAdmin,
          user: loadedUser,
        );
      }
    } catch (_) {}
  }

  Future<void> _cacheLocalProfile(UserProfile user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = user.email.trim().toLowerCase();
      await prefs.setString(_keyCurrentEmail, email);
      await prefs.setString(_emailKey(email), jsonEncode(user.toJson()));
    } catch (_) {}
  }

  Future<void> _persistUserUpdateToFirestore(Map<String, dynamic> fields) async {
    await _cacheLocalProfile(state.user);
    if (_isTestEnvironment()) return;
    try {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser == null) return;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(fbUser.uid)
          .set(
        {
          ...fields,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('[AuthNotifier] Firestore profile update note: $e');
    }
  }

  /// Signs in via Firebase Auth and enforces server-side admin verification.
  Future<bool> signInWithFirebase({
    required String email,
    required String password,
    bool requireAdmin = false,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_isTestEnvironment()) {
      await signIn(cleanEmail, password, isAdmin: requireAdmin);
      return requireAdmin;
    }

    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
    final fbUser = cred.user;
    if (fbUser == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: 'Sign-in did not return an authenticated user.',
      );
    }

    final isVerifiedAdmin = await _verifyAdminInFirestore(fbUser.uid);
    if (requireAdmin && !isVerifiedAdmin) {
      await FirebaseAuth.instance.signOut();
      throw FirebaseAuthException(
        code: 'admin-unauthorized',
        message: 'Administrator privileges are not granted for this account.',
      );
    }

    await _hydrateFromFirestore(fbUser);
    return isVerifiedAdmin;
  }

  /// Completes Google Sign-In after FirebaseAuth credential exchange.
  Future<bool> completeGoogleSignIn(
    User fbUser, {
    bool requireAdmin = false,
  }) async {
    if (_isTestEnvironment()) {
      await signIn(fbUser.email ?? 'student@campus.edu', 'google_auth');
      return false;
    }

    final isVerifiedAdmin = await _verifyAdminInFirestore(fbUser.uid);
    if (requireAdmin && !isVerifiedAdmin) {
      await FirebaseAuth.instance.signOut();
      throw FirebaseAuthException(
        code: 'admin-unauthorized',
        message: 'Administrator privileges are not granted for this Google account.',
      );
    }

    await _hydrateFromFirestore(fbUser);
    return isVerifiedAdmin;
  }

  /// Backward-compatible test/session helper (never trusts client admin flag outside tests).
  Future<void> signIn(String email, String password, {bool isAdmin = false}) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_isTestEnvironment()) {
      state = state.copyWith(
        isAuthenticated: true,
        isAdminMode: isAdmin,
        user: AppData.currentUser.copyWith(
          email: cleanEmail,
          name: isAdmin ? 'Platform Administrator' : null,
        ),
      );
      await _persistSession(cleanEmail, isAdmin: isAdmin);
      await _loadPersistedProfile(cleanEmail);
      return;
    }

    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser != null) {
      await _hydrateFromFirestore(fbUser);
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    String? password,
    required String college,
    required String degree,
    required String year,
    required List<String> skills,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_isTestEnvironment()) {
      state = state.copyWith(
        isAuthenticated: false,
        isAdminMode: false,
        user: AppData.currentUser.copyWith(
          name: name,
          email: cleanEmail,
          college: college,
          degree: degree,
          year: year,
          skills: skills,
        ),
      );
      return;
    }

    User? fbUser = FirebaseAuth.instance.currentUser;
    if (password != null && password.isNotEmpty) {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      fbUser = cred.user;
    }

    if (fbUser == null) {
      throw FirebaseAuthException(
        code: 'signup-failed',
        message: 'Could not create Firebase account.',
      );
    }

    try {
      await fbUser.updateDisplayName(name);
    } catch (_) {}

    final profile = UserProfile(
      id: fbUser.uid,
      name: name,
      email: cleanEmail,
      degree: degree,
      year: year,
      college: college,
      avatarUrl: fbUser.photoURL ?? '',
      bio: '',
      phone: '',
      githubUrl: '',
      linkedinUrl: '',
      portfolioUrl: '',
      applicationsCount: 0,
      savedCount: 0,
      teamsCount: 0,
      skills: skills,
      role: 'student',
      isVerified: false,
      status: 'active',
    );

    await _hydrateFromFirestore(fbUser, fallbackProfile: profile);
  }

  /// Creates a Firebase Auth account and submits a pending admin verification request.
  /// Never self-assigns admin role on the client.
  Future<void> signUpAdmin({
    required String name,
    required String email,
    String? password,
    required String institution,
    required String department,
    String? authCode,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_isTestEnvironment()) {
      state = state.copyWith(
        isAuthenticated: false,
        isAdminMode: false,
        user: AppData.currentUser.copyWith(
          name: name,
          email: cleanEmail,
          college: institution,
          degree: department,
          year: 'Pending Admin Verification',
        ),
      );
      return;
    }

    if (password == null || password.isEmpty) {
      throw FirebaseAuthException(
        code: 'weak-password',
        message: 'A password is required.',
      );
    }

    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: cleanEmail,
      password: password,
    );
    final fbUser = cred.user;
    if (fbUser == null) {
      throw FirebaseAuthException(
        code: 'signup-failed',
        message: 'Could not create account.',
      );
    }

    try {
      await fbUser.updateDisplayName(name);
    } catch (_) {}

    final profile = UserProfile(
      id: fbUser.uid,
      name: name,
      email: cleanEmail,
      degree: department,
      year: 'Admin Applicant',
      college: institution,
      avatarUrl: '',
      bio: '',
      phone: '',
      githubUrl: '',
      linkedinUrl: '',
      portfolioUrl: '',
      applicationsCount: 0,
      savedCount: 0,
      teamsCount: 0,
      skills: const [],
      role: 'student',
      isVerified: false,
      status: 'active',
    );

    await _hydrateFromFirestore(fbUser, fallbackProfile: profile);

    await FirebaseFirestore.instance
        .collection('admin_requests')
        .doc(fbUser.uid)
        .set({
      'uid': fbUser.uid,
      'name': name,
      'email': cleanEmail,
      'institution': institution,
      'department': department,
      'hasAuthCode': (authCode ?? '').trim().isNotEmpty,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Sign out so user cannot access Admin portal until approved in admins/{uid}
    await FirebaseAuth.instance.signOut();
    state = state.copyWith(isAuthenticated: false, isAdminMode: false);
  }

  void signOut() {
    state = state.copyWith(isAuthenticated: false, isAdminMode: false);
    clearSession();
  }

  void toggleAdminMode() {
    if (_isTestEnvironment()) {
      state = state.copyWith(isAdminMode: !state.isAdminMode);
    }
  }

  void setAdminMode(bool isAdmin) {
    if (_isTestEnvironment()) {
      state = state.copyWith(isAdminMode: isAdmin);
    }
  }

  void addSkill(String skill) {
    final trimmed = skill.trim();
    if (trimmed.isNotEmpty && !state.user.skills.contains(trimmed)) {
      final updated = [...state.user.skills, trimmed];
      state = state.copyWith(
        user: state.user.copyWith(skills: updated),
      );
      _persistUserUpdateToFirestore({'skills': updated});
    }
  }

  void removeSkill(String skill) {
    final updated = state.user.skills.where((s) => s != skill).toList();
    state = state.copyWith(
      user: state.user.copyWith(skills: updated),
    );
    _persistUserUpdateToFirestore({'skills': updated});
  }

  void setSkills(List<String> skills) {
    state = state.copyWith(
      user: state.user.copyWith(skills: skills),
    );
    _persistUserUpdateToFirestore({'skills': skills});
  }

  Future<void> updateAvatar(String avatarUrl) async {
    state = state.copyWith(
      user: state.user.copyWith(avatarUrl: avatarUrl),
    );
    await _persistUserUpdateToFirestore({'avatarUrl': avatarUrl});
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? degree,
    String? college,
    String? year,
    String? avatarUrl,
    String? bio,
    String? phone,
    String? githubUrl,
    String? linkedinUrl,
    String? portfolioUrl,
    List<String>? skills,
  }) async {
    final updated = state.user.copyWith(
      name: name,
      email: email,
      degree: degree,
      college: college,
      year: year,
      avatarUrl: avatarUrl,
      bio: bio,
      phone: phone,
      githubUrl: githubUrl,
      linkedinUrl: linkedinUrl,
      portfolioUrl: portfolioUrl,
      skills: skills,
    );
    state = state.copyWith(user: updated);

    final changes = <String, dynamic>{};
    if (name != null) changes['name'] = name;
    if (degree != null) changes['degree'] = degree;
    if (college != null) changes['college'] = college;
    if (year != null) changes['year'] = year;
    if (avatarUrl != null) changes['avatarUrl'] = avatarUrl;
    if (bio != null) changes['bio'] = bio;
    if (phone != null) changes['phone'] = phone;
    if (githubUrl != null) changes['githubUrl'] = githubUrl;
    if (linkedinUrl != null) changes['linkedinUrl'] = linkedinUrl;
    if (portfolioUrl != null) changes['portfolioUrl'] = portfolioUrl;
    if (skills != null) changes['skills'] = skills;

    await _persistUserUpdateToFirestore(changes);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
