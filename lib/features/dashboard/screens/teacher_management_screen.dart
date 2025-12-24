// lib/features/dashboard/screens/teacher_management_screen.dart
import 'package:flutter/material.dart';
import '../../../services/teacher_service.dart';
import '../../../utils/credential_generator.dart';

class TeacherManagementScreen extends StatefulWidget {
  final String schoolId;
  const TeacherManagementScreen({super.key, required this.schoolId});

  @override
  State<TeacherManagementScreen> createState() => _TeacherManagementScreenState();
}

class _TeacherManagementScreenState extends State<TeacherManagementScreen> {
  final TeacherService _service = TeacherService();
  List<Map<String, dynamic>> _teachers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTeachers();
  }

  Future<void> _loadTeachers() async {
    final data = await _service.getTeachers(widget.schoolId);
    if(mounted) {
      setState(() {
        _teachers = data;
        _isLoading = false;
      });
    }
  }

  void _showAddTeacherDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTeacherDialog(
        schoolId: widget.schoolId,
        onAdd: (name, username) async {
          // Call the Service to Save to Database
          final error = await _service.addTeacher(
            schoolId: widget.schoolId,
            fullName: name,
            username: username,
          );

          if (mounted) {
            if (error == null) {
              Navigator.pop(context);
              _loadTeachers(); // Refresh the list from DB
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Teacher Saved!")));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
            }
          }
        },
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
                const Text("Staff List", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: _showAddTeacherDialog,
                  icon: const Icon(Icons.add),
                  label: const Text("Add Teacher"),
                )
              ],
            ),
            const SizedBox(height: 20),
            _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Expanded(
                  child: _teachers.isEmpty 
                    ? const Center(child: Text("No teachers found."))
                    : ListView.builder(
                        itemCount: _teachers.length,
                        itemBuilder: (context, index) {
                          final teacher = _teachers[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text(teacher['name'][0])),
                              title: Text(teacher['name']),
                              subtitle: Text("User: ${teacher['username']}"),
                              trailing: const Chip(label: Text("Active"), backgroundColor: Colors.greenAccent),
                            ),
                          );
                        },
                      ),
                ),
          ],
        ),
      ),
    );
  }
}

// --- DIALOG WIDGET ---
class AddTeacherDialog extends StatefulWidget {
  final String schoolId;
  final Function(String name, String username) onAdd;

  const AddTeacherDialog({super.key, required this.schoolId, required this.onAdd});

  @override
  State<AddTeacherDialog> createState() => _AddTeacherDialogState();
}

class _AddTeacherDialogState extends State<AddTeacherDialog> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  String _generatedUsername = "---";

  void _updatePreview() {
    if (_firstNameCtrl.text.isEmpty || _lastNameCtrl.text.isEmpty) return;

    final user = CredentialGenerator.generateUsername(
      firstName: _firstNameCtrl.text,
      lastName: _lastNameCtrl.text,
      schoolName: "School", // In real app, fetch school name
    );

    setState(() => _generatedUsername = user);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add New Teacher"),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _firstNameCtrl, decoration: const InputDecoration(labelText: "First Name"), onChanged: (_) => _updatePreview()),
            const SizedBox(height: 10),
            TextField(controller: _lastNameCtrl, decoration: const InputDecoration(labelText: "Last Name"), onChanged: (_) => _updatePreview()),
            const SizedBox(height: 20),
            Text("Username: $_generatedUsername", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          onPressed: () => widget.onAdd("${_firstNameCtrl.text} ${_lastNameCtrl.text}", _generatedUsername),
          child: const Text("Create Account"),
        ),
      ],
    );
  }
}