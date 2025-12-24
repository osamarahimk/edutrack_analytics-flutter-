// lib/features/dashboard/screens/subject_management_screen.dart
import 'package:flutter/material.dart';
import '../../../services/subject_service.dart';

class SubjectManagementScreen extends StatefulWidget {
  final String schoolId;
  const SubjectManagementScreen({super.key, required this.schoolId});

  @override
  State<SubjectManagementScreen> createState() => _SubjectManagementScreenState();
}

class _SubjectManagementScreenState extends State<SubjectManagementScreen> {
  final SubjectService _service = SubjectService();
  List<Map<String, dynamic>> _subjects = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final data = await _service.getSubjects(widget.schoolId);
    if(mounted) {
      setState(() {
        _subjects = data;
        _isLoading = false;
      });
    }
  }

  void _showAddDialog() {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add New Subject"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Subject Name (e.g. Mathematics)")),
            const SizedBox(height: 10),
            TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: "Code (e.g. MTC)")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              await _service.createSubject(widget.schoolId, nameCtrl.text, codeCtrl.text);
              if (mounted) {
                Navigator.pop(context);
                _loadSubjects();
              }
            }, 
            child: const Text("Add Subject")
          )
        ],
      )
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
                const Text("School Subjects", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: _showAddDialog, 
                  icon: const Icon(Icons.add), 
                  label: const Text("New Subject")
                )
              ],
            ),
            const SizedBox(height: 20),
            _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, // Adjust based on screen size
                    childAspectRatio: 2.5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10
                  ),
                  itemCount: _subjects.length,
                  itemBuilder: (ctx, i) {
                    final sub = _subjects[i];
                    return Card(
                      color: Colors.blue[50],
                      child: Center(
                        child: ListTile(
                          title: Text(sub['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Code: ${sub['code'] ?? '--'}"),
                          leading: const Icon(Icons.book, color: Colors.blue),
                        ),
                      ),
                    );
                  }
                ),
              )
          ],
        ),
      ),
    );
  }
}