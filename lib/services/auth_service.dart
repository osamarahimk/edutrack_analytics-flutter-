// lib/services/auth_service.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/credential_generator.dart';
import '../models/user_profile.dart'; 

class AuthService extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // --- 1. LOGIN ---
  Future<String?> signInWithUsername(String username, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Convert "Rahim-Gayaza" -> "Rahim-Gayaza@edutrack.internal"
      // If it looks like an email, use it directly (for Admins)
      String email = username;
      if (!username.contains('@')) {
         email = CredentialGenerator.toSystemEmail(username);
      }

      final AuthResponse res = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (res.user == null) {
        _isLoading = false;
        notifyListeners();
        return "Login failed: User not found";
      }

      _isLoading = false;
      notifyListeners();
      return null; 
    } on AuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "An unexpected error occurred: $e";
    }
  }

  // --- 2. GET USER SCHOOLS ---
  Future<List<SchoolMembership>> getUserSchools() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      // Safe Select: We request specific columns to prevent API schema crashes
      final data = await _supabase
          .from('school_memberships')
          .select('school_id, role, is_active, schools(name)') 
          .eq('user_id', userId)
          .eq('is_active', true);

      final List<dynamic> rows = data as List<dynamic>;
      return rows.map((e) => SchoolMembership.fromSupabase(e)).toList();
    } catch (e) {
      print("Error fetching schools: $e");
      return [];
    }
  }

  // --- 3. REGISTER NEW SCHOOL (FINAL FIX) ---
  Future<String?> registerSchool({
    required String schoolName,
    required String adminName,
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // STEP A: Create the user using Supabase Auth
      final AuthResponse res = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (res.user == null) {
        _isLoading = false;
        notifyListeners();
        return "Registration failed: Could not create user.";
      }

      // STEP B: Call SQL with EXPLICIT ID
      // We pass the new User ID manually so the database doesn't have to guess.
      // This fixes the "violates not-null constraint" error.
      await _supabase.rpc('create_school_for_new_admin', params: {
        'school_name': schoolName,
        'admin_full_name': adminName,
        'new_user_id': res.user!.id,  // <--- KEY FIX
        'admin_email': email,         // <--- KEY FIX
      });

      _isLoading = false;
      notifyListeners();
      return null; // Success

    } on AuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return "Auth Error: ${e.message}";
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "Registration Error: $e";
    }
  }

  // --- 4. SIGN OUT ---
  Future<void> signOut() async {
    await _supabase.auth.signOut();
    notifyListeners();
  }
}