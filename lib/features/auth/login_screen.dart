import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../dashboard/admin_dashboard.dart';
import '../dashboard/teacher_dashboard.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_usernameCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) return;

    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);

    // DEBUG PRINT 1: Starting Login
    print("Attempting login for: ${_usernameCtrl.text}");

    final error = await authService.signInWithUsername(
      _usernameCtrl.text.trim(),
      _passwordCtrl.text.trim(),
    );

    if (error != null) {
      print("Auth Error: $error"); // DEBUG PRINT
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Auth Error: $error"),
          backgroundColor: Colors.red,
        ));
      }
      return;
    }

    // DEBUG PRINT 2: Auth Successful, fetching schools
    print("Auth success. Fetching school memberships...");
    final memberships = await authService.getUserSchools();
    print("Memberships found: ${memberships.length}"); // DEBUG PRINT

    if (mounted) {
      setState(() => _isLoading = false);

      if (memberships.isEmpty) {
        // This is the specific error likely causing your issue
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Login OK, but no School linked. Data may be missing."),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final primaryLink = memberships.first;
      print("Redirecting as role: ${primaryLink.role}"); // DEBUG PRINT

      if (primaryLink.role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => 
          AdminDashboard(
            schoolName: primaryLink.schoolName, 
            schoolId: primaryLink.schoolId
          )
        ));
      } else if (primaryLink.role == 'teacher') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => 
          const TeacherDashboard()
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Unknown role: ${primaryLink.role}")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.1))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.school, size: 60, color: Colors.blue),
              const SizedBox(height: 20),
              const Text("EduTrack Login", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              
              TextField(
                controller: _usernameCtrl,
                decoration: const InputDecoration(
                  labelText: "Username / Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
              
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[900],
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Sign In"),
                    ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
                },
                child: const Text("Need an account? Register New School"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}