// lib/features/dashboard/admin/logic/teacher_creation_service.dart

import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../utils/credential_generator.dart';

class TeacherCreationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // This function is called when Admin fills the "Add Teacher" form
  Future<String> createTeacherAccount({
    required String firstName,
    required String lastName,
    required String schoolName,
    required String schoolId,
  }) async {
    
    // 1. Generate the Credentials
    final username = CredentialGenerator.generateUsername(
      firstName: firstName, 
      lastName: lastName, 
      schoolName: schoolName
    );
    final email = CredentialGenerator.toSystemEmail(username);
    const defaultPassword = "123456789";

    // 2. Call Supabase Edge Function to create the user
    // (We cannot do auth.signUp() here because it would log the Admin out!)
    try {
      final response = await _supabase.functions.invoke(
        'create-teacher-user', // You will need to deploy this function later
        body: {
          'email': email,
          'password': defaultPassword,
          'full_name': "$firstName $lastName",
          'school_id': schoolId,
          'role': 'teacher'
        },
      );
      
      if (response.status != 200) {
        throw "Failed to create user on server.";
      }

      return "Success! Username: $username | Password: $defaultPassword";
      
    } catch (e) {
      return "Error: $e";
    }
  }
}