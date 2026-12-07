import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient? _tryGetClient() {
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
}

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(Supabase.instance.client);
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  final client = _tryGetClient();
  if (client == null) return const Stream.empty();
  return client.auth.onAuthStateChange;
});

final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider).asData?.value;
  return authState?.session?.user ?? _tryGetClient()?.auth.currentUser;
});

final userProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(authServiceProvider).getProfile(user.id);
});

final userRoleProvider = FutureProvider<String?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final profileAsync = ref.watch(userProfileProvider);
  return profileAsync.when(
    data: (profile) => profile?['role'] as String? ?? 'family',
    loading: () => null,
    error: (e, st) => 'family',
  );
});

class AuthService {
  final SupabaseClient _client;

  AuthService(this._client);

  User? get currentUser => _client.auth.currentUser;

  Future<AuthResponse> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return response;
    } on AuthException catch (e) {
      throw _parseAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  Future<AuthResponse> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    String intendedRole = 'family',
  }) async {
    final safeRole = intendedRole == 'companion' ? 'companion' : 'family';
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'phone': phone.trim(),
          'intended_role': safeRole,
        },
      );

      final user = response.user;
      if (user != null && response.session != null) {
        try {
          await _client
              .from('profiles')
              .update({'full_name': fullName.trim(), 'phone': phone.trim()})
              .eq('id', user.id);
        } catch (_) {
          // Trigger sets initial profile
        }
      }

      return response;
    } on AuthException catch (e) {
      throw _parseAuthException(e);
    } catch (e) {
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  Future<void> resendVerificationEmail(String email) async {
    try {
      await _client.auth.resend(type: OtpType.signup, email: email.trim());
    } on AuthException catch (e) {
      throw _parseAuthException(e);
    } catch (_) {
      throw 'Failed to resend verification email. Please try again.';
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } on AuthException catch (e) {
      throw _parseAuthException(e);
    } catch (e) {
      throw 'Failed to send password reset email. Please try again.';
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e) {
      throw _parseAuthException(e);
    } catch (_) {
      throw 'Failed to update password. Please try again.';
    }
  }

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final response = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (_) {
      return null;
    }
  }

  Future<void> updateProfile({
    required String userId,
    required String fullName,
    required String phone,
    String? avatarUrl,
  }) async {
    try {
      final payload = <String, dynamic>{
        'full_name': fullName.trim(),
        'phone': phone.trim(),
      };
      if (avatarUrl != null) {
        payload['avatar_url'] = avatarUrl;
      }
      await _client.from('profiles').update(payload).eq('id', userId);
    } on PostgrestException catch (e) {
      throw e.message;
    } catch (e) {
      throw 'Failed to update profile. Please try again.';
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw 'Failed to sign out. Please try again.';
    }
  }

  String _parseAuthException(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('email not confirmed') ||
        msg.contains('email_not_confirmed')) {
      return 'Please confirm your email first. Check your inbox or resend the verification email.';
    } else if (msg.contains('invalid login credentials') ||
        msg.contains('invalid_credentials')) {
      return 'Invalid email or password. Please check your credentials and try again.';
    } else if (msg.contains('already registered') ||
        msg.contains('user_already_exists') ||
        msg.contains('already exists')) {
      return 'An account with this email address already exists.';
    } else if (msg.contains('password should be at least')) {
      return 'Password should be at least 6 characters.';
    } else if (msg.contains('rate limit')) {
      return 'Too many requests. Please wait a moment and try again.';
    }
    return e.message;
  }
}
