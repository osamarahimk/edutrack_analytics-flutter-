// lib/features/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../dashboard/admin_dashboard.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController(); 
  final _passController = TextEditingController();
  
  void _handleLogin() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    final error = await authService.signInWithUsername(
      _usernameController.text.trim(), 
      _passController.text.trim()
    );

    if (error != null) {
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    } else {
      if (_passController.text == '123456789') {
        _promptPasswordChange();
      } else {
        print("Login Success - Go to Dashboard");
      }
    }
  }

  void _promptPasswordChange() {
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("First Time Login"),
        content: const Text("For security, please update your username and password."),
        actions: [
          TextButton(
            onPressed: () {
               Navigator.pop(context);
            }, 
            child: const Text("Update Now")
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthService>(context).isLoading;

    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.school, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              const Text("Teacher Portal", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: "Username", 
                  hintText: "e.g. John-Doe-Gayaza",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person)
                ),
              ),
              const SizedBox(height: 16),
              
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password", 
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock)
                ),
              ),
              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleLogin,
                  child: isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text("Login"),
                ),
              ),

              const SizedBox(height: 20),
              const Divider(),
              
              // --- FIXED DEV BUTTON (Now uses a valid UUID) ---
              TextButton.icon(
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text("DEV ONLY: Open Admin Dashboard"),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => 
                    const AdminDashboard(
                      schoolName: "Gayaza High (Dev)", 
                      // This UUID matches the one we just created in SQL
                      schoolId: "d0c2c2e6-7e39-4c17-88cc-662637171542" 
                    )
                  ));
                }, 
              )
            ],
          ),
        ),
      ),
    );
  }
}