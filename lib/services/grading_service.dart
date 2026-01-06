// lib/services/grading_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class GradingService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // 1. Fetch classes assigned to the logged-in Teacher
  Future<List<Map<String, dynamic>>> getMyClasses() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      // Join: TeacherSubjects -> Subjects & Streams & Classes
      final response = await _supabase
          .from('teacher_subjects')
          .select('*, subjects(name, code), streams(name, classes(name))')
          .eq('teacher_id', userId); // <--- CRITICAL: Filter by current user

      return List<Map<String, dynamic>>.from(response.map((e) {
        final sub = e['subjects'] ?? {};
        final strm = e['streams'] ?? {};
        final cls = strm['classes'] ?? {};

        return {
          'subject_id': e['subject_id'],
          'stream_id': e['stream_id'],
          'subject_name': sub['name'],
          'class_name': "${cls['name']} ${strm['name']}",
        };
      }));
    } catch (e) {
      print("Error fetching my classes: $e");
      return [];
    }
  }

  // 2. Fetch Students + Their Marks for a specific subject
  Future<List<Map<String, dynamic>>> getGradebook(String streamId, String subjectId) async {
    try {
      // Fetch students in the stream
      final students = await _supabase
          .from('students')
          .select('id, full_name')
          .eq('current_stream_id', streamId)
          .order('full_name');

      // Fetch existing marks for this subject
      final marks = await _supabase
          .from('marks')
          .select('student_id, score')
          .eq('subject_id', subjectId);

      // Merge the two lists
      List<Map<String, dynamic>> gradebook = [];
      for (var s in students) {
        final markEntry = marks.firstWhere(
          (m) => m['student_id'] == s['id'],
          orElse: () => {'score': null},
        );

        gradebook.add({
          'student_id': s['id'],
          'name': s['full_name'],
          'score': markEntry['score'], // Will be null if no mark yet
        });
      }
      return gradebook;
    } catch (e) {
      print("Error fetching gradebook: $e");
      return [];
    }
  }

  // 3. Save a Mark (Upsert: Insert if new, Update if exists)
  Future<void> saveMark({
    required String studentId,
    required String subjectId,
    required int score,
  }) async {
    await _supabase.from('marks').upsert({
      'student_id': studentId,
      'subject_id': subjectId,
      'score': score,
    }, onConflict: 'student_id, subject_id');
  }
}