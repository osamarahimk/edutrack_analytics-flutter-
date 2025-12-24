// lib/services/teacher_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class TeacherService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // 1. Fetch all teachers (READ)
  Future<List<Map<String, dynamic>>> getTeachers(String schoolId) async {
    try {
      final response = await _supabase
          .from('school_memberships')
          .select('id, user_id, role, profiles(full_name, email)') 
          .eq('school_id', schoolId)
          .eq('role', 'teacher');
      
      return List<Map<String, dynamic>>.from(response.map((e) {
        final profile = e['profiles'] ?? {};
        // Extract "Rahim-Gayaza" from "Rahim-Gayaza@edutrack.internal"
        String displayUser = '---';
        if (profile['email'] != null) {
          displayUser = profile['email'].toString().split('@')[0];
        }

        return {
          'id': e['id'], 
          'name': profile['full_name'] ?? 'Unknown',
          'username': displayUser
        };
      }));
    } catch (e) {
      print('Error fetching teachers: $e');
      return [];
    }
  }

  // 2. Add Teacher (WRITE) -> Calls the SQL Function we just created
  Future<String?> addTeacher({
    required String schoolId,
    required String fullName,
    required String username,
  }) async {
    try {
      // RPC = Remote Procedure Call (Calling the SQL function)
      await _supabase.rpc('create_teacher_account', params: {
        'teacher_name': fullName,
        'username': username,
        'password': '123456789', // Default password
        'school_uuid': schoolId,
      });

      return null; // Success
    } catch (e) {
      // Return the error message to show in the SnackBar
      return "Failed to add teacher: ${e.toString()}";
    }
  }
}