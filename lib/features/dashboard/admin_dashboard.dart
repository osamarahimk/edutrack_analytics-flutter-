// lib/features/dashboard/admin_dashboard.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'screens/teacher_management_screen.dart';
import 'screens/academic_structure_screen.dart';
import 'screens/subject_management_screen.dart'; // <--- Ensure this import is here
// import 'screens/student_management_screen.dart'; // Uncomment when you create the student screen

class AdminDashboard extends StatefulWidget {
  final String schoolName;
  final String schoolId;

  const AdminDashboard({
    super.key, 
    required this.schoolName, 
    required this.schoolId
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      TeacherManagementScreen(schoolId: widget.schoolId),
      AcademicStructureScreen(schoolId: widget.schoolId),
      SubjectManagementScreen(schoolId: widget.schoolId), // <--- This class name should now be found
      const Center(child: Text("Students (Coming Soon)")), // Placeholder until next step
      const Center(child: Text("Analytics (Coming Soon)")),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.schoolName} - Admin"),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
               Provider.of<AuthService>(context, listen: false).signOut();
               Navigator.of(context).popUntil((route) => route.isFirst);
            },
          )
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.people), label: Text('Teachers')),
              NavigationRailDestination(icon: Icon(Icons.class_), label: Text('Classes')),
              NavigationRailDestination(icon: Icon(Icons.library_books), label: Text('Subjects')),
              NavigationRailDestination(icon: Icon(Icons.school), label: Text('Students')),
              NavigationRailDestination(icon: Icon(Icons.bar_chart), label: Text('Analytics')),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
    );
  }
}