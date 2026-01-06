import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class StudentService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Uuid _uuid = const Uuid();

  // 1. Enroll
  Future<String?> enrollStudent({
    required String schoolId,
    required String fullName,
    required String? streamId,
    required String parentEmail,
  }) async {
    try {
      final String loginToken = _uuid.v4().substring(0, 8).toUpperCase();
      await _supabase.from('students').insert({
        'school_id': schoolId,
        'full_name': fullName,
        'current_stream_id': streamId,
        'parent_email': parentEmail,
        'access_token': loginToken,
        'is_active': true,
      });
      return null;
    } catch (e) {
      return "Enrollment failed: $e";
    }
  }

  // 2. Fetch Students
  Future<List<Map<String, dynamic>>> getStudents(String schoolId) async {
    try {
      final response = await _supabase
          .from('students')
          .select('*, streams(id, name, classes(name))') 
          .eq('school_id', schoolId)
          .eq('is_active', true)
          .order('full_name');

      return List<Map<String, dynamic>>.from(response.map((s) {
        final streamData = s['streams'] ?? {};
        final classData = streamData['classes'] ?? {};
        
        String location = "Unassigned";
        if (streamData['name'] != null) {
          location = "${classData['name'] ?? ''} ${streamData['name']}";
        }

        return {
          'id': s['id'],
          'name': s['full_name'],
          'stream_id': s['current_stream_id'],
          'location': location,
          'token': s['access_token'],
        };
      }));
    } catch (e) {
      print("Error fetching students: $e");
      return [];
    }
  }

  // --- NEW FUNCTIONS REQUIRED FOR THE POPUP ---

  // 3. Update Stream
  Future<void> updateStudentStream(String studentId, String streamId) async {
    await _supabase.from('students').update({
      'current_stream_id': streamId
    }).eq('id', studentId);
  }

  // 4. Get All Subjects
  Future<List<Map<String, dynamic>>> getAllSubjects(String schoolId) async {
    final response = await _supabase.from('subjects').select().eq('school_id', schoolId);
    return List<Map<String, dynamic>>.from(response);
  }

  // 5. Get Student's Current Subjects
  Future<List<String>> getStudentSubjectIds(String studentId) async {
    final response = await _supabase
        .from('student_subjects')
        .select('subject_id')
        .eq('student_id', studentId);
    return List<String>.from(response.map((e) => e['subject_id'] as String));
  }

  // 6. Save Subjects
  Future<void> updateStudentSubjects(String studentId, List<String> subjectIds) async {
    await _supabase.from('student_subjects').delete().eq('student_id', studentId);

    if (subjectIds.isNotEmpty) {
      final List<Map<String, dynamic>> records = subjectIds.map((sid) => {
        'student_id': studentId,
        'subject_id': sid,
      }).toList();
      
      await _supabase.from('student_subjects').insert(records);
    }
  }

  // 7. Get Streams for Dropdown
  Future<List<Map<String, dynamic>>> getStreamsForDropdown(String schoolId) async {
    final response = await _supabase
        .from('streams')
        .select('id, name, classes!inner(name, school_id)')
        .eq('classes.school_id', schoolId); 
    
    return List<Map<String, dynamic>>.from(response.map((e) => {
      'id': e['id'],
      'full_name': "${e['classes']['name']} ${e['name']}"
    }));
  }
}