import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  // Sign up user
  Future<String?> signUp(String email, String password, String name) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    final userId = response.user?.id;

    if (userId != null) {
      // Save user info in users table
      await supabase.from('users').insert({
        'id': userId,
        'name': name,
        'email': email,
      });
    }

    return response.user?.id;
  }

  // Login user
  Future<String?> login(String email, String password) async {
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response.user?.id;
  }

  // Logout
  Future<void> logout() async {
    await supabase.auth.signOut();
  }

  // Get current user
  User? getCurrentUser() {
    return supabase.auth.currentUser;
  }
}