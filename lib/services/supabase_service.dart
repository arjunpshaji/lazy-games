import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Public row returned by `public.get_leaderboard`.
class LeaderboardEntry {
  final String userId;
  final String username;
  final String avatarId;
  final int totalXp;
  final int totalStars;
  final int totalWins;

  const LeaderboardEntry({
    required this.userId,
    required this.username,
    required this.avatarId,
    required this.totalXp,
    required this.totalStars,
    required this.totalWins,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['user_id'] as String,
      username: (json['username'] as String?) ?? 'Adventurer',
      avatarId: (json['avatar_id'] as String?) ?? 'crown_knight',
      totalXp: (json['total_xp'] as num?)?.toInt() ?? 0,
      totalStars: (json['total_stars'] as num?)?.toInt() ?? 0,
      totalWins: (json['total_wins'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Central Supabase wrapper handling anonymous play, Email/Password auth,
/// Google OAuth, password reset, and public Leaderboard RPC queries.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  static const _url = 'https://nhxbeqmamxjvtgcvjjgk.supabase.co';
  static const _anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5oeGJlcW1hbXhqdnRnY3ZqamdrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODI3MDc2NDgsImV4cCI6MjA5ODI4MzY0OH0.TXvEnbNVuGzgLyt0q4j8LoUzyvmzT5bykMtEzuABohc';

  bool _initialized = false;

  /// Initializes the local Supabase client without blocking startup on network auth.
  static Future<void> initialize() async {
    if (instance._initialized) return;
    try {
      await Supabase.initialize(url: _url, anonKey: _anonKey);
      instance._initialized = true;
    } catch (e) {
      debugPrint('[SupabaseService] Init error: $e');
    }
  }

  /// Warms up anonymous auth in the background after the first frame renders.
  Future<void> warmUpSession() async {
    if (!_initialized) return;
    await _signInAnonymouslyIfNeeded();
  }

  bool get isInitialized => _initialized;
  SupabaseClient get client => Supabase.instance.client;
  User? get currentUser => _initialized ? client.auth.currentUser : null;
  String? get userId => currentUser?.id;
  String? get currentEmail => currentUser?.email;
  bool get isAnonymous => currentUser?.isAnonymous ?? true;
  bool get isLinkedAccount => currentUser != null && !isAnonymous;

  String get authProviderLabel {
    final user = currentUser;
    if (user == null || user.isAnonymous) return 'Guest Account';
    final provider = user.appMetadata['provider'] as String?;
    if (provider == 'google') return 'Google Account';
    return 'Email Account';
  }

  Stream<AuthState> get onAuthStateChange => client.auth.onAuthStateChange;

  /// Ensures the user has a valid authenticated session, retrying anonymous sign-in if needed.
  Future<String> ensureAuthenticated() async {
    if (!_initialized) {
      throw Exception('Cloud sync unavailable while offline.');
    }
    final session = client.auth.currentSession;
    if (session != null) return session.user.id;

    final response = await client.auth
        .signInAnonymously()
        .timeout(const Duration(seconds: 6));
    final uid = response.user?.id;
    if (uid == null) {
      throw Exception(
        'Failed to obtain a user ID. Verify Anonymous Sign-in is enabled in Supabase.',
      );
    }
    return uid;
  }

  /// Sign in with Email & Password.
  Future<AuthResponse> signInWithEmail(String email, String password) {
    return client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Create a new account (or upgrade via email metadata) with Email & Password.
  Future<AuthResponse> signUpWithEmail(
    String email,
    String password, {
    String? username,
  }) {
    return client.auth.signUp(
      email: email.trim(),
      password: password,
      data: username != null && username.trim().isNotEmpty
          ? {'username': username.trim()}
          : null,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return client.auth.resetPasswordForEmail(email.trim());
  }

  /// Launches Google OAuth via Supabase (configure Google provider & redirect URLs in Supabase Dashboard).
  Future<bool> signInWithGoogle() async {
    final redirectTo = kIsWeb
        ? '${Uri.base.origin}/'
        : 'io.supabase.lazygames://login-callback/';
    return client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
    );
  }

  /// Signs out from Email/Google and creates a fresh Guest session so gameplay stays uninterrupted.
  Future<void> signOutToGuest() async {
    await client.auth.signOut();
    await _signInAnonymouslyIfNeeded();
  }

  /// Calls the safe `public.get_leaderboard` RPC.
  Future<List<LeaderboardEntry>> fetchLeaderboard({int limit = 25}) async {
    final res = await client.rpc(
      'get_leaderboard',
      params: {'limit_count': limit},
    );
    final rows = (res as List<dynamic>? ?? []);
    return rows
        .map((r) => LeaderboardEntry.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<void> _signInAnonymouslyIfNeeded() async {
    try {
      final uid = await ensureAuthenticated();
      debugPrint('[SupabaseService] Authenticated user: $uid');
    } catch (e) {
      debugPrint('[SupabaseService] Auth error: $e');
    }
  }
}
