// lib/features/dashboard/teacher_dashboard.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/grading_service.dart';
import 'screens/grading_screen.dart'; // We will create this next

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final GradingService _service = GradingService();
  List<Map<String, dynamic>> _myClasses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMyClasses();
  }

  Future<void> _loadMyClasses() async {
    final data = await _service.getMyClasses();
    if (mounted) setState(() { _myClasses = data; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Teacher Portal"),
        backgroundColor: Colors.teal[800], // Different color to distinguish from Admin
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthService>(context, listen: false).signOut();
              // Navigate back to Login (Assuming logic exists)
            },
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("My Assigned Classes", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Expanded(
                  child: _myClasses.isEmpty 
                    ? const Center(child: Text("You have not been assigned any classes yet."))
                    : ListView.builder(
                        itemCount: _myClasses.length,
                        itemBuilder: (ctx, i) {
                          final cls = _myClasses[i];
                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.teal[100],
                                child: const Icon(Icons.book, color: Colors.teal),
                              ),
                              title: Text(cls['subject_name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(cls['class_name']),
                              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                              onTap: () {
                                // Navigate to Grading Screen
                                Navigator.push(context, MaterialPageRoute(builder: (_) => 
                                  GradingScreen(
                                    streamId: cls['stream_id'],
                                    subjectId: cls['subject_id'],
                                    className: cls['class_name'],
                                    subjectName: cls['subject_name'],
                                  )
                                ));
                              },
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