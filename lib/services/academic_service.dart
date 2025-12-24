// lib/services/academic_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class AcademicService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // --- CLASSES ---
  
  // Fetch all classes for a specific school (e.g., Senior 1, Senior 2)
  Future<List<Map<String, dynamic>>> getClasses(String schoolId) async {
    try {
      final response = await _supabase
          .from('classes')
          .select('*')
          .eq('school_id', schoolId)
          .order('level_index', ascending: true); // Sort by level (S1, S2...)
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching classes: $e');
      return [];
    }
  }

  Future<String?> createClass(String schoolId, String name, int levelIndex) async {
    try {
      await _supabase.from('classes').insert({
        'school_id': schoolId,
        'name': name,
        'level_index': levelIndex,
      });
      return null; // Success
    } catch (e) {
      return "Error creating class: $e";
    }
  }

  // --- STREAMS ---

  // Fetch streams for a specific class (e.g., S1 Blue, S1 Red)
  Future<List<Map<String, dynamic>>> getStreams(String classId) async {
    try {
      final response = await _supabase
          .from('streams')
          .select('*, school_memberships(user_id, role)') // Fetch teacher info if assigned
          .eq('class_id', classId);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      return [];
    }
  }

  Future<String?> createStream(String classId, String name) async {
    try {
      await _supabase.from('streams').insert({
        'class_id': classId,
        'name': name,
      });
      return null;
    } catch (e) {
      return "Error creating stream: $e";
    }
  }
}