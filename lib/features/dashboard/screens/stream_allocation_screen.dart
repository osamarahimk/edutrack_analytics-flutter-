// lib/features/dashboard/screens/stream_allocation_screen.dart
import 'package:flutter/material.dart';
import '../../../services/subject_service.dart';
import '../../../services/teacher_service.dart';

class StreamAllocationScreen extends StatefulWidget {
  final String schoolId;
  final String streamId;
  final String streamName;
  final String className;

  const StreamAllocationScreen({
    super.key,
    required this.schoolId,
    required this.streamId,
    required this.streamName,
    required this.className,
  });

  @override
  State<StreamAllocationScreen> createState() => _StreamAllocationScreenState();
}

class _StreamAllocationScreenState extends State<StreamAllocationScreen> {
  final SubjectService _subjectService = SubjectService();
  final TeacherService _teacherService = TeacherService();

  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _availableSubjects = [];
  List<Map<String, dynamic>> _availableTeachers = [];
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final assignments = await _subjectService.getStreamAssignments(widget.streamId);
    final subjects = await _subjectService.getSubjects(widget.schoolId);
    final teachers = await _teacherService.getTeachers(widget.schoolId);

    if (mounted) {
      setState(() {
        _assignments = assignments;
        _availableSubjects = subjects;
        _availableTeachers = teachers;
        _isLoading = false;
      });
    }
  }

  void _showAssignDialog() {
    String? selectedSubjectId;
    String? selectedTeacherId;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Assign Subject Teacher"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Select Subject"),
                items: _availableSubjects.map((s) => DropdownMenuItem(
                  value: s['id'] as String,
                  child: Text("${s['name']} (${s['code']})"),
                )).toList(),
                onChanged: (val) => setDialogState(() => selectedSubjectId = val),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: "Select Teacher"),
                items: _availableTeachers.map((t) => DropdownMenuItem(
                  value: t['id'] as String,
                  child: Text(t['name']),
                )).toList(),
                onChanged: (val) => setDialogState(() => selectedTeacherId = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                if (selectedSubjectId == null || selectedTeacherId == null) return;
                
                await _subjectService.assignTeacherToStream(
                  teacherId: selectedTeacherId!,
                  subjectId: selectedSubjectId!,
                  streamId: widget.streamId,
                );
                
                if (mounted) {
                  Navigator.pop(context);
                  _loadData();
                }
              }, 
              child: const Text("Assign")
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.className} - ${widget.streamName}"),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Subject Allocations", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ElevatedButton.icon(
                      onPressed: _showAssignDialog, 
                      icon: const Icon(Icons.link), 
                      label: const Text("Assign Teacher")
                    )
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: _assignments.isEmpty 
                  ? const Center(child: Text("No subjects assigned yet."))
                  : ListView.builder(
                      itemCount: _assignments.length,
                      itemBuilder: (context, index) {
                        final item = _assignments[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue[100],
                            child: Text(item['code'].substring(0, 1)),
                          ),
                          title: Text(item['subject']),
                          subtitle: Text("Teacher: ${item['teacher']}"),
                          trailing: const Icon(Icons.check_circle, color: Colors.green),
                        );
                      },
                    ),
              )
            ],
          ),
    );
  }
}