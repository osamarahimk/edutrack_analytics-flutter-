// lib/services/subject_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SubjectService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // 1. Fetch all subjects for the school
  Future<List<Map<String, dynamic>>> getSubjects(String schoolId) async {
    try {
      final response = await _supabase
          .from('subjects')
          .select('*')
          .eq('school_id', schoolId)
          .order('name', ascending: true);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching subjects: $e');
      return [];
    }
  }

  // 2. Create a new subject (e.g., "Mathematics", Code: "MTC")
  Future<String?> createSubject(String schoolId, String name, String code) async {
    try {
      await _supabase.from('subjects').insert({
        'school_id': schoolId,
        'name': name,
        'code': code.toUpperCase(),
      });
      return null;
    } catch (e) {
      return "Error creating subject: $e";
    }
  }

  // --- TEACHER ALLOCATION (The Link) ---
  
  // 3. Assign a teacher to a specific subject in a specific stream
  Future<String?> assignTeacherToStream({
    required String teacherId,
    required String subjectId,
    required String streamId,
  }) async {
    try {
      await _supabase.from('teacher_subjects').insert({
        'teacher_id': teacherId,
        'subject_id': subjectId,
        'stream_id': streamId,
      });
      return null;
    } catch (e) {
      return "Assignment failed: $e";
    }
  }

  // 4. (NEW) Fetch all subjects taught in a specific stream and who teaches them
  Future<List<Map<String, dynamic>>> getStreamAssignments(String streamId) async {
    try {
      // Fetch teacher_subjects and join with subjects and teacher profiles
      final response = await _supabase
          .from('teacher_subjects')
          .select('id, subjects(name, code), school_memberships(profiles(full_name))')
          .eq('stream_id', streamId);

      // Map the nested Supabase response to a flat list for the UI
      return List<Map<String, dynamic>>.from(response.map((e) {
        // Handle potential nulls safely, though database constraints usually prevent them
        final subject = e['subjects'] ?? {'name': 'Unknown', 'code': '???'};
        final membership = e['school_memberships'] ?? {};
        final profile = membership['profiles'] ?? {'full_name': 'Unknown Teacher'};

        return {
          'id': e['id'],
          'subject': subject['name'],
          'code': subject['code'],
          'teacher': profile['full_name'],
        };
      }));
    } catch (e) {
      print('Error fetching assignments: $e');
      return [];
    }
  }
}