// lib/features/dashboard/screens/student_management_screen.dart
import 'package:flutter/material.dart';
import '../../../services/student_service.dart';

class StudentManagementScreen extends StatefulWidget {
  final String schoolId;
  const StudentManagementScreen({super.key, required this.schoolId});

  @override
  State<StudentManagementScreen> createState() => _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final StudentService _service = StudentService();
  List<Map<String, dynamic>> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await _service.getStudents(widget.schoolId);
    if(mounted) setState(() { _students = data; _isLoading = false; });
  }

  void _showEnrollDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Enroll New Student"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Full Name")),
            const SizedBox(height: 10),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: "Parent Email (Optional)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              await _service.enrollStudent(
                schoolId: widget.schoolId,
                fullName: nameCtrl.text,
                streamId: null, 
                parentEmail: emailCtrl.text,
              );
              if (mounted) {
                Navigator.pop(context);
                _loadData();
              }
            }, 
            child: const Text("Enroll")
          )
        ],
      )
    );
  }

  // --- NEW: Opens the details sheet for assignments ---
  void _openStudentDetails(Map<String, dynamic> student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => StudentDetailsSheet(
        schoolId: widget.schoolId,
        studentId: student['id'],
        studentName: student['name'],
        currentStreamId: student['stream_id'],
        service: _service,
        onUpdate: _loadData, // Refresh list after closing
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Student Body", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: _showEnrollDialog, 
                  icon: const Icon(Icons.person_add), 
                  label: const Text("Enroll Student")
                )
              ],
            ),
            const SizedBox(height: 20),
            _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : Expanded(
                  child: _students.isEmpty
                    ? const Center(child: Text("No students enrolled yet.")) 
                    : ListView.builder(
                    itemCount: _students.length,
                    itemBuilder: (ctx, i) {
                      final s = _students[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(child: Text(s['name'][0])),
                          title: Text(s['name']),
                          subtitle: Text(s['location']),
                          trailing: const Icon(Icons.edit, color: Colors.blue), // <--- Look for this Pencil Icon
                          onTap: () => _openStudentDetails(s), // <--- This is the missing link!
                        ),
                      );
                    },
                  ),
                )
          ],
        ),
      ),
    );
  }
}

// --- SUB-WIDGET: The Assignment Sheet ---
class StudentDetailsSheet extends StatefulWidget {
  final String schoolId;
  final String studentId;
  final String studentName;
  final String? currentStreamId;
  final StudentService service;
  final VoidCallback onUpdate;

  const StudentDetailsSheet({
    super.key, 
    required this.schoolId, 
    required this.studentId, 
    required this.studentName,
    required this.currentStreamId,
    required this.service,
    required this.onUpdate,
  });

  @override
  State<StudentDetailsSheet> createState() => _StudentDetailsSheetState();
}

class _StudentDetailsSheetState extends State<StudentDetailsSheet> {
  bool _loading = true;
  List<Map<String, dynamic>> _streams = [];
  List<Map<String, dynamic>> _allSubjects = [];
  List<String> _selectedSubjectIds = [];
  String? _selectedStreamId;

  @override
  void initState() {
    super.initState();
    _selectedStreamId = widget.currentStreamId;
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    // Parallel fetching for speed
    final streams = await widget.service.getStreamsForDropdown(widget.schoolId);
    final subjects = await widget.service.getAllSubjects(widget.schoolId);
    final existingSubjects = await widget.service.getStudentSubjectIds(widget.studentId);

    if (mounted) {
      setState(() {
        _streams = streams;
        _allSubjects = subjects;
        _selectedSubjectIds = existingSubjects;
        _loading = false;
      });
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _loading = true);
    
    // 1. Update Stream
    if (_selectedStreamId != widget.currentStreamId) {
      if (_selectedStreamId != null) {
        await widget.service.updateStudentStream(widget.studentId, _selectedStreamId!);
      }
    }

    // 2. Update Subjects
    await widget.service.updateStudentSubjects(widget.studentId, _selectedSubjectIds);

    if (mounted) {
      widget.onUpdate(); // Tell parent to refresh
      Navigator.pop(context); // Close sheet
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Manage ${widget.studentName}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Divider(),
          if (_loading) const LinearProgressIndicator(),
          const SizedBox(height: 10),
          
          // --- SECTION 1: CLASS ASSIGNMENT ---
          const Text("Assign Class Stream", style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButtonFormField<String>(
            value: _selectedStreamId,
            items: _streams.map((s) => DropdownMenuItem(
              value: s['id'] as String,
              child: Text(s['full_name']),
            )).toList(),
            onChanged: (val) => setState(() => _selectedStreamId = val),
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Select Class"),
          ),
          const SizedBox(height: 20),

          // --- SECTION 2: SUBJECTS ---
          const Text("Registered Subjects", style: TextStyle(fontWeight: FontWeight.bold)),
          const Text("Select the subjects this student takes:", style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: ListView.builder(
                itemCount: _allSubjects.length,
                itemBuilder: (ctx, i) {
                  final sub = _allSubjects[i];
                  final isSelected = _selectedSubjectIds.contains(sub['id']);
                  return CheckboxListTile(
                    title: Text(sub['name']),
                    subtitle: Text(sub['code'] ?? ''),
                    value: isSelected,
                    onChanged: (bool? checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedSubjectIds.add(sub['id']);
                        } else {
                          _selectedSubjectIds.remove(sub['id']);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _saveChanges,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[900], foregroundColor: Colors.white),
              icon: const Icon(Icons.save),
              label: const Text("Save Changes"),
            ),
          )
        ],
      ),
    );
  }
}